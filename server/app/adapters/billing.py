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
from urllib.parse import quote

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


STRIPE_API = "https://api.stripe.com"
# The API version stripe-python 11.4.1 pinned, so every answer keeps the shape
# `_sub_from_stripe` reads (period dates on the items).
STRIPE_VERSION = "2024-12-18.acacia"
# Retried once, like the SDK's `max_network_retries=1`: a lost connection, a
# timeout, 409 (lock), 429 and 5xx. Writes carry an idempotency key, so the
# retry of a POST is a replay, never a second write.
RETRY_STATUS = {409, 429, 500, 502, 503, 504}


def _form(data: dict[str, Any], prefix: str = "") -> list[tuple[str, str]]:
    """Stripe's form encoding: nested dicts as `a[b][c]`, booleans as
    `true`/`false`, None left out."""
    out: list[tuple[str, str]] = []
    for key, value in data.items():
        name = f"{prefix}[{key}]" if prefix else str(key)
        if value is None:
            continue
        if isinstance(value, dict):
            out.extend(_form(value, name))
        elif isinstance(value, bool):
            out.append((name, "true" if value else "false"))
        else:
            out.append((name, str(value)))
    return out


def _error_name(status: int, body: Any) -> str:
    """The stripe-python exception name for an HTTP error, for the log and
    the BillingUnavailable message. Never Stripe's message (it names the key
    prefix and the account)."""
    if status == 403:
        return "PermissionError"
    if status == 401:
        return "AuthenticationError"
    if status == 429:
        return "RateLimitError"
    err = body.get("error") if isinstance(body, dict) else None
    kind = err.get("type") if isinstance(err, dict) else None
    if kind == "idempotency_error":
        return "IdempotencyError"
    if kind == "card_error":
        return "CardError"
    if 400 <= status < 500:
        return "InvalidRequestError"
    return "APIError"


