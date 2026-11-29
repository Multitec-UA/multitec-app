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

from fastapi import Body, Depends, FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from starlette.concurrency import run_in_threadpool

from .adapters.billing import Billing, StripeBilling
from .adapters.events import EventsSource, EventsUnavailable
from .adapters.feeds import AdminList, FeedStore, store_from_env
from .config import Settings
from .identity import (
    DenyAllVerifier,
    FakeVerifier,
    IapVerifier,
    Identity,
    Verifier,
    identity_from_request,
)
from .members import ApiError, MemberService
from .static import FlutterStatic

log = logging.getLogger("mt.app")
MADRID = ZoneInfo("Europe/Madrid")
LINKS_FILE = Path(__file__).parent / "data" / "links.json"

SECURITY_HEADERS = {
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "strict-origin-when-cross-origin",
    "X-Frame-Options": "DENY",
    "Content-Security-Policy": "frame-ancestors 'none'",
    "Strict-Transport-Security": "max-age=31536000",
}


def _verifier(settings: Settings) -> Verifier:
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
) -> FastAPI:
    import os

    settings = settings or Settings.from_env()
    settings.check()
    app = FastAPI(title="Multitec app", docs_url=None, redoc_url=None, openapi_url=None)
    app.state.verifier = verifier or _verifier(settings)
    if billing is None and settings.stripe_secret_key:
        billing = StripeBilling(settings.stripe_secret_key)
    service = MemberService(
        feeds=feeds or store_from_env(os.environ.get("FEED_DIR", ""), settings.db_url),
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
        if request.url.path.startswith("/api/") or request.url.path == "/salud":
            response.headers["Cache-Control"] = "no-store"
        return response

    @app.exception_handler(ApiError)
    async def api_error(_: Request, exc: ApiError):
        return JSONResponse({"code": exc.code}, status_code=exc.status)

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
    async def cancel(i: Identity = who, body: dict[str, Any] | None = Body(default=None)):
        reason = (body or {}).get("reason")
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
    async def seat_subscribe(i: Identity = who, body: dict[str, Any] | None = Body(default=None)):
        tier = (body or {}).get("tier")
        return await call(service.seat_subscribe, i.email, tier if isinstance(tier, str) else None)

    @app.post(f"{api}/claude/seat/cancel")
    async def seat_cancel(i: Identity = who):
        return await call(service.seat_cancel, i.email)

    @app.post(f"{api}/claude/seat/resume")
    async def seat_resume(i: Identity = who):
        return await call(service.seat_resume, i.email)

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
    async def links(i: Identity = who):
        member = await call(service.member, i.email)
        role = service.role(member)
        data = json.loads(LINKS_FILE.read_text(encoding="utf-8"))["links"]
        return {"links": [l for l in data if l["category"] != "board" or role == "junta"]}

    @app.get(f"{api}/announcements")
    async def announcements(i: Identity = who):
        return {"announcements": []}

    @app.get(f"{api}/notifications")
    async def notifications(i: Identity = who):
        try:
            items, _ = await call(events.events)
        except EventsUnavailable:
            items = []
        return {"notifications": await call(service.notifications, i.email, items, now().date())}

    @app.get(f"{api}/junta/summary")
    async def junta_summary(i: Identity = who):
        return await call(service.junta_summary, i.email)

    @app.get(f"{api}/junta/approvals")
    async def junta_approvals(i: Identity = who):
        await call(service.require_junta, i.email)
        return {"approvals": []}

    @app.get(f"{api}/junta/services")
    async def junta_services(i: Identity = who):
        return {"services": await call(service.junta_services, i.email)}

    @app.post(f"{api}/junta/approvals/{{approval_id}}")
    async def junta_decide(approval_id: str, i: Identity = who):
        await call(service.require_junta, i.email)
        raise ApiError(501, "not_available")

    @app.api_route(f"{api}/{{rest:path}}", methods=["GET", "POST", "PUT", "DELETE"])
    async def api_not_found(rest: str):
        raise ApiError(404, "not_found")

    app.mount("/", FlutterStatic(settings.static_dir), name="web")
    return app


def factory() -> FastAPI:
    """`uvicorn --factory app.main:factory` (the image's CMD)."""
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s %(message)s")
    # The SDK logs every API error at INFO with a masked key and account id.
    logging.getLogger("stripe").setLevel(logging.ERROR)
    return create_app()
