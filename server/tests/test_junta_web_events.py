from __future__ import annotations

from datetime import datetime

from app.adapters.events import normalise

from .conftest import EVENTS_DOC, as_


def test_junta_refuses_socio(client):
    for path in ("/api/v1/junta/summary", "/api/v1/junta/approvals", "/api/v1/junta/services"):
        r = client.get(path, headers=as_("tok-ana"))
        assert r.status_code == 403 and r.json() == {"code": "forbidden"}, path
    assert client.post("/api/v1/junta/approvals/x", headers=as_("tok-ana")).status_code == 403
    assert client.get("/api/v1/junta/summary", headers=as_("tok-sa")).status_code == 403


def test_junta_summary_aggregates_only(client):
    r = client.get("/api/v1/junta/summary", headers=as_("tok-junta"))
    body = r.json()
    assert r.status_code == 200
    assert body["members_count"] == 268 and body["renewals_due"] == 1
    assert body["seats_used"] == 127 and body["seats_total"] == 150
    assert "@" not in r.text and "Bob" not in r.text


def test_board_links_only_for_junta(client):
    socio = client.get("/api/v1/links", headers=as_("tok-ana")).json()["links"]
    junta = client.get("/api/v1/links", headers=as_("tok-junta")).json()["links"]
    assert not any(l["category"] == "board" for l in socio)
    assert any(l["category"] == "board" for l in junta)


def test_junta_role_in_me(client):
    assert client.get("/api/v1/me", headers=as_("tok-junta")).json()["role"] == "junta"


def test_events_normalised():
    items = normalise(EVENTS_DOC).upcoming(datetime.now())
    ids = [e["id"] for e in items]
    assert ids == ["taller-x", "svg"]
    assert items[0]["category"] == "workshop" and items[0]["image_url"] == "/api/v1/events/taller-x/image"
    assert items[0]["signup_url"] == "https://example.org/x"
    assert items[1]["image_url"] is None and items[1]["category"] == "gamejam"


def test_events_endpoint(client):
    r = client.get("/api/v1/events", headers=as_("tok-ana")).json()
    assert [e["id"] for e in r["events"]] == ["taller-x", "svg"]


def test_events_stale_copy_when_source_fails():
    from app.adapters.events import EventsSource

    calls = {"n": 0}

    def fetch(url):
        calls["n"] += 1
        if calls["n"] > 1:
            raise OSError("down")
        return EVENTS_DOC

    src = EventsSource(["a"], ttl=0, fetch=fetch, spawn=lambda f: f())
    first, _ = src.events()
    again, _ = src.events()
    assert first == again


def test_spa_root_and_deep_link(client):
    r = client.get("/")
    assert r.status_code == 200 and "app" in r.text and r.headers["cache-control"] == "no-cache"
    r = client.get("/planes/cuota")
    assert r.status_code == 200 and "app" in r.text and r.headers["cache-control"] == "no-cache"


def test_static_cache_headers(client):
    assert client.get("/flutter_service_worker.js").headers["cache-control"] == "no-cache"
    assert client.get("/main.dart.js").headers["cache-control"] == "no-cache"
    assert "immutable" in client.get("/canvaskit.0123abcd4567.wasm").headers["cache-control"]
    assert "max-age=300" in client.get("/assets/logo.png").headers["cache-control"]


def test_missing_asset_is_404_not_index(client):
    assert client.get("/assets/nope.png").status_code == 404


def test_security_headers(client):
    r = client.get("/")
    assert r.headers["x-content-type-options"] == "nosniff"
    assert r.headers["x-frame-options"] == "DENY"
