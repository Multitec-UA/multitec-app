"""Reads keyed by the verified email, and the money actions with ownership."""

from __future__ import annotations

from app.config import Features

from .conftest import ANA, BOB, DAY, NOW, SA, as_, make_client


def test_me_member(client):
    r = client.get("/api/v1/me", headers=as_("tok-ana")).json()
    assert r["role"] == "socio" and r["number"] == 123 and r["first_name"] == "Ana"
    assert r["member_until"] == "2027-06-01"
    assert r["features"]["cancel"] is True and r["features"]["waitlist"] is False
    assert "email" not in r and r["email_domain"] == "multitecua.com"


def test_service_account_is_visitor_with_no_data(client):
    r = client.get("/api/v1/me", headers=as_("tok-sa"))
    body = r.json()
    assert r.status_code == 200 and body["state"] == "visitor" and body["role"] == "visitor"
    for k in ("number", "first_name", "member_until"):
        assert k not in body
    assert client.get("/api/v1/membership", headers=as_("tok-sa")).status_code == 404
    seat = client.get("/api/v1/claude/seat", headers=as_("tok-sa")).json()
    assert seat["status"] == "none"
    mc = client.get("/api/v1/minecraft", headers=as_("tok-sa")).json()
    assert mc["addresses"] == []


def test_member_reads_only_own_rows(client):
    ana = client.get("/api/v1/minecraft", headers=as_("tok-ana")).json()
    bob = client.get("/api/v1/minecraft", headers=as_("tok-bob")).json()
    assert [a["label"] for a in ana["addresses"]] == ["Casa", "Piso"]
    assert [a["label"] for a in bob["addresses"]] == ["Bob-casa"]
    assert "Bob-casa" not in str(ana)


def test_email_key_match_is_case_insensitive(web_dir, billing, feeds):
    feeds["member-membership"]["ANA@multitecua.com"] = feeds["member-membership"].pop(ANA)
    c = make_client(web_dir, billing, feeds)
    assert c.get("/api/v1/me", headers=as_("tok-ana")).json()["number"] == 123


def test_membership_live(client):
    r = client.get("/api/v1/membership", headers=as_("tok-ana")).json()
    assert r["live"] is True and r["auto_renew"] is True and r["cancel_at_period_end"] is False
    assert r["next_charge"] and r["amount_cents"] == 1200
    assert r["invoices"][0]["pdf_url"].startswith("https://")


def test_membership_degrades_to_feed_when_stripe_is_down(client, billing):
    billing.down = True
    r = client.get("/api/v1/membership", headers=as_("tok-bob"))
    assert r.status_code == 200
    assert r.json()["live"] is False and r.json()["auto_renew"] is False


def test_cancel_own_membership(client, billing):
    r = client.post("/api/v1/membership/cancel", headers=as_("tok-ana"), json={"reason": "not_using"})
    assert r.status_code == 200 and r.json()["cancel_at_period_end"] is True
    assert billing.writes == [("sub_ana", True)]
    # Idempotent: a second call writes nothing.
    assert client.post("/api/v1/membership/cancel", headers=as_("tok-ana")).status_code == 200
    assert billing.writes == [("sub_ana", True)]


def test_cannot_cancel_another_members_subscription(client, billing):
    """Stripe's email list returns cus_bob2 for Ana (shared personal email),
    but that customer is not Ana's: her cancel only ever touches sub_ana."""
    client.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert ("sub_bob2", True) not in billing.writes
    assert all(sub == "sub_ana" for sub, _ in billing.writes)


def test_cannot_cancel_when_only_someone_elses_subscription_exists(client, billing):
    del billing.subs["sub_ana"]
    r = client.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert r.status_code == 404 and r.json()["code"] == "no_subscription"
    assert billing.writes == []


def test_write_rechecks_owner_on_fresh_copy(client, billing):
    """The subscription moved to another customer between read and write."""
    from dataclasses import replace

    original = billing.get_subscription

    def moved(sub_id):
        s = original(sub_id)
        return replace(s, customer="cus_bob")

    billing.get_subscription = moved
    r = client.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert r.status_code == 403 and r.json()["code"] == "not_owner"
    assert billing.writes == []


def test_resume(client, billing):
    r = client.post("/api/v1/membership/resume", headers=as_("tok-bob"))
    assert r.status_code == 200
    assert billing.writes == [("sub_bob", False)]


def test_portal_uses_own_customer(client):
    r = client.post("/api/v1/membership/portal", headers=as_("tok-ana")).json()
    assert r["url"].endswith("test_cus_ana")


def test_renew_refused_when_auto_renewing(client):
    r = client.post("/api/v1/membership/renew", headers=as_("tok-ana"))
    assert r.status_code == 409 and r.json()["code"] == "already_auto_renewing"


