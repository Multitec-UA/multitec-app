"""Who is calling: the email inside a Google-signed token, nothing else.

One image, two front doors, chosen by `MT_AUTH_MODE` (never both at once):

- `iap` (default, app.multitecua.com): the signed `X-Goog-IAP-JWT-Assertion`
  that Google IAP adds. `Authorization` is never read for identity there.
- `firebase` (api.multitecua.com, the Android/iOS apps, no IAP in front):
  `Authorization: Bearer <Firebase ID token>` of the configured Firebase
  project, Google sign-in, verified `@multitecua.com` email. An IAP header on
  this host is refused: nothing in front of it would have checked it.

The server never reads an email from the client. `X-Goog-Authenticated-User-Email`
is ignored on purpose. Every failure is the same 401 `unauthenticated`, so a
caller cannot tell a wrong domain from a bad signature.
"""

from __future__ import annotations

import logging
import threading
import time
from dataclasses import dataclass
from typing import Protocol

import httpx
from fastapi import HTTPException, Request

log = logging.getLogger("mt.identity")

IAP_HEADER = "x-goog-iap-jwt-assertion"
IAP_ISSUER = "https://cloud.google.com/iap"
IAP_CERTS_URL = "https://www.gstatic.com/iap/verify/public_key"

# Firebase Auth ID tokens: RS256, signed with the securetoken service account,
# audience = the Firebase project id, issuer = securetoken.google.com/<project>.
FIREBASE_CERTS_URL = (
    "https://www.googleapis.com/robot/v1/metadata/x509/"
    "securetoken@system.gserviceaccount.com"
)
FIREBASE_ISSUER_PREFIX = "https://securetoken.google.com/"
# Only members' Workspace accounts, and only through Google sign-in. A constant,
# not an environment variable: nothing in a deploy can widen it by mistake.
ALLOWED_DOMAIN = "multitecua.com"
GOOGLE_PROVIDER = "google.com"

AUTH_MODES = ("iap", "firebase")


@dataclass(frozen=True)
class Identity:
    email: str  # lower case
    uid: str = ""  # Firebase user id on the api host; empty behind IAP


class Verifier(Protocol):
    def verify(self, assertion: str) -> "str | Identity":
        """Returns the verified email (or Identity) or raises ValueError."""


class _GoogleKeys:
    """A Google public key set, cached and refetched hourly (see `_keys`)."""

    name = "Google"

    def __init__(self, certs_url: str) -> None:
        self._certs_url = certs_url
        self._certs: dict[str, str] = {}
        self._fetched = 0.0
        self._next_try = 0.0  # no fetch before this (after a failure or a forced one)
        self._fetching = False
        self._lock = threading.Lock()

    def _fetch(self) -> dict[str, str]:
        resp = httpx.get(self._certs_url, timeout=5.0)
        resp.raise_for_status()
        certs = resp.json()
        if not isinstance(certs, dict) or not certs:
            raise ValueError(f"empty {self.name} key set")
        return certs

    def _keys(self, force: bool = False) -> dict[str, str]:
        """The keys, refetched hourly.

        The fetch runs OUTSIDE the lock, so a slow gstatic never queues every
        request behind it. On a failed fetch the last good keys stay in use
        (they are still valid; Google rotates slowly) and the next try is in
        60 s. A forced refetch (unknown key id) also waits 60 s between tries,
        so forged key ids cannot turn every request into a fetch. Only with
        no keys at all does a failure reach the caller (fail closed: 401).
        """
        now = time.time()
        with self._lock:
            certs = self._certs
            due = not certs or force or now - self._fetched > 3600
            if certs and (now < self._next_try or self._fetching):
                due = False
            if not due:
                return certs
            self._fetching = True
        try:
            fresh = self._fetch()
        except Exception as exc:  # noqa: BLE001
            with self._lock:
                self._fetching = False
                self._next_try = time.time() + 60
            if certs:
                log.warning("%s key refresh failed, keeping the old keys: %s", self.name, type(exc).__name__)
                return certs
            raise
        with self._lock:
            self._certs = fresh
            self._fetched = time.time()
            self._fetching = False
            self._next_try = self._fetched + 60 if force else 0.0
        return fresh

    def warm(self) -> None:
        """Startup: import the JWT library and fetch the keys once, so the
        first request does neither. Failures are left to that request."""
        from google.auth import jwt  # noqa: F401

        self._keys()

    def _decode(self, token: str, audience: str, clock_skew: int = 0) -> dict:
        from google.auth import jwt

        try:
            return jwt.decode(
                token, certs=self._keys(), audience=audience,
                clock_skew_in_seconds=clock_skew,
            )
        except ValueError as exc:
            # A key rotation: refetch once.
            if "Certificate for key id" not in str(exc):
                raise
            return jwt.decode(
                token, certs=self._keys(force=True), audience=audience,
                clock_skew_in_seconds=clock_skew,
            )


