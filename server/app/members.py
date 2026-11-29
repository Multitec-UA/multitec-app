"""What the app shows, computed for ONE verified email.

Every function takes the verified email; nothing reads an email from the
request. Writes to Stripe check ownership twice: the subscription must belong
to a customer that is this member's, re-read from Stripe right before the
write.
"""

from __future__ import annotations

import logging
import re
import time
from dataclasses import dataclass
from datetime import date, datetime, timedelta, timezone
from typing import Any
from urllib.parse import quote

from .adapters.billing import (
    MEMBERSHIP_LIVE,
    SEAT_OCCUPYING,
    MAX_SEATS,
    Billing,
    BillingUnavailable,
    Customer,
    Subscription,
)
from .adapters.feeds import AdminList, Feed, FeedStore, FeedUnavailable
from .config import Features

log = logging.getLogger("mt.members")

PAYMENT_LINK = "https://buy.stripe.com/bJefZg4Hu6Zw1zc0nT8IU00"
RENEW_URL = re.compile(r"^https://n8n\.multitecua\.com/webhook/renovar\?t=[A-Za-z0-9_-]{16,64}$")
SEATS_PAGE = "https://claude.multitecua.com/"
MINECRAFT_PAGE = "https://minecraft.multitecua.com/"
CANCEL_REASONS = {"finished_studies", "not_using", "other"}


class ApiError(Exception):
    def __init__(self, status: int, code: str) -> None:
        super().__init__(code)
        self.status = status
        self.code = code


def _iso(ts: int | None) -> str | None:
    if not ts:
        return None
    return datetime.fromtimestamp(ts, tz=timezone.utc).date().isoformat()


def _book_date(raw: Any) -> date | None:
    """`DD/MM/YYYY` as the members book writes it."""
    if not isinstance(raw, str):
        return None
    m = re.fullmatch(r"\s*(\d{1,2})/(\d{1,2})/(\d{4})\s*", raw)
    if not m:
        return None
    try:
        return date(int(m.group(3)), int(m.group(2)), int(m.group(1)))
    except ValueError:
        return None


@dataclass
class Member:
    email: str
    membership: dict[str, Any] | None
    subscription: dict[str, Any] | None
    feed_age: int | None

    @property
    def known(self) -> bool:
        return self.membership is not None or self.subscription is not None

    @property
    def stripe_hint(self) -> str | None:
        hint = (self.subscription or {}).get("stripeCliente")
        return hint if isinstance(hint, str) and hint.startswith("cus_") else None

    @property
    def paid_until(self) -> date | None:
        dates = [
            d
            for d in (
                _book_date((self.membership or {}).get("cuotaHasta")),
                _book_date((self.subscription or {}).get("cuotaHasta")),
                _book_date((self.subscription or {}).get("stripeHasta")),
            )
            if d
        ]
        return max(dates) if dates else None


