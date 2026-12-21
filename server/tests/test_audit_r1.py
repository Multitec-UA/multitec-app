"""Fixes from audit round 1 (security S*, functional F*, design D*)."""

from __future__ import annotations

import gzip
import threading
import time
from datetime import datetime, timezone

import pytest

from app.adapters.events import EventsSource, EventsUnavailable, normalise
from app.config import Features
from app.main import CSP

from .conftest import ANA, as_, make_client

# ---- events: dates, past, all-day, unknown counts (F1 F8 F13 D3 D4 D10) ----

DOC = {
    "events": [
        {"id": "pasado", "start": "2026-11-10", "title": {"es": "Pasado"}},
        {"id": "pasado-con-hora", "start": "2026-11-29T09:00", "end": "2026-11-29T11:00", "title": {"es": "Esta mañana"}},
        {"id": "hackathon", "start": "2026-11-26", "end": "2026-12-03", "title": {"es": "Hackathon"}, "image": "events/h.webp"},
        {"id": "hoy-tarde", "start": "2026-11-29T18:00", "title": {"es": "Hoy tarde"}},
        {"id": "futuro", "start": "2026-12-10", "title": {"es": "Futuro"}},
        {"id": "solo-mes", "start": "2027-01", "title": {"es": "Mes"}},
    ]
}
NOON = datetime(2026, 11, 29, 12, 0)


def test_past_events_are_never_listed():
    ids = [e["id"] for e in normalise(DOC).upcoming(NOON)]
    assert ids == ["hackathon", "hoy-tarde", "futuro"]


def test_multi_day_event_keeps_its_last_day():
    data = normalise(DOC)
    last_day = datetime(2026, 12, 3, 22, 0)
    assert "hackathon" in [e["id"] for e in data.upcoming(last_day)]
    assert "hackathon" not in [e["id"] for e in data.upcoming(datetime(2026, 12, 4, 0, 1))]
    h = next(e for e in data.upcoming(NOON) if e["id"] == "hackathon")
    assert h["all_day"] is True and h["ends_at"] == "2026-12-03T23:59" and h["starts_at"] == "2026-11-26T00:00"


def test_timed_event_is_not_all_day_and_counts_are_unknown():
    e = next(e for e in normalise(DOC).upcoming(NOON) if e["id"] == "hoy-tarde")
    assert e["all_day"] is False
    assert e["attendees_count"] is None and e["attending"] is None and e["free"] is None


def test_past_filter_runs_at_serve_time_not_fetch_time():
    clock = {"now": NOON}
    src = EventsSource(["a"], fetch=lambda u: DOC, clock=lambda: clock["now"])
    assert "hoy-tarde" in [e["id"] for e in src.events()[0]]
    clock["now"] = datetime(2026, 11, 30, 9, 0)  # same cached copy, next day
    assert "hoy-tarde" not in [e["id"] for e in src.events()[0]]


def test_events_default_source_is_the_one_that_answers():
    from app.config import Settings

    assert Settings().events_url.startswith("https://raw.githubusercontent.com/")
    assert "multitecua.com/i18n" not in Settings().events_url


def test_stale_copy_is_served_at_once_while_one_refresh_runs():
    calls = {"n": 0}
    gate = threading.Event()

    def fetch(url):
        calls["n"] += 1
        if calls["n"] > 1:
            gate.wait(5)  # a slow, then failing, source
            raise OSError("down")
        return DOC

    started: list[threading.Thread] = []

    def spawn(fn):
        t = threading.Thread(target=fn, daemon=True)
        started.append(t)
        t.start()

    src = EventsSource(["a"], ttl=0, fetch=fetch, clock=lambda: NOON, spawn=spawn)
    src.events()
    t0 = time.monotonic()
    for _ in range(5):
        items, _ = src.events()
        assert items
    assert time.monotonic() - t0 < 0.5
    assert len(started) == 1  # one refresh in flight, not one per request
    gate.set()
    started[0].join(5)
    # After the failure, nothing is tried again for retry_after seconds.
    src.events()
    assert len(started) == 1 and calls["n"] == 2


def test_cold_failure_is_remembered():
    calls = {"n": 0}

    def fetch(url):
        calls["n"] += 1
        raise OSError("down")

    src = EventsSource(["a", "b"], fetch=fetch)
    with pytest.raises(EventsUnavailable):
        src.events()
    with pytest.raises(EventsUnavailable):
        src.events()
    assert calls["n"] == 2  # both sources once, then the remembered failure


# ---- event photos through this origin (F12 D9) ----------------------------


def image_source(fetched):
    def image_fetch(url):
        fetched.append(url)
        return b"RIFFxxxxWEBP", "image/webp"

    return EventsSource(["a"], fetch=lambda u: DOC, clock=lambda: NOON, image_fetch=image_fetch)


