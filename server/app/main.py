"""One container: the Flutter web build at `/` and the member API at `/api/v1`.

Run: `uvicorn --factory app.main:factory --host 0.0.0.0 --port 8080`.
"""

from __future__ import annotations

import json
import logging
from datetime import datetime
from pathlib import Path
from typing import Any, Callable
from zoneinfo import ZoneInfo

from fastapi import Depends, FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse, Response
from starlette.concurrency import run_in_threadpool

from .adapters.billing import Billing, StripeBilling
from .adapters.events import EventsSource, EventsUnavailable
from .adapters.feeds import AdminList, FeedStore, store_from_env
from .config import Settings
from .identity import (
    DenyAllVerifier,
    FakeVerifier,
    FirebaseVerifier,
    IapVerifier,
    RateLimiter,
    Identity,
    Verifier,
    identity_from_request,
)
from .members import ApiError, MemberService
from .static import FlutterStatic

log = logging.getLogger("mt.app")
MADRID = ZoneInfo("Europe/Madrid")
LINKS_FILE = Path(__file__).parent / "data" / "links.json"

# What the Flutter web build (CanvasKit served from this origin, see the
# Dockerfile's --no-web-resources-cdn) needs, and nothing else:
# - script 'wasm-unsafe-eval': CanvasKit compiles its WebAssembly.
# - style 'unsafe-inline': Flutter writes inline styles on its host elements.
# - img/worker blob: and data:: decoded images and the engine's workers.
# - fonts.gstatic.com: the engine's fallback fonts (Roboto, Noto for glyphs
#   the bundled Ubuntu font lacks); fetched with fetch(), so also connect-src.
# - accounts.google.com/gsi/client: the google_sign_in web plugin still loads
#   it in the IAP build; drop it once the app stops registering that plugin.
# Event photos come through /api/v1/events/<id>/image, so img-src stays 'self'.
CSP = "; ".join(
    [
        "default-src 'self'",
        "script-src 'self' 'wasm-unsafe-eval' https://accounts.google.com/gsi/client",
        "style-src 'self' 'unsafe-inline'",
        "img-src 'self' data: blob:",
        "font-src 'self' data: https://fonts.gstatic.com",
        "connect-src 'self' https://fonts.gstatic.com",
        "worker-src 'self' blob:",
        "manifest-src 'self'",
        "object-src 'none'",
        "base-uri 'self'",
        "form-action 'self'",
        "frame-ancestors 'none'",
    ]
)

SECURITY_HEADERS = {
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "strict-origin-when-cross-origin",
    "X-Frame-Options": "DENY",
    "Content-Security-Policy": CSP,
    "Strict-Transport-Security": "max-age=31536000",
}

# Loggers that would write request URLs: the Stripe SDK and httpx log every
# call at INFO/DEBUG, and Stripe URLs carry the member's email
# (`/v1/customers?email=`) and customer ids. Warnings and errors only.
QUIET_LOGGERS = ("httpx", "httpcore", "stripe", "hpack", "urllib3")


def quiet_third_party_loggers() -> None:
    for name in QUIET_LOGGERS:
        logging.getLogger(name).setLevel(logging.WARNING)


def request_lang(request: Request) -> str:
    """`?lang=` first, then the first Accept-Language tag; Spanish otherwise."""
    raw = request.query_params.get("lang") or request.headers.get("accept-language") or ""
    first = raw.split(",", 1)[0].split(";", 1)[0].strip().lower()
    return "en" if first.startswith("en") else "es"


async def json_body(request: Request) -> dict[str, Any]:
    """The optional JSON body, read only AFTER the caller is identified, so an
    anonymous caller gets 401 before any parsing. Bad JSON is 400."""
    raw = await request.body()
    if not raw.strip():
        return {}
    try:
        body = json.loads(raw)
    except ValueError:
        raise ApiError(400, "bad_request") from None
    return body if isinstance(body, dict) else {}


def _verifier(settings: Settings) -> Verifier:
    if settings.auth_mode == "firebase":
        if settings.firebase_project_id:
            return FirebaseVerifier(settings.firebase_project_id)
        log.error("FIREBASE_PROJECT_ID is not set: every personal endpoint answers 401")
        return DenyAllVerifier()
    if settings.insecure_fake_iap:
        log.warning("MT_INSECURE_FAKE_IAP is on: local smoke tests only")
        return FakeVerifier()
    if settings.iap_audience:
        return IapVerifier(settings.iap_audience)
    log.error("IAP_AUDIENCE is not set: every personal endpoint answers 401")
    return DenyAllVerifier()


