"""Who is calling: the email inside the IAP-signed JWT, nothing else.

The server never reads an email from the client. `X-Goog-Authenticated-User-Email`
is ignored on purpose: only the signed `X-Goog-IAP-JWT-Assertion` counts.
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


@dataclass(frozen=True)
class Identity:
    email: str  # lower case


class Verifier(Protocol):
    def verify(self, assertion: str) -> str:
        """Returns the verified email or raises ValueError."""


class IapVerifier:
    """Checks signature (ES256, Google IAP keys), audience, issuer and expiry."""

    def __init__(self, audience: str, certs_url: str = IAP_CERTS_URL) -> None:
        if not audience:
            raise ValueError("IAP audience is required")
        self._audience = audience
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
            raise ValueError("empty IAP key set")
        return certs

    def _keys(self, force: bool = False) -> dict[str, str]:
        """The IAP keys, refetched hourly.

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
                log.warning("IAP key refresh failed, keeping the old keys: %s", type(exc).__name__)
                return certs
            raise
        with self._lock:
            self._certs = fresh
            self._fetched = time.time()
            self._fetching = False
            self._next_try = self._fetched + 60 if force else 0.0
        return fresh

    def verify(self, assertion: str) -> str:
        from google.auth import jwt

        try:
            claims = jwt.decode(assertion, certs=self._keys(), audience=self._audience)
        except ValueError as exc:
            # A key rotation: refetch once.
            if "Certificate for key id" not in str(exc):
                raise
            claims = jwt.decode(
                assertion, certs=self._keys(force=True), audience=self._audience
            )
        if claims.get("iss") != IAP_ISSUER:
            raise ValueError("wrong issuer")
        email = claims.get("email")
        if not isinstance(email, str) or "@" not in email:
            raise ValueError("no email in token")
        return email.strip().lower()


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
    """Used when no audience is configured: every personal call is refused."""

    def verify(self, assertion: str) -> str:
        raise ValueError("IAP audience not configured")


def identity_from_request(request: Request) -> Identity:
    verifier: Verifier = request.app.state.verifier
    assertion = request.headers.get(IAP_HEADER)
    if not assertion:
        raise HTTPException(status_code=401, detail={"code": "unauthenticated"})
    try:
        email = verifier.verify(assertion)
    except Exception as exc:  # noqa: BLE001 - any failure means no identity
        log.warning("IAP assertion rejected: %s", type(exc).__name__)
        raise HTTPException(status_code=401, detail={"code": "unauthenticated"}) from None
    return Identity(email=email)
