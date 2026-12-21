"""NEGATIVE and positive controls for the phone host (MT_AUTH_MODE=firebase).

The real FirebaseVerifier runs against a locally generated RSA key standing in
for Google's securetoken keys. Every email here is invented.
"""

from __future__ import annotations

import base64
import json
import time

import pytest
from fastapi.testclient import TestClient

from app.config import Features, Settings
from app.identity import FIREBASE_ISSUER_PREFIX, FirebaseVerifier, RateLimiter

from .conftest import ANA, BOB, DictSource, FakeBilling, FixedAdmins, JUNTA, as_, feeds_payload, EVENTS_DOC

PROJECT = "multitecweb"
NOBODY = "nadie@multitecua.com"  # domain account with no feed row (not a member)


def _rsa():
    from cryptography.hazmat.primitives import serialization
    from cryptography.hazmat.primitives.asymmetric import rsa

    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    priv = key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    )
    pub = key.public_key().public_bytes(
        serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
    )
    return priv, pub


PRIV, PUB = _rsa()
OTHER_PRIV, _ = _rsa()


def claims(**over):
    now = int(time.time())
    base = {
        "iss": FIREBASE_ISSUER_PREFIX + PROJECT,
        "aud": PROJECT,
        "auth_time": now - 60,
        "iat": now - 5,
        "exp": now + 3600,
        "sub": "uid-ana",
        "user_id": "uid-ana",
        "email": "Ana@MultitecUA.com",
        "email_verified": True,
        "firebase": {"identities": {"google.com": ["1"], "email": ["ana@multitecua.com"]}, "sign_in_provider": "google.com"},
    }
    base.update(over)
    return {k: v for k, v in base.items() if v is not ...}


def token(c=None, priv=PRIV, kid="k1"):
    from google.auth import crypt, jwt

    signer = crypt.RSASigner.from_string(priv, key_id=kid)
    return jwt.encode(signer, c if c is not None else claims()).decode()


def make_verifier():
    v = FirebaseVerifier(PROJECT)
    v._certs = {"k1": PUB.decode()}
    v._fetched = time.time()
    return v


def bearer(tok):
    return {"Authorization": f"Bearer {tok}"}


def api_client(web_dir, billing=None, verifier=None, limiter=None, features=None, feeds=None, admins=None):
    from app.adapters.events import EventsSource
    from app.adapters.feeds import FeedStore
    from app.main import create_app

    app = create_app(
        Settings(static_dir=str(web_dir), auth_mode="firebase", firebase_project_id=PROJECT,
                 features=features or Features()),
        verifier=verifier or make_verifier(),
        feeds=feeds or FeedStore(DictSource(feeds_payload())),
        billing=billing or FakeBilling(),
        admins=admins or FixedAdmins({JUNTA}),
        events=EventsSource(["fake://events"], fetch=lambda url: EVENTS_DOC),
        rate_limiter=limiter,
    )
    return TestClient(app)


@pytest.fixture
def api(web_dir, billing):
    return api_client(web_dir, billing)


# ---- the verifier itself --------------------------------------------------

def test_valid_google_token_gives_email_and_uid():
    who = make_verifier().verify(token())
    assert who.email == ANA and who.uid == "uid-ana"


def _forged_alg(alg):
    def b64(d):
        return base64.urlsafe_b64encode(json.dumps(d).encode()).rstrip(b"=").decode()

    return b64({"alg": alg, "kid": "k1", "typ": "JWT"}) + "." + b64(claims()) + "."


