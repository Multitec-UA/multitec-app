"""Audit round 2 (server): cross-site writes, the old seat routes' owner
re-check, provisional events, the Stripe client without the SDK, one feed
read per cold request, and the startup warm-up. Every email here is invented."""

from __future__ import annotations

from dataclasses import replace
from datetime import datetime

import pytest
from fastapi.testclient import TestClient

from app.adapters.billing import StripeBilling, _form
from app.adapters.events import EventsSource, normalise
from app.adapters.feeds import DirFeedSource, FeedStore
from app.main import CSP

from .conftest import ANA, BOB, as_, make_client
from .fake_stripe import FakeStripe, _sub

SEAT_PRICE = "price_1UgO7PA0uAixpfy3tQ3OtjjK"
APP = "https://app.multitecua.com"

# ---- R2 security 1: no write from another site --------------------------------

# What a hostile page's `<form method="post" enctype="text/plain">` sends, as
# modern browsers label it, as an older one does (Origin only), and from a
# sibling subdomain.
CROSS_SITE = [
    {"Sec-Fetch-Site": "cross-site", "Origin": "https://evil.example", "Content-Type": "text/plain"},
    {"Sec-Fetch-Site": "same-site", "Origin": "https://claude.multitecua.com", "Content-Type": "text/plain"},
    {"Origin": "https://evil.example", "Content-Type": "text/plain"},
    {"Origin": "null", "Content-Type": "application/x-www-form-urlencoded"},
]
WRITES = [
    "/api/v1/membership/cancel",
    "/api/v1/membership/resume",
    "/api/v1/claude/seat/cancel",
    "/api/v1/claude/seat/resume",
    "/api/v1/claude/seats/sub_ana_seat/cancel",
    "/api/v1/claude/seats/sub_ana_seat/portal",
    "/api/v1/membership/portal",
]


@pytest.mark.parametrize("hdrs", CROSS_SITE)
def test_cross_site_post_is_refused_and_writes_nothing(client, billing, hdrs):
    for path in WRITES:
        r = client.post(path, headers={**as_("tok-ana"), **hdrs}, content=b"")
        assert (r.status_code, r.json()) == (403, {"code": "forbidden"}), path
        assert r.headers["Content-Security-Policy"] == CSP
    assert billing.writes == [] and billing.portals == [] and billing.n_calls == 0


def test_same_origin_app_request_still_writes(client, billing):
    hdrs = {"Sec-Fetch-Site": "same-origin", "Origin": APP}
    r = client.post("/api/v1/membership/cancel", headers={**as_("tok-ana"), **hdrs}, json={"reason": "other"})
    assert r.status_code == 200 and r.json()["action"] == "done"
    assert billing.writes == [("sub_ana", True)]


def test_origin_of_this_host_without_fetch_metadata_still_writes(client, billing):
    # An older browser: no Sec-Fetch-Site, Origin of the page itself.
    r = client.post("/api/v1/membership/cancel", headers={**as_("tok-ana"), "Origin": "http://testserver"})
    assert r.status_code == 200
    r = client.post("/api/v1/membership/resume", headers={**as_("tok-ana"), "Origin": APP})
    assert r.status_code == 200
    assert billing.writes == [("sub_ana", True), ("sub_ana", False)]


def test_a_client_that_is_not_a_browser_page_still_writes(client, billing):
    # curl / the house service account: no Origin, no fetch metadata.
    assert client.post("/api/v1/membership/cancel", headers=as_("tok-ana")).status_code == 200


def test_reads_are_never_refused_for_their_origin(client):
    r = client.get("/api/v1/me", headers={**as_("tok-ana"), "Sec-Fetch-Site": "cross-site", "Origin": "https://evil.example"})
    assert r.status_code == 200


def test_json_body_must_be_sent_as_json(client, billing):
    hdrs = {**as_("tok-ana"), "Content-Type": "text/plain"}
    r = client.post("/api/v1/claude/seats", headers=hdrs, content=b'{"tier": "standard"}')
    assert (r.status_code, r.json()) == (400, {"code": "bad_request"})
    r = client.post("/api/v1/membership/cancel", headers=hdrs, content=b'{"reason": "other"}')
    assert (r.status_code, r.json()) == (400, {"code": "bad_request"}) and billing.writes == []
    r = client.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": "standard"})
    assert r.status_code in (200, 409)  # JSON is accepted (409: no espacio left in the fixture)


def test_api_host_is_not_subject_to_the_browser_check(web_dir, billing):
    # Bearer tokens are never added by a browser on its own.
    from .test_firebase import api_client, bearer, token

    api = api_client(web_dir, billing)
    r = api.post("/api/v1/membership/cancel", headers={**bearer(token()), **CROSS_SITE[0]}, content=b"")
    assert r.status_code == 200 and billing.writes == [("sub_ana", True)]


# ---- M-10: no Google sign-in script in the CSP --------------------------------

