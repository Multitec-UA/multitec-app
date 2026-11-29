"""Compare app/seatlogic.py with the real claude-seats modules (not part of CI).

Run from server/: python3 scripts/check-seatlogic-against-claude-seats.py
Needs ~/code/claude-seats/app importable (stdlib + its own imports only for
pricing.py and workspaces.py, which have none outside the standard library).
"""
import importlib.util
import sys
from datetime import date
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from app import seatlogic as mine  # noqa: E402

base = Path.home() / "code/claude-seats/app"


def load(name):
    spec = importlib.util.spec_from_file_location(f"cs_{name}", base / f"{name}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


pricing, workspaces = load("pricing"), load("workspaces")
bad = 0
for month in range(1, 13):
    for day in range(1, 29):
        d = date(2026, month, day)
        for anchor in (26, 28, 31):
            for price in (Decimal(10), Decimal(45)):
                a = pricing.first_charge_plan(price, d, anchor)
                b = mine.first_charge_plan(price, d, anchor)
                if a != b:
                    bad += 1
                    print("MISMATCH", d, anchor, price, a, b)
mirror = {"next_charge_at": "2026-12-26T07:16:40Z", "members_sha256": [workspaces.email_hash("a@x.com")]}
for uuid in (mine.REGISTRY[0]["uuid"], mine.REGISTRY[1]["uuid"]):
    assert workspaces.charge_day(uuid, mirror, main_day=28) == mine.charge_day(uuid, mirror)
assert [r["uuid"] for r in workspaces.REGISTRY] == [r["uuid"] for r in mine.REGISTRY]
assert workspaces.email_hash("A@x.com") == mine.email_hash("A@x.com")
for occ in (set(), {mine.REGISTRY[0]["uuid"]}, {r["uuid"] for r in mine.REGISTRY}):
    ms = {mine.REGISTRY[0]["uuid"]: {}, mine.REGISTRY[1]["uuid"]: mirror}
    a = workspaces.choose_workspace("a@x.com", occ, ms, multi=True, main_day=28)
    b = mine.choose_workspace("a@x.com", occ, ms)
    assert (a[0] and a[0]["uuid"]) == (b[0] and b[0]["uuid"]) and a[1] == b[1], (occ, a, b)
print("MISMATCHES:", bad)
sys.exit(1 if bad else 0)