def test_event_image_is_proxied_from_the_allowlist(web_dir, billing, feeds):
    from app.main import create_app
    from app.adapters.feeds import FeedStore
    from app.config import Settings
    from fastapi.testclient import TestClient

    from .conftest import DictSource, FixedAdmins, TokenVerifier

    fetched: list[str] = []
    app = create_app(
        Settings(static_dir=str(web_dir)),
        verifier=TokenVerifier(),
        feeds=FeedStore(DictSource(feeds)),
        billing=billing,
        admins=FixedAdmins(set()),
        events=image_source(fetched),
    )
    c = TestClient(app)
    ev = c.get("/api/v1/events", headers=as_("tok-ana")).json()["events"]
    url = next(e["image_url"] for e in ev if e["id"] == "hackathon")
    assert url == "/api/v1/events/hackathon/image"
    r = c.get(url, headers=as_("tok-ana"))
    assert r.status_code == 200 and r.headers["content-type"] == "image/webp"
    assert r.headers["cache-control"] == "private, max-age=3600"
    assert fetched == ["https://multitecua.com/assets/images/events/h.webp"]
    c.get(url, headers=as_("tok-ana"))
    assert len(fetched) == 1  # cached
    assert c.get("/api/v1/events/futuro/image", headers=as_("tok-ana")).status_code == 404
    assert c.get("/api/v1/events/..%2F..%2Fetc/image", headers=as_("tok-ana")).status_code == 404
    assert c.get(url).status_code == 401


def test_event_image_rejects_non_images():
    src = EventsSource(["a"], fetch=lambda u: DOC, clock=lambda: NOON, image_fetch=lambda u: (b"<html>", "text/html"))
    with pytest.raises(EventsUnavailable):
        src.image("hackathon")


# ---- Madrid dates (F9) ------------------------------------------------------


def test_stripe_stamps_are_madrid_dates():
    from app.members import _iso

    late = int(datetime(2026, 12, 27, 23, 30, tzinfo=timezone.utc).timestamp())
    assert _iso(late) == "2026-12-28"


# ---- seats in use: one definition (F10) ------------------------------------


def test_junta_and_members_count_seats_the_same_way(client, billing):
    billing.taken = 46
    junta = client.get("/api/v1/junta/summary", headers=as_("tok-junta")).json()
    seat = client.get("/api/v1/claude/seat", headers=as_("tok-ana")).json()
    assert junta["seats_used"] == 46 == seat["capacity"]["total"] - seat["capacity"]["free"]
    assert junta["seats_source"] == "stripe"


def test_seats_fall_back_to_the_feed_for_both(client, billing):
    billing.down = True
    junta = client.get("/api/v1/junta/summary", headers=as_("tok-junta")).json()
    assert junta["seats_used"] == 127 and junta["seats_source"] == "feed"


# ---- seat prices and portal (F2 F7) ----------------------------------------


def test_seat_tiers_have_prices(client):
    r = client.get("/api/v1/claude/seat", headers=as_("tok-bob")).json()
    assert r["tiers"]["standard"]["price_cents"] == 1000 and r["tiers"]["premium"]["price_cents"] == 4500
    assert r["prices"] == {"standard": 1000, "premium": 4500}


def test_seat_price_unknown_is_null(client, billing):
    billing.prices = {"standard": None, "premium": (4500, "eur")}
    r = client.get("/api/v1/claude/seat", headers=as_("tok-bob")).json()
    assert r["tiers"]["standard"] == {"price_cents": None, "currency": None, "available": False}


