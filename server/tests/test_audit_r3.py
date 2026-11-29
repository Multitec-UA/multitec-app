"""Audit round 3 (server): a month-only event keeps its real end, and the
Servicios Drive link opens what its subtitle promises."""

from __future__ import annotations

import json
from datetime import datetime
from pathlib import Path

from app.adapters.events import normalise

# ---- R3 functional 2: a month-only programme keeps its real end --------------

DOC = {
    "events": [
        # The live shape: santander-explorer, "doce semanas", Jan to Apr.
        {"id": "programa", "start": "2027-01", "end": "2027-04", "title": {"es": "Programa"}},
        # A month start with a day end.
        {"id": "dia", "start": "2027-01", "end": "2027-02-15", "title": {"es": "Hasta el 15"}},
        # An end before the start, or unreadable, is ignored.
        {"id": "al-reves", "start": "2027-03", "end": "2027-01", "title": {"es": "Al revés"}},
        {"id": "basura", "start": "2027-03", "end": "pronto", "title": {"es": "Basura"}},
        {"id": "solo-mes", "start": "2027-01", "title": {"es": "Solo enero"}},
    ]
}


def _by_id(now: datetime) -> dict:
    return {e["id"]: e for e in normalise(DOC).upcoming(now, include_tentative=True)}


def test_month_event_reads_its_month_end():
    by = _by_id(datetime(2026, 11, 29, 12, 0))
    assert by["programa"]["starts_at"] == "2027-01-01T00:00"
    assert by["programa"]["ends_at"] == "2027-04-30T23:59"
    assert by["programa"]["date_precision"] == "month"
    assert by["dia"]["ends_at"] == "2027-02-15T23:59"
    assert by["al-reves"]["ends_at"] == "2027-03-31T23:59"
    assert by["basura"]["ends_at"] == "2027-03-31T23:59"
    assert by["solo-mes"]["ends_at"] == "2027-01-31T23:59"


def test_month_programme_stays_in_the_agenda_until_it_ends():
    feb = _by_id(datetime(2027, 2, 1, 9, 0))
    assert "programa" in feb and "dia" in feb
    assert "solo-mes" not in feb
    assert "dia" not in _by_id(datetime(2027, 2, 16, 0, 1))
    assert "programa" in _by_id(datetime(2027, 4, 30, 20, 0))
    assert "programa" not in _by_id(datetime(2027, 5, 1, 0, 1))


# ---- R3 functional 4: the Drive row says what it opens -----------------------


def test_drive_link_names_the_members_own_drive():
    links = json.loads((Path(__file__).parents[1] / "app" / "data" / "links.json").read_text())["links"]
    drive = next(link for link in links if link["id"] == "drive")
    assert drive["url"] == "https://drive.google.com/drive/my-drive"
    # My Drive is the member's own: no promise of the association's files.
    for text in (drive["title"], drive["description"], drive["title_en"], drive["description_en"]):
        assert "asociación" not in text and "association" not in text
        assert "Multitec Drive" not in text and "Drive de Multitec" not in text
