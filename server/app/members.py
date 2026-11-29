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
from datetime import date, datetime, timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo
from typing import Any
from urllib.parse import quote

from .adapters.billing import (
    MEMBERSHIP_LIVE,
    SEAT_OCCUPYING,
    MAX_SEATS,
    Billing,
    BillingForbidden,
    BillingUnavailable,
    Customer,
    Subscription,
)
from .adapters.feeds import AdminList, Feed, FeedStore, FeedUnavailable
from .config import Features
from .photos import PhotoService
from . import seatlogic

log = logging.getLogger("mt.members")

PAYMENT_LINK = "https://buy.stripe.com/bJefZg4Hu6Zw1zc0nT8IU00"
RENEW_URL = re.compile(r"^https://n8n\.multitecua\.com/webhook/renovar\?t=[A-Za-z0-9_-]{16,64}$")
SEATS_PAGE = "https://claude.multitecua.com/"
SEATS_CHECKOUT = "https://claude.multitecua.com/?lang=es"
CHANGE_PHOTO_URL = "https://myaccount.google.com/personal-info"
SEAT_ID = re.compile(r"^sub_[A-Za-z0-9]{1,64}$")
REQUESTED_WINDOW = 24 * 3600
SEAT_USAGE = {"standard": "1.25", "premium": "6.25"}
MINECRAFT_PAGE = "https://minecraft.multitecua.com/"
CANCEL_REASONS = {"finished_studies", "not_using", "other"}
# Every date a member reads is a Madrid calendar date: Stripe stamps are cut
# here, not in UTC (a charge at 23:30 UTC is the next day in Madrid).
MADRID = ZoneInfo("Europe/Madrid")


class ApiError(Exception):
    def __init__(self, status: int, code: str) -> None:
        super().__init__(code)
        self.status = status
        self.code = code


def _iso(ts: int | None) -> str | None:
    if not ts:
        return None
    return datetime.fromtimestamp(ts, tz=MADRID).date().isoformat()


def madrid_today() -> date:
    return datetime.now(MADRID).date()


