"""The portal's feeds: per-member rows keyed by the corporate email.

Same sources and rules as mt-private-portal (`feed-store.ts`):
- FEED_DIR: a directory of bundle files `{"feeds": {name: {"payload", "updatedAt"}}}`
  (the read-only mount of gs://mt-portal-feeds). Files are read in sorted
  order; a later file wins for the same feed name.
The old Neon fallback (DB_URL) is gone: the publisher stopped writing it, and
a mounted database credential the service never uses is only a risk.
Whole feeds are cached 60 s; a member's slice is cut on every request.
"""

from __future__ import annotations

import json
import logging
import os
import re
import threading
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Protocol

log = logging.getLogger("mt.feeds")

FEED_NAME = re.compile(r"^[a-z0-9][a-z0-9-]{0,63}$")
TTL_SECONDS = 60


class FeedUnavailable(Exception):
    """The feed cannot be read now (source down, missing, broken)."""


@dataclass(frozen=True)
class Feed:
    name: str
    payload: dict[str, Any]
    updated_at: datetime | None

    def age_seconds(self, now: float | None = None) -> int | None:
        if self.updated_at is None:
            return None
        now = now if now is not None else time.time()
        return max(0, int(now - self.updated_at.timestamp()))

    def member_row(self, email: str) -> dict[str, Any] | None:
        """Exact, case-insensitive key match, like the portal's /feed/me."""
        wanted = email.strip().lower()
        for key, row in self.payload.items():
            if key == "_meta" or not isinstance(row, dict):
                continue
            if key.strip().lower() == wanted:
                return row
        return None

    def member_rows(self) -> list[dict[str, Any]]:
        return [
            row
            for key, row in self.payload.items()
            if key != "_meta" and isinstance(row, dict)
        ]


def _parse_stamp(raw: Any) -> datetime | None:
    if not isinstance(raw, str) or not raw:
        return None
    try:
        return datetime.fromisoformat(raw.replace("Z", "+00:00")).astimezone(timezone.utc)
    except ValueError:
        return None


class FeedSource(Protocol):
    def read(self, name: str) -> Feed | None: ...


class DirFeedSource:
    def __init__(self, directory: str) -> None:
        self._dir = Path(directory)

    def read_all(self) -> dict[str, Feed]:
        if not self._dir.is_dir():
            raise FeedUnavailable("feed directory missing")
        out: dict[str, Feed] = {}
        for path in sorted(self._dir.glob("*.json")):
            try:
                doc = json.loads(path.read_text(encoding="utf-8"))
            except (OSError, ValueError):
                log.warning("skipping unreadable bundle %s", path.name)
                continue
            feeds = doc.get("feeds") if isinstance(doc, dict) else None
            if not isinstance(feeds, dict):
                continue
            for name, entry in feeds.items():
                if not FEED_NAME.match(str(name)) or not isinstance(entry, dict):
                    continue
                payload = entry.get("payload")
                if not isinstance(payload, dict):
                    continue
                out[name] = Feed(name, payload, _parse_stamp(entry.get("updatedAt")))
        return out

    def read(self, name: str) -> Feed | None:
        return self.read_all().get(name)


class FeedStore:
    """Cached access to whole feeds. Never caches a member's slice."""

    def __init__(self, source: FeedSource | None, ttl: int = TTL_SECONDS) -> None:
        self._source = source
        self._ttl = ttl
        self._cache: dict[str, tuple[float, Feed | None]] = {}
        self._lock = threading.Lock()
        # A directory source parses every bundle in one go: one read serves
        # every feed name (it used to be one full read of the GCS mount per
        # name, five or six on a cold /me), and only one runs at a time.
        self._all: tuple[float, dict[str, Feed]] | None = None
        self._load = threading.Lock()

    @property
    def configured(self) -> bool:
        return self._source is not None

    def get(self, name: str) -> Feed:
        if not FEED_NAME.match(name):
            raise ValueError("bad feed name")
        if self._source is None:
            raise FeedUnavailable("no feed source configured")
        if hasattr(self._source, "read_all"):
            feed = self._snapshot().get(name)
            if feed is None:
                raise FeedUnavailable(f"feed {name} missing")
            return feed
        now = time.monotonic()
        with self._lock:
            hit = self._cache.get(name)
            if hit and now - hit[0] < self._ttl:
                feed = hit[1]
            else:
                feed = None
                hit = None
        if hit is None:
            feed = self._source.read(name)
            with self._lock:
                self._cache[name] = (now, feed)
        if feed is None:
            raise FeedUnavailable(f"feed {name} missing")
        return feed


    def _snapshot(self) -> dict[str, Feed]:
        with self._lock:
            if self._all and time.monotonic() - self._all[0] < self._ttl:
                return self._all[1]
        with self._load:
            with self._lock:
                if self._all and time.monotonic() - self._all[0] < self._ttl:
                    return self._all[1]
            feeds = self._source.read_all()  # type: ignore[union-attr]
            with self._lock:
                self._all = (time.monotonic(), feeds)
            return feeds

    def warm(self) -> None:
        """Reads the feeds once (startup), so the first request does not."""
        try:
            if hasattr(self._source, "read_all"):
                self._snapshot()
        except FeedUnavailable:
            pass


def store_from_env(feed_dir: str) -> FeedStore:
    if feed_dir:
        return FeedStore(DirFeedSource(feed_dir))
    return FeedStore(None)


def load_admins(path: str) -> frozenset[str]:
    """The portal's admins.json: `{"members": [...]}`. Broken or missing: nobody."""
    if not path or not os.path.isfile(path):
        return frozenset()
    try:
        doc = json.loads(Path(path).read_text(encoding="utf-8"))
        members = doc.get("members", [])
        return frozenset(
            m.strip().lower() for m in members if isinstance(m, str) and "@" in m
        )
    except (OSError, ValueError, AttributeError):
        return frozenset()


class AdminList:
    """Re-reads the admins file at most once a minute."""

    def __init__(self, path: str, ttl: int = 60) -> None:
        self._path = path
        self._ttl = ttl
        self._at = 0.0
        self._set: frozenset[str] = frozenset()
        self._lock = threading.Lock()

    @property
    def configured(self) -> bool:
        return bool(self._path)

    def contains(self, email: str) -> bool:
        with self._lock:
            if time.monotonic() - self._at > self._ttl:
                self._set = load_admins(self._path)
                self._at = time.monotonic()
            return email.strip().lower() in self._set
