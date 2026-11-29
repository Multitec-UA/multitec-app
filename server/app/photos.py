"""The member's Google photo, served same-origin (S-10).

Source: feed `member-photo`, `{"<lowercase email>": {"url": "...", "v": "<8 hex>"}}`.
Only the VERIFIED caller's row is ever read; nothing in the request names a
person. The URL is fetched server side under an SSRF guard: https, host ending
`.googleusercontent.com`, no redirect to another host, 5 s, 512 KB, image
content types only. Neither the URL nor the email is ever logged.
"""

from __future__ import annotations

import hashlib
import logging
import re
import threading
import time
from collections import OrderedDict
from urllib.parse import urljoin, urlsplit

import httpx

from .adapters.feeds import FeedStore, FeedUnavailable

log = logging.getLogger("mt.photos")

ALLOWED_SUFFIX = ".googleusercontent.com"
MAX_BYTES = 512 * 1024
TIMEOUT = 5.0
MAX_HOPS = 3
CACHE_SECONDS = 3600
CACHE_MAX = 200
NEGATIVE_SECONDS = 60
TYPES = {"image/jpeg", "image/png", "image/webp", "image/gif"}
SIZE_SUFFIX = re.compile(r"=s\d+(-c)?$")
V_OK = re.compile(r"^[A-Za-z0-9]{1,16}$")


def allowed_url(url: object) -> bool:
    """The SSRF guard: https on a `*.googleusercontent.com` host, default port,
    no credentials in the URL."""
    if not isinstance(url, str) or len(url) > 2048:
        return False
    try:
        parts = urlsplit(url)
        host = (parts.hostname or "").lower()
        port = parts.port
    except ValueError:
        return False
    return (
        parts.scheme == "https"
        and parts.username is None
        and parts.password is None
        and port in (None, 443)
        and host.endswith(ALLOWED_SUFFIX)
        and len(host) > len(ALLOWED_SUFFIX)
    )


def sized(url: str) -> str:
    """lh3 accepts `=s192-c`; a URL that already has a size suffix gets ours."""
    return SIZE_SUFFIX.sub("=s192-c", url)


class PhotoService:
    def __init__(self, feeds: FeedStore, transport: httpx.BaseTransport | None = None) -> None:
        self._feeds = feeds
        self.transport = transport  # tests only
        self._lock = threading.Lock()
        self._cache: OrderedDict[tuple[str, str], tuple[float, tuple[bytes, str] | None]] = OrderedDict()

    def info(self, email: str) -> tuple[str, str] | None:
        """(url, v) of THIS email's feed row, or None. Never raises."""
        try:
            row = self._feeds.get("member-photo").member_row(email)
        except FeedUnavailable:
            return None
        if not row:
            return None
        url = row.get("url")
        if not allowed_url(url):
            return None
        v = row.get("v")
        if not (isinstance(v, str) and V_OK.match(v)):
            v = hashlib.sha256(url.encode()).hexdigest()[:8]
        return url, v

    def public(self, email: str) -> dict:
        info = self.info(email)
        if info is None:
            return {"url": None, "has_photo": False}
        return {"url": f"/api/v1/me/photo?v={info[1]}", "has_photo": True}

    def fetch(self, email: str) -> tuple[bytes, str] | None:
        """(bytes, content type) or None (no photo, or it cannot be fetched)."""
        info = self.info(email)
        if info is None:
            return None
        url, v = info
        key = (email.strip().lower(), v)
        now = time.monotonic()
        with self._lock:
            hit = self._cache.get(key)
            if hit and hit[0] > now:
                self._cache.move_to_end(key)
                return hit[1]
        result = self._download(sized(url))
        ttl = CACHE_SECONDS if result else NEGATIVE_SECONDS
        with self._lock:
            self._cache[key] = (now + ttl, result)
            self._cache.move_to_end(key)
            while len(self._cache) > CACHE_MAX:
                self._cache.popitem(last=False)
        return result

    def _download(self, url: str) -> tuple[bytes, str] | None:
        try:
            with httpx.Client(timeout=TIMEOUT, follow_redirects=False, transport=self.transport) as client:
                for _ in range(MAX_HOPS + 1):
                    if not allowed_url(url):
                        return None
                    with client.stream("GET", url) as resp:
                        if resp.status_code in (301, 302, 303, 307, 308):
                            loc = resp.headers.get("location")
                            if not loc:
                                return None
                            url = urljoin(url, loc)  # re-checked at the top of the loop
                            continue
                        if resp.status_code != 200:
                            return None
                        media = resp.headers.get("content-type", "").split(";", 1)[0].strip().lower()
                        if media not in TYPES:
                            return None
                        declared = resp.headers.get("content-length")
                        if declared and declared.isdigit() and int(declared) > MAX_BYTES:
                            return None
                        body = bytearray()
                        for chunk in resp.iter_bytes():
                            body += chunk
                            if len(body) > MAX_BYTES:
                                return None
                        return (bytes(body), media) if body else None
        except Exception as exc:  # noqa: BLE001 - never a 500, never the URL in a log
            log.warning("photo fetch failed %s", type(exc).__name__)
        return None
