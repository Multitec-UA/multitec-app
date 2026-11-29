"""GET/POST /claude/seats and the per-seat actions (design round D3)."""

from __future__ import annotations

from dataclasses import replace
from datetime import date, datetime
from zoneinfo import ZoneInfo

import pytest

from app import members, seatlogic
from app.adapters.billing import OpenInvoice
from tests.conftest import ANA, BOB, DAY, NOW, as_, make_client, sub

MAIN, SECOND = (o["uuid"] for o in seatlogic.REGISTRY)
PREM_PRICE, PREM_PROD = "price_1U9mKfA0uAixpfy33xG07VzP", "prod_VA6XwzBIPeZs36"
STD_PRICE, STD_PROD = "price_1UgO7PA0uAixpfy3tQ3OtjjK", "prod_VhniDfZvZPraAD"


def ts(y, m, d):
    """Noon in Madrid, as a unix stamp."""
    return int(datetime(y, m, d, 12, tzinfo=ZoneInfo("Europe/Madrid")).timestamp())


@pytest.fixture(autouse=True)
def fixed_today(monkeypatch):
    monkeypatch.setattr(members, "madrid_today", lambda: date(2026, 11, 29))


def seat(id, customer, tier="standard", **kw):
    price, prod, amount = (STD_PRICE, STD_PROD, 1000) if tier == "standard" else (PREM_PRICE, PREM_PROD, 4500)
    meta = {"member_email": kw.pop("owner", ANA)}
    if "org" in kw:
        meta["org_uuid"] = kw.pop("org")
    meta.update(kw.pop("metadata", {}))
    return sub(id, customer, product=prod, price=price, amount=amount, metadata=meta, **kw)


def only_seats(billing, *subs):
    """Ana's seat subscriptions are exactly these."""
    for k in [k for k, v in billing.subs.items() if v.customer == "cus_ana" and v.id != "sub_ana"]:
        del billing.subs[k]
    for s in subs:
        billing.subs[s.id] = s


def get(client, token="tok-ana"):
    r = client.get("/api/v1/claude/seats", headers=as_(token))
    assert r.status_code == 200, r.text
    return r.json()


def set_mirror(feeds, *, day=True, hashed=(), drop=False):
    ws = feeds["claude-workspaces"]["workspaces"]
    if drop:
        del feeds["claude-workspaces"]
        return
    ws[1]["next_charge_at"] = "2026-12-26T07:16:40Z" if day else None
    ws[1]["members_sha256"] = [seatlogic.email_hash(e) for e in hashed]


# ---- 0, 1, N seats ---------------------------------------------------------

def test_zero_seats_sells_main_on_the_28th(client, billing):
    only_seats(billing)
    r = get(client)
    assert r["seats"] == [] and r["month_total_cents"] == 0 and r["upcoming"] == []
    assert r["can_add"] is True and r["add_blocked"] is None and r["add_frees_on"] is None
    assert r["next_workspace"] == {"key": "main", "name": "MultitecUA", "charge_day": 28}
    assert r["first_charge"] == {
        "standard": {"amount_cents": 967, "days": 29, "anchor": "2026-12-28", "free_start": False},
        "premium": {"amount_cents": 4350, "days": 29, "anchor": "2026-12-28", "free_start": False},
    }
    assert r["tiers"] == {
        "standard": {"price_cents": 1000, "usage": "1.25", "available": True},
        "premium": {"price_cents": 4500, "usage": "6.25", "list_price_cents": 9000, "available": True},
    }
    assert r["capacity"] == {"free": 23, "total": 150}
    assert r["feed_age_seconds"] is not None


def test_one_main_seat_next_is_the_second_workspace_on_the_26th(client, billing):
    only_seats(billing, seat("sub_m1", "cus_ana", "premium"))
    r = get(client)
    s = r["seats"][0]
    assert s["id"] == "sub_m1" and s["tier"] == "premium" and s["state"] == "active"
    assert s["workspace"] == {"key": "main", "name": "MultitecUA", "charge_day": 28}
    assert s["price_cents"] == 4500 and s["currency"] == "EUR"
    assert s["next_charge"]["amount_cents"] == 4500 and s["next_charge"]["date"]
    assert s["access_until"] is None and s["payment_failed_at"] is None and s["amount_due_cents"] is None
    assert s["grace_until"] is None and s["card"] is None
    assert s["can_cancel"] is True and s["can_resume"] is False
    assert r["next_workspace"] == {"key": "second", "name": "Multitecua-Teams", "charge_day": 26}
    assert r["first_charge"]["standard"] == {"amount_cents": 900, "days": 27, "anchor": "2026-12-26", "free_start": False}
    assert r["first_charge"]["premium"]["amount_cents"] == 4050
    assert r["can_add"] is True


