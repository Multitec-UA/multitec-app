"""Stripe, behind a small interface so tests use a fake.

One Stripe account sells several products (ADR 0059 in
quantumpc-management-agent): every read filters by product, prices are the
narrower check. Ids below are the ones the portal and claude-seats use.
"""

from __future__ import annotations

import logging
import threading
import time
import uuid
from dataclasses import dataclass, field
from typing import Any, Protocol

log = logging.getLogger("mt.billing")

MEMBERSHIP_PRODUCT = "prod_TL62rjjzyfFv4c"
SEAT_PRODUCTS = {
    "prod_VA6XwzBIPeZs36": "premium",
    "prod_VhniDfZvZPraAD": "standard",
}
SEAT_PRICES = {
    "price_1U9mKfA0uAixpfy33xG07VzP": "premium",
    "price_1UgO7PA0uAixpfy3tQ3OtjjK": "standard",
}
SEAT_OCCUPYING = ("active", "trialing", "past_due", "unpaid")
MEMBERSHIP_LIVE = ("active", "trialing", "past_due")
MAX_SEATS = 150


class BillingUnavailable(Exception):
    pass


class BillingForbidden(BillingUnavailable):
    """Stripe answered 403: the restricted key lacks the permission.

    Only `stripe.PermissionError` (HTTP 403) becomes this, so a network
    failure or a 5xx is never mistaken for a missing permission.
    """


@dataclass(frozen=True)
class Customer:
    id: str
    email: str = ""
    metadata_email: str = ""
    description: str = ""

    def belongs_to(self, email: str) -> bool:
        e = email.strip().lower()
        return e in {
            self.email.strip().lower(),
            self.metadata_email.strip().lower(),
            self.description.strip().lower(),
        }


@dataclass(frozen=True)
class Subscription:
    id: str
    customer: str
    status: str
    cancel_at_period_end: bool = False
    current_period_end: int | None = None
    current_period_start: int | None = None
    trial_end: int | None = None
    created: int = 0
    start_date: int | None = None
    products: tuple[str, ...] = ()
    prices: tuple[str, ...] = ()
    unit_amount: int | None = None
    currency: str = "eur"
    metadata: dict[str, str] = field(default_factory=dict)
    # (brand, last4) of the default card, only when Stripe sent it expanded.
    card: tuple[str, str] | None = None

    @property
    def is_membership(self) -> bool:
        return MEMBERSHIP_PRODUCT in self.products

    @property
    def seat_tier(self) -> str | None:
        """Price wins, then product (claude-seats `is_seat` order)."""
        for p in self.prices:
            if p in SEAT_PRICES:
                return SEAT_PRICES[p]
        for p in self.products:
            if p in SEAT_PRODUCTS:
                return SEAT_PRODUCTS[p]
        return None

    @property
    def paid_until(self) -> int | None:
        stamps = [s for s in (self.current_period_end,) if s]
        if self.status == "trialing" and self.trial_end:
            stamps.append(self.trial_end)
        return max(stamps) if stamps else None


@dataclass(frozen=True)
class InvoiceRow:
    id: str
    created: int
    amount_cents: int
    currency: str
    paid: bool
    pdf_url: str | None


@dataclass(frozen=True)
class OpenInvoice:
    """The latest open (unpaid) invoice of a subscription, read-only."""

    created: int
    amount_due_cents: int


class Billing(Protocol):
    def customers_for(self, email: str, hint: str | None = None) -> list[Customer]: ...
    def subscriptions(self, customer_id: str) -> list[Subscription]: ...
    def get_subscription(self, sub_id: str) -> Subscription: ...
    def set_cancel_at_period_end(self, sub_id: str, value: bool) -> Subscription: ...
    def portal_url(
        self, customer_id: str, return_url: str, cancel_subscription: str | None = None
    ) -> str: ...
    def invoices(self, customer_id: str, subscription_id: str) -> list[InvoiceRow]: ...
    def open_invoice(self, customer_id: str, subscription_id: str) -> OpenInvoice | None: ...
    def seats_taken(self) -> int: ...
    def seat_prices(self) -> dict[str, tuple[int, str] | None]: ...