NOW = int(time.time())
REJECTED = {
    "expired": claims(iat=NOW - 7200, exp=NOW - 3600),
    "issued-in-future": claims(iat=NOW + 600),
    "wrong-audience": claims(aud="multitec-app-prod"),
    "wrong-issuer": claims(iss=FIREBASE_ISSUER_PREFIX + "multitec-app-prod"),
    "iap-issuer": claims(iss="https://cloud.google.com/iap"),
    "other-domain": claims(email="ana@gmail.com"),
    "lookalike-domain": claims(email="ana@multitecua.com.evil.org"),
    "subdomain": claims(email="ana@x.multitecua.com"),
    "two-at": claims(email="ana@evil.org@multitecua.com"),
    "unverified-email": claims(email_verified=False),
    "email-verified-string": claims(email_verified="true"),
    "no-email-verified": claims(email_verified=...),
    "no-email": claims(email=...),
    "empty-local": claims(email="@multitecua.com"),
    "password-provider": claims(firebase={"sign_in_provider": "password"}),
    "custom-token": claims(firebase={"sign_in_provider": "custom"}),
    "anonymous": claims(firebase={"sign_in_provider": "anonymous"}),
    "no-provider": claims(firebase=...),
    "no-sub": claims(sub=...),
    "empty-sub": claims(sub=""),
    "auth-time-future": claims(auth_time=NOW + 3600),
    "no-auth-time": claims(auth_time=...),
}


@pytest.mark.parametrize("name", sorted(REJECTED))
def test_verifier_rejects(name):
    with pytest.raises(Exception):
        make_verifier().verify(token(REJECTED[name]))


def test_verifier_rejects_other_key():
    with pytest.raises(Exception):
        make_verifier().verify(token(priv=OTHER_PRIV))


def test_verifier_rejects_unknown_kid_without_fetch_storm(monkeypatch):
    v = make_verifier()
    calls = []

    def fetch():
        calls.append(1)
        return {"k1": PUB.decode()}

    monkeypatch.setattr(v, "_fetch", fetch)
    for _ in range(5):
        with pytest.raises(Exception):
            v.verify(token(kid="forged"))
    assert len(calls) <= 1


@pytest.mark.parametrize("alg", ["none", "HS256", "ES256"])
def test_verifier_rejects_other_algorithms(alg):
    with pytest.raises(Exception):
        make_verifier().verify(_forged_alg(alg))


def test_verifier_rejects_hs256_keyed_with_public_pem():
    import hashlib
    import hmac

    def b64(b):
        return base64.urlsafe_b64encode(b).rstrip(b"=").decode()

    head = b64(json.dumps({"alg": "HS256", "kid": "k1"}).encode())
    body = b64(json.dumps(claims()).encode())
    sig = b64(hmac.new(PUB, f"{head}.{body}".encode(), hashlib.sha256).digest())
    with pytest.raises(Exception):
        make_verifier().verify(f"{head}.{body}.{sig}")


def test_project_id_required():
    with pytest.raises(ValueError):
        FirebaseVerifier("")


# ---- the api host (MT_AUTH_MODE=firebase) ----------------------------------

def test_api_host_serves_real_member_data(api):
    r = api.get("/api/v1/me", headers=bearer(token()))
    assert r.status_code == 200, r.text
    assert r.json()["number"] == 123
    assert r.headers["cache-control"] == "no-store"


def test_api_host_key_is_the_token_not_the_client(api):
    # Bob's token, Ana everywhere else: Bob's data.
    tok = token(claims(sub="uid-bob", email=BOB))
    r = api.get(
        "/api/v1/me?email=" + ANA,
        headers={**bearer(tok), "X-Goog-Authenticated-User-Email": f"accounts.google.com:{ANA}"},
    )
    assert r.status_code == 200 and r.json()["number"] == 77


@pytest.mark.parametrize("name", ["expired", "wrong-audience", "other-domain", "unverified-email", "password-provider"])
def test_api_host_refuses_bad_tokens_identically(api, billing, name):
    r = api.get("/api/v1/me", headers=bearer(token(REJECTED[name])))
    assert r.status_code == 401
    assert r.json() == {"code": "unauthenticated"}
    r = api.post("/api/v1/membership/cancel", headers=bearer(token(REJECTED[name])))
    assert r.status_code == 401 and r.json() == {"code": "unauthenticated"}
    assert billing.writes == []