def test_csp_allows_no_google_sign_in_script():
    assert "accounts.google.com" not in CSP
    script = next(p for p in CSP.split("; ") if p.startswith("script-src"))
    assert script == "script-src 'self' 'wasm-unsafe-eval'"
    assert "https://fonts.gstatic.com" in CSP  # CanvasKit fallback fonts stay


# ---- R2 security 2: the old seat routes re-check the seat owner --------------

@pytest.mark.parametrize("path", ["cancel", "resume"])
def test_old_seat_route_rechecks_member_email_on_the_fresh_copy(client, billing, monkeypatch, path):
    if path == "resume":
        billing.subs["sub_ana_seat"] = replace(billing.subs["sub_ana_seat"], cancel_at_period_end=True)
    real = billing.get_subscription
    monkeypatch.setattr(billing, "get_subscription", lambda i: replace(real(i), metadata={"member_email": BOB}))
    r = client.post(f"/api/v1/claude/seat/{path}", headers=as_("tok-ana"))
    assert (r.status_code, r.json()) == (404, {"code": "no_seat"})
    assert billing.writes == [] and billing.portals == []


# ---- R2 functional 6: the chosen tier rides to claude-seats -----------------

@pytest.mark.parametrize("tier", ["standard", "premium"])
def test_add_account_checkout_carries_the_tier(web_dir, feeds, billing, tier):
    # Free second espacio for Ana: only her main seat.
    billing.subs = {k: v for k, v in billing.subs.items() if k != "sub_bob2"}
    c = make_client(web_dir, billing, feeds)
    r = c.post("/api/v1/claude/seats", headers=as_("tok-ana"), json={"tier": tier})
    assert r.status_code == 200
    assert r.json() == {"checkout_url": f"https://claude.multitecua.com/?lang=es&tier={tier}"}


# ---- R2 functional 5: provisional and month-only events ----------------------

DOC = {
    "events": [
        {"id": "feria", "start": "2026-12-10", "tentative": True, "title": {"es": "Feria"}, "image": "events/f.webp"},
        {"id": "gamejam", "start": "2027-01-29", "end": "2027-01-31", "tentative": True, "title": {"es": "Gamejam"}},
        {"id": "explorer", "start": "2027-01", "title": {"es": "Explorer"}, "summary": {"es": "Inscripción hasta el 10 de diciembre"}},
        {"id": "mes-pasado", "start": "2026-10", "title": {"es": "Octubre"}},
        {"id": "mes-raro", "start": "2027-13", "title": {"es": "Nunca"}},
        {"id": "firme", "start": "2026-12-05T18:00", "title": {"es": "Firme"}},
        {"id": "pasado-provisional", "start": "2026-11-01", "tentative": True, "title": {"es": "Ya pasó"}},
    ]
}
NOON = datetime(2026, 11, 29, 12, 0)


def test_default_list_is_unchanged_confirmed_only():
    items = normalise(DOC).upcoming(NOON)
    assert [e["id"] for e in items] == ["firme"]
    assert items[0]["tentative"] is False and items[0]["date_precision"] == "day"


def test_include_tentative_adds_provisional_and_month_events_in_order():
    items = normalise(DOC).upcoming(NOON, include_tentative=True)
    assert [e["id"] for e in items] == ["firme", "feria", "explorer", "gamejam"]
    by = {e["id"]: e for e in items}
    assert by["feria"]["tentative"] is True and by["feria"]["date_precision"] == "day"
    assert by["feria"]["image_url"] == "/api/v1/events/feria/image"
    assert by["gamejam"]["ends_at"] == "2027-01-31T23:59"
    ex = by["explorer"]
    assert ex["date_precision"] == "month" and ex["all_day"] is True and ex["tentative"] is False
    assert ex["starts_at"] == "2027-01-01T00:00" and ex["ends_at"] == "2027-01-31T23:59"


def test_month_event_stays_until_its_month_is_over():
    data = normalise(DOC)
    assert "explorer" in [e["id"] for e in data.upcoming(datetime(2027, 1, 31, 20, 0), True)]
    assert "explorer" not in [e["id"] for e in data.upcoming(datetime(2027, 2, 1, 0, 1), True)]


def test_events_endpoint_and_notifications(web_dir, feeds, billing):
    from app.main import create_app
    from app.config import Settings
    from .conftest import DictSource, FixedAdmins, JUNTA, TokenVerifier

    app = create_app(
        Settings(static_dir=str(web_dir)),
        verifier=TokenVerifier(),
        feeds=FeedStore(DictSource(feeds)),
        billing=billing,
        admins=FixedAdmins({JUNTA}),
        events=EventsSource(["x"], fetch=lambda u: DOC, clock=lambda: NOON),
        today=lambda: NOON,
    )
    c = TestClient(app)
    plain = c.get("/api/v1/events", headers=as_("tok-ana")).json()["events"]
    assert [e["id"] for e in plain] == ["firme"]
    full = c.get("/api/v1/events?include=tentative", headers=as_("tok-ana")).json()["events"]
    assert [e["id"] for e in full] == ["firme", "feria", "explorer", "gamejam"]
    # Notices never announce a date that may still move.
    notes = c.get("/api/v1/notifications", headers=as_("tok-ana")).json()["notifications"]
    assert [n["id"] for n in notes if n["kind"] == "event"] == ["ev-firme"]
    # The provisional event's photo is served like any listed event's.
    assert "feria" in normalise(DOC).images