def create_app(
    settings: Settings | None = None,
    *,
    verifier: Verifier | None = None,
    feeds: FeedStore | None = None,
    billing: Billing | None = None,
    admins: AdminList | None = None,
    events: EventsSource | None = None,
    today: Callable[[], datetime] | None = None,
    rate_limiter: RateLimiter | None = None,
) -> FastAPI:
    import os

    settings = settings or Settings.from_env()
    settings.check()
    quiet_third_party_loggers()
    app = FastAPI(title="Multitec app", docs_url=None, redoc_url=None, openapi_url=None)
    app.state.verifier = verifier or _verifier(settings)
    app.state.auth_mode = settings.auth_mode
    api_only = settings.auth_mode == "firebase"
    # Per-uid limits on the public api host only; IAP already fronts the web.
    app.state.rate_limiter = (rate_limiter or RateLimiter()) if api_only else None
    if billing is None and settings.stripe_secret_key:
        billing = StripeBilling(settings.stripe_secret_key)
    service = MemberService(
        feeds=feeds or store_from_env(os.environ.get("FEED_DIR", "")),
        billing=billing,
        admins=admins or AdminList(os.environ.get("ADMINS_FILE", "")),
        features=settings.features,
        public_base_url=settings.public_base_url,
    )
    app.state.service = service
    events = events or EventsSource([settings.events_url, settings.events_fallback_url])
    now = today or (lambda: datetime.now(MADRID).replace(tzinfo=None))

    @app.middleware("http")
    async def headers(request: Request, call_next):
        response = await call_next(request)
        for k, v in SECURITY_HEADERS.items():
            response.headers.setdefault(k, v)
        path = request.scope.get("path", "")
        if path.startswith("/api/") or path == "/salud":
            # Personal answers are never cached; an endpoint that sets its own
            # policy (the public event photos) keeps it.
            response.headers.setdefault("Cache-Control", "no-store")
        return response

    @app.exception_handler(ApiError)
    async def api_error(_: Request, exc: ApiError):
        return JSONResponse({"code": exc.code}, status_code=exc.status)

    @app.exception_handler(RequestValidationError)
    async def bad_request(_: Request, exc: RequestValidationError):
        # No framework detail and no echo of the input.
        return JSONResponse({"code": "bad_request"}, status_code=400)

    @app.exception_handler(HTTPException)
    async def http_error(_: Request, exc: HTTPException):
        detail = exc.detail if isinstance(exc.detail, dict) else {"code": str(exc.detail)}
        return JSONResponse(detail, status_code=exc.status_code)

    @app.get("/salud")
    async def salud() -> dict[str, Any]:
        # No external calls: the process is up and configured.
        return {"ok": True}

    async def call(fn, *args):
        return await run_in_threadpool(fn, *args)

    who = Depends(identity_from_request)
    api = "/api/v1"

    @app.get(f"{api}/me")
    async def me(i: Identity = who):
        return await call(service.me, i.email)

    @app.get(f"{api}/me/photo")
    async def my_photo(i: Identity = who):
        # No parameter is read: the photo is the verified caller's, only.
        found = await call(service.photos.fetch, i.email)
        if found is None:
            raise ApiError(404, "no_photo")
        body, media = found
        return Response(
            body,
            media_type=media,
            headers={"Cache-Control": "private, max-age=86400", "X-Content-Type-Options": "nosniff"},
        )

    @app.get(f"{api}/membership")
    async def membership(i: Identity = who):
        return await call(service.membership, i.email)

    @app.get(f"{api}/membership/application")
    async def application(i: Identity = who):
        return await call(service.application, i.email)

    @app.get(f"{api}/membership/cancel-info")
    async def cancel_info(i: Identity = who):
        return await call(service.cancel_info, i.email)

    @app.post(f"{api}/membership/cancel")
    async def cancel(request: Request, i: Identity = who):
        reason = (await json_body(request)).get("reason")
        return await call(service.cancel_membership, i.email, reason if isinstance(reason, str) else None)

    @app.post(f"{api}/membership/resume")
    async def resume(i: Identity = who):
        return await call(service.resume_membership, i.email)

    @app.post(f"{api}/membership/portal")
    async def portal(i: Identity = who):
        return await call(service.membership_portal, i.email)

    @app.post(f"{api}/membership/renew")
    async def renew(i: Identity = who):
        return await call(service.renew, i.email)

    @app.post(f"{api}/membership/join")
    async def join(i: Identity = who):
        return await call(service.join, i.email)

    @app.get(f"{api}/claude/seat")
    async def seat(i: Identity = who):
        return await call(service.seat, i.email)

    @app.post(f"{api}/claude/seat/subscribe")
    async def seat_subscribe(request: Request, i: Identity = who):
        tier = (await json_body(request)).get("tier")
        return await call(service.seat_subscribe, i.email, tier if isinstance(tier, str) else None)

    @app.post(f"{api}/claude/seat/portal")
    async def seat_portal(i: Identity = who):
        return await call(service.seat_portal, i.email)

    @app.post(f"{api}/claude/seat/cancel")
    async def seat_cancel(i: Identity = who):
        return await call(service.seat_cancel, i.email)

    @app.post(f"{api}/claude/seat/resume")
    async def seat_resume(i: Identity = who):
        return await call(service.seat_resume, i.email)

    @app.get(f"{api}/claude/seats")
    async def seats(i: Identity = who):
        return await call(service.seats, i.email)

    @app.post(f"{api}/claude/seats")
    async def seats_add(request: Request, i: Identity = who):
        tier = (await json_body(request)).get("tier")
        return await call(service.seats_add, i.email, tier if isinstance(tier, str) else None)

    @app.post(f"{api}/claude/seats/{{seat_id}}/cancel")
    async def seats_cancel(seat_id: str, i: Identity = who):
        return await call(service.seat_cancel_one, i.email, seat_id)

    @app.post(f"{api}/claude/seats/{{seat_id}}/resume")
    async def seats_resume(seat_id: str, i: Identity = who):
        return await call(service.seat_resume_one, i.email, seat_id)

    @app.post(f"{api}/claude/seats/{{seat_id}}/portal")
    async def seats_portal(seat_id: str, i: Identity = who):
        return await call(service.seat_portal_one, i.email, seat_id)

    @app.post(f"{api}/claude/waitlist")
    async def waitlist(i: Identity = who):
        raise ApiError(501, "not_available")

    async def _events() -> tuple[list[dict[str, Any]], int]:
        try:
            return await call(events.events)
        except EventsUnavailable:
            raise ApiError(503, "events_unavailable") from None

    @app.get(f"{api}/events")
    async def list_events(i: Identity = who):
        items, age = await _events()
        return {"events": items, "feed_age_seconds": age}

    def image_caller(request: Request) -> None:
        """The event photos are public pictures from multitecua.com, and a
        phone's image widget sends no Authorization header. On the api host
        they need no token, under ONE shared limit for every anonymous caller
        (it cannot be dodged by changing address); behind IAP nothing
        changes. Only images named in events.json are ever served."""
        if not api_only:
            identity_from_request(request)
            return
        if not app.state.image_limiter.allow("anonymous-images"):
            raise ApiError(429, "rate_limited")

    app.state.image_limiter = RateLimiter(rate_per_min=600, burst=200)

    @app.get(f"{api}/events/{{event_id}}/image")
    async def event_image(event_id: str, _: None = Depends(image_caller)):
        try:
            body, media = await call(events.image, event_id)
        except KeyError:
            raise ApiError(404, "not_found") from None
        except EventsUnavailable:
            raise ApiError(503, "events_unavailable") from None
        # Public photos from multitecua.com: the browser may keep them.
        return Response(body, media_type=media, headers={"Cache-Control": "private, max-age=3600"})

    @app.get(f"{api}/minecraft")
    async def minecraft(i: Identity = who):
        return await call(service.minecraft, i.email)

    @app.get(f"{api}/services/highlights")
    async def highlights(i: Identity = who):
        return await call(service.highlights)

    @app.get(f"{api}/services/apps")
    async def cloud_apps(i: Identity = who):
        # Autodespliegue has no per-member API yet: nothing to list.
        return {"apps": []}

    @app.get(f"{api}/links")
    async def links(request: Request, i: Identity = who):
        member = await call(service.member, i.email)
        role = service.role(member)
        en = request_lang(request) == "en"
        data = json.loads(LINKS_FILE.read_text(encoding="utf-8"))["links"]
        out = []
        for l in data:
            if l["category"] == "board" and role != "junta":
                continue
            out.append(
                {
                    "id": l["id"],
                    "title": (l.get("title_en") if en else None) or l["title"],
                    "url": l["url"],
                    "category": l["category"],
                    "description": (l.get("description_en") if en else None) or l["description"],
                }
            )
        return {"links": out}

    @app.get(f"{api}/announcements")
    async def announcements(i: Identity = who):
        return {"announcements": []}

    @app.get(f"{api}/notifications")
    async def notifications(request: Request, i: Identity = who):
        try:
            items, _ = await call(events.events)
        except EventsUnavailable:
            items = []
        lang = request_lang(request)
        return {"notifications": await call(service.notifications, i.email, items, now().date(), lang)}

    @app.get(f"{api}/junta/summary")
    async def junta_summary(i: Identity = who):
        return await call(service.junta_summary, i.email)

    @app.get(f"{api}/junta/approvals")
    async def junta_approvals(i: Identity = who):
        await call(service.require_junta, i.email)
        return {"approvals": []}

    @app.get(f"{api}/junta/services")
    async def junta_services(request: Request, i: Identity = who):
        return {"services": await call(service.junta_services, i.email, request_lang(request))}

    @app.post(f"{api}/junta/approvals/{{approval_id}}")
    async def junta_decide(approval_id: str, i: Identity = who):
        await call(service.require_junta, i.email)
        raise ApiError(501, "not_available")

    @app.api_route(f"{api}/{{rest:path}}", methods=["GET", "POST", "PUT", "DELETE"])
    async def api_not_found(rest: str):
        raise ApiError(404, "not_found")

    if api_only:
        # The phone host serves the API and /salud, never the web files.
        @app.api_route("/{rest:path}", methods=["GET", "HEAD", "POST", "PUT", "DELETE"])
        async def not_here(rest: str):
            raise ApiError(404, "not_found")
    else:
        app.mount("/", FlutterStatic(settings.static_dir), name="web")
    return app


def factory() -> FastAPI:
    """`uvicorn --factory app.main:factory` (the image's CMD)."""
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s %(message)s")
    quiet_third_party_loggers()  # again in create_app(); no URL may reach the log
    return create_app()