def test_api_host_no_token_is_401(api):
    for path in ("/api/v1/me", "/api/v1/membership", "/api/v1/junta/summary", "/api/v1/events"):
        r = api.get(path)
        assert r.status_code == 401 and r.json() == {"code": "unauthenticated"}


@pytest.mark.parametrize("value", ["Basic abc", "Bearer", "Bearer ", "bearer-" , "Token x"])
def test_api_host_malformed_authorization_is_401(api, value):
    r = api.get("/api/v1/me", headers={"Authorization": value})
    assert r.status_code == 401


def test_api_host_refuses_iap_header(api):
    # A real-looking IAP assertion means nothing here (no IAP in front).
    r = api.get("/api/v1/me", headers=as_("tok-ana"))
    assert r.status_code == 401
    # ... and it spoils a valid bearer too: a request is never "both".
    r = api.get("/api/v1/me", headers={**bearer(token()), **as_("tok-ana")})
    assert r.status_code == 401


def test_iap_host_ignores_bearer(client):
    # The web host (conftest client, MT_AUTH_MODE=iap) with a perfect Firebase
    # token and no IAP assertion: nobody.
    r = client.get("/api/v1/me", headers=bearer(token()))
    assert r.status_code == 401 and r.json() == {"code": "unauthenticated"}
    # Even a token the IAP verifier WOULD accept is nothing when it comes as a
    # bearer: only the IAP header is read on this host.
    r = client.get("/api/v1/me", headers={"Authorization": "Bearer tok-ana"})
    assert r.status_code == 401 and r.json() == {"code": "unauthenticated"}
    # With an IAP assertion the IAP identity wins, whatever Authorization says.
    r = client.get("/api/v1/me", headers={**as_("tok-bob"), **bearer(token())})
    assert r.status_code == 200 and r.json()["number"] == 77


def test_iap_host_still_serves_web(client):
    assert client.get("/").status_code == 200


def test_api_host_serves_no_web_files(api):
    for path in ("/", "/index.html", "/main.dart.js", "/fee/manage"):
        r = api.get(path)
        assert r.status_code == 404 and r.json() == {"code": "not_found"}
    assert api.get("/salud").json() == {"ok": True}


def test_api_host_refuses_an_account_that_is_in_no_feed(api, client):
    # Audit R2 security 3: Firebase tokens carry no Workspace `hd`, so a
    # consumer Google account holding an @multitecua.com address would pass
    # the token checks. The api host also wants a member row or the board
    # list; anything else is 403 not_member on every personal path.
    tok = token(claims(sub="uid-nadie", email=NOBODY))
    for path in ("/api/v1/me", "/api/v1/membership", "/api/v1/events", "/api/v1/junta/summary"):
        r = api.get(path, headers=bearer(tok))
        assert r.status_code == 403 and r.json() == {"code": "not_member"}, path
    r = api.post("/api/v1/membership/join", headers=bearer(tok))
    assert r.status_code == 403 and r.json() == {"code": "not_member"}
    # A member passes, and the board check still answers for them.
    assert api.get("/api/v1/me", headers=bearer(token())).status_code == 200
    r_member = api.get("/api/v1/junta/summary", headers=bearer(token()))
    assert r_member.status_code == 403 and r_member.json() == {"code": "forbidden"}
    # The web host (IAP: Workspace accounts only) still answers a visitor.
    assert client.get("/api/v1/me", headers=as_("tok-sa")).json()["role"] == "visitor"


def test_api_host_gate_lets_the_board_in_and_fails_open_without_feeds(web_dir):
    from app.adapters.feeds import FeedStore

    tok = token(claims(sub="uid-nadie", email=NOBODY))
    board = api_client(web_dir, admins=FixedAdmins({NOBODY}))
    assert board.get("/api/v1/me", headers=bearer(tok)).status_code == 200
    # No feeds at all: the token decides (the caller sees only their own data).
    nofeeds = api_client(web_dir, feeds=FeedStore(None))
    r = nofeeds.get("/api/v1/events", headers=bearer(tok))
    assert r.status_code == 200


