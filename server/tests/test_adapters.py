from __future__ import annotations

import json

from app.adapters.billing import StripeBilling, _sub_from_stripe
from app.adapters.feeds import DirFeedSource, FeedStore, load_admins


def test_bundles_later_file_wins(tmp_path):
    (tmp_path / "a-slow.json").write_text(json.dumps({"feeds": {"members": {"payload": {"socios": 1}, "updatedAt": "2026-11-29T10:00:00Z"}}}))
    (tmp_path / "b-fast.json").write_text(json.dumps({"feeds": {"members": {"payload": {"socios": 2}, "updatedAt": "2026-11-29T11:00:00Z"}}}))
    (tmp_path / "broken.json").write_text("{nope")
    feed = FeedStore(DirFeedSource(str(tmp_path))).get("members")
    assert feed.payload == {"socios": 2}
    assert feed.updated_at.hour == 11


def test_meta_key_is_never_a_member(tmp_path):
    (tmp_path / "x.json").write_text(json.dumps({"feeds": {"member-membership": {"payload": {"_meta": {"a": 1}}, "updatedAt": ""}}}))
    feed = FeedStore(DirFeedSource(str(tmp_path))).get("member-membership")
    assert feed.member_row("_meta") is None and feed.member_rows() == []


def test_admins_file(tmp_path):
    p = tmp_path / "admins.json"
    p.write_text(json.dumps({"members": [" Jefa@MultitecUA.com ", 3]}))
    assert load_admins(str(p)) == frozenset({"jefa@multitecua.com"})
    p.write_text("broken")
    assert load_admins(str(p)) == frozenset()
    assert load_admins("") == frozenset()


def test_stripe_subscription_parsing_new_api_shape():
    s = _sub_from_stripe({
        "id": "sub_1", "customer": "cus_1", "status": "active", "cancel_at_period_end": False,
        "created": 1, "currency": "eur",
        "items": {"data": [{"price": {"id": "price_x", "product": "prod_TL62rjjzyfFv4c", "unit_amount": 1200, "currency": "eur"}, "current_period_end": 2000}]},
    })
    assert s.is_membership and s.current_period_end == 2000 and s.unit_amount == 1200 and s.seat_tier is None


def test_stripe_client_really_makes_sync_calls():
    """A real request to a closed port: the SDK must try the network (a
    connection error), not refuse sync calls (the bug found in the smoke test)."""
    import pytest

    from app.adapters.billing import BillingUnavailable

    b = StripeBilling("sk_test_dummy", timeout=1.0, api_base="http://127.0.0.1:9")
    with pytest.raises(BillingUnavailable) as err:
        b.subscriptions("cus_x")
    assert str(err.value) == "APIConnectionError"


def test_unexpected_stripe_client_error_is_unavailable():
    import pytest

    from app.adapters.billing import BillingUnavailable

    def boom():
        raise RuntimeError("client misconfigured")

    with pytest.raises(BillingUnavailable):
        StripeBilling("sk_test_dummy")._call(boom)
