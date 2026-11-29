"""NEGATIVE controls for identity: no header, bad token, forged email."""

from __future__ import annotations

import time

import pytest

from app.config import Settings
from app.identity import IAP_ISSUER, IapVerifier

from .conftest import ANA, BOB, as_

PERSONAL = [
    ("get", "/api/v1/me"),
    ("get", "/api/v1/membership"),
    ("get", "/api/v1/membership/cancel-info"),
    ("post", "/api/v1/membership/cancel"),
    ("post", "/api/v1/membership/resume"),
    ("post", "/api/v1/membership/portal"),
    ("post", "/api/v1/membership/renew"),
    ("get", "/api/v1/claude/seat"),
    ("post", "/api/v1/claude/seat/cancel"),
    ("get", "/api/v1/minecraft"),
    ("get", "/api/v1/events"),
    ("get", "/api/v1/links"),
    ("get", "/api/v1/notifications"),
    ("get", "/api/v1/junta/summary"),
]


@pytest.mark.parametrize("method,path", PERSONAL)
def test_no_iap_header_is_401(client, billing, method, path):
    r = getattr(client, method)(path)
    assert r.status_code == 401
    assert r.json() == {"code": "unauthenticated"}
    assert billing.writes == []


@pytest.mark.parametrize("method,path", PERSONAL)
def test_bad_token_is_401(client, method, path):
    r = getattr(client, method)(path, headers=as_("not-a-real-jwt"))
    assert r.status_code == 401


def test_forged_email_header_is_ignored(client):
    # IAP's plain email header (and any query or body email) says Ana,
    # the signed token says Bob: Bob's data comes back, never Ana's.
    r = client.get(
        "/api/v1/me?email=" + ANA,
        headers={
            **as_("tok-bob"),
            "X-Goog-Authenticated-User-Email": f"accounts.google.com:{ANA}",
            "X-Dev-Email": ANA,
        },
    )
    assert r.status_code == 200
    assert r.json()["number"] == 77
    assert r.json()["first_name"] == "Bob"


def test_forged_email_without_token_is_401(client):
    r = client.get(
        "/api/v1/me",
        headers={"X-Goog-Authenticated-User-Email": f"accounts.google.com:{ANA}"},
    )
    assert r.status_code == 401


def test_health_needs_no_identity(client):
    r = client.get("/salud")
    assert r.status_code == 200 and r.json() == {"ok": True}
    assert r.headers["cache-control"] == "no-store"


def test_fake_iap_refused_on_cloud_run(monkeypatch):
    monkeypatch.setenv("K_SERVICE", "app")
    with pytest.raises(RuntimeError):
        Settings(insecure_fake_iap=True).check()


def test_fake_iap_off_by_default(monkeypatch):
    monkeypatch.delenv("MT_INSECURE_FAKE_IAP", raising=False)
    assert Settings.from_env().insecure_fake_iap is False


def test_no_audience_denies_everything(web_dir, monkeypatch):
    from fastapi.testclient import TestClient

    from app.main import create_app

    monkeypatch.delenv("FEED_DIR", raising=False)
    app = create_app(Settings(static_dir=str(web_dir)))
    c = TestClient(app)
    assert c.get("/api/v1/me", headers=as_("fake:" + ANA)).status_code == 401
    assert c.get("/salud").status_code == 200


# ---- the real verifier, with a locally generated ES256 key ---------------

def _keypair():
    from cryptography.hazmat.primitives import serialization
    from cryptography.hazmat.primitives.asymmetric import ec

    key = ec.generate_private_key(ec.SECP256R1())
    priv = key.private_bytes(
        serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8,
        serialization.NoEncryption(),
    )
    pub = key.public_key().public_bytes(
        serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
    )
    return priv, pub


def _token(priv, claims, kid="k1"):
    from google.auth import crypt, jwt

    signer = crypt.ES256Signer.from_string(priv, key_id=kid)
    return jwt.encode(signer, claims).decode()


AUD = "/projects/123/locations/europe-west1/services/app"


@pytest.fixture
def iap():
    priv, pub = _keypair()
    v = IapVerifier(AUD)
    v._certs = {"k1": pub.decode()}
    v._fetched = time.time()
    return v, priv


def _claims(**over):
    now = int(time.time())
    base = {"iss": IAP_ISSUER, "aud": AUD, "email": "Ana@MultitecUA.com", "iat": now, "exp": now + 600, "sub": "accounts.google.com:1"}
    base.update(over)
    return base


def test_real_verifier_accepts_valid_token(iap):
    v, priv = iap
    assert v.verify(_token(priv, _claims())) == ANA


@pytest.mark.parametrize(
    "over",
    [
        {"aud": "/projects/999/locations/europe-west1/services/other"},
        {"iss": "https://accounts.google.com"},
        {"exp": int(time.time()) - 3600, "iat": int(time.time()) - 7200},
        {"email": None},
    ],
    ids=["wrong-audience", "wrong-issuer", "expired", "no-email"],
)
def test_real_verifier_rejects(iap, over):
    v, priv = iap
    with pytest.raises(Exception):
        v.verify(_token(priv, _claims(**over)))


def test_real_verifier_rejects_other_key(iap):
    v, _ = iap
    other, _pub = _keypair()
    with pytest.raises(Exception):
        v.verify(_token(other, _claims()))


def test_real_verifier_rejects_unsigned(iap):
    import base64
    import json

    v, _ = iap

    def b64(d):
        return base64.urlsafe_b64encode(json.dumps(d).encode()).rstrip(b"=").decode()

    forged = b64({"alg": "none", "kid": "k1"}) + "." + b64(_claims()) + "."
    with pytest.raises(Exception):
        v.verify(forged)
