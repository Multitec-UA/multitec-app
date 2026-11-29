"""Pure rules of the Claude seats, ported from claude-seats (`app/`).

No I/O. Each function names the claude-seats function it follows; when one of
them changes there, change it here and in its test (`tests/test_seatlogic.py`
pins the known values and `scripts/check-seatlogic-against-claude-seats.py`
compares them with the real module).
"""

from __future__ import annotations

import hashlib
from calendar import monthrange
from datetime import date, datetime, timezone
from decimal import ROUND_HALF_UP, Decimal
from typing import Any

from .adapters.billing import SEAT_PRICES, SEAT_PRODUCTS

PREMIUM, STANDARD = "premium", "standard"
TIERS = (PREMIUM, STANDARD)

# claude-seats `workspaces.DEFAULT_ORGS` (runbook 4.1), by uuid, never by name.
REGISTRY: list[dict[str, Any]] = [
    {"key": "main", "uuid": "feeabb25-dc6e-4b58-9a65-42d04c6a53d8", "name": "MultitecUA", "order": 1},
    {"key": "second", "uuid": "448ec21c-2966-41d0-bbbe-a4d475fc472c", "name": "Multitecua-Teams", "order": 2},
]
MAIN_DAY = 28  # claude-seats `pricing.ANCHOR_DAY`
LIST_PRICE_CENTS = 9000  # claude-seats `pricing.LIST_PRICE_EUR` = 90
STRIPE_MIN_CHARGE = Decimal("0.50")  # claude-seats `pricing.STRIPE_MIN_CHARGE`
CENT = Decimal("0.01")

NO_WORKSPACE = "none_for_sale"
ALL_TAKEN = "all_taken"


# ---- tier (claude-seats main.py `tier_for_refs`, `workspaces.norm_tier`) -----

def norm_tier(tier: str | None) -> str:
    value = str(tier or "").strip().lower()
    return value if value in TIERS else PREMIUM


def tier_for_refs(prices: set[str], products: set[str], metadata: dict | None = None) -> str:
    """The price paid decides, then the product, then `metadata.seat_tier`,
    then Premium (the legacy default)."""
    by_price = {v: k for k, v in SEAT_PRICES.items()}
    by_product = {v: k for k, v in SEAT_PRODUCTS.items()}
    std_price = by_price.get(STANDARD)
    prem_price = by_price.get(PREMIUM)
    std_product = by_product.get(STANDARD)
    prem_product = by_product.get(PREMIUM)
    if std_price and std_price in prices:
        return STANDARD
    if prem_price and prem_price in prices:
        return PREMIUM
    if std_product and std_product in products:
        return STANDARD
    if prem_product and prem_product in products:
        return PREMIUM
    return norm_tier((metadata or {}).get("seat_tier"))


# ---- workspaces (claude-seats workspaces.py) ---------------------------------

def main_org(registry: list[dict] | None = None) -> dict:
    registry = registry or REGISTRY
    return next((r for r in registry if r["key"] == "main"), registry[0])


def resolve_org(org_uuid: str | None, registry: list[dict] | None = None) -> str:
    """`workspaces.resolve_org`: a missing uuid is the main workspace's."""
    value = str(org_uuid or "").strip().lower()
    return value or main_org(registry)["uuid"]


def org_for_seat(org_uuid: str | None, registry: list[dict] | None = None) -> dict:
    """The registry row of a subscription's `metadata.org_uuid`; missing or
    unknown means main (the app never shows a made-up espacio)."""
    registry = registry or REGISTRY
    value = resolve_org(org_uuid, registry)
    return next((r for r in registry if r["uuid"] == value), main_org(registry))


def email_hash(email: str) -> str:
    """`workspaces.email_hash`: sha256 of the lowercase address."""
    return hashlib.sha256((email or "").strip().lower().encode()).hexdigest()


def _when(value: Any) -> datetime | None:
    """`workspaces._when`: ISO string, datetime or unix number, else None."""
    if isinstance(value, datetime):
        return value if value.tzinfo else value.replace(tzinfo=timezone.utc)
    if isinstance(value, (int, float)) and not isinstance(value, bool) and value > 0:
        return datetime.fromtimestamp(value, timezone.utc)
    if isinstance(value, str) and value.strip():
        try:
            parsed = datetime.fromisoformat(value.strip().replace("Z", "+00:00"))
        except ValueError:
            return None
        return parsed if parsed.tzinfo else parsed.replace(tzinfo=timezone.utc)
    return None


