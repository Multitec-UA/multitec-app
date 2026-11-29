"""Fakes for IAP, feeds and Stripe. Every email here is invented."""

from __future__ import annotations

import time
from dataclasses import replace
from datetime import datetime, timezone
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app.adapters.billing import (
    MEMBERSHIP_PRODUCT,
    BillingForbidden,
    BillingUnavailable,
    Customer,
    InvoiceRow,
    OpenInvoice,
    Subscription,
)
from app.adapters.events import EventsSource
from app.adapters.feeds import AdminList, Feed, FeedStore
from app.config import Features, Settings

ANA = "ana@multitecua.com"  # socio with a membership and a seat
BOB = "bob@multitecua.com"  # socio, another member
JUNTA = "jefa@multitecua.com"  # board
SA = "quantumpc-agent@sergio-conejero.iam.gserviceaccount.com"  # not a member

DAY = 86400
NOW = int(time.time())
STAMP = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


class TokenVerifier:
    """`tok-<name>` -> email. Anything else is rejected like a bad JWT."""

    tokens = {"tok-ana": ANA, "tok-bob": BOB, "tok-junta": JUNTA, "tok-sa": SA}

    def verify(self, assertion: str) -> str:
        if assertion not in self.tokens:
            raise ValueError("bad token")
        return self.tokens[assertion]


class DictSource:
    def __init__(self, feeds: dict[str, dict]) -> None:
        self.feeds = feeds

    def read(self, name: str):
        if name not in self.feeds:
            return None
        return Feed(name, self.feeds[name], datetime.now(timezone.utc))


def feeds_payload() -> dict[str, dict]:
    return {
        "member-membership": {
            "_meta": {"collectedAt": STAMP},
            ANA: {"numero": "123", "nombre": "Ana Pérez", "cuotaHasta": "01/06/2027", "cuentaActiva": True, "diasRestantes": 184},
            BOB: {"numero": "77", "nombre": "Bob", "cuotaHasta": "15/12/2026", "cuentaActiva": True, "diasRestantes": 16},
            JUNTA: {"numero": "1", "nombre": "Jefa", "cuotaHasta": "01/10/2027", "cuentaActiva": True, "diasRestantes": 300},
        },
        "member-subscription": {
            "_meta": {},
            ANA: {"nombre": "Ana Pérez", "stripeCliente": "cus_ana", "stripeActiva": True, "stripeRenuevaSola": True, "stripeHasta": "01/06/2027", "renovarUrl": "https://n8n.multitecua.com/webhook/renovar?t=abcdefghijklmnop1234"},
            BOB: {"nombre": "Bob", "stripeCliente": "cus_bob", "stripeActiva": True, "stripeRenuevaSola": False, "stripeHasta": "15/12/2026"},
        },
        "member-minecraft": {
            ANA: {"direcciones": 2, "etiquetas": ["Casa", "Piso"], "expiraEl": "2027-08-20"},
            BOB: {"direcciones": 1, "etiquetas": ["Bob-casa"], "expiraEl": "2027-01-01"},
        },
        "claude-workspaces": {
            "workspaces": [
                {"key": "main", "uuid": "feeabb25-dc6e-4b58-9a65-42d04c6a53d8", "name": "MultitecUA", "order": 1, "next_charge_at": "2026-12-28T07:00:00Z", "members_sha256": []},
                {"key": "second", "uuid": "448ec21c-2966-41d0-bbbe-a4d475fc472c", "name": "Multitecua-Teams", "order": 2, "next_charge_at": "2026-12-26T07:16:40Z", "members_sha256": []},
            ]
        },
        "member-photo": {
            ANA: {"url": "https://lh3.googleusercontent.com/a/ana-photo=s96-c", "v": "3f9a1c2b"},
            BOB: {"url": "https://lh3.googleusercontent.com/a/bob-photo=s96-c", "v": "bb00bb00"},
        },
        "minecraft": {"up": True, "online": 3, "max": 20, "version": "26.2"},
        "members": {"socios": 268},
        "claude-seats": {"usuarios": 127, "maximo": 150},
        "books": {"total": 1240},
        "discord": {"humanos": 5},
        "drive-latest": {"recientes": 2},
        "backups": {"color": "teal"},
    }


def sub(id, customer, product=MEMBERSHIP_PRODUCT, status="active", cape=False, end=NOW + 180 * DAY, price=None, amount=1200, metadata=None):
    return Subscription(
        id=id, customer=customer, status=status, cancel_at_period_end=cape,
        current_period_end=end, created=NOW - 100 * DAY, start_date=NOW - 100 * DAY,
        products=(product,), prices=((price,) if price else ()), unit_amount=amount,
        metadata=metadata or {},
    )


