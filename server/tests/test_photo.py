"""/me photo fields and GET /me/photo (S-10)."""

from __future__ import annotations

import httpx
import pytest

from app import photos
from app.photos import PhotoService, allowed_url
from tests.conftest import ANA, BOB, as_, make_client

JPEG = b"\xff\xd8\xff-fake-jpeg"


class Upstream:
    """A fake googleusercontent: records every request."""

    def __init__(self):
        self.requests: list[httpx.Request] = []
        self.type = "image/jpeg"
        self.body = JPEG
        self.status = 200
        self.redirect_to: str | None = None
        self.delay_error = False

    def __call__(self, request: httpx.Request) -> httpx.Response:
        self.requests.append(request)
        if self.delay_error:
            raise httpx.ConnectTimeout("slow")
        if self.redirect_to:
            return httpx.Response(302, headers={"location": self.redirect_to})
        body = self.body if "ana-photo" in request.url.path else b"BOB-" + self.body
        return httpx.Response(self.status, headers={"content-type": self.type}, content=body)


@pytest.fixture
def upstream():
    return Upstream()


@pytest.fixture
def pclient(web_dir, billing, feeds, upstream):
    c = make_client(web_dir, billing, feeds)
    c.app.state.service.photos.transport = httpx.MockTransport(upstream)
    return c


def test_me_has_photo_name_and_change_url(pclient):
    r = pclient.get("/api/v1/me", headers=as_("tok-ana")).json()
    assert r["photo"] == {"url": "/api/v1/me/photo?v=3f9a1c2b", "has_photo": True}
    assert r["change_photo_url"] == "https://myaccount.google.com/personal-info"
    assert r["name"] == "Ana Pérez" and r["first_name"] == "Ana"


def test_me_visitor_photo_fields(pclient):
    r = pclient.get("/api/v1/me", headers=as_("tok-sa")).json()
    assert r["state"] == "visitor"
    assert r["photo"] == {"url": None, "has_photo": False}
    assert r["change_photo_url"] == "https://myaccount.google.com/personal-info"


def test_me_without_photo_feed_or_row(web_dir, billing, feeds):
    del feeds["member-photo"]
    c = make_client(web_dir, billing, feeds)
    assert c.get("/api/v1/me", headers=as_("tok-ana")).json()["photo"] == {"url": None, "has_photo": False}
    feeds["member-photo"] = {BOB: {"url": "https://lh3.googleusercontent.com/b=s96-c", "v": "aaaa1111"}}
    c = make_client(web_dir, billing, feeds)
    assert c.get("/api/v1/me", headers=as_("tok-ana")).json()["photo"]["has_photo"] is False


def test_me_hides_a_photo_whose_host_is_not_allowed(web_dir, billing, feeds):
    feeds["member-photo"][ANA]["url"] = "https://evil.example/x.jpg"
    c = make_client(web_dir, billing, feeds)
    assert c.get("/api/v1/me", headers=as_("tok-ana")).json()["photo"]["has_photo"] is False