class IapVerifier(_GoogleKeys):
    """Checks signature (ES256, Google IAP keys), audience, issuer and expiry."""

    name = "IAP"

    def __init__(self, audience: str, certs_url: str = IAP_CERTS_URL) -> None:
        if not audience:
            raise ValueError("IAP audience is required")
        super().__init__(certs_url)
        self._audience = audience

    def verify(self, assertion: str) -> str:
        claims = self._decode(assertion, self._audience)
        if claims.get("iss") != IAP_ISSUER:
            raise ValueError("wrong issuer")
        email = claims.get("email")
        if not isinstance(email, str) or "@" not in email:
            raise ValueError("no email in token")
        return email.strip().lower()


def _header_alg(token: str) -> str:
    import base64
    import json

    head = token.split(".", 1)[0]
    try:
        data = json.loads(base64.urlsafe_b64decode(head + "=" * (-len(head) % 4)))
    except Exception:  # noqa: BLE001
        raise ValueError("bad token header") from None
    alg = data.get("alg") if isinstance(data, dict) else None
    return alg if isinstance(alg, str) else ""


class FirebaseVerifier(_GoogleKeys):
    """A Firebase Auth ID token of ONE project, from Google sign-in, for a
    verified `@multitecua.com` address.

    Checked here, every one of them a hard 401: RS256 only; signature with
    Google's securetoken keys; `aud` = the project id; `iss` =
    securetoken.google.com/<project id>; `exp`, `iat` and `auth_time` (10 s
    skew); a non-empty `sub`; `email_verified` is literally true; the email is
    `<local>@multitecua.com`; `firebase.sign_in_provider` is `google.com`, so
    an email/password or custom-token user of the same project (icaroRS signs
    in there with email and password) never counts as a member.
    """

    name = "Firebase"
    SKEW = 10

    def __init__(
        self,
        project_id: str,
        certs_url: str = FIREBASE_CERTS_URL,
        providers: tuple[str, ...] = (GOOGLE_PROVIDER,),
    ) -> None:
        if not project_id:
            raise ValueError("Firebase project id is required")
        super().__init__(certs_url)
        self._project = project_id
        self._issuer = FIREBASE_ISSUER_PREFIX + project_id
        self._providers = providers

    def verify(self, token: str) -> Identity:
        if _header_alg(token) != "RS256":
            raise ValueError("not RS256")
        claims = self._decode(token, self._project, clock_skew=self.SKEW)
        if claims.get("iss") != self._issuer:
            raise ValueError("wrong issuer")
        sub = claims.get("sub")
        if not isinstance(sub, str) or not sub or len(sub) > 128:
            raise ValueError("bad subject")
        auth_time = claims.get("auth_time")
        if not isinstance(auth_time, (int, float)) or auth_time > time.time() + self.SKEW:
            raise ValueError("bad auth_time")
        if claims.get("email_verified") is not True:
            raise ValueError("email not verified")
        fb = claims.get("firebase")
        provider = fb.get("sign_in_provider") if isinstance(fb, dict) else None
        if provider not in self._providers:
            raise ValueError("sign-in provider not allowed")
        email = claims.get("email")
        if not isinstance(email, str):
            raise ValueError("no email in token")
        email = email.strip().lower()
        local, at, domain = email.partition("@")
        if not local or not at or "@" in domain or domain != ALLOWED_DOMAIN:
            raise ValueError("domain not allowed")
        return Identity(email=email, uid=sub)