def test_rate_limit_per_uid(web_dir):
    t = [0.0]
    limiter = RateLimiter(rate_per_min=60, burst=3, clock=lambda: t[0])
    api = api_client(web_dir, limiter=limiter)
    ana = bearer(token())
    bob = bearer(token(claims(sub="uid-bob", email=BOB)))
    assert [api.get("/api/v1/me", headers=ana).status_code for _ in range(4)] == [200, 200, 200, 429]
    assert api.get("/api/v1/me", headers=ana).json() == {"code": "rate_limited"}
    # Another member is not affected.
    assert api.get("/api/v1/me", headers=bob).status_code == 200
    # One second later Ana has one more request.
    t[0] += 1.0
    assert api.get("/api/v1/me", headers=ana).status_code == 200
    assert api.get("/api/v1/me", headers=ana).status_code == 429


def test_rate_limiter_memory_is_bounded():
    limiter = RateLimiter(max_keys=10)
    for i in range(100):
        limiter.allow(f"u{i}")
    assert len(limiter._buckets) <= 10


def test_iap_host_has_no_rate_limiter(client):
    assert client.app.state.rate_limiter is None


def test_settings_from_env(monkeypatch):
    monkeypatch.setenv("MT_AUTH_MODE", "Firebase")
    monkeypatch.setenv("FIREBASE_PROJECT_ID", "multitecweb")
    s = Settings.from_env()
    assert s.auth_mode == "firebase" and s.firebase_project_id == "multitecweb"
    monkeypatch.delenv("MT_AUTH_MODE")
    assert Settings.from_env().auth_mode == "iap"


def test_unknown_auth_mode_refuses_to_start():
    with pytest.raises(RuntimeError):
        Settings(auth_mode="both").check()


def test_fake_iap_refused_with_firebase_mode():
    with pytest.raises(RuntimeError):
        Settings(auth_mode="firebase", insecure_fake_iap=True).check()


def test_firebase_mode_without_project_denies_everything(web_dir, monkeypatch):
    from app.main import create_app

    monkeypatch.delenv("FEED_DIR", raising=False)
    app = create_app(Settings(static_dir=str(web_dir), auth_mode="firebase"))
    c = TestClient(app)
    assert c.get("/api/v1/me", headers=bearer(token())).status_code == 401
    assert c.get("/salud").status_code == 200


def test_firebase_mode_builds_the_real_verifier(web_dir, monkeypatch):
    from app.main import create_app

    monkeypatch.delenv("FEED_DIR", raising=False)
    app = create_app(Settings(static_dir=str(web_dir), auth_mode="firebase", firebase_project_id=PROJECT))
    assert isinstance(app.state.verifier, FirebaseVerifier)


# ---- event photos: public pictures, no token on the api host ----------------

def test_api_host_event_photo_needs_no_token(web_dir, monkeypatch):
    from app.adapters.events import EventsSource

    monkeypatch.setattr(EventsSource, "image", lambda self, event_id: (b"img", "image/webp") if event_id == "taller-x" else (_ for _ in ()).throw(KeyError(event_id)))
    api = api_client(web_dir)
    r = api.get("/api/v1/events/taller-x/image")
    assert r.status_code == 200 and r.content == b"img"
    assert api.get("/api/v1/events/not-listed/image").status_code == 404


def test_api_host_event_photos_share_one_anonymous_limit(web_dir, monkeypatch):
    from app.adapters.events import EventsSource

    monkeypatch.setattr(EventsSource, "image", lambda self, event_id: (b"img", "image/webp"))
    api = api_client(web_dir)
    api.app.state.image_limiter = RateLimiter(rate_per_min=1, burst=2)
    codes = [api.get("/api/v1/events/taller-x/image", headers={"X-Forwarded-For": f"10.0.0.{n}"}).status_code for n in range(3)]
    assert codes == [200, 200, 429]


def test_iap_host_event_photo_still_needs_identity(client):
    assert client.get("/api/v1/events/taller-x/image").status_code == 401