# ---- Stripe over httpx (no SDK) ---------------------------------------------

def test_form_encoding_matches_stripe():
    pairs = _form({"a": True, "b": False, "c": None, "d": 3, "e": {"f": {"g": "h"}}})
    assert pairs == [("a", "true"), ("b", "false"), ("d", "3"), ("e[f][g]", "h")]


@pytest.fixture
def stripe_fake():
    fake = FakeStripe({"cus_ana": ANA, "cus_bob": BOB}).start()
    fake.add_sub(_sub("sub_ana", "cus_ana"))
    yield fake
    fake.stop()


def test_seat_count_reads_every_page_of_every_list(stripe_fake):
    for i in range(5):
        s = _sub(f"sub_s{i}", "cus_bob", product="prod_VhniDfZvZPraAD", price=SEAT_PRICE, amount=1000)
        stripe_fake.add_sub(s)
    stripe_fake.page_size = 2  # three pages for the active list
    b = StripeBilling("rk_test_fake", timeout=3.0, api_base=stripe_fake.url)
    assert b.seats_taken() == 5


def test_seat_count_answers_a_recent_count_at_once_and_refreshes_once(monkeypatch):
    b = StripeBilling("rk_test_fake")
    calls = []
    monkeypatch.setattr(b, "_count_seats", lambda: calls.append(1) or 9)
    started = []
    import app.adapters.billing as mod

    class T:
        def __init__(self, target, **kw):
            self.target = target

        def start(self):
            started.append(self.target)

    monkeypatch.setattr(mod.threading, "Thread", T)
    t = [1000.0]
    monkeypatch.setattr(mod.time, "monotonic", lambda: t[0])
    b._seats_cache = (1000.0, 7)
    t[0] = 1030.0
    assert b.seats_taken() == 7 and started == []  # fresh
    t[0] = 1200.0
    assert b.seats_taken() == 7 and b.seats_taken() == 7  # stale: old count, one refresh
    assert len(started) == 1 and calls == []
    t[0] = 2000.0  # too old: read now
    assert b.seats_taken() == 9 and calls == [1]


def test_stripe_key_and_version_are_sent_and_errors_keep_no_message(stripe_fake, caplog):
    import logging

    caplog.set_level(logging.DEBUG)
    b = StripeBilling("rk_test_fake", timeout=3.0, api_base=stripe_fake.url)
    b.subscriptions("cus_ana")
    h = stripe_fake.last_headers
    assert h["Authorization"] == "Bearer rk_test_fake" and h["Stripe-Version"] == "2024-12-18.acacia"
    stripe_fake.forbid_invoices = True
    from app.adapters.billing import BillingForbidden

    with pytest.raises(BillingForbidden):
        b.invoices("cus_ana", "sub_ana")
    text = "\n".join(r.getMessage() for r in caplog.records)
    assert "rk_test" not in text and "acct_" not in text


# ---- cold start: one feed read, warm-up -----------------------------------------

def test_one_directory_read_serves_every_feed(tmp_path, monkeypatch):
    import json

    (tmp_path / "a.json").write_text(json.dumps({"feeds": {
        "members": {"payload": {"socios": 1}, "updatedAt": ""},
        "member-membership": {"payload": {ANA: {"numero": "1"}}, "updatedAt": ""},
    }}))
    src = DirFeedSource(str(tmp_path))
    reads = []
    real = src.read_all
    monkeypatch.setattr(src, "read_all", lambda: reads.append(1) or real())
    store = FeedStore(src)
    store.get("members")
    store.get("member-membership")
    with pytest.raises(Exception):
        store.get("member-photo")
    assert reads == [1]


def test_startup_warm_up_reads_feeds_keys_and_events(web_dir, feeds, billing):
    from app.main import create_app
    from app.config import Settings
    from .conftest import DictSource, FixedAdmins, JUNTA

    fetched, warmed = [], []

    class Verifier:
        def warm(self):
            warmed.append("keys")

        def verify(self, a):
            raise ValueError("no")

    class Source(DictSource):
        def read_all(self):
            warmed.append("feeds")
            return {}

    app = create_app(
        Settings(static_dir=str(web_dir)),
        verifier=Verifier(),
        feeds=FeedStore(Source(feeds)),
        billing=billing,
        admins=FixedAdmins({JUNTA}),
        events=EventsSource(["x"], fetch=lambda u: fetched.append(u) or DOC),
    )
    with TestClient(app) as c:
        assert c.get("/salud").status_code == 200
        import time

        for _ in range(50):
            if fetched and len(warmed) >= 2:
                break
            time.sleep(0.02)
    assert warmed[:2] == ["keys", "feeds"] and fetched == ["x"]