class FakeVerifier:
    """Local smoke tests only: accepts `fake:<email>`.

    Enabled by MT_INSECURE_FAKE_IAP=1, which Settings.check() refuses on
    Cloud Run. Tests use their own fakes.
    """

    def verify(self, assertion: str) -> str:
        if not assertion.startswith("fake:") or "@" not in assertion:
            raise ValueError("not a fake assertion")
        return assertion[len("fake:") :].strip().lower()


class DenyAllVerifier:
    """Used when no audience (or no Firebase project) is configured: every
    personal call is refused."""

    def verify(self, assertion: str) -> str:
        raise ValueError("identity not configured")


class RateLimiter:
    """Per caller (Firebase uid) token bucket, per instance: `rate` requests a
    minute, bursts up to `burst`. The app opens a screen with about ten calls,
    so 120/min is far above a member and far below a scraper. Bounded memory:
    at `max_keys` callers the oldest half is forgotten."""

    def __init__(self, rate_per_min: int = 120, burst: int = 60, max_keys: int = 10000,
                 clock=time.monotonic) -> None:
        self._rate = rate_per_min / 60.0
        self._burst = float(burst)
        self._max = max_keys
        self._clock = clock
        self._buckets: dict[str, tuple[float, float]] = {}
        self._lock = threading.Lock()

    def allow(self, key: str) -> bool:
        now = self._clock()
        with self._lock:
            tokens, last = self._buckets.get(key, (self._burst, now))
            tokens = min(self._burst, tokens + (now - last) * self._rate)
            ok = tokens >= 1.0
            if ok:
                tokens -= 1.0
            if key not in self._buckets and len(self._buckets) >= self._max:
                for old in list(self._buckets)[: self._max // 2]:
                    del self._buckets[old]
            self._buckets[key] = (tokens, now)
            return ok


def _unauthenticated() -> HTTPException:
    return HTTPException(status_code=401, detail={"code": "unauthenticated"})


def _bearer(request: Request) -> str:
    raw = request.headers.get("authorization") or ""
    scheme, _, token = raw.partition(" ")
    if scheme.lower() != "bearer" or not token.strip():
        return ""
    return token.strip()


def identity_from_request(request: Request) -> Identity:
    verifier: Verifier = request.app.state.verifier
    mode = getattr(request.app.state, "auth_mode", "iap")
    if mode == "firebase":
        # No IAP in front of this host: an IAP header here was written by the
        # caller, so its presence alone refuses the request.
        if request.headers.get(IAP_HEADER) is not None:
            raise _unauthenticated()
        assertion = _bearer(request)
    else:
        # Behind IAP only the IAP assertion counts; Authorization is ignored.
        assertion = request.headers.get(IAP_HEADER)
    if not assertion:
        raise _unauthenticated()
    try:
        who = verifier.verify(assertion)
    except Exception as exc:  # noqa: BLE001 - any failure means no identity
        log.warning("%s token rejected: %s", mode, type(exc).__name__)
        raise _unauthenticated() from None
    identity = who if isinstance(who, Identity) else Identity(email=who)
    limiter = getattr(request.app.state, "rate_limiter", None)
    if limiter is not None and not limiter.allow(identity.uid or identity.email):
        raise HTTPException(status_code=429, detail={"code": "rate_limited"})
    return identity
