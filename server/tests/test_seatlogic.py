"""Pins the claude-seats rules ported to app/seatlogic.py."""

from __future__ import annotations

from datetime import date
from decimal import Decimal

from app import seatlogic as sl
from app.adapters.billing import SEAT_PRICES, SEAT_PRODUCTS

MAIN, SECOND = (o["uuid"] for o in sl.REGISTRY)
PREM_PRICE = next(k for k, v in SEAT_PRICES.items() if v == "premium")
STD_PRICE = next(k for k, v in SEAT_PRICES.items() if v == "standard")
PREM_PROD = next(k for k, v in SEAT_PRODUCTS.items() if v == "premium")
STD_PROD = next(k for k, v in SEAT_PRODUCTS.items() if v == "standard")


def plan(price, today, day):
    p = sl.first_charge_plan(Decimal(price), today, day)
    return p["amount"], p["days"], p["anchor"], p["free_start"]


def test_first_charge_known_values_on_2026_11_29():
    today = date(2026, 11, 29)
    assert plan(45, today, 28) == (Decimal("43.50"), 29, date(2026, 12, 28), False)
    assert plan(10, today, 28) == (Decimal("9.67"), 29, date(2026, 12, 28), False)
    assert plan(45, today, 26) == (Decimal("40.50"), 27, date(2026, 12, 26), False)
    assert plan(10, today, 26) == (Decimal("9.00"), 27, date(2026, 12, 26), False)


def test_free_start_and_full_cycle():
    assert sl.free_start(Decimal(10), date(2026, 11, 27), 28)  # one day: 0,32 EUR
    assert not sl.free_start(Decimal(45), date(2026, 11, 27), 28)
    assert sl.full_cycle(date(2026, 11, 28), 28)
    assert sl.next_anchor(date(2026, 12, 29), 28) == date(2027, 1, 28)
    assert sl.next_anchor(date(2027, 2, 10), 31) == date(2027, 2, 28)


def test_tier_price_wins_then_product_then_metadata_then_premium():
    f = sl.tier_for_refs
    assert f({STD_PRICE}, {PREM_PROD}, {"seat_tier": "premium"}) == "standard"
    assert f({PREM_PRICE}, {STD_PROD}, {"seat_tier": "standard"}) == "premium"
    assert f(set(), {STD_PROD}, {"seat_tier": "premium"}) == "standard"
    assert f(set(), {PREM_PROD}, {}) == "premium"
    assert f(set(), set(), {"seat_tier": "standard"}) == "standard"
    assert f(set(), set(), {"seat_tier": "weird"}) == "premium"
    assert f(set(), set(), None) == "premium"


def test_charge_day():
    mirror = {"next_charge_at": "2026-12-26T07:16:40Z"}
    assert sl.charge_day(MAIN, None) == 28
    assert sl.charge_day(SECOND, mirror) == 26
    assert sl.charge_day(SECOND, None) is None
    assert sl.charge_day(SECOND, {"next_charge_at": "garbage"}) is None
    assert sl.charge_day(SECOND, {"next_charge_at": 1798269400}) is not None


def test_unknown_org_is_main():
    assert sl.org_for_seat(None)["key"] == "main"
    assert sl.org_for_seat("nope")["key"] == "main"
    assert sl.org_for_seat(SECOND.upper())["key"] == "second"


def mirrors(second_day=True, hashed=()):
    return {
        MAIN: {},
        SECOND: {"next_charge_at": "2026-12-26T07:16:40Z" if second_day else None,
                 "members_sha256": [sl.email_hash(e) for e in hashed]},
    }


def test_choose_workspace():
    f = sl.choose_workspace
    assert f("a@x.com", set(), mirrors())[0]["key"] == "main"
    assert f("a@x.com", {MAIN}, mirrors())[0]["key"] == "second"
    assert f("a@x.com", {MAIN, SECOND}, mirrors()) == (None, sl.ALL_TAKEN)
    assert f("a@x.com", {MAIN}, mirrors(second_day=False)) == (None, sl.NO_WORKSPACE)
    assert f("a@x.com", {MAIN}, {MAIN: {}, SECOND: None}) == (None, sl.NO_WORKSPACE)
    assert f("A@x.com", {MAIN}, mirrors(hashed=["a@x.com"])) == (None, sl.ALL_TAKEN)
    assert f("a@x.com", set(), mirrors(hashed=["a@x.com"]))[0]["key"] == "main"