def test_n_seats_total_and_upcoming_sorted(client, billing):
    only_seats(
        billing,
        seat("sub_m1", "cus_ana", "premium"),
        seat("sub_s1", "cus_ana", "standard", org=SECOND),
    )
    r = get(client)
    assert [s["id"] for s in r["seats"]] == ["sub_m1", "sub_s1"]  # workspace order
    assert r["seats"][1]["workspace"]["key"] == "second" and r["seats"][1]["workspace"]["charge_day"] == 26
    assert r["month_total_cents"] == 5500
    assert len(r["upcoming"]) == 2
    dates = [u["date"] for u in r["upcoming"]]
    assert dates == sorted(dates)
    assert all("due" not in u for u in r["upcoming"])


def test_every_seat_of_every_own_customer_not_just_newest(client, billing):
    # Ana's second customer is hers by the metadata email.
    from app.adapters.billing import Customer

    billing.customers["cus_ana2"] = Customer("cus_ana2", email="other@mail.com", metadata_email=ANA)
    billing.by_email[ANA].append("cus_ana2")
    only_seats(billing, seat("sub_a", "cus_ana", "premium"), seat("sub_b", "cus_ana2", "standard", org=SECOND))
    assert {s["id"] for s in get(client)["seats"]} == {"sub_a", "sub_b"}


def test_unknown_or_missing_org_is_main(client, billing):
    only_seats(billing, seat("sub_u", "cus_ana", org="00000000-0000-0000-0000-000000000000"))
    assert get(client)["seats"][0]["workspace"]["key"] == "main"


# ---- tier by claude-seats rules --------------------------------------------

def test_tier_price_wins_over_metadata(client, billing):
    only_seats(billing, seat("sub_t", "cus_ana", "standard", metadata={"seat_tier": "premium"}))
    assert get(client)["seats"][0]["tier"] == "standard"


def test_tier_from_product_then_metadata_then_premium(client, billing):
    s = seat("sub_t", "cus_ana", "standard")
    only_seats(billing, replace(s, prices=()))  # product only
    assert get(client)["seats"][0]["tier"] == "standard"


# ---- states ----------------------------------------------------------------

def test_state_requested_only_when_active_and_under_24h(client, billing):
    only_seats(billing, replace(seat("sub_new", "cus_ana"), created=NOW - 3600))
    assert get(client)["seats"][0]["state"] == "requested"
    only_seats(billing, replace(seat("sub_new", "cus_ana"), created=NOW - 3600, metadata={"member_email": ANA, "seat_assigned": "1"}))
    assert get(client)["seats"][0]["state"] == "active"
    only_seats(billing, replace(seat("sub_new", "cus_ana"), created=NOW - 25 * 3600))
    assert get(client)["seats"][0]["state"] == "active"


def test_state_past_due_with_invoice(client, billing):
    only_seats(billing, seat("sub_pd", "cus_ana", status="past_due"))
    billing.open_invoices["sub_pd"] = OpenInvoice(created=ts(2026, 11, 26), amount_due_cents=1000)
    s = get(client)["seats"][0]
    assert s["state"] == "past_due" and s["payment_failed_at"] == "2026-11-26" and s["amount_due_cents"] == 1000
    assert s["can_cancel"] is True and s["next_charge"] is not None


def test_state_past_due_without_invoice_uses_period_start(client, billing):
    s0 = replace(seat("sub_pd", "cus_ana", status="unpaid"), current_period_start=ts(2026, 11, 26))
    only_seats(billing, s0)
    billing.forbid_invoices = True  # the production key cannot read invoices
    s = get(client)["seats"][0]
    assert s["state"] == "past_due" and s["payment_failed_at"] == "2026-11-26" and s["amount_due_cents"] is None


