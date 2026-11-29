"""Public events from multiweb `i18n/events.json`, cached 5 minutes.

multitecua.com does not serve the JSON itself (only the rendered page), so the
primary URL is configurable and GitHub raw is the fallback.
"""

from __future__ import annotations

import logging
import re
import threading
import time
from datetime import datetime, timedelta
from typing import Any, Callable
from zoneinfo import ZoneInfo

import httpx

log = logging.getLogger("mt.events")

MADRID = ZoneInfo("Europe/Madrid")
IMAGE_BASE = "https://multitecua.com/assets/images/"
RASTER = re.compile(r"\.(webp|png|jpe?g)$", re.I)
DAY = re.compile(r"^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2})?$")


class EventsUnavailable(Exception):
    pass


def _category(e: dict[str, Any]) -> str:
    series = str(e.get("series") or "")
    if "cohete" in series or "rocket" in series:
        return "rockets"
    return {
        "hackathon": "gamejam",
        "jam": "gamejam",
        "taller": "workshop",
        "charla": "talk",
        "jornada": "talk",
        "social": "social",
    }.get(str(e.get("category") or ""), "talk")


def _es(v: Any) -> str | None:
    if isinstance(v, dict):
        v = v.get("es") or v.get("en")
    return v.strip() if isinstance(v, str) and v.strip() else None


def _parse(raw: Any) -> datetime | None:
    """Local Madrid time without offset; only day precision or better."""
    if not isinstance(raw, str) or not DAY.match(raw):
        return None
    return datetime.fromisoformat(raw)


def normalise(doc: Any, now: datetime) -> list[dict[str, Any]]:
    events = doc.get("events") if isinstance(doc, dict) else None
    if not isinstance(events, list):
        raise EventsUnavailable("no events list")
    since = now - timedelta(days=30)
    out = []
    for e in events:
        if not isinstance(e, dict) or e.get("cancelled") or e.get("tentative"):
            continue
        start = _parse(e.get("start"))
        title = _es(e.get("title"))
        if start is None or title is None or not e.get("id"):
            continue
        end = _parse(e.get("end"))
        if (end or start) < since:
            continue
        image = e.get("image")
        link = e.get("link")
        out.append(
            {
                "id": str(e["id"]),
                "title": title,
                "starts_at": start.isoformat(timespec="minutes"),
                "ends_at": end.isoformat(timespec="minutes") if end else None,
                "category": _category(e),
                "location": _es(e.get("location")),
                "summary": _es(e.get("summary")),
                "image_url": IMAGE_BASE + image
                if isinstance(image, str) and RASTER.search(image) and ".." not in image
                else None,
                "signup_url": link
                if isinstance(link, str) and link.startswith("https://")
                else None,
                "members_only": e.get("audience") == "socios",
                "free": False,
                "attending": False,
                "attendees_count": 0,
            }
        )
    out.sort(key=lambda x: x["starts_at"])
    return out


class EventsSource:
    def __init__(
        self,
        urls: list[str],
        ttl: int = 300,
        fetch: Callable[[str], Any] | None = None,
        clock: Callable[[], datetime] | None = None,
    ) -> None:
        self._urls = [u for u in urls if u]
        self._ttl = ttl
        self._fetch = fetch or self._http_get
        self._clock = clock or (lambda: datetime.now(MADRID).replace(tzinfo=None))
        self._cache: tuple[float, list[dict[str, Any]]] | None = None
        self._lock = threading.Lock()

    @staticmethod
    def _http_get(url: str) -> Any:
        resp = httpx.get(url, timeout=5.0, follow_redirects=True)
        resp.raise_for_status()
        return resp.json()

    def events(self) -> tuple[list[dict[str, Any]], int]:
        """Events and the age of the cached copy in seconds."""
        with self._lock:
            if self._cache and time.monotonic() - self._cache[0] < self._ttl:
                return self._cache[1], int(time.monotonic() - self._cache[0])
        last_error: Exception | None = None
        for url in self._urls:
            try:
                items = normalise(self._fetch(url), self._clock())
            except Exception as exc:  # noqa: BLE001
                last_error = exc
                log.info("events source failed: %s", type(exc).__name__)
                continue
            with self._lock:
                self._cache = (time.monotonic(), items)
            return items, 0
        with self._lock:
            if self._cache:  # serve the stale copy rather than nothing
                return self._cache[1], int(time.monotonic() - self._cache[0])
        raise EventsUnavailable(type(last_error).__name__ if last_error else "no source")