def test_renew_says_resume_when_cancelling(client):
    r = client.post("/api/v1/membership/renew", headers=as_("tok-bob"))
    assert r.status_code == 409 and r.json()["code"] == "resume_instead"


def test_renew_uses_portal_link(client, billing):
    del billing.subs["sub_ana"]
    r = client.post("/api/v1/membership/renew", headers=as_("tok-ana"))
    assert r.json()["url"].startswith("https://n8n.multitecua.com/webhook/renovar?t=")


def test_renew_falls_back_to_payment_link(client, billing, feeds):
    del billing.subs["sub_bob"]
    del billing.subs["sub_bob2"]
    r = client.post("/api/v1/membership/renew", headers=as_("tok-bob")).json()
    assert r["url"].startswith("https://buy.stripe.com/") and "prefilled_email=bob%40multitecua.com" in r["url"]


def test_join_only_for_visitors(client):
    assert client.post("/api/v1/membership/join", headers=as_("tok-ana")).status_code == 409
    assert client.post("/api/v1/membership/join", headers=as_("tok-sa")).json()["url"].startswith("https://buy.stripe.com/")


def test_flagged_off_action_is_501(web_dir, billing, feeds):
    c = make_client(web_dir, billing, feeds, Features(cancel=False))
    r = c.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert r.status_code == 501 and r.json()["code"] == "not_available"
    assert billing.writes == []
    assert c.get("/api/v1/me", headers=as_("tok-ana")).json()["features"]["cancel"] is False


def test_seat(client):
    r = client.get("/api/v1/claude/seat", headers=as_("tok-ana")).json()
    assert r["status"] == "active" and r["tier"] == "standard" and r["price_cents"] == 1000
    assert r["capacity"] == {"free": 23, "total": 150}


def test_seat_cancel_and_resume_own_only(client, billing):
    assert client.post("/api/v1/claude/seat/cancel", headers=as_("tok-bob")).status_code == 404
    assert billing.writes == []
    r = client.post("/api/v1/claude/seat/cancel", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.json()["ends_on"]
    assert billing.writes == [("sub_ana_seat", True)]
    assert client.get("/api/v1/claude/seat", headers=as_("tok-ana")).json()["status"] == "cancelling"
    client.post("/api/v1/claude/seat/resume", headers=as_("tok-ana"))
    assert billing.writes[-1] == ("sub_ana_seat", False)


def test_seat_of_other_email_in_metadata_is_not_mine(client, billing):
    from dataclasses import replace

    billing.subs["sub_ana_seat"] = replace(billing.subs["sub_ana_seat"], metadata={"member_email": BOB})
    assert client.get("/api/v1/claude/seat", headers=as_("tok-ana")).json()["status"] == "none"


def test_seat_subscribe(client, billing):
    assert client.post("/api/v1/claude/seat/subscribe", headers=as_("tok-ana"), json={"tier": "standard"}).status_code == 409
    r = client.post("/api/v1/claude/seat/subscribe", headers=as_("tok-bob"), json={"tier": "standard"})
    assert r.json()["url"] == "https://claude.multitecua.com/"
    billing.taken = 150
    r = client.post("/api/v1/claude/seat/subscribe", headers=as_("tok-bob"), json={"tier": "standard"})
    assert r.status_code == 409 and r.json()["code"] == "programme_full"


def test_waitlist_off(client):
    assert client.post("/api/v1/claude/waitlist", headers=as_("tok-ana")).status_code == 501


def test_feed_unavailable_is_clear_error(web_dir, billing):
    c = make_client(web_dir, billing, {})
    r = c.get("/api/v1/me", headers=as_("tok-ana"))
    assert r.status_code == 503 and r.json()["code"] == "feed_unavailable"


def test_cancel_info(client):
    r = client.get("/api/v1/membership/cancel-info", headers=as_("tok-ana")).json()
    assert r["access_until"] == "2027-06-01" and r["unaffected"] == ["claudeSeat"]


def test_notifications_expiring_fee(client):
    r = client.get("/api/v1/notifications", headers=as_("tok-bob")).json()["notifications"]
    assert any(n["kind"] == "charge" for n in r)
    assert any(n["kind"] == "event" for n in r)


def test_unknown_api_path_is_json_404(client):
    r = client.get("/api/v1/nope", headers=as_("tok-ana"))
    assert r.status_code == 404 and r.json() == {"code": "not_found"}


def test_renew_keeps_days_only_with_personal_link(client):
    assert client.get("/api/v1/me", headers=as_("tok-ana")).json()["features"]["renew_keeps_days"] is True
    assert client.get("/api/v1/me", headers=as_("tok-bob")).json()["features"]["renew_keeps_days"] is False
    assert client.get("/api/v1/me", headers=as_("tok-sa")).json()["features"]["renew_keeps_days"] is False