def test_state_cancelling(client, billing):
    end = ts(2026, 12, 29)
    only_seats(billing, seat("sub_c", "cus_ana", cape=True, end=end))
    s = get(client)["seats"][0]
    assert s["state"] == "cancelling" and s["next_charge"] is None
    assert s["access_until"] == "2026-12-28"
    assert s["can_cancel"] is False and s["can_resume"] is True


def test_card_when_stripe_sent_it(client, billing):
    only_seats(billing, replace(seat("sub_k", "cus_ana"), card=("visa", "4242")))
    assert get(client)["seats"][0]["card"] == {"brand": "visa", "last4": "4242"}


# ---- month_total / upcoming ------------------------------------------------

def test_cancelling_excluded_and_past_due_first(client, billing):
    only_seats(
        billing,
        seat("sub_ok", "cus_ana", "premium", end=NOW + 30 * DAY),
        seat("sub_cx", "cus_ana", "standard", org=SECOND, cape=True, end=NOW + 20 * DAY),
        seat("sub_pd", "cus_ana", "standard", org="x", status="past_due", end=NOW + 10 * DAY),
    )
    billing.open_invoices["sub_pd"] = OpenInvoice(created=NOW - 3 * DAY, amount_due_cents=1000)
    r = get(client)
    assert r["month_total_cents"] == 5500  # premium + past_due standard, not the cancelling one
    assert [u["seat_id"] for u in r["upcoming"]] == ["sub_pd", "sub_pd", "sub_ok"]
    first = r["upcoming"][0]
    assert first["due"] is True and first["amount_cents"] == 1000
    assert r["upcoming"][1].get("due") is None
    assert "sub_cx" not in str(r["upcoming"])


# ---- next_workspace / add_blocked -------------------------------------------

def test_both_workspaces_taken_and_frees_on(client, billing):
    only_seats(
        billing,
        seat("sub_m", "cus_ana", "premium"),
        seat("sub_s", "cus_ana", "standard", org=SECOND, cape=True, end=ts(2026, 12, 29)),
    )
    r = get(client)
    assert r["can_add"] is False and r["add_blocked"] == "all_workspaces_taken"
    assert r["next_workspace"] is None and r["first_charge"] is None
    assert r["add_frees_on"] == "2026-12-28"


def test_both_taken_no_cancelling_has_no_frees_on(client, billing):
    only_seats(billing, seat("sub_m", "cus_ana"), seat("sub_s", "cus_ana", org=SECOND))
    r = get(client)
    assert r["add_blocked"] == "all_workspaces_taken" and r["add_frees_on"] is None


def test_mirror_missing_second_unsellable_main_still_sells(web_dir, billing, feeds):
    set_mirror(feeds, drop=True)
    c = make_client(web_dir, billing, feeds)
    only_seats(billing)
    r = get(c)
    assert r["next_workspace"]["key"] == "main" and r["can_add"] is True
    only_seats(billing, seat("sub_m", "cus_ana"))
    r = get(c)
    assert r["add_blocked"] == "no_workspace" and r["can_add"] is False and r["next_workspace"] is None


def test_second_without_readable_day_is_no_workspace(web_dir, billing, feeds):
    set_mirror(feeds, day=False)
    c = make_client(web_dir, billing, feeds)
    only_seats(billing, seat("sub_m", "cus_ana"))
    assert get(c)["add_blocked"] == "no_workspace"


def test_member_already_inside_second_workspace_by_hash(web_dir, billing, feeds):
    set_mirror(feeds, hashed=[ANA])
    c = make_client(web_dir, billing, feeds)
    only_seats(billing, seat("sub_m", "cus_ana"))
    r = get(c)
    assert r["add_blocked"] == "all_workspaces_taken" and r["next_workspace"] is None


def test_hash_of_someone_else_does_not_block(web_dir, billing, feeds):
    set_mirror(feeds, hashed=[BOB])
    c = make_client(web_dir, billing, feeds)
    only_seats(billing, seat("sub_m", "cus_ana"))
    assert get(c)["next_workspace"]["key"] == "second"


def test_programme_full(client, billing):
    only_seats(billing)
    billing.taken = 150
    r = get(client)
    assert r["add_blocked"] == "programme_full" and r["can_add"] is False
    assert r["capacity"]["free"] == 0
    assert r["tiers"]["standard"]["available"] is False
    assert r["next_workspace"]["key"] == "main"