class StripeBilling:
    """Real Stripe over plain HTTPS (httpx). Every call has a timeout; every
    failure becomes BillingUnavailable, and HTTP 403 BillingForbidden.

    Not the stripe SDK on purpose: importing it took 2 s of CPU (18 MB of
    modules), the largest single part of a cold start, for ten endpoints.
    """

    def __init__(
        self,
        secret_key: str,
        timeout: float = 8.0,
        api_base: str | None = None,
        forbidden_ttl: float = 3600.0,
    ) -> None:
        self._key = secret_key
        self._base = (api_base or STRIPE_API).rstrip("/")
        self._timeout = timeout
        self._http: Any = None
        self._seats_cache: tuple[float, int] | None = None
        self._seats_refreshing = False
        self._prices_cache: tuple[float, dict[str, tuple[int, str] | None]] | None = None
        # When the key cannot read invoices (403), asking again on every
        # /membership cost a Stripe round trip that always failed (p50 1.2 s).
        # The refusal is remembered for `forbidden_ttl` seconds.
        self._forbidden_ttl = forbidden_ttl
        self._invoices_forbidden_until = 0.0
        self._lock = threading.Lock()

    def _client(self) -> Any:
        if self._http is None:
            import httpx

            with self._lock:
                if self._http is None:
                    self._http = httpx.Client(
                        timeout=self._timeout,
                        follow_redirects=False,
                        headers={
                            "Authorization": f"Bearer {self._key}",
                            "Stripe-Version": STRIPE_VERSION,
                            "User-Agent": "mt-app",
                        },
                    )
        return self._http

    def _request(
        self,
        method: str,
        path: str,
        params: dict[str, Any] | None = None,
        idempotency_key: str | None = None,
    ) -> dict[str, Any]:
        import httpx

        url = f"{self._base}{path}"
        pairs = _form(params or {})
        headers = {"Idempotency-Key": idempotency_key} if idempotency_key else {}
        name = "APIError"
        for attempt in (0, 1):
            try:
                if method == "GET":
                    resp = self._client().get(url, params=pairs, headers=headers)
                else:
                    resp = self._client().post(url, data=dict(pairs), headers=headers)
            except httpx.HTTPError:
                name = "APIConnectionError"
            else:
                try:
                    body = resp.json()
                except ValueError:
                    body = None
                if resp.status_code < 300 and isinstance(body, dict):
                    return body
                name = _error_name(resp.status_code, body) if resp.status_code >= 300 else "APIError"
                if resp.status_code == 403:
                    # Type name only: Stripe's message names the key prefix and account.
                    log.warning("stripe permission refused %s", name)
                    raise BillingForbidden(name)
                if resp.status_code not in RETRY_STATUS:
                    break
            if attempt == 0:
                time.sleep(0.25)
        log.warning("stripe error %s", name)
        raise BillingUnavailable(name)

    def _call(self, fn, *args, **kwargs):
        """Runs `fn`; anything unexpected is a card error, never a 500."""
        try:
            return fn(*args, **kwargs)
        except BillingUnavailable:
            raise
        except Exception as exc:  # noqa: BLE001
            log.error("stripe client failure %s", type(exc).__name__)
            raise BillingUnavailable(type(exc).__name__) from None

    def _get(self, path: str, params: dict[str, Any] | None = None) -> dict[str, Any]:
        return self._call(self._request, "GET", path, params)

    def _list_all(self, path: str, params: dict[str, Any], cap: int = 2000) -> list[dict[str, Any]]:
        """Every page of a list (the SDK's auto_paging_iter)."""
        out: list[dict[str, Any]] = []
        query = dict(params)
        while True:
            page = self._get(path, query)
            data = page.get("data") or []
            out.extend(data)
            if not page.get("has_more") or not data or len(out) >= cap:
                return out
            query["starting_after"] = data[-1]["id"]

    def customers_for(self, email: str, hint: str | None = None) -> list[Customer]:
        e = email.strip().lower()
        found: dict[str, Customer] = {}

        def add(c: Any) -> None:
            if not isinstance(c, dict) or c.get("deleted") or not c.get("id"):
                return
            found[c["id"]] = Customer(
                id=c["id"],
                email=c.get("email") or "",
                metadata_email=(c.get("metadata") or {}).get("multitec_email", ""),
                description=c.get("description") or "",
            )

        for c in self._get("/v1/customers", {"email": e, "limit": 10}).get("data") or []:
            add(c)
        safe = e.replace("'", "").replace("\\", "")
        try:
            searched = self._get(
                "/v1/customers/search",
                {"query": f"metadata['multitec_email']:'{safe}'", "limit": 10},
            )
            for c in searched.get("data") or []:
                add(c)
        except BillingUnavailable:
            pass  # search is best effort (eventual consistency)
        if hint and hint.startswith("cus_") and hint not in found:
            try:
                add(self._get(f"/v1/customers/{quote(hint, safe='')}"))
            except BillingUnavailable:
                pass
        return list(found.values())

    def subscriptions(self, customer_id: str) -> list[Subscription]:
        res = self._get(
            "/v1/subscriptions", {"customer": customer_id, "status": "all", "limit": 30}
        )
        return [_sub_from_stripe(s) for s in res.get("data") or []]

    def get_subscription(self, sub_id: str) -> Subscription:
        return _sub_from_stripe(self._get(f"/v1/subscriptions/{quote(sub_id, safe='')}"))

    def set_cancel_at_period_end(self, sub_id: str, value: bool) -> Subscription:
        # A fresh key per request. Stripe replays the saved response for 24 h
        # when a key comes back with the same parameters, so a key built from
        # (sub, value, minute) turned cancel -> resume -> cancel inside one
        # minute into a replay that changed nothing. The one network retry in
        # `_request` reuses this key, which is the only replay we want.
        obj = self._call(
            self._request,
            "POST",
            f"/v1/subscriptions/{quote(sub_id, safe='')}",
            {"cancel_at_period_end": value},
            idempotency_key=f"mt-app-{sub_id}-cape-{int(value)}-{uuid.uuid4().hex}",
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
                self._request,
                "POST",
                "/v1/billing_portal/sessions",
                params,
                idempotency_key=f"mt-app-portal-{uuid.uuid4().hex}",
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
        url = session.get("url")
        if not isinstance(url, str) or not url.startswith("https://"):
            raise BillingUnavailable("no_url")
        return url

    def _invoices(self, params: dict[str, Any]) -> list[dict[str, Any]]:
        """GET /v1/invoices, remembering a 403 for `forbidden_ttl` seconds."""
        with self._lock:
            if time.monotonic() < self._invoices_forbidden_until:
                raise BillingForbidden("PermissionError")
        try:
            return self._get("/v1/invoices", params).get("data") or []
        except BillingForbidden:
            with self._lock:
                self._invoices_forbidden_until = time.monotonic() + self._forbidden_ttl
            raise

    def invoices(self, customer_id: str, subscription_id: str) -> list[InvoiceRow]:
        rows = self._invoices({"customer": customer_id, "subscription": subscription_id, "limit": 12})
        out = []
        for inv in rows:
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
        data = self._invoices(
            {"customer": customer_id, "subscription": subscription_id, "status": "open", "limit": 3}
        )
        rows = [i for i in data if i.get("status") == "open"]
        if not rows:
            return None
        inv = max(rows, key=lambda i: int(i.get("created") or 0))
        return OpenInvoice(int(inv.get("created") or 0), int(inv.get("amount_due") or 0))

    def _count_seats(self) -> int:
        """Same count as claude-seats (`seats.py`): per price, per occupying
        status. The eight lists run side by side: one after another they took
        about 3 s on a cache miss."""
        from concurrent.futures import ThreadPoolExecutor

        jobs = [(price, status) for price in SEAT_PRICES for status in SEAT_OCCUPYING]
        with ThreadPoolExecutor(max_workers=len(jobs)) as pool:
            counts = list(
                pool.map(
                    lambda j: len(
                        self._list_all("/v1/subscriptions", {"price": j[0], "status": j[1], "limit": 100})
                    ),
                    jobs,
                )
            )
        total = sum(counts)
        with self._lock:
            self._seats_cache = (time.monotonic(), total)
        return total

    def _refresh_seats(self) -> None:
        try:
            self._count_seats()
        except BillingUnavailable:
            pass
        finally:
            with self._lock:
                self._seats_refreshing = False

    def seats_taken(self) -> int:
        """Seats in use. Fresh for 60 s; up to 10 min old, the cached count is
        answered at once while ONE background refresh runs (a seat is bought
        through claude-seats' Checkout, minutes apart). Older or missing: read
        now."""
        now = time.monotonic()
        with self._lock:
            cache = self._seats_cache
            age = now - cache[0] if cache else None
            if cache and age < 60:
                return cache[1]
            stale_ok = cache is not None and age < 600
            kick = stale_ok and not self._seats_refreshing
            if kick:
                self._seats_refreshing = True
        if stale_ok:
            if kick:
                threading.Thread(target=self._refresh_seats, name="seats-refresh", daemon=True).start()
            return cache[1]
        return self._count_seats()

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
                p = self._get(f"/v1/prices/{price_id}")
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
