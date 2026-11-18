#!/usr/bin/env python3
"""Check youth master references and the production competition boundary."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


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
    assert {row["event_id"] for row in season} == {"EV_SEASON_08", "EV_SEASON_09", "EV_SEASON_11"}
    occupied = {row["id"]: row for row in read("data/youth_calendar.json")["items"] if row["kind"] == "seasonal"}
    for event in season:
        row = occupied[event["event_id"]]
        assert row["start"] == event["window"]["start"]
        assert row["end"] == event["window"]["end"]
        assert row["slots"] == event["slot_cost"]
    additions = [event for event in read("game/content/story/C05.json")["events"] if event["content_status"] == "draft"]
    assert len(additions) == 10
    for event in additions:
        if event["type"] in {"lover", "buddy"}:
            assert 500 <= sum(len(line["text"]) for line in event["lines"]) <= 1200
        if "anchor" in event:
            anchor = event["anchor"]
            assert anchor["date"] == event["window"]["start"]
            assert dates[event["window"]["end"]] - dates[anchor["date"]] == anchor["grace_days"]
    for file in ("training_resolver", "match_simulator", "cheer_resolver", "tournament_service", "skill_service",
                 "objective_service", "result_ledger", "progression_service", "match_rules"):
        source = (ROOT / f"game/src/domain/{file}.gd").read_text()
        assert not re.search(r"\b(?:youth|affection|romance_status|friendship_status|lover|buddy)\b", source), file
    print("PASS: youth masters, draft anchors and competition references")


if __name__ == "__main__":
    main()