def test_visitor_is_not_member(client, billing):
    r = get(client, "tok-sa")
    assert r["seats"] == [] and r["add_blocked"] == "not_member" and r["can_add"] is False


def test_stripe_down_is_503(client, billing):
    billing.down = True
    assert client.get("/api/v1/claude/seats", headers=as_("tok-ana")).status_code == 503


def test_401_without_identity(client):
    assert client.get("/api/v1/claude/seats").status_code == 401
    assert client.post("/api/v1/claude/seats", json={"tier": "standard"}).status_code == 401
    assert client.post("/api/v1/claude/seats/sub_x/cancel").status_code == 401


# ---- NEGATIVE CONTROLS: ownership -------------------------------------------

def test_never_another_members_seats(client, billing):
    only_seats(billing)
    billing.subs["sub_bob_seat"] = seat("sub_bob_seat", "cus_bob", "premium", owner=BOB)
    # B's metadata email on A's own customer: not A's seat.
    billing.subs["sub_bobmeta"] = seat("sub_bobmeta", "cus_ana", "standard", owner=BOB)
    # B's seat on a customer that shares B's email: not A's customer.
    billing.subs["sub_bob2_seat"] = seat("sub_bob2_seat", "cus_bob2", "standard", owner=BOB)
    a = get(client)
    assert a["seats"] == []
    assert "sub_bob" not in str(a)
    b = get(client, "tok-bob")
    assert {s["id"] for s in b["seats"]} == {"sub_bob_seat", "sub_bob2_seat"}


@pytest.mark.parametrize("action", ["cancel", "resume", "portal"])
def test_other_members_or_unknown_ids_are_the_same_404(client, billing, action):
    only_seats(billing, seat("sub_mine", "cus_ana"))
    billing.subs["sub_bob_seat"] = seat("sub_bob_seat", "cus_bob", "premium", owner=BOB)
    billing.subs["sub_bobmeta"] = seat("sub_bobmeta", "cus_ana", "standard", owner=BOB)
    billing.subs["sub_bob2_seat"] = seat("sub_bob2_seat", "cus_bob2", "standard", owner=BOB)
    answers = []
    for sid in ("sub_bob_seat", "sub_bobmeta", "sub_bob2_seat", "sub_doesnotexist", "sub_ana"):  # sub_ana: her membership
        r = client.post(f"/api/v1/claude/seats/{sid}/{action}", headers=as_("tok-ana"))
        answers.append((r.status_code, r.json()))
    assert answers == [(404, {"code": "no_seat"})] * 5
    assert billing.writes == [] and billing.portals == []


@pytest.mark.parametrize("bad", ["x", "sub_", "sub_a-b", "sub_%20x", "SUB_abc", "sub_" + "a" * 65, "sub_a.b"])
def test_malformed_id_is_404_before_any_stripe_call(client, billing, bad):
    for action in ("cancel", "resume", "portal"):
        r = client.post(f"/api/v1/claude/seats/{bad}/{action}", headers=as_("tok-ana"))
        assert (r.status_code, r.json()) == (404, {"code": "no_seat"})
    assert billing.n_calls == 0


def test_fresh_copy_owner_recheck_on_write(client, billing, monkeypatch):
    only_seats(billing, seat("sub_mine", "cus_ana"))
    real = billing.get_subscription

    def swapped(sub_id):  # Stripe now says the subscription belongs to Bob's customer
        return replace(real(sub_id), customer="cus_bob")

    monkeypatch.setattr(billing, "get_subscription", swapped)
    r = client.post("/api/v1/claude/seats/sub_mine/cancel", headers=as_("tok-ana"))
    assert r.status_code == 403 and billing.writes == []


def test_fresh_copy_member_email_recheck_on_write(client, billing, monkeypatch):
    only_seats(billing, seat("sub_mine", "cus_ana"))
    real = billing.get_subscription
    monkeypatch.setattr(billing, "get_subscription", lambda i: replace(real(i), metadata={"member_email": BOB}))
    r = client.post("/api/v1/claude/seats/sub_mine/cancel", headers=as_("tok-ana"))
    assert (r.status_code, r.json()) == (404, {"code": "no_seat"}) and billing.writes == []


# ---- actions ---------------------------------------------------------------

