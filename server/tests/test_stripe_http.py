"""The REAL StripeBilling client against a fake Stripe HTTP server: idempotency,
the permission fallback to the billing portal, and no personal data in logs."""

from __future__ import annotations

import logging

import pytest

from app.adapters.billing import StripeBilling

from .conftest import ANA, BOB, as_, make_client
from .fake_stripe import FakeStripe, _sub

SEAT_PRICE = "price_1UgO7PA0uAixpfy3tQ3OtjjK"


@pytest.fixture
def stripe_fake():
    fake = FakeStripe({"cus_ana": ANA, "cus_bob": BOB}).start()
    fake.add_sub(_sub("sub_ana", "cus_ana"))
    fake.add_sub(_sub("sub_bob", "cus_bob"))
    fake.add_sub(_sub("sub_ana_seat", "cus_ana", product="prod_VhniDfZvZPraAD", price=SEAT_PRICE, amount=1000, metadata={"member_email": ANA}))
    yield fake
    fake.stop()


@pytest.fixture
def real(web_dir, feeds, stripe_fake):
    billing = StripeBilling("rk_test_fake", timeout=3.0, api_base=stripe_fake.url)
    client = make_client(web_dir, billing, feeds)
    client.billing = billing
    return client


def test_cancel_resume_cancel_in_one_minute_really_cancels(real, stripe_fake):
    """Stripe replays a reused idempotency key: with a per-minute key the
    third call came back 'cancelled' and changed nothing."""
    h = as_("tok-ana")
    for path, want in (("cancel", True), ("resume", False), ("cancel", True), ("resume", False), ("cancel", True)):
        r = real.post(f"/api/v1/membership/{path}", headers=h)
        assert r.status_code == 200, r.text
        assert r.json()["action"] == "done"
        assert stripe_fake.subs["sub_ana"]["cancel_at_period_end"] is want, path
    assert len(stripe_fake.writes) == 5
    keys = list(stripe_fake.idem)
    assert len(keys) == len(set(keys)) == 5


def test_seat_cancel_resume_cancel_really_cancels(real, stripe_fake):
    h = as_("tok-ana")
    for path, want in (("cancel", True), ("resume", False), ("cancel", True)):
        assert real.post(f"/api/v1/claude/seat/{path}", headers=h).status_code == 200
        assert stripe_fake.subs["sub_ana_seat"]["cancel_at_period_end"] is want


def test_permission_refused_cancel_opens_portal_cancel_flow(real, stripe_fake):
    stripe_fake.forbid_writes = True
    r = real.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert r.status_code == 200
    body = r.json()
    assert body == {"action": "redirect", "url": "https://billing.stripe.com/p/session/test_cus_ana"}
    req = stripe_fake.portal_requests[-1]
    assert req["customer"] == "cus_ana"
    assert req["flow_data[type]"] == "subscription_cancel"
    assert req["flow_data[subscription_cancel][subscription]"] == "sub_ana"
    assert stripe_fake.subs["sub_ana"]["cancel_at_period_end"] is False


def test_permission_refused_resume_opens_plain_portal(real, stripe_fake):
    stripe_fake.subs["sub_ana"]["cancel_at_period_end"] = True
    stripe_fake.forbid_writes = True
    r = real.post("/api/v1/membership/resume", headers=as_("tok-ana"))
    assert r.status_code == 200 and r.json()["action"] == "redirect"
    req = stripe_fake.portal_requests[-1]
    assert req["customer"] == "cus_ana" and not any(k.startswith("flow_data") for k in req)


def test_permission_refused_seat_cancel_uses_the_seat_subscription(real, stripe_fake):
    stripe_fake.forbid_writes = True
    r = real.post("/api/v1/claude/seat/cancel", headers=as_("tok-ana"))
    assert r.json()["action"] == "redirect"
    assert stripe_fake.portal_requests[-1]["flow_data[subscription_cancel][subscription]"] == "sub_ana_seat"


def test_server_error_is_not_mistaken_for_permission(real, stripe_fake):
    stripe_fake.fail_writes_500 = True
    r = real.post("/api/v1/membership/cancel", headers=as_("tok-ana"))
    assert r.status_code == 503 and r.json() == {"code": "billing_unavailable"}
    assert stripe_fake.portal_requests == []


def test_invoice_permission_refused_is_flagged_not_empty(real, stripe_fake):
    stripe_fake.forbid_invoices = True
    r = real.get("/api/v1/membership", headers=as_("tok-ana")).json()
    assert r["invoices"] == [] and r["invoices_unavailable"] is True
    asked = stripe_fake.invoice_requests
    stripe_fake.forbid_invoices = False
    # The refusal is remembered (it cost a failing round trip on every call):
    # Stripe is not asked again until it expires.
    r = real.get("/api/v1/membership", headers=as_("tok-ana")).json()
    assert r["invoices_unavailable"] is True and stripe_fake.invoice_requests == asked
    real.billing._invoices_forbidden_until = 0.0
    r = real.get("/api/v1/membership", headers=as_("tok-ana")).json()
    assert r["invoices_unavailable"] is False and stripe_fake.invoice_requests == asked + 1


def test_seat_prices_come_from_stripe(real):
    r = real.get("/api/v1/claude/seat", headers=as_("tok-bob")).json()
    assert r["tiers"]["standard"] == {"price_cents": 1000, "currency": "EUR", "available": True}
    assert r["tiers"]["premium"]["price_cents"] == 4500
    assert r["prices"] == {"standard": 1000, "premium": 4500}


def test_no_email_or_stripe_id_in_logs(real, caplog):
    caplog.set_level(logging.DEBUG)
    h = as_("tok-ana")
    for path in ("/api/v1/me", "/api/v1/membership", "/api/v1/claude/seat", "/api/v1/membership/cancel-info"):
        assert real.get(path, headers=h).status_code == 200, path
    real.post("/api/v1/membership/cancel", headers=h, json={"reason": "not_using"})
    real.post("/api/v1/membership/portal", headers=h)
    text = "\n".join(f"{r.name} {r.getMessage()}" for r in caplog.records)
    assert caplog.records, "the calls above must have logged something to make this test meaningful"
    for needle in ("ana@", "ana%40", "%40multitecua", "cus_ana", "sub_ana", "/v1/customers", "/v1/subscriptions"):
        assert needle not in text, needle


def test_seats_through_the_real_client_past_due_invoice(real, stripe_fake):
    stripe_fake.subs["sub_ana_seat"]["status"] = "past_due"
    stripe_fake.subs["sub_ana_seat"]["default_payment_method"] = {"id": "pm_1", "card": {"brand": "visa", "last4": "4242"}}
    stripe_fake.open_invoices = [{"id": "in_1", "status": "open", "created": 1795780000, "amount_due": 1000}]
    r = real.get("/api/v1/claude/seats", headers=as_("tok-ana")).json()
    seat = r["seats"][0]
    assert seat["state"] == "past_due" and seat["amount_due_cents"] == 1000 and seat["payment_failed_at"] == "2026-11-27"
    assert seat["card"] == {"brand": "visa", "last4": "4242"}
    assert r["upcoming"][0]["due"] is True
    # A key that cannot read invoices degrades, it does not fail the page.
    stripe_fake.forbid_invoices = True
    seat = real.get("/api/v1/claude/seats", headers=as_("tok-ana")).json()["seats"][0]
    assert seat["state"] == "past_due" and seat["amount_due_cents"] is None