class MemberService:
    def __init__(
        self,
        feeds: FeedStore,
        billing: Billing | None,
        admins: AdminList,
        features: Features,
        public_base_url: str,
    ) -> None:
        self.feeds = feeds
        self.billing = billing
        self.admins = admins
        self.features = features
        self.public_base_url = public_base_url.rstrip("/")

    # ---- reads -------------------------------------------------------------

    def _feed(self, name: str) -> Feed:
        try:
            return self.feeds.get(name)
        except FeedUnavailable:
            raise ApiError(503, "feed_unavailable") from None

    def member(self, email: str) -> Member:
        m = self._feed("member-membership")
        try:
            s: Feed | None = self.feeds.get("member-subscription")
        except FeedUnavailable:
            s = None
        ages = [a for a in (m.age_seconds(), s.age_seconds() if s else None) if a is not None]
        return Member(
            email=email,
            membership=m.member_row(email),
            subscription=s.member_row(email) if s else None,
            feed_age=max(ages) if ages else None,
        )

    def role(self, member: Member) -> str:
        if not member.known:
            return "visitor"
        return "junta" if self.admins.contains(member.email) else "socio"

    def me(self, email: str) -> dict[str, Any]:
        member = self.member(email)
        role = self.role(member)
        base = {
            "role": role,
            "email_domain": email.split("@", 1)[1],
            "features": {**self.features.as_dict(), "renew_keeps_days": self.renew_keeps_days(member)},
            "feed_age_seconds": member.feed_age,
        }
        if role == "visitor":
            return {**base, "state": "visitor"}
        row = member.membership or {}
        name = str(row.get("nombre") or (member.subscription or {}).get("nombre") or "")
        number = str(row.get("numero") or "")
        paid = member.paid_until
        return {
            **base,
            "state": "member",
            "first_name": name.split()[0] if name.split() else "",
            "number": int(number) if number.isdigit() else None,
            "member_until": paid.isoformat() if paid else None,
            "account_active": bool(row.get("cuentaActiva", True)),
        }

    def renew_keeps_days(self, member: Member) -> bool:
        """The n8n renewal link starts the new year on the old expiry when
        more than two days are left (Stripe's 48 h trial minimum); an expired
        fee has nothing to keep. The plain Payment Link fallback keeps nothing.
        """
        link = (member.subscription or {}).get("renovarUrl")
        if not (isinstance(link, str) and RENEW_URL.match(link)):
            return False
        paid = member.paid_until
        if paid is None:
            return False
        left = (paid - datetime.now(timezone.utc).date()).days
        return left > 2 or left < 0

    def _billing(self) -> Billing:
        if self.billing is None:
            raise ApiError(503, "billing_unavailable")
        return self.billing

    def _owned_customers(self, email: str, hint: str | None) -> list[Customer]:
        billing = self._billing()
        try:
            customers = billing.customers_for(email, hint)
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        # The hint is the house join for THIS verified email (feed keyed by it).
        return [c for c in customers if c.belongs_to(email) or (hint and c.id == hint)]

    def _subs(self, customers: list[Customer]) -> list[Subscription]:
        out: list[Subscription] = []
        try:
            for c in customers:
                out.extend(self._billing().subscriptions(c.id))
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        owned = {c.id for c in customers}
        return [s for s in out if s.customer in owned]

    def _membership_sub(self, member: Member) -> tuple[list[Customer], Subscription | None]:
        customers = self._owned_customers(member.email, member.stripe_hint)
        subs = [s for s in self._subs(customers) if s.is_membership]
        live = [s for s in subs if s.status in MEMBERSHIP_LIVE]
        pool = live or subs
        pool.sort(key=lambda s: s.created, reverse=True)
        return customers, (pool[0] if pool else None)

    def membership(self, email: str) -> dict[str, Any]:
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        row = member.subscription or {}
        out: dict[str, Any] = {
            "feed_age_seconds": member.feed_age,
            "amount_cents": 1200,
            "currency": "EUR",
            "invoices": [],
            "manual": bool(row.get("pagoManual")),
            "can_prepay": False,
            "renew_keeps_days": self.renew_keeps_days(member),
        }
        try:
            customers, sub = self._membership_sub(member)
        except ApiError as err:
            if err.code != "billing_unavailable":
                raise
            # Degrade to the feed's copy of Stripe (up to 3 h old).
            auto = bool(row.get("stripeRenuevaSola"))
            hasta = _book_date(row.get("stripeHasta"))
            return {
                **out,
                "live": False,
                "has_subscription": bool(row.get("stripeActiva")),
                "cancel_at_period_end": not auto,
                "auto_renew": auto,
                "next_charge": hasta.isoformat() if auto and hasta else None,
                "payment_failed": row.get("stripeEstado") in ("past_due", "unpaid"),
            }
        live = sub is not None and sub.status in MEMBERSHIP_LIVE
        auto = live and not sub.cancel_at_period_end
        out.update(
            {
                "live": True,
                "has_subscription": live,
                "cancel_at_period_end": not auto,
                "auto_renew": auto,
                "next_charge": _iso(sub.paid_until) if auto and sub else None,
                "ends_on": _iso(sub.paid_until) if live and not auto and sub else None,
                "payment_failed": bool(sub and sub.status in ("past_due", "unpaid")),
                "started_at": _iso(sub.start_date or sub.created) if sub else None,
            }
        )
        if sub and sub.unit_amount is not None:
            out["amount_cents"] = sub.unit_amount
            out["currency"] = sub.currency.upper()
        if sub:
            try:
                rows = self._billing().invoices(sub.customer, sub.id)
            except BillingUnavailable:
                rows = []
            out["invoices"] = [
                {
                    "id": r.id,
                    "issued_at": _iso(r.created),
                    "amount_cents": r.amount_cents,
                    "currency": r.currency.upper(),
                    "paid": r.paid,
                    "pdf_url": r.pdf_url if (r.pdf_url or "").startswith("https://") else None,
                }
                for r in rows
            ]
        return out

    def application(self, email: str) -> dict[str, Any]:
        # No source holds the board's queue yet: a visitor has no application.
        member = self.member(email)
        return {"state": None, "feed_age_seconds": member.feed_age}

    def cancel_info(self, email: str) -> dict[str, Any]:
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        paid = member.paid_until
        seat = False
        try:
            seat = self.seat(email).get("status") not in (None, "none")
        except ApiError:
            pass
        return {
            "access_until": paid.isoformat() if paid else None,
            "kept": ["memberAccess", "workspaceAccount", "driveFiles", "events"],
            "lost": ["memberAccess", "workspaceAccount", "driveFiles", "events"],
            "unaffected": ["claudeSeat"] if seat else [],
        }

    # ---- membership writes ------------------------------------------------

    def _write_cape(self, email: str, sub: Subscription, customers: list[Customer], value: bool) -> Subscription:
        """Second ownership check on a fresh copy, then the write."""
        billing = self._billing()
        try:
            fresh = billing.get_subscription(sub.id)
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        if fresh.customer not in {c.id for c in customers}:
            log.error("ownership check failed on write")
            raise ApiError(403, "not_owner")
        if fresh.cancel_at_period_end == value:
            return fresh  # idempotent
        try:
            return billing.set_cancel_at_period_end(fresh.id, value)
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None

    def cancel_membership(self, email: str, reason: str | None) -> dict[str, Any]:
        self._require("cancel")
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        customers, sub = self._membership_sub(member)
        if sub is None or sub.status not in MEMBERSHIP_LIVE:
            raise ApiError(404, "no_subscription")
        done = self._write_cape(email, sub, customers, True)
        if reason in CANCEL_REASONS:
            log.info("membership cancel reason=%s", reason)  # no member id
        return {"ends_on": _iso(done.paid_until), "cancel_at_period_end": True}

    def resume_membership(self, email: str) -> dict[str, Any]:
        self._require("resume")
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        customers, sub = self._membership_sub(member)
        if sub is None or sub.status not in MEMBERSHIP_LIVE:
            raise ApiError(404, "no_subscription")
        if sub.paid_until and sub.paid_until < time.time():
            raise ApiError(409, "already_ended")
        done = self._write_cape(email, sub, customers, False)
        return {"next_charge": _iso(done.paid_until), "cancel_at_period_end": False}

    def membership_portal(self, email: str) -> dict[str, Any]:
        self._require("portal")
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        customers, sub = self._membership_sub(member)
        customer = sub.customer if sub else (customers[0].id if customers else None)
        if not customer:
            raise ApiError(404, "no_customer")
        try:
            url = self._billing().portal_url(customer, f"{self.public_base_url}/planes")
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        return {"url": url}

    def renew(self, email: str) -> dict[str, Any]:
        """The portal's renewal link (`renewTarget`), never a new Checkout."""
        self._require("renew")
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        try:
            _, sub = self._membership_sub(member)
        except ApiError as err:
            if err.code != "billing_unavailable":
                raise
            sub = None
            if (member.subscription or {}).get("stripeActiva"):
                raise
        if sub is not None and sub.status in MEMBERSHIP_LIVE:
            if sub.cancel_at_period_end:
                raise ApiError(409, "resume_instead")
            raise ApiError(409, "already_auto_renewing")
        link = (member.subscription or {}).get("renovarUrl")
        if isinstance(link, str) and RENEW_URL.match(link):
            return {"url": link}
        return {"url": f"{PAYMENT_LINK}?locale=es&prefilled_email={quote(email)}"}

    def join(self, email: str) -> dict[str, Any]:
        self._require("join")
        if self.member(email).known:
            raise ApiError(409, "already_member")
        return {"url": f"{PAYMENT_LINK}?locale=es"}

    # ---- Claude seat ------------------------------------------------------

    def _seat_sub(self, email: str) -> tuple[list[Customer], Subscription | None]:
        customers = self._owned_customers(email, None)
        subs = [
            s
            for s in self._subs(customers)
            if s.seat_tier
            and s.status in SEAT_OCCUPYING
            and s.metadata.get("member_email", email).strip().lower() == email
        ]
        subs.sort(key=lambda s: s.created, reverse=True)
        return customers, (subs[0] if subs else None)

    def _capacity(self) -> dict[str, int]:
        try:
            taken = self._billing().seats_taken()
        except BillingUnavailable:
            taken = None
        if taken is None:
            # The shared claude-seats feed (hourly) as a fallback.
            try:
                feed = self.feeds.get("claude-seats").payload
                taken = int(feed.get("usuarios") or feed.get("members"))
            except (FeedUnavailable, TypeError, ValueError):
                raise ApiError(503, "billing_unavailable") from None
        return {"free": max(0, MAX_SEATS - taken), "total": MAX_SEATS}

    def seat(self, email: str) -> dict[str, Any]:
        _, sub = self._seat_sub(email)
        capacity = self._capacity()
        out: dict[str, Any] = {
            "status": "none",
            "capacity": capacity,
            "anchor_day": 28,
            "currency": "EUR",
            "grace_until": None,
        }
        if sub is None:
            if capacity["free"] <= 0:
                out["state"] = "full"
            return out
        status = (
            "past_due"
            if sub.status in ("past_due", "unpaid")
            else "cancelling"
            if sub.cancel_at_period_end
            else "active"
        )
        out.update(
            {
                "status": status,
                "tier": sub.seat_tier,
                "price_cents": sub.unit_amount,
                "currency": sub.currency.upper(),
                "next_charge": _iso(sub.current_period_end) if status != "cancelling" else None,
            }
        )
        if status == "cancelling" and sub.current_period_end:
            # ADR 0037: the seat goes the day before the charge.
            out["access_until"] = _iso(sub.current_period_end - 86400)
        return out

    def seat_subscribe(self, email: str, tier: str | None) -> dict[str, Any]:
        self._require("seat_request")
        member = self.member(email)
        if not member.known:
            raise ApiError(403, "not_member")
        _, sub = self._seat_sub(email)
        if sub is not None:
            raise ApiError(409, "already_has_seat")
        if self._capacity()["free"] <= 0:
            raise ApiError(409, "programme_full")
        # claude-seats owns the Checkout (anchor day 28, prorations, seat
        # metadata): the member picks the plan on its own page.
        return {"url": SEATS_PAGE}

    def _seat_cape(self, email: str, value: bool) -> dict[str, Any]:
        customers, sub = self._seat_sub(email)
        if sub is None:
            raise ApiError(404, "no_seat")
        done = self._write_cape(email, sub, customers, value)
        return {
            "ends_on": _iso(done.current_period_end - 86400) if value and done.current_period_end else None,
            "cancel_at_period_end": value,
        }

    def seat_cancel(self, email: str) -> dict[str, Any]:
        self._require("seat_cancel")
        return self._seat_cape(email, True)

    def seat_resume(self, email: str) -> dict[str, Any]:
        self._require("seat_resume")
        return self._seat_cape(email, False)

    def _require(self, feature: str) -> None:
        if not getattr(self.features, feature):
            raise ApiError(501, "not_available")

    # ---- services ---------------------------------------------------------

    def minecraft(self, email: str) -> dict[str, Any]:
        server = self._feed("minecraft")
        payload = server.payload
        mine = None
        try:
            mine = self.feeds.get("member-minecraft").member_row(email)
        except FeedUnavailable:
            pass
        labels = list((mine or {}).get("etiquetas") or [])
        count = int((mine or {}).get("direcciones") or len(labels))
        expires = (mine or {}).get("expiraEl")
        return {
            "online": bool(payload.get("up")),
            "players_online": int(payload.get("online") or 0),
            "players_max": int(payload.get("max") or 0),
            "version": str(payload.get("version") or ""),
            "access_until": expires if isinstance(expires, str) else None,
            "addresses": [
                {"id": f"addr-{i}", "label": str(labels[i]) if i < len(labels) else "", "masked_ip": "•••.•••.•••.•••"}
                for i in range(count)
            ],
            "max_ips": 10,
            "manage_url": MINECRAFT_PAGE,
            "feed_age_seconds": server.age_seconds(),
        }

    def highlights(self) -> dict[str, Any]:
        def num(feed: str, key: str) -> int | None:
            try:
                v = self.feeds.get(feed).payload.get(key)
                return int(v) if v is not None else None
            except (FeedUnavailable, TypeError, ValueError):
                return None

        return {
            "library_books": num("books", "total"),
            "discord_online": num("discord", "humanos"),
            "drive_new_docs": num("drive-latest", "recientes"),
        }

    # ---- junta ------------------------------------------------------------

    def require_junta(self, email: str) -> None:
        if not self.admins.contains(email):
            raise ApiError(403, "forbidden")

    def junta_summary(self, email: str) -> dict[str, Any]:
        self.require_junta(email)
        members = self._feed("members").payload
        rows = self._feed("member-membership").member_rows()
        due = 0
        for r in rows:
            left = r.get("diasRestantes")
            if isinstance(left, int) and 0 <= left <= 30:
                due += 1
        seats_used = None
        try:
            s = self.feeds.get("claude-seats").payload
            seats_used = int(s.get("usuarios") if s.get("usuarios") is not None else s.get("members"))
        except (FeedUnavailable, TypeError, ValueError):
            pass
        return {
            "members_count": int(members.get("socios") or 0),
            "pending_approvals": 0,
            "pending_known": False,
            "renewals_due": due,
            "seats_used": seats_used or 0,
            "seats_total": MAX_SEATS,
            "feed_age_seconds": self._feed("members").age_seconds(),
        }

    def junta_services(self, email: str) -> list[dict[str, Any]]:
        self.require_junta(email)
        out = []
        for feed, name, ok in (
            ("minecraft", "Minecraft", lambda p: bool(p.get("up"))),
            ("books", "Biblioteca", lambda p: not p.get("error")),
            ("backups", "Copias de seguridad", lambda p: p.get("color") in ("teal", "yellow")),
        ):
            try:
                out.append({"name": name, "ok": ok(self.feeds.get(feed).payload)})
            except FeedUnavailable:
                out.append({"name": name, "ok": False})
        return out

    # ---- notifications ------------------------------------------------------

    def notifications(self, email: str, events: list[dict[str, Any]], today: date) -> list[dict[str, Any]]:
        member = self.member(email)
        out: list[dict[str, Any]] = []
        paid = member.paid_until
        if member.known and paid:
            left = (paid - today).days
            auto = bool((member.subscription or {}).get("stripeRenuevaSola"))
            if 0 <= left <= 30 and not auto:
                out.append(
                    {
                        "id": f"fee-{paid.isoformat()}",
                        "kind": "charge",
                        "title": f"Tu cuota vence en {left} {'día' if left == 1 else 'días'}",
                        "detail": "Renuévala desde Planes para no perder el acceso.",
                        "at": datetime.combine(today, datetime.min.time()).isoformat(),
                        "unread": True,
                    }
                )
            elif left < 0:
                out.append(
                    {
                        "id": f"fee-expired-{paid.isoformat()}",
                        "kind": "payment",
                        "title": "Tu cuota ha vencido",
                        "detail": "Puedes volver a ser socio desde Planes.",
                        "at": datetime.combine(paid, datetime.min.time()).isoformat(),
                        "unread": True,
                    }
                )
        horizon = today + timedelta(days=7)
        for e in events:
            start = datetime.fromisoformat(e["starts_at"])
            if today <= start.date() <= horizon:
                out.append(
                    {
                        "id": f"ev-{e['id']}",
                        "kind": "event",
                        "title": e["title"],
                        "detail": e.get("location") or "",
                        "at": e["starts_at"],
                        "unread": False,
                    }
                )
        return out