def test_cancel_then_resume_one_seat_only(client, billing):
    only_seats(billing, seat("sub_a", "cus_ana", "premium"), seat("sub_b", "cus_ana", "standard", org=SECOND))
    r = client.post("/api/v1/claude/seats/sub_b/cancel", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.json()["action"] == "done" and r.json()["access_until"]
    assert billing.writes == [("sub_b", True)]
    s = {x["id"]: x for x in get(client)["seats"]}
    assert s["sub_b"]["state"] == "cancelling" and s["sub_a"]["state"] == "active"
    r = client.post("/api/v1/claude/seats/sub_b/resume", headers=as_("tok-ana"))
    assert r.json() == {"action": "done", "state": "active"}
    assert billing.writes[-1] == ("sub_b", False)


def test_resume_after_access_until_is_409(client, billing):
    only_seats(billing, seat("sub_a", "cus_ana", cape=True, end=NOW + 3600))
    r = client.post("/api/v1/claude/seats/sub_a/resume", headers=as_("tok-ana"))
    assert r.status_code == 409 and billing.writes == []


def test_cancel_403_falls_back_to_portal_redirect(client, billing):
    only_seats(billing, seat("sub_a", "cus_ana"))
    billing.forbid_writes = True
    r = client.post("/api/v1/claude/seats/sub_a/cancel", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.json()["action"] == "redirect" and r.json()["url"].startswith("https://billing.stripe.com/")
    assert billing.portals == [("cus_ana", "sub_a")]


def test_portal_for_the_seats_customer(client, billing):
    only_seats(billing, seat("sub_a", "cus_ana"))
    r = client.post("/api/v1/claude/seats/sub_a/portal", headers=as_("tok-ana"))
    assert r.json() == {"url": "https://billing.stripe.com/p/session/test_cus_ana"}


def test_actions_respect_feature_flags(web_dir, billing, feeds):
    from app.config import Features

    c = make_client(web_dir, billing, feeds, Features(seat_cancel=False, seat_resume=False, seat_portal=False, seat_request=False))
    only_seats(billing, seat("sub_a", "cus_ana"))
    for path in ("sub_a/cancel", "sub_a/resume", "sub_a/portal"):
        assert c.post(f"/api/v1/claude/seats/{path}", headers=as_("tok-ana")).status_code == 501
    assert c.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "standard"}).status_code == 501


# ---- POST /claude/seats ------------------------------------------------------

def test_add_returns_the_checkout(client, billing):
    only_seats(billing)
    r = client.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "premium"})
    assert r.status_code == 200 and r.json() == {"checkout_url": "https://claude.multitecua.com/?lang=es&tier=premium"}


@pytest.mark.parametrize("body", [{}, {"tier": "gold"}, {"tier": 3}, {"tier": None}, []])
def test_add_bad_tier_is_400(client, body):
    r = client.post("/api/v1/claude/seats", headers=as_("tok-ana"), json=body)
    assert (r.status_code, r.json()) == (400, {"code": "bad_request"})


def test_add_visitor_403(client):
    r = client.post("/api/v1/claude/seats", headers=as_("tok-sa"), json={"tier": "standard"})
    assert (r.status_code, r.json()) == (403, {"code": "not_member"})


def test_add_409s(web_dir, billing, feeds):
    c = make_client(web_dir, billing, feeds)
    only_seats(billing, seat("sub_m", "cus_ana"), seat("sub_s", "cus_ana", org=SECOND))
    r = c.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "standard"})
    assert (r.status_code, r.json()) == (409, {"code": "all_workspaces_taken"})
    only_seats(billing)
    billing.taken = 150
    r = c.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "standard"})
    assert (r.status_code, r.json()) == (409, {"code": "programme_full"})
    billing.taken = 100
    only_seats(billing, seat("sub_m", "cus_ana"))
    set_mirror(feeds, drop=True)
    c2 = make_client(web_dir, billing, feeds)
    r = c2.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "standard"})
    assert (r.status_code, r.json()) == (409, {"code": "no_workspace"})


def test_old_seat_endpoints_unchanged(client, billing):
    r = client.get("/api/v1/claude/seat", headers=as_("tok-ana")).json()
    assert r["status"] == "active" and r["tier"] == "standard"
    assert client.post("/api/v1/claude/seat/cancel", headers=as_("tok-ana")).json()["cancel_at_period_end"] is True
