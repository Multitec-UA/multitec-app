"""Public events from multiweb `i18n/events.json`.

Rules:
- Times are Madrid wall-clock time without an offset, as multiweb writes them.
- A date without a time is an all-day event (`all_day: true`). Its end date is
  the LAST day, inclusive, so `ends_at` is that day at 23:59.
- Only events that have not ended are listed (in progress and upcoming,
  ascending). The filter runs on every request, not when the JSON is fetched,
  so a cached or stale copy never brings back a past event.
- The JSON is cached 5 minutes. When the cache is old, the stale copy is
  served at once and ONE background refresh runs; after a failed refresh no
  source is tried again for 60 s. A source that is down never makes a request
  wait. Only a cold start (no copy yet) waits, for at most one short timeout
  per source.
- Event photos are served through this origin (`/api/v1/events/<id>/image`),
  because multitecua.com sends no CORS header and Flutter web fetches images
  with XHR. Only the images named in events.json can be fetched.

multitecua.com does not serve the JSON itself (404), so GitHub raw of the
MultiWeb repo is the default source.
"""

from __future__ import annotations

import logging
import re
import threading
import time
from datetime import datetime, timedelta
from typing import Any, Callable
from urllib.parse import quote
from zoneinfo import ZoneInfo

import httpx

log = logging.getLogger("mt.events")

MADRID = ZoneInfo("Europe/Madrid")
DEFAULT_EVENTS_URL = (
    "https://raw.githubusercontent.com/Multitec-UA/MultiWeb/main/i18n/events.json"
)
IMAGE_BASE = "https://multitecua.com/assets/images/"
RASTER = re.compile(r"\.(webp|png|jpe?g)$", re.I)
IMAGE_TYPES = {"webp": "image/webp", "png": "image/png", "jpg": "image/jpeg", "jpeg": "image/jpeg"}
DAY = re.compile(r"^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2})?$")
FETCH_TIMEOUT = 2.5
MAX_IMAGE_BYTES = 3 * 1024 * 1024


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


def _parse(raw: Any) -> tuple[datetime, bool] | None:
    """(Madrid local time, has_time). Day precision or better only."""
    if not isinstance(raw, str) or not DAY.match(raw):
        return None
    try:
        return datetime.fromisoformat(raw), "T" in raw
    except ValueError:
        return None


def image_path(event_id: str) -> str:
    return f"/api/v1/events/{quote(event_id, safe='')}/image"


class Normalised:
    """Every listable event with the moment it ends, plus the image allowlist."""

    def __init__(self, rows: list[tuple[datetime, dict[str, Any]]], images: dict[str, str]):
        self.rows = rows
        self.images = images

    def upcoming(self, now: datetime) -> list[dict[str, Any]]:
        return [item for until, item in self.rows if until >= now]


def normalise(doc: Any) -> Normalised:
    events = doc.get("events") if isinstance(doc, dict) else None
    if not isinstance(events, list):
        raise EventsUnavailable("no events list")
    rows: list[tuple[datetime, dict[str, Any]]] = []
    images: dict[str, str] = {}
    vague = 0
    for e in events:
        if not isinstance(e, dict) or e.get("cancelled") or e.get("tentative"):
            continue
        start = _parse(e.get("start"))
        title = _es(e.get("title"))
        if title is None or not e.get("id"):
            continue
        if start is None:
            vague += 1  # e.g. "2027-01": no day to show yet
            continue
        start_at, start_has_time = start
        end = _parse(e.get("end"))
        all_day = not start_has_time
        if end is not None:
            end_at, end_has_time = end
            if not end_has_time:
                # Inclusive last day: the event lasts until that day ends.
                end_at = end_at.replace(hour=23, minute=59)
            if end_at < start_at:
                end_at = None
        else:
            end_at = None
        if end_at is not None:
            until = end_at
        else:
            # No end: it is over when its (start) day is over.
            until = start_at.replace(hour=23, minute=59)
        event_id = str(e["id"])
        image = e.get("image")
        image_url = None
        if isinstance(image, str) and RASTER.search(image) and ".." not in image and "//" not in image:
            images[event_id] = IMAGE_BASE + image.lstrip("/")
            image_url = image_path(event_id)
        link = e.get("link")
        rows.append(
            (
                until,
                {
                    "id": event_id,
                    "title": title,
                    "starts_at": start_at.isoformat(timespec="minutes"),
                    "ends_at": end_at.isoformat(timespec="minutes") if end_at else None,
                    "all_day": all_day,
                    "category": _category(e),
                    "location": _es(e.get("location")),
                    "summary": _es(e.get("summary")),
                    "image_url": image_url,
                    "signup_url": link
                    if isinstance(link, str) and link.startswith("https://")
                    else None,
                    "members_only": e.get("audience") == "socios",
                    # Unknown, not "no": RSVP and prices live on the event page.
                    "free": None,
                    "attending": None,
                    "attendees_count": None,
                },
            )
        )
    if vague:
        log.info("events without a day skipped: %d", vague)
    rows.sort(key=lambda r: r[1]["starts_at"])
    return Normalised(rows, images)