def test_seat_portal_uses_the_seat_customer(client, billing):
    from dataclasses import replace

    billing.subs["sub_ana_seat"] = replace(billing.subs["sub_ana_seat"], customer="cus_ana_seat")
    from app.adapters.billing import Customer

    billing.customers["cus_ana_seat"] = Customer("cus_ana_seat", email=ANA)
    billing.by_email[ANA].append("cus_ana_seat")
    r = client.post("/api/v1/claude/seat/portal", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.json()["url"].endswith("test_cus_ana_seat")
    assert client.post("/api/v1/claude/seat/portal", headers=as_("tok-bob")).status_code == 404


def test_seat_portal_flag(web_dir, billing, feeds):
    c = make_client(web_dir, billing, feeds, Features(seat_portal=False))
    assert c.post("/api/v1/claude/seat/portal", headers=as_("tok-ana")).status_code == 501


def test_permission_fallback_only_for_own_subscription(client, billing):
    billing.forbid_writes = True
    r = client.post("/api/v1/membership/cancel", headers=as_("tok-ana")).json()
    assert r["action"] == "redirect"
    assert billing.portals == [("cus_ana", "sub_ana")]


def test_invoices_unavailable_flag(client, billing):
    assert client.get("/api/v1/membership", headers=as_("tok-ana")).json()["invoices_unavailable"] is False
    billing.forbid_invoices = True
    r = client.get("/api/v1/membership", headers=as_("tok-ana")).json()
    assert r["invoices"] == [] and r["invoices_unavailable"] is True


# ---- language (D11) ----------------------------------------------------------


def test_links_and_junta_services_follow_the_language(client):
    es = client.get("/api/v1/links", headers=as_("tok-junta")).json()["links"]
    en = client.get("/api/v1/links?lang=en", headers=as_("tok-junta")).json()["links"]
    en2 = client.get("/api/v1/links", headers={**as_("tok-junta"), "Accept-Language": "en-GB,en;q=0.9"}).json()["links"]
    assert next(l for l in es if l["id"] == "directory")["title"] == "Directorio de socios"
    assert next(l for l in en if l["id"] == "directory")["title"] == "Member directory"
    assert en == en2
    assert set(es[0]) == {"id", "title", "url", "category", "description"}
    names = [s["name"] for s in client.get("/api/v1/junta/services?lang=en", headers=as_("tok-junta")).json()["services"]]
    assert "Backups" in names and "Library" in names


# ---- auth before body, error shape (S5) -------------------------------------


def test_bad_body_without_identity_is_401_not_422(client):
    r = client.post("/api/v1/membership/cancel", content=b"{bad", headers={"Content-Type": "application/json"})
    assert r.status_code == 401 and r.json() == {"code": "unauthenticated"}


def test_bad_body_with_identity_is_plain_400(client, billing):
    r = client.post("/api/v1/membership/cancel", content=b"{bad", headers={**as_("tok-ana"), "Content-Type": "application/json"})
    assert r.status_code == 400 and r.json() == {"code": "bad_request"}
    assert billing.writes == []


# ---- headers, compression, deep links (S7 F5 F14) ---------------------------


def test_full_csp(client):
    r = client.get("/")
    assert r.headers["content-security-policy"] == CSP
    for part in ("default-src 'self'", "object-src 'none'", "frame-ancestors 'none'", "base-uri 'self'", "'wasm-unsafe-eval'"):
        assert part in CSP
    assert "'unsafe-eval'" not in CSP


def test_gzip_copy_is_served_when_accepted(web_dir, billing, feeds):
    big = "// flutter " * 500
    (web_dir / "main.dart.js").write_text(big)
    (web_dir / "main.dart.js.gz").write_bytes(gzip.compress(big.encode()))
    c = make_client(web_dir, billing, feeds)
    r = c.get("/main.dart.js", headers={"Accept-Encoding": "gzip, br"})
    assert r.headers["content-encoding"] == "gzip"
    assert r.headers["content-type"].startswith("text/javascript") or "javascript" in r.headers["content-type"]
    assert r.headers["vary"] == "Accept-Encoding" and r.headers["cache-control"] == "no-cache"
    assert r.text == big  # the client decoded it
    plain = c.get("/main.dart.js", headers={"Accept-Encoding": "identity"})
    assert "content-encoding" not in plain.headers and plain.text == big


def test_path_deep_links_reach_the_app(client):
    for path in ("/fee/manage", "/seat/cancel", "/agenda", "/planes"):
        r = client.get(path)
        assert r.status_code == 200 and "app" in r.text, path
        assert r.headers["cache-control"] == "no-cache"
    assert client.get("/fee/manage.png").status_code == 404
    assert client.get("/api/v1/fee/manage", headers=as_("tok-ana")).json() == {"code": "not_found"}


# ---- IAP key cache (S6) ------------------------------------------------------


def test_key_cache_keeps_last_good_keys_and_never_fetches_under_lock(monkeypatch):
    from app.identity import IapVerifier

    v = IapVerifier("/projects/1/x")
    calls = {"n": 0}
    good = {"kid1": "PEM"}

    def ok():
        calls["n"] += 1
        return good

    monkeypatch.setattr(v, "_fetch", ok)
    assert v._keys() == good

    def down():
        calls["n"] += 1
        assert not v._lock.locked(), "fetch must run outside the lock"
        raise OSError("gstatic down")

    monkeypatch.setattr(v, "_fetch", down)
    v._fetched -= 4000  # an hour later
    assert v._keys() == good  # still the last good keys
    n = calls["n"]
    for _ in range(10):
        assert v._keys() == good
    assert calls["n"] == n  # retry waits 60 s, not every request
    # A forged unknown key id cannot force a fetch per request either.
    assert v._keys(force=True) == good and calls["n"] == n


def test_key_cache_fails_closed_with_no_keys(monkeypatch):
    from app.identity import IapVerifier

    v = IapVerifier("/projects/1/x")

    def down():
        raise OSError("gstatic down")

    monkeypatch.setattr(v, "_fetch", down)
    with pytest.raises(OSError):
        v._keys()


# ---- DB_URL gone (S8) ---------------------------------------------------------


def test_no_database_dependency():
    from pathlib import Path

    import app.adapters.feeds as feeds_mod
    from app.config import Settings

    assert not hasattr(Settings(), "db_url")
    assert not hasattr(feeds_mod, "NeonFeedSource")
    req = (Path(__file__).parent.parent / "requirements.txt").read_text()
    assert "psycopg" not in req