def _sub_from_stripe(obj: Any) -> Subscription:
    items = (obj.get("items") or {}).get("data") or []
    products, prices, ends, starts = [], [], [], []
    unit_amount = None
    currency = obj.get("currency") or "eur"
    for it in items:
        price = it.get("price") or {}
        pid = price.get("id")
        prod = price.get("product")
        if isinstance(prod, dict):
            prod = prod.get("id")
        if pid:
            prices.append(pid)
        if prod:
            products.append(prod)
        if unit_amount is None and price.get("unit_amount") is not None:
            unit_amount = int(price["unit_amount"])
            currency = price.get("currency") or currency
        if it.get("current_period_end"):
            ends.append(int(it["current_period_end"]))
        if it.get("current_period_start"):
            starts.append(int(it["current_period_start"]))
    card = None
    dpm = obj.get("default_payment_method")
    if isinstance(dpm, dict) and isinstance(dpm.get("card"), dict):
        brand, last4 = dpm["card"].get("brand"), dpm["card"].get("last4")
        if isinstance(brand, str) and isinstance(last4, str) and brand and last4:
            card = (brand, last4)
    cpe = obj.get("current_period_end") or (max(ends) if ends else None)
    cps = obj.get("current_period_start") or (min(starts) if starts else None)
    return Subscription(
        id=obj["id"],
        customer=obj["customer"] if isinstance(obj["customer"], str) else obj["customer"]["id"],
        status=obj.get("status") or "",
        cancel_at_period_end=bool(obj.get("cancel_at_period_end")),
        current_period_end=int(cpe) if cpe else None,
        current_period_start=int(cps) if cps else None,
        trial_end=obj.get("trial_end"),
        created=int(obj.get("created") or 0),
        start_date=obj.get("start_date"),
        products=tuple(products),
        prices=tuple(prices),
        unit_amount=unit_amount,
        currency=currency,
        metadata=dict(obj.get("metadata") or {}),
        card=card,
    )