class FakeBilling:
    def __init__(self) -> None:
        self.customers = {
            "cus_ana": Customer("cus_ana", email=ANA),
            "cus_bob": Customer("cus_bob", email=BOB),
            # Same personal email typed by two people: Stripe's email list
            # returns it for Ana, but it is Bob's customer.
            "cus_bob2": Customer("cus_bob2", email=BOB, metadata_email=BOB),
        }
        self.by_email = {ANA: ["cus_ana", "cus_bob2"], BOB: ["cus_bob", "cus_bob2"]}
        self.subs = {
            "sub_ana": sub("sub_ana", "cus_ana"),
            "sub_bob": sub("sub_bob", "cus_bob", cape=True, end=NOW + 16 * DAY),
            "sub_bob2": sub("sub_bob2", "cus_bob2"),
            "sub_ana_seat": sub("sub_ana_seat", "cus_ana", product="prod_VhniDfZvZPraAD", price="price_1UgO7PA0uAixpfy3tQ3OtjjK", amount=1000, metadata={"member_email": ANA}),
        }
        self.writes: list[tuple[str, bool]] = []
        self.portals: list[tuple[str, str | None]] = []
        self.down = False
        self.forbid_writes = False
        self.forbid_invoices = False
        self.taken = 127
        self.open_invoices: dict[str, OpenInvoice] = {}
        self.invoice_calls: list[str] = []
        self.n_calls = 0  # every Stripe call, to prove "no Stripe call"
        self.prices = {"standard": (1000, "eur"), "premium": (4500, "eur")}

    def _check(self):
        self.n_calls += 1
        if self.down:
            raise BillingUnavailable("down")

    def customers_for(self, email, hint=None):
        self._check()
        ids = list(self.by_email.get(email, []))
        if hint and hint not in ids and hint in self.customers:
            ids.append(hint)
        return [self.customers[i] for i in ids]

    def subscriptions(self, customer_id):
        self._check()
        return [s for s in self.subs.values() if s.customer == customer_id]

    def get_subscription(self, sub_id):
        self._check()
        return self.subs[sub_id]

    def set_cancel_at_period_end(self, sub_id, value):
        self._check()
        if self.forbid_writes:
            raise BillingForbidden("PermissionError")
        self.writes.append((sub_id, value))
        self.subs[sub_id] = replace(self.subs[sub_id], cancel_at_period_end=value)
        return self.subs[sub_id]

    def portal_url(self, customer_id, return_url, cancel_subscription=None):
        self._check()
        self.portals.append((customer_id, cancel_subscription))
        return f"https://billing.stripe.com/p/session/test_{customer_id}"

    def invoices(self, customer_id, subscription_id):
        self._check()
        if self.forbid_invoices:
            raise BillingForbidden("PermissionError")
        return [InvoiceRow("in_1", NOW - 100 * DAY, 1200, "eur", True, "https://pay.stripe.com/invoice/x/pdf")]

    def open_invoice(self, customer_id, subscription_id):
        self._check()
        self.invoice_calls.append(subscription_id)
        if self.forbid_invoices:
            raise BillingForbidden("PermissionError")
        return self.open_invoices.get(subscription_id)

    def seats_taken(self):
        self._check()
        return self.taken

    def seat_prices(self):
        self._check()
        return dict(self.prices)


class FixedAdmins(AdminList):
    def __init__(self, emails):
        super().__init__("")
        self._emails = set(emails)

    def contains(self, email):
        return email in self._emails


EVENTS_DOC = {
    "events": [
        {"id": "taller-x", "category": "taller", "start": datetime.now().strftime("%Y-%m-%dT18:00"), "title": {"es": "Taller X"}, "link": "https://example.org/x", "image": "events/x.webp", "audience": "publico"},
        {"id": "solo-anyo", "category": "charla", "start": "2027", "title": {"es": "Sin fecha"}},
        {"id": "cancelado", "category": "charla", "start": "2030-01-01", "cancelled": True, "title": {"es": "Cancelado"}},
        {"id": "svg", "category": "jam", "start": "2030-02-01T10:00", "title": {"es": "Jam"}, "image": "events/j.svg"},
    ]
}


@pytest.fixture
def web_dir(tmp_path: Path) -> Path:
    d = tmp_path / "web"
    (d / "assets").mkdir(parents=True)
    (d / "index.html").write_text("<html>app</html>")
    (d / "main.dart.js").write_text("// js")
    (d / "flutter_service_worker.js").write_text("// sw")
    (d / "assets" / "logo.png").write_bytes(b"png")
    (d / "canvaskit.0123abcd4567.wasm").write_bytes(b"wasm")
    return d


@pytest.fixture
def billing() -> FakeBilling:
    return FakeBilling()


@pytest.fixture
def feeds() -> dict:
    return feeds_payload()


def make_client(web_dir, billing, feeds, features=None):
    from app.main import create_app

    app = create_app(
        Settings(static_dir=str(web_dir), features=features or Features()),
        verifier=TokenVerifier(),
        feeds=FeedStore(DictSource(feeds)),
        billing=billing,
        admins=FixedAdmins({JUNTA}),
        events=EventsSource(["fake://events"], fetch=lambda url: EVENTS_DOC),
    )
    return TestClient(app)


@pytest.fixture
def client(web_dir, billing, feeds):
    return make_client(web_dir, billing, feeds)


def as_(token: str) -> dict[str, str]:
    return {"X-Goog-IAP-JWT-Assertion": token}