def _spawn_thread(fn: Callable[[], Any]) -> None:
    threading.Thread(target=fn, name="events-refresh", daemon=True).start()


class EventsSource:
    def __init__(
        self,
        urls: list[str],
        ttl: int = 300,
        fetch: Callable[[str], Any] | None = None,
        clock: Callable[[], datetime] | None = None,
        retry_after: float = 60.0,
        spawn: Callable[[Callable[[], Any]], None] | None = None,
        image_fetch: Callable[[str], tuple[bytes, str]] | None = None,
    ) -> None:
        self._urls = [u for u in urls if u]
        self._ttl = ttl
        self._fetch = fetch or self._http_get
        self._image_fetch = image_fetch or self._http_image
        self._clock = clock or (lambda: datetime.now(MADRID).replace(tzinfo=None))
        self._retry_after = retry_after
        self._spawn = spawn or _spawn_thread
        self._cache: tuple[float, Normalised] | None = None
        self._retry_at = 0.0
        self._refreshing = False
        self._lock = threading.Lock()
        self._cold = threading.Lock()  # one cold fetch at a time
        self._images: dict[str, tuple[float, bytes, str]] = {}

    @staticmethod
    def _http_get(url: str) -> Any:
        resp = httpx.get(url, timeout=FETCH_TIMEOUT, follow_redirects=True)
        resp.raise_for_status()
        return resp.json()

    @staticmethod
    def _http_image(url: str) -> tuple[bytes, str]:
        resp = httpx.get(url, timeout=FETCH_TIMEOUT, follow_redirects=False)
        resp.raise_for_status()
        return resp.content, resp.headers.get("content-type", "")

    def _refresh(self) -> bool:
        """Tries each source once. Always clears the refreshing flag."""
        try:
            for url in self._urls:
                try:
                    data = normalise(self._fetch(url))
                except Exception as exc:  # noqa: BLE001
                    log.info("events source failed: %s", type(exc).__name__)
                    continue
                with self._lock:
                    self._cache = (time.monotonic(), data)
                    self._retry_at = 0.0
                return True
            with self._lock:
                self._retry_at = time.monotonic() + self._retry_after
            return False
        finally:
            with self._lock:
                self._refreshing = False

    def _data(self) -> tuple[Normalised, int]:
        now = time.monotonic()
        with self._lock:
            cache = self._cache
            fresh = cache is not None and now - cache[0] < self._ttl
            kick = (
                cache is not None
                and not fresh
                and not self._refreshing
                and now >= self._retry_at
            )
            if kick:
                self._refreshing = True
        if cache is not None:
            if kick:
                self._spawn(self._refresh)
            return cache[1], int(now - cache[0])
        # Cold start: nothing to serve yet.
        with self._cold:
            with self._lock:
                if self._cache is not None:
                    return self._cache[1], int(time.monotonic() - self._cache[0])
                if time.monotonic() < self._retry_at:
                    raise EventsUnavailable("sources failed recently")
                self._refreshing = True
            if not self._refresh():
                raise EventsUnavailable("no source")
            with self._lock:
                assert self._cache is not None
                return self._cache[1], 0

    def events(self) -> tuple[list[dict[str, Any]], int]:
        """Events that have not ended, and the age of the copy in seconds."""
        data, age = self._data()
        return data.upcoming(self._clock()), age

    def image(self, event_id: str) -> tuple[bytes, str]:
        """The photo of one listed event. KeyError when there is none."""
        data, _ = self._data()
        url = data.images.get(event_id)
        if url is None:
            raise KeyError(event_id)
        now = time.monotonic()
        with self._lock:
            hit = self._images.get(url)
            if hit and now - hit[0] < 86400:
                return hit[1], hit[2]
        try:
            body, ctype = self._image_fetch(url)
        except Exception as exc:  # noqa: BLE001
            log.info("event image failed: %s", type(exc).__name__)
            if hit:
                return hit[1], hit[2]
            raise EventsUnavailable("image") from None
        if not ctype.split(";")[0].strip().startswith("image/") or len(body) > MAX_IMAGE_BYTES:
            raise EventsUnavailable("not an image")
        ext = url.rsplit(".", 1)[-1].lower()
        media = IMAGE_TYPES.get(ext, "application/octet-stream")
        with self._lock:
            if len(self._images) >= 64:
                self._images.pop(next(iter(self._images)))
            self._images[url] = (now, body, media)
        return body, media
