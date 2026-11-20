#!/usr/bin/env python3
"""Check youth master references and the production competition boundary."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


BATCH_OWNERS = ("C02", "C03", "C04", *(f"C{n:02}" for n in range(6, 21)))


def read(path):
    return json.loads((ROOT / path).read_text())


def main():
    rules, = read("data/youth_rules.json")["items"]
    caps = rules["caps"]
    assert caps["bond"] + 3 * rules["period_gain"]["bond"] < 50
    assert caps["trust"] + 3 * rules["period_gain"]["trust"] < 50
    dates = {day["id"]: day["index"] for day in read("game/content/master/calendar.json")["items"]}
    assert dates["Y1-10-17"] == 199 and dates["Y1-11-01"] == 214
    destinations = read("data/outing_destinations.json")["items"]
    assert [row["id"] for row in destinations] == [f"D{i:02}" for i in range(1, 13)]
    assert all(row["asset_ready"] == (i < 9) for i, row in enumerate(destinations))
    season = read("game/content/story/season.json")["events"]
    assert {row["event_id"] for row in season} == {f"EV_SEASON_{n:02}" for n in range(1, 15)} | {"EV_YOUTH_CALENDAR_INTRO", "NEWTEAM_START", "EV_YOUTH_OUTING_INTRO", "ALBUM_YEAR"}
    occupied = {row["id"]: row for row in read("data/youth_calendar.json")["items"] if row["kind"] == "seasonal"}
    for event in season:
        if event["event_id"] == "EV_YOUTH_OUTING_INTRO":
            assert event["slot_cost"] == 0
            continue
        row = occupied[event["event_id"]]
        assert row["start"] == event["window"]["start"]
        assert row["end"] == event["window"]["end"]
        assert row["slots"] == event["slot_cost"]
    types = {"date", "lover", "buddy"}
    additions = [event for event in read("game/content/story/C05.json")["events"] if event["type"] in types]
    prototype = {event["event_id"][7:]: event for event in additions}
    assert len(prototype) == 10 and all(event["content_status"] == "draft" for event in additions)
    profiles = {row["id"]: row for row in read("data/outing_profiles.json")["items"]}
    for owner in BATCH_OWNERS:
        document = read(f"game/content/story/{owner}.json")
        events = {event["event_id"][7:]: event for event in document["events"] if event["type"] in types}
        assert events.keys() == prototype.keys(), owner
        for key, event in events.items():
            sample = json.loads(json.dumps(prototype[key]).replace("C05", owner))
            for field in ("type", "window", "slot", "priority", "requires", "mode_scope", "anchor", "guarantee_day", "effects"):
                assert event.get(field) == sample.get(field), (owner, key, field)
            assert event["content_status"] == "integrated", (owner, key)
            assert [choice["effects"] for choice in event["choices"]] == [choice["effects"] for choice in sample["choices"]]
            if key in ("DATE_R_01", "DATE_F_01"):
                assert event["destination_id"] == profiles[owner]["first_destination"]
                assert event["destination_id"] in ({"D09"} if profiles[owner]["group"] == "distant" else {"D01", "D02", "D03", "D04", "D05"})
        additions.extend(events.values())
    for event in additions:
        if event["type"] in {"lover", "buddy"}:
            assert 500 <= sum(len(line["text"]) for line in event["lines"]) <= 1200, event["event_id"]
        if "anchor" in event:
            anchor = event["anchor"]
            assert anchor["date"] == event["window"]["start"]
            assert dates[event["window"]["end"]] - dates[anchor["date"]] == anchor["grace_days"]
    for file in ("training_resolver", "match_simulator", "cheer_resolver", "tournament_service", "skill_service",
                 "objective_service", "result_ledger", "progression_service", "match_rules"):
        source = (ROOT / f"game/src/domain/{file}.gd").read_text()
        assert not re.search(r"\b(?:youth|affection|romance_status|friendship_status|lover|buddy)\b", source), file
    print("PASS: youth masters, authored anchors and competition references")


if __name__ == "__main__":
    main()