def charge_day(org_uuid: str, mirror: dict | None, *, main_day: int = MAIN_DAY,
               registry: list[dict] | None = None) -> int | None:
    """`workspaces.charge_day`: main is the constant, any other workspace takes
    the day of its mirror's `next_charge_at`; none readable means None."""
    if resolve_org(org_uuid, registry) == main_org(registry)["uuid"]:
        return main_day
    when = _when((mirror or {}).get("next_charge_at"))
    return when.day if when else None


def members_of(mirror: dict | None) -> set[str]:
    raw = (mirror or {}).get("members_sha256") or []
    if isinstance(raw, str):
        raw = raw.replace(",", "\n").split()
    if not isinstance(raw, (list, tuple, set)):
        return set()
    return {str(x).strip().lower() for x in raw if str(x).strip()}


def holds(mirror: dict | None, email: str) -> bool:
    return email_hash(email) in members_of(mirror)


def choose_workspace(email: str, occupied: set[str], mirrors: dict[str, dict | None], *,
                     multi: bool = True, main_day: int = MAIN_DAY,
                     registry: list[dict] | None = None) -> tuple[dict | None, str]:
    """`workspaces.choose_workspace` (runbook 4.4): the first workspace, in
    `order`, where the member has no account. Returns `(org, "ok")` or
    `(None, ALL_TAKEN | NO_WORKSPACE)`."""
    registry = registry or REGISTRY
    candidates = registry if multi else [main_org(registry)]
    saw_free_but_unsellable = False
    for org in sorted(candidates, key=lambda r: r["order"]):
        if org["uuid"] in occupied:
            continue
        mirror = mirrors.get(org["uuid"])
        if multi:
            if mirror is None or charge_day(org["uuid"], mirror, main_day=main_day,
                                            registry=registry) is None:
                saw_free_but_unsellable = True
                continue
            if holds(mirror, email):
                continue
        return org, "ok"
    return None, NO_WORKSPACE if saw_free_but_unsellable else ALL_TAKEN


# ---- pricing (claude-seats pricing.py) ---------------------------------------

def next_anchor(today: date, anchor_day: int = MAIN_DAY) -> date:
    """`pricing.next_anchor`: the next billing date on or after tomorrow."""
    this_month = min(anchor_day, monthrange(today.year, today.month)[1])
    if today.day < this_month:
        return today.replace(day=this_month)
    year, month = (today.year + 1, 1) if today.month == 12 else (today.year, today.month + 1)
    return date(year, month, min(anchor_day, monthrange(year, month)[1]))


def previous_anchor(anchor: date, anchor_day: int = MAIN_DAY) -> date:
    year, month = (anchor.year - 1, 12) if anchor.month == 1 else (anchor.year, anchor.month - 1)
    return date(year, month, min(anchor_day, monthrange(year, month)[1]))


def proration_days(today: date, anchor_day: int = MAIN_DAY) -> int:
    return (next_anchor(today, anchor_day) - today).days


def period_days(today: date, anchor_day: int = MAIN_DAY) -> int:
    anchor = next_anchor(today, anchor_day)
    return (anchor - previous_anchor(anchor, anchor_day)).days


def prorated_amount(monthly_price: Decimal, today: date, anchor_day: int = MAIN_DAY) -> Decimal:
    days = proration_days(today, anchor_day)
    period = period_days(today, anchor_day)
    return (monthly_price * days / period).quantize(CENT, rounding=ROUND_HALF_UP)


def full_cycle(today: date, anchor_day: int = MAIN_DAY) -> bool:
    return proration_days(today, anchor_day) == period_days(today, anchor_day)


def free_start(monthly_price: Decimal, today: date, anchor_day: int = MAIN_DAY) -> bool:
    if full_cycle(today, anchor_day):
        return False
    return prorated_amount(monthly_price, today, anchor_day) < STRIPE_MIN_CHARGE


def first_charge_plan(monthly_price: Decimal, today: date, anchor_day: int = MAIN_DAY) -> dict:
    """`pricing.first_charge_plan`."""
    free = free_start(monthly_price, today, anchor_day)
    return {
        "amount": Decimal("0.00") if free else prorated_amount(monthly_price, today, anchor_day),
        "days": proration_days(today, anchor_day),
        "anchor": next_anchor(today, anchor_day),
        "full_cycle": full_cycle(today, anchor_day),
        "free_start": free,
    }
