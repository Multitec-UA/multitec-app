"""A small fake of the Stripe HTTP API, served on 127.0.0.1, for the REAL
`StripeBilling` client (SDK, httpx, idempotency keys, error mapping).

It honours idempotency keys the way Stripe does: a key seen before with the
same parameters replays the saved response and changes nothing; the same key
with other parameters is a 400 `idempotency_error`.
Every email and id here is invented.
"""

from __future__ import annotations

import json
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qsl, urlsplit

MEMBERSHIP_PRODUCT = "prod_TL62rjjzyfFv4c"
NOW = int(time.time())


def _sub(id, customer, product=MEMBERSHIP_PRODUCT, price="price_member", amount=1200, metadata=None):
    return {
        "id": id,
        "object": "subscription",
        "customer": customer,
        "status": "active",
        "cancel_at_period_end": False,
        "created": NOW - 100 * 86400,
        "start_date": NOW - 100 * 86400,
        "currency": "eur",
        "metadata": metadata or {},
        "items": {
            "object": "list",
            "data": [
                {
                    "price": {"id": price, "product": product, "unit_amount": amount, "currency": "eur"},
                    "current_period_end": NOW + 180 * 86400,
                }
            ],
        },
    }


PERMISSION_ERROR = {
    "error": {
        "type": "invalid_request_error",
        "message": "The provided key 'rk_test_***' does not have the required permissions for this endpoint on account 'acct_x'.",
    }
}


class FakeStripe:
    def __init__(self, emails: dict[str, str]) -> None:
        # emails: {"cus_ana": "ana@...", ...}
        self.customers = {
            cid: {"id": cid, "object": "customer", "email": e, "metadata": {}, "description": None}
            for cid, e in emails.items()
        }
        self.subs: dict[str, dict] = {}
        self.idem: dict[str, tuple[dict, int, dict]] = {}
        self.writes: list[tuple[str, dict]] = []
        self.portal_requests: list[dict] = []
        self.forbid_writes = False
        self.forbid_invoices = False
        self.invoice_requests = 0
        self.page_size = 100
        self.last_headers: dict = {}
        self.open_invoices: list[dict] = []
        self.fail_writes_500 = False
        self.prices = {
            "price_1UgO7PA0uAixpfy3tQ3OtjjK": {"id": "price_1UgO7PA0uAixpfy3tQ3OtjjK", "object": "price", "unit_amount": 1000, "currency": "eur", "active": True},
            "price_1U9mKfA0uAixpfy33xG07VzP": {"id": "price_1U9mKfA0uAixpfy33xG07VzP", "object": "price", "unit_amount": 4500, "currency": "eur", "active": True},
        }
        self._server = ThreadingHTTPServer(("127.0.0.1", 0), self._handler())
        self._thread = threading.Thread(target=self._server.serve_forever, daemon=True)

    @property
    def url(self) -> str:
        return f"http://127.0.0.1:{self._server.server_address[1]}"

    def start(self) -> "FakeStripe":
        self._thread.start()
        return self

    def stop(self) -> None:
        self._server.shutdown()
        self._server.server_close()

    def add_sub(self, sub: dict) -> None:
        self.subs[sub["id"]] = sub

    # ---- request handling ----------------------------------------------

    def _route(self, method: str, path: str, query: dict, form: dict, headers) -> tuple[int, dict]:
        parts = [p for p in path.split("/") if p]
        if parts[:1] != ["v1"]:
            return 404, {"error": {"type": "invalid_request_error", "message": "no route"}}
        parts = parts[1:]
        if method == "GET" and parts == ["customers"]:
            email = query.get("email", "")
            data = [c for c in self.customers.values() if c["email"] == email]
            return 200, {"object": "list", "data": data, "has_more": False, "url": "/v1/customers"}
        if method == "GET" and parts == ["customers", "search"]:
            return 200, {"object": "search_result", "data": [], "has_more": False, "url": "/v1/customers/search"}
        if method == "GET" and len(parts) == 2 and parts[0] == "customers":
            c = self.customers.get(parts[1])
            return (200, c) if c else (404, {"error": {"type": "invalid_request_error", "message": "No such customer"}})
        if method == "GET" and parts == ["subscriptions"]:
            data = [s for s in self.subs.values() if s["customer"] == query.get("customer")]
            if "price" in query:
                data = [
                    s for s in self.subs.values()
                    if s["status"] == query.get("status") and s["items"]["data"][0]["price"]["id"] == query["price"]
                ]
            if "starting_after" in query:
                ids = [s["id"] for s in data]
                data = data[ids.index(query["starting_after"]) + 1:]
            size = min(int(query.get("limit") or 10), self.page_size)
            return 200, {"object": "list", "data": data[:size], "has_more": len(data) > size, "url": "/v1/subscriptions"}
        if method == "GET" and len(parts) == 2 and parts[0] == "subscriptions":
            return 200, self.subs[parts[1]]
        if method == "POST" and len(parts) == 2 and parts[0] == "subscriptions":
            return self._update_sub(parts[1], form, headers)
        if method == "POST" and parts == ["billing_portal", "sessions"]:
            self.portal_requests.append(form)
            return 200, {"object": "billing_portal.session", "id": "bps_1", "url": f"https://billing.stripe.com/p/session/test_{form.get('customer')}"}
        if method == "GET" and parts == ["invoices"]:
            self.invoice_requests += 1
            if self.forbid_invoices:
                return 403, PERMISSION_ERROR
            data = self.open_invoices if query.get("status") == "open" else []
            return 200, {"object": "list", "data": data, "has_more": False, "url": "/v1/invoices"}
        if method == "GET" and len(parts) == 2 and parts[0] == "prices":
            return 200, self.prices[parts[1]]
        return 404, {"error": {"type": "invalid_request_error", "message": "no route"}}

    def _update_sub(self, sub_id: str, form: dict, headers) -> tuple[int, dict]:
        if self.forbid_writes:
            return 403, PERMISSION_ERROR
        if self.fail_writes_500:
            return 500, {"error": {"type": "api_error", "message": "boom"}}
        key = headers.get("Idempotency-Key")
        if key and key in self.idem:
            saved_form, status, body = self.idem[key]
            if saved_form != form:
                return 400, {"error": {"type": "idempotency_error", "message": "Keys for idempotent requests can only be used with the same parameters"}}
            return status, body  # replay: nothing changes
        sub = self.subs[sub_id]
        if "cancel_at_period_end" in form:
            sub["cancel_at_period_end"] = form["cancel_at_period_end"].lower() == "true"  # the SDK sends "True"
        self.writes.append((sub_id, dict(form)))
        body = json.loads(json.dumps(sub))
        if key:
            self.idem[key] = (form, 200, body)
        return 200, body

    def _handler(self):
        fake = self

        class Handler(BaseHTTPRequestHandler):
            def log_message(self, *args):  # quiet
                pass

            def _go(self, method: str) -> None:
                parts = urlsplit(self.path)
                query = dict(parse_qsl(parts.query))
                length = int(self.headers.get("Content-Length") or 0)
                raw = self.rfile.read(length).decode() if length else ""
                form = dict(parse_qsl(raw))
                fake.last_headers = dict(self.headers)
                status, body = fake._route(method, parts.path, query, form, self.headers)
                out = json.dumps(body).encode()
                self.send_response(status)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(out)))
                self.send_header("Request-Id", "req_fake")
                self.end_headers()
                self.wfile.write(out)

            def do_GET(self):
                self._go("GET")

            def do_POST(self):
                self._go("POST")

        return Handler