def test_photo_served_with_headers_and_size_suffix(pclient, upstream):
    r = pclient.get("/api/v1/me/photo?v=3f9a1c2b", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.content == JPEG
    assert r.headers["content-type"] == "image/jpeg"
    assert r.headers["cache-control"] == "private, max-age=86400"
    assert r.headers["x-content-type-options"] == "nosniff"
    assert str(upstream.requests[0].url) == "https://lh3.googleusercontent.com/a/ana-photo=s192-c"


def test_photo_url_without_size_is_left_alone():
    from app.photos import sized

    assert sized("https://lh3.googleusercontent.com/a/x") == "https://lh3.googleusercontent.com/a/x"
    assert sized("https://lh3.googleusercontent.com/a/x=s64") == "https://lh3.googleusercontent.com/a/x=s192-c"


def test_photo_needs_identity(pclient, upstream):
    assert pclient.get("/api/v1/me/photo").status_code == 401
    assert upstream.requests == []


def test_photo_is_only_the_callers_never_a_parameter(pclient, upstream):
    r = pclient.get(f"/api/v1/me/photo?email={BOB}&id=bob&user={BOB}&v=bb00bb00", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.content == JPEG  # Ana's, not "BOB-..."
    assert all("bob-photo" not in str(q.url) for q in upstream.requests)
    r = pclient.get("/api/v1/me/photo", headers=as_("tok-bob"))
    assert r.content == b"BOB-" + JPEG
    # A visitor with no row gets nothing, whatever they ask for.
    r = pclient.get(f"/api/v1/me/photo?email={ANA}", headers=as_("tok-sa"))
    assert (r.status_code, r.json()) == (404, {"code": "no_photo"})


def test_photo_cached_by_email_and_version(pclient, upstream, feeds):
    for _ in range(3):
        pclient.get("/api/v1/me/photo", headers=as_("tok-ana"))
    assert len(upstream.requests) == 1
    pclient.get("/api/v1/me/photo", headers=as_("tok-bob"))
    assert len(upstream.requests) == 2


def test_cache_is_bounded():
    from collections import OrderedDict  # noqa: F401
    from app.adapters.feeds import FeedStore
    from tests.conftest import DictSource

    rows = {f"u{i}@multitecua.com": {"url": f"https://lh3.googleusercontent.com/{i}=s96-c", "v": "aaaa1111"} for i in range(photos.CACHE_MAX + 20)}
    svc = PhotoService(FeedStore(DictSource({"member-photo": rows})), transport=httpx.MockTransport(lambda r: httpx.Response(200, headers={"content-type": "image/png"}, content=b"p")))
    for e in rows:
        assert svc.fetch(e) is not None
    assert len(svc._cache) == photos.CACHE_MAX


@pytest.mark.parametrize(
    "url",
    [
        "http://lh3.googleusercontent.com/a/x",
        "https://evil.example/x",
        "https://googleusercontent.com/x",
        "https://lh3.googleusercontent.com.evil.example/x",
        "https://evil.example/.googleusercontent.com/x",
        "https://evil.example#.googleusercontent.com",
        "https://lh3.googleusercontent.com@evil.example/x",
        "https://user:pw@lh3.googleusercontent.com/x",
        "https://lh3.googleusercontent.com:8443/x",
        "https://169.254.169.254/computeMetadata/v1/",
        "https://[::1]/x",
        "file:///etc/passwd",
        "//lh3.googleusercontent.com/x",
        "",
        None,
        123,
    ],
)
def test_ssrf_guard_refuses(url):
    assert allowed_url(url) is False


def test_ssrf_guard_allows_google_hosts():
    assert allowed_url("https://lh3.googleusercontent.com/a/x=s96-c")
    assert allowed_url("https://lh4.GoogleUserContent.com/a/x")


def test_feed_with_bad_host_is_never_fetched(web_dir, billing, feeds, upstream):
    feeds["member-photo"][ANA]["url"] = "https://169.254.169.254/latest/meta-data"
    c = make_client(web_dir, billing, feeds)
    c.app.state.service.photos.transport = httpx.MockTransport(upstream)
    r = c.get("/api/v1/me/photo", headers=as_("tok-ana"))
    assert (r.status_code, r.json()) == (404, {"code": "no_photo"})
    assert upstream.requests == []


def test_redirect_to_another_host_is_refused(pclient, upstream):
    upstream.redirect_to = "https://169.254.169.254/x"
    r = pclient.get("/api/v1/me/photo", headers=as_("tok-ana"))
    assert r.status_code == 404 and len(upstream.requests) == 1


def test_redirect_inside_google_is_followed(web_dir, billing, feeds):
    calls = []

    def handler(req):
        calls.append(str(req.url))
        if len(calls) == 1:
            return httpx.Response(302, headers={"location": "https://lh5.googleusercontent.com/real"})
        return httpx.Response(200, headers={"content-type": "image/webp"}, content=b"w")

    c = make_client(web_dir, billing, feeds)
    c.app.state.service.photos.transport = httpx.MockTransport(handler)
    r = c.get("/api/v1/me/photo", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.headers["content-type"] == "image/webp" and len(calls) == 2


@pytest.mark.parametrize("ctype", ["text/html", "image/svg+xml", "application/octet-stream", ""])
def test_only_image_content_types(pclient, upstream, ctype):
    upstream.type = ctype
    assert pclient.get("/api/v1/me/photo", headers=as_("tok-ana")).status_code == 404


def test_too_big_is_refused(pclient, upstream):
    upstream.body = b"x" * (photos.MAX_BYTES + 1)
    assert pclient.get("/api/v1/me/photo", headers=as_("tok-ana")).status_code == 404


def test_upstream_failure_is_404_no_photo(pclient, upstream):
    upstream.status = 500
    assert pclient.get("/api/v1/me/photo", headers=as_("tok-ana")).json() == {"code": "no_photo"}
    upstream.status, upstream.delay_error = 200, True
    assert pclient.get("/api/v1/me/photo", headers=as_("tok-bob")).status_code == 404


def test_no_url_or_email_in_logs(pclient, upstream, caplog):
    import logging

    upstream.delay_error = True
    with caplog.at_level(logging.DEBUG):
        pclient.get("/api/v1/me/photo", headers=as_("tok-ana"))
    text = caplog.text
    assert "googleusercontent" not in text and ANA not in text and "ana-photo" not in text


def test_works_on_the_firebase_host_and_is_personal(web_dir, billing, upstream):
    from tests.test_firebase import api_client, bearer, token

    c = api_client(web_dir, billing)
    c.app.state.service.photos.transport = httpx.MockTransport(upstream)
    assert c.get("/api/v1/me/photo").status_code == 401
    r = c.get("/api/v1/me/photo", headers=bearer(token()))
    assert r.status_code == 200 and r.content == JPEG
    assert c.get("/api/v1/me", headers=bearer(token())).json()["photo"]["has_photo"] is True
    assert c.get("/api/v1/claude/seats", headers=bearer(token())).status_code == 200