class StripeBilling:
    """Real Stripe. Every call has a timeout; errors become BillingUnavailable."""

    def __init__(self, secret_key: str, timeout: float = 8.0, api_base: str | None = None) -> None:
        import stripe

        self._client = stripe.StripeClient(
            secret_key,
            **({"base_addresses": {"api": api_base}} if api_base else {}),
            http_client=stripe.HTTPXClient(timeout=timeout, allow_sync_methods=True),
            max_network_retries=1,
        )
        self._seats_cache: tuple[float, int] | None = None
        self._prices_cache: tuple[float, dict[str, tuple[int, str] | None]] | None = None
        self._lock = threading.Lock()

    def _call(self, fn, *args, **kwargs):
        import stripe

        try:
            return fn(*args, **kwargs)
        except stripe.PermissionError as exc:
            # Type name only: Stripe's message names the key prefix and account.
            log.warning("stripe permission refused %s", type(exc).__name__)
            raise BillingForbidden(type(exc).__name__) from None
        except stripe.StripeError as exc:
            log.warning("stripe error %s", type(exc).__name__)
            raise BillingUnavailable(type(exc).__name__) from None
        except Exception as exc:  # noqa: BLE001 - a card error, never a 500
            log.error("stripe client failure %s", type(exc).__name__)
            raise BillingUnavailable(type(exc).__name__) from None

    def customers_for(self, email: str, hint: str | None = None) -> list[Customer]:
        e = email.strip().lower()
        found: dict[str, Customer] = {}

        def add(c: Any) -> None:
            if c.get("deleted"):
                return
            found[c["id"]] = Customer(
                id=c["id"],
                email=c.get("email") or "",
                metadata_email=(c.get("metadata") or {}).get("multitec_email", ""),
                description=c.get("description") or "",
            )

        listed = self._call(
            self._client.customers.list, params={"email": e, "limit": 10}
        )
        for c in listed.data:
            add(c)
        safe = e.replace("'", "").replace("\\", "")
        try:
            searched = self._call(
                self._client.customers.search,
                params={"query": f"metadata['multitec_email']:'{safe}'", "limit": 10},
            )
            for c in searched.data:
                add(c)
        except BillingUnavailable:
            pass  # search is best effort (eventual consistency)
        if hint and hint.startswith("cus_") and hint not in found:
            try:
                add(self._call(self._client.customers.retrieve, hint))
            except BillingUnavailable:
                pass
        return list(found.values())

    def subscriptions(self, customer_id: str) -> list[Subscription]:
        res = self._call(
            self._client.subscriptions.list,
            params={"customer": customer_id, "status": "all", "limit": 30},
        )
        return [_sub_from_stripe(s) for s in res.data]

    def get_subscription(self, sub_id: str) -> Subscription:
        return _sub_from_stripe(self._call(self._client.subscriptions.retrieve, sub_id))

    def set_cancel_at_period_end(self, sub_id: str, value: bool) -> Subscription:
        # A fresh key per request. Stripe replays the saved response for 24 h
        # when a key comes back with the same parameters, so a key built from
        # (sub, value, minute) turned cancel -> resume -> cancel inside one
        # minute into a replay that changed nothing. The SDK reuses this key
        # for its own network retry, which is the only replay we want.
        obj = self._call(
            self._client.subscriptions.update,
            sub_id,
            params={"cancel_at_period_end": value},
            options={"idempotency_key": f"mt-app-{sub_id}-cape-{int(value)}-{uuid.uuid4().hex}"},
        )
        done = _sub_from_stripe(obj)
        if done.cancel_at_period_end != value:
            log.error("stripe update returned the old state")
            raise BillingUnavailable("state_mismatch")
        return done

    def portal_url(
        self, customer_id: str, return_url: str, cancel_subscription: str | None = None
    ) -> str:
        """A billing portal session. With `cancel_subscription`, it opens
        straight on Stripe's cancel flow for that subscription."""
        params: dict[str, Any] = {
            "customer": customer_id,
            "return_url": return_url,
            "locale": "es",
        }
        if cancel_subscription:
            params["flow_data"] = {
                "type": "subscription_cancel",
                "subscription_cancel": {"subscription": cancel_subscription},
                "after_completion": {
                    "type": "redirect",
                    "redirect": {"return_url": return_url},
                },
            }

        def create() -> Any:
            return self._call(
                self._client.billing_portal.sessions.create,
                params=params,
                options={"idempotency_key": f"mt-app-portal-{uuid.uuid4().hex}"},
            )

        try:
            session = create()
        except BillingForbidden:
            raise
        except BillingUnavailable:
            if "flow_data" not in params:
                raise
            # The portal configuration may not allow the cancel flow; the
            # plain portal still lets the member cancel there.
            params.pop("flow_data")
            session = create()
        return session["url"]

    def invoices(self, customer_id: str, subscription_id: str) -> list[InvoiceRow]:
        res = self._call(
            self._client.invoices.list,
            params={"customer": customer_id, "subscription": subscription_id, "limit": 12},
        )
        out = []
        for inv in res.data:
            if inv.get("status") in ("draft", "void"):
                continue
            out.append(
                InvoiceRow(
                    id=inv["id"],
                    created=int(inv.get("created") or 0),
                    amount_cents=int(inv.get("amount_paid") or inv.get("amount_due") or 0),
                    currency=inv.get("currency") or "eur",
                    paid=inv.get("status") == "paid",
                    pdf_url=inv.get("invoice_pdf"),
                )
            )
        return out

    def open_invoice(self, customer_id: str, subscription_id: str) -> OpenInvoice | None:
        """Newest open invoice of the subscription (read only). `created` is the
        day the cycle's invoice was made and first tried. May raise
        BillingForbidden: the production key cannot read invoices today."""
        res = self._call(
            self._client.invoices.list,
            params={"customer": customer_id, "subscription": subscription_id,
                    "status": "open", "limit": 3},
        )
        rows = [i for i in res.data if i.get("status") == "open"]
        if not rows:
            return None
        inv = max(rows, key=lambda i: int(i.get("created") or 0))
        return OpenInvoice(int(inv.get("created") or 0), int(inv.get("amount_due") or 0))

    def seats_taken(self) -> int:
        """Same count as claude-seats (`seats.py`): per price, per occupying status."""
        with self._lock:
            if self._seats_cache and time.monotonic() - self._seats_cache[0] < 60:
                return self._seats_cache[1]
        total = 0
        for price in SEAT_PRICES:
            for status in SEAT_OCCUPYING:
                res = self._call(
                    self._client.subscriptions.list,
                    params={"price": price, "status": status, "limit": 100},
                )
                total += sum(1 for _ in res.auto_paging_iter())
        with self._lock:
            self._seats_cache = (time.monotonic(), total)
        return total

    def seat_prices(self) -> dict[str, tuple[int, str] | None]:
        """Monthly price per seat tier, from the prices claude-seats charges.

        Cached 10 minutes. A price that cannot be read is None, so the app
        never shows an amount the charging side did not give.
        """
        with self._lock:
            if self._prices_cache and time.monotonic() - self._prices_cache[0] < 600:
                return self._prices_cache[1]
        out: dict[str, tuple[int, str] | None] = {}
        for price_id, tier in SEAT_PRICES.items():
            try:
                p = self._call(self._client.prices.retrieve, price_id)
            except BillingUnavailable:
                out[tier] = None
                continue
            amount = p.get("unit_amount")
            ok = bool(p.get("active")) and amount is not None
            out[tier] = (int(amount), str(p.get("currency") or "eur")) if ok else None
        if all(v is not None for v in out.values()):
            with self._lock:
                self._prices_cache = (time.monotonic(), out)
        return out