def _en(lang: str | None) -> bool:
    return lang == "en"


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
        photos: PhotoService | None = None,
    ) -> None:
        self.photos = photos or PhotoService(feeds)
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

    def known_account(self, email: str) -> bool:
        """A row in the member feeds or on the board list. When the feeds
        cannot be read this answers True: the caller is still only ever
        shown their own address's data."""
        try:
            if self.member(email).known:
                return True
        except ApiError:
            return True
        return self.admins.contains(email)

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
            "photo": self.photos.public(email),
            "change_photo_url": CHANGE_PHOTO_URL,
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
            "name": name,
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
        left = (paid - madrid_today()).days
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
            # True when the receipts could not be read: the app must not say
            # "no payments" then (the key may lack Invoices: read).
            "invoices_unavailable": True,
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
            except BillingForbidden:
                log.error("stripe key cannot read invoices: receipts hidden")
                rows = None
            except BillingUnavailable:
                rows = None
            out["invoices_unavailable"] = rows is None
            out["invoices"] = [
                {
                    "id": r.id,
                    "issued_at": _iso(r.created),
                    "amount_cents": r.amount_cents,
                    "currency": r.currency.upper(),
                    "paid": r.paid,
                    "pdf_url": r.pdf_url if (r.pdf_url or "").startswith("https://") else None,
                }
                for r in rows or []
            ]
        else:
            out["invoices_unavailable"] = False  # no subscription, nothing to list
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

    def _write_cape(
        self,
        email: str,
        sub: Subscription,
        customers: list[Customer],
        value: bool,
        seat_owner: str | None = None,
    ) -> Subscription | dict[str, Any]:
        """Second ownership check on a fresh copy, then the write.

        When Stripe refuses the write for lack of permission (a restricted key
        that only reads subscriptions), the member is sent to Stripe's own
        billing portal for THIS subscription instead: the cancel flow for a
        cancel, the plain portal for a resume. The answer is then
        `{"action": "redirect", "url": ...}`.
        """
        billing = self._billing()
        try:
            fresh = billing.get_subscription(sub.id)
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        if fresh.customer not in {c.id for c in customers}:
            log.error("ownership check failed on write")
            raise ApiError(403, "not_owner")
        if seat_owner is not None and not self._seat_mine(fresh, seat_owner):
            log.error("seat owner check failed on write")
            raise ApiError(404, "no_seat")
        if fresh.cancel_at_period_end == value:
            return fresh  # idempotent
        try:
            return billing.set_cancel_at_period_end(fresh.id, value)
        except BillingForbidden:
            log.warning("stripe key cannot write subscriptions: portal fallback")
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        # `fresh` passed the ownership check above: its customer is the caller's.
        try:
            url = billing.portal_url(
                fresh.customer,
                f"{self.public_base_url}/planes",
                cancel_subscription=fresh.id if value else None,
            )
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        return {"action": "redirect", "url": url}

    def cancel_membership(self, email: str, reason: str | None) -> dict[str, Any]:
        self._require("cancel")
        member = self.member(email)
        if not member.known:
            raise ApiError(404, "not_member")
        customers, sub = self._membership_sub(member)
        if sub is None or sub.status not in MEMBERSHIP_LIVE:
            raise ApiError(404, "no_subscription")
        done = self._write_cape(email, sub, customers, True)
        if isinstance(done, dict):
            return done
        if reason in CANCEL_REASONS:
            log.info("membership cancel reason=%s", reason)  # no member id
        return {"action": "done", "ends_on": _iso(done.paid_until), "cancel_at_period_end": True}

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
        if isinstance(done, dict):
            return done
        return {"action": "done", "next_charge": _iso(done.paid_until), "cancel_at_period_end": False}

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

    @staticmethod
    def _seat_mine(s: Subscription, email: str) -> bool:
        """`metadata.member_email`, when present, must be the caller's."""
        return s.metadata.get("member_email", email).strip().lower() == email.strip().lower()

    def _seat_subs(self, email: str) -> tuple[list[Customer], list[Subscription]]:
        """EVERY seat subscription of the caller's own customers (newest first)."""
        customers = self._owned_customers(email, None)
        subs = [
            s
            for s in self._subs(customers)
            if s.seat_tier and s.status in SEAT_OCCUPYING and self._seat_mine(s, email)
        ]
        subs.sort(key=lambda s: s.created, reverse=True)
        return customers, subs

    def _seat_sub(self, email: str) -> tuple[list[Customer], Subscription | None]:
        customers, subs = self._seat_subs(email)
        return customers, (subs[0] if subs else None)

    def seats_in_use(self) -> tuple[int, str]:
        """THE count of seats in use, for members and the board alike.

        Definition (claude-seats `seats.py`): Stripe subscriptions on either
        seat price whose status still holds the seat (active, trialing,
        past_due, unpaid). A past_due seat keeps its place until Stripe gives
        up, so it counts. Fallback when Stripe cannot be read: the hourly
        claude-seats feed. Returns (count, "stripe" | "feed").
        """
        billing = self.billing
        if billing is not None:
            try:
                return billing.seats_taken(), "stripe"
            except BillingUnavailable:
                pass
        try:
            feed = self.feeds.get("claude-seats").payload
            raw = feed.get("usuarios") if feed.get("usuarios") is not None else feed.get("members")
            return int(raw), "feed"
        except (FeedUnavailable, TypeError, ValueError):
            raise ApiError(503, "billing_unavailable") from None

    def _capacity(self) -> dict[str, int]:
        taken, _ = self.seats_in_use()
        return {"free": max(0, MAX_SEATS - taken), "total": MAX_SEATS}

    def _tiers(self, free: int) -> dict[str, dict[str, Any]]:
        prices: dict[str, Any] = {}
        if self.billing is not None:
            try:
                prices = self.billing.seat_prices()
            except BillingUnavailable:
                prices = {}
        out = {}
        for tier in ("standard", "premium"):
            p = prices.get(tier)
            out[tier] = {
                "price_cents": p[0] if p else None,
                "currency": p[1].upper() if p else None,
                "available": bool(p) and free > 0,
            }
        return out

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
        tiers = self._tiers(capacity["free"])
        out["tiers"] = tiers
        out["prices"] = {t: v["price_cents"] for t, v in tiers.items()}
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

    # ---- Claude seats (several per member) ---------------------------------

    def _mirrors(self) -> tuple[dict[str, dict | None], Feed | None]:
        """Per workspace uuid, what the house publishes in `claude-workspaces`.

        Main needs no mirror (its day is the constant 28): `{}` when absent.
        Any other workspace without an entry (or with no feed at all) is None,
        which claude-seats' `choose_workspace` treats as not for sale.
        """
        try:
            feed: Feed | None = self.feeds.get("claude-workspaces")
        except FeedUnavailable:
            feed = None
        rows: dict[str, dict] = {}
        raw = (feed.payload.get("workspaces") if feed else None) or []
        for row in raw if isinstance(raw, list) else []:
            if isinstance(row, dict) and isinstance(row.get("uuid"), str):
                rows[row["uuid"].strip().lower()] = row
        main = seatlogic.main_org()["uuid"]
        out: dict[str, dict | None] = {}
        for org in seatlogic.REGISTRY:
            out[org["uuid"]] = rows.get(org["uuid"], {} if org["uuid"] == main else None)
        return out, feed

    def _ws(self, org: dict, mirrors: dict[str, dict | None]) -> dict[str, Any]:
        return {
            "key": org["key"],
            "name": org["name"],
            "charge_day": seatlogic.charge_day(org["uuid"], mirrors.get(org["uuid"])),
        }

    def _seat_state(self, sub: Subscription) -> str:
        if sub.status in ("past_due", "unpaid"):
            return "past_due"
        if sub.cancel_at_period_end:
            return "cancelling"
        # `requested`: claude-seats' own request state is in its Firestore, which
        # this server cannot read. Rule: paid and active, created under 24 h ago,
        # and nothing in the metadata says the account is ready (`seat_assigned`).
        if (
            sub.status in ("active", "trialing")
            and sub.created
            and time.time() - sub.created < REQUESTED_WINDOW
            and not sub.metadata.get("seat_assigned")
        ):
            return "requested"
        return "active"

    def _seat_row(self, sub: Subscription, mirrors: dict[str, dict | None]) -> dict[str, Any]:
        org = seatlogic.org_for_seat(sub.metadata.get("org_uuid"))
        state = self._seat_state(sub)
        cape = sub.cancel_at_period_end
        end = sub.paid_until if not cape else sub.current_period_end
        failed_at: str | None = None
        due: int | None = None
        if state == "past_due":
            inv = None
            try:
                inv = self._billing().open_invoice(sub.customer, sub.id)
            except BillingUnavailable:  # includes Forbidden: dates degrade, no 5xx
                inv = None
            failed_at = _iso(inv.created) if inv else _iso(sub.current_period_start)
            due = inv.amount_due_cents if inv else None
        return {
            "id": sub.id,
            "tier": seatlogic.tier_for_refs(set(sub.prices), set(sub.products), sub.metadata),
            "state": state,
            "workspace": self._ws(org, mirrors),
            "price_cents": sub.unit_amount,
            "currency": sub.currency.upper(),
            "next_charge": (
                {"date": _iso(end), "amount_cents": sub.unit_amount}
                if not cape and end
                else None
            ),
            # ADR 0037: the account goes the day before the charge.
            "access_until": _iso(sub.current_period_end - 86400) if cape and sub.current_period_end else None,
            "payment_failed_at": failed_at,
            "amount_due_cents": due,
            "grace_until": None,
            "card": {"brand": sub.card[0], "last4": sub.card[1]} if sub.card else None,
            "can_cancel": not cape,
            "can_resume": cape,
            "_order": (org["order"], sub.id),
        }

    def seats(self, email: str) -> dict[str, Any]:
        member = self.member(email)
        _, subs = self._seat_subs(email)
        mirrors, ws_feed = self._mirrors()
        rows = [self._seat_row(s, mirrors) for s in subs]
        rows.sort(key=lambda r: r["_order"])
        for r in rows:
            del r["_order"]
        capacity = self._capacity()
        tiers = self._tiers(capacity["free"])
        out_tiers: dict[str, Any] = {}
        for tier in ("standard", "premium"):
            t = tiers[tier]
            out_tiers[tier] = {
                "price_cents": t["price_cents"],
                "usage": SEAT_USAGE[tier],
                **({"list_price_cents": seatlogic.LIST_PRICE_CENTS} if tier == "premium" else {}),
                "available": t["available"],
            }

        # Where a new account would go: claude-seats `pick_workspace` (multi on).
        occupied = {seatlogic.org_for_seat(s.metadata.get("org_uuid"))["uuid"] for s in subs}
        target, why = seatlogic.choose_workspace(email, occupied, mirrors, multi=True)
        next_ws = self._ws(target, mirrors) if target else None
        first_charge = None
        if target:
            day = seatlogic.charge_day(target["uuid"], mirrors.get(target["uuid"]))
            today = madrid_today()
            first_charge = {}
            for tier in ("standard", "premium"):
                cents = out_tiers[tier]["price_cents"]
                if cents is None or day is None:
                    first_charge[tier] = None
                    continue
                plan = seatlogic.first_charge_plan(Decimal(cents) / 100, today, day)
                first_charge[tier] = {
                    "amount_cents": int(plan["amount"] * 100),
                    "days": plan["days"],
                    "anchor": plan["anchor"].isoformat(),
                    "free_start": plan["free_start"],
                }

        blocked: str | None = None
        if not member.known:
            blocked = "not_member"
        elif target is None:
            blocked = "no_workspace" if why == seatlogic.NO_WORKSPACE else "all_workspaces_taken"
        elif capacity["free"] <= 0:
            blocked = "programme_full"
        frees_on = None
        if blocked == "all_workspaces_taken":
            dates = [r["access_until"] for r in rows if r["access_until"]]
            frees_on = min(dates) if dates else None

        charging = [r for r in rows if r["can_cancel"] and r["next_charge"]]
        upcoming = [
            {"seat_id": r["id"], "date": r["payment_failed_at"],
             "amount_cents": r["amount_due_cents"] if r["amount_due_cents"] is not None else r["price_cents"],
             "due": True}
            for r in rows
            if r["state"] == "past_due" and r["payment_failed_at"]
        ]
        upcoming.sort(key=lambda u: (u["date"], u["seat_id"]))
        later = [
            {"seat_id": r["id"], "date": r["next_charge"]["date"], "amount_cents": r["next_charge"]["amount_cents"]}
            for r in charging
        ]
        later.sort(key=lambda u: (u["date"], u["seat_id"]))
        ages = [a for a in (member.feed_age, ws_feed.age_seconds() if ws_feed else None) if a is not None]
        return {
            "seats": rows,
            "month_total_cents": sum(r["price_cents"] or 0 for r in rows if r["can_cancel"]),
            "upcoming": upcoming + later,
            "tiers": out_tiers,
            "can_add": blocked is None,
            "add_blocked": blocked,
            "add_frees_on": frees_on,
            "next_workspace": next_ws,
            "first_charge": first_charge,
            "capacity": capacity,
            "feed_age_seconds": max(ages) if ages else None,
        }

    def seats_add(self, email: str, tier: str | None) -> dict[str, Any]:
        self._require("seat_request")
        if tier not in ("standard", "premium"):
            raise ApiError(400, "bad_request")
        member = self.member(email)
        if not member.known:
            raise ApiError(403, "not_member")
        _, subs = self._seat_subs(email)
        mirrors, _ = self._mirrors()
        occupied = {seatlogic.org_for_seat(s.metadata.get("org_uuid"))["uuid"] for s in subs}
        target, why = seatlogic.choose_workspace(email, occupied, mirrors, multi=True)
        if target is None:
            raise ApiError(409, "no_workspace" if why == seatlogic.NO_WORKSPACE else "all_workspaces_taken")
        if self._capacity()["free"] <= 0:
            raise ApiError(409, "programme_full")
        # claude-seats owns the Checkout and picks the espacio with the same rule.
        # The chosen tier rides along (`&tier=`) so its page can preselect it.
        return {"checkout_url": f"{SEATS_CHECKOUT}&tier={tier}"}

    def _own_seat(self, email: str, seat_id: str) -> tuple[list[Customer], Subscription]:
        """The caller's own seat subscription with this id, re-read from Stripe.
        Malformed, unknown and someone else's are the same 404 (no enumeration)."""
        if not isinstance(seat_id, str) or not SEAT_ID.match(seat_id):
            raise ApiError(404, "no_seat")
        customers, subs = self._seat_subs(email)
        for s in subs:
            if s.id == seat_id:
                return customers, s
        raise ApiError(404, "no_seat")

    def seat_cancel_one(self, email: str, seat_id: str) -> dict[str, Any]:
        self._require("seat_cancel")
        customers, sub = self._own_seat(email, seat_id)
        done = self._write_cape(email, sub, customers, True, seat_owner=email)
        if isinstance(done, dict):
            return done
        return {
            "action": "done",
            "access_until": _iso(done.current_period_end - 86400) if done.current_period_end else None,
        }

    def seat_resume_one(self, email: str, seat_id: str) -> dict[str, Any]:
        self._require("seat_resume")
        customers, sub = self._own_seat(email, seat_id)
        if sub.cancel_at_period_end and sub.current_period_end and sub.current_period_end - 86400 < time.time():
            raise ApiError(409, "already_ended")
        done = self._write_cape(email, sub, customers, False, seat_owner=email)
        if isinstance(done, dict):
            return done
        return {"action": "done", "state": "active"}

    def seat_portal_one(self, email: str, seat_id: str) -> dict[str, Any]:
        self._require("seat_portal")
        _, sub = self._own_seat(email, seat_id)
        try:
            url = self._billing().portal_url(sub.customer, f"{self.public_base_url}/planes")
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        return {"url": url}

    def _seat_cape(self, email: str, value: bool) -> dict[str, Any]:
        customers, sub = self._seat_sub(email)
        if sub is None:
            raise ApiError(404, "no_seat")
        # The same owner re-check on the fresh copy as the per-seat routes.
        done = self._write_cape(email, sub, customers, value, seat_owner=email)
        if isinstance(done, dict):
            return done
        return {
            "action": "done",
            "ends_on": _iso(done.current_period_end - 86400) if value and done.current_period_end else None,
            "cancel_at_period_end": value,
        }

    def seat_portal(self, email: str) -> dict[str, Any]:
        """Billing portal for the customer that pays the caller's own seat
        (often not the membership's customer), so its card and receipts show."""
        self._require("seat_portal")
        _, sub = self._seat_sub(email)
        if sub is None:
            raise ApiError(404, "no_seat")
        try:
            url = self._billing().portal_url(sub.customer, f"{self.public_base_url}/planes")
        except BillingUnavailable:
            raise ApiError(503, "billing_unavailable") from None
        return {"url": url}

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
        # Same definition as the member view (150 - capacity.free).
        try:
            seats_used, seats_source = self.seats_in_use()
        except ApiError:
            seats_used, seats_source = None, None
        return {
            "members_count": int(members.get("socios") or 0),
            "pending_approvals": 0,
            "pending_known": False,
            "renewals_due": due,
            "seats_used": seats_used or 0,
            "seats_source": seats_source,
            "seats_total": MAX_SEATS,
            "feed_age_seconds": self._feed("members").age_seconds(),
        }

    def junta_services(self, email: str, lang: str | None = None) -> list[dict[str, Any]]:
        self.require_junta(email)
        en = _en(lang)
        out = []
        for feed, name, ok in (
            ("minecraft", "Minecraft", lambda p: bool(p.get("up"))),
            ("books", "Library" if en else "Biblioteca", lambda p: not p.get("error")),
            ("backups", "Backups" if en else "Copias de seguridad", lambda p: p.get("color") in ("teal", "yellow")),
        ):
            try:
                out.append({"name": name, "ok": ok(self.feeds.get(feed).payload)})
            except FeedUnavailable:
                out.append({"name": name, "ok": False})
        return out

    # ---- notifications ------------------------------------------------------

    def notifications(
        self, email: str, events: list[dict[str, Any]], today: date, lang: str | None = None
    ) -> list[dict[str, Any]]:
        en = _en(lang)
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
                        "title": (
                            f"Your fee ends in {left} {'day' if left == 1 else 'days'}"
                            if en
                            else f"Tu cuota vence en {left} {'día' if left == 1 else 'días'}"
                        ),
                        "detail": (
                            "Renew it from Plans to keep your access."
                            if en
                            else "Renuévala desde Planes para no perder el acceso."
                        ),
                        "at": datetime.combine(today, datetime.min.time()).isoformat(),
                        "unread": True,
                    }
                )
            elif left < 0:
                out.append(
                    {
                        "id": f"fee-expired-{paid.isoformat()}",
                        "kind": "payment",
                        "title": "Your fee has ended" if en else "Tu cuota ha vencido",
                        "detail": (
                            "You can become a member again from Plans."
                            if en
                            else "Puedes volver a ser socio desde Planes."
                        ),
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
