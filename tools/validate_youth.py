#!/usr/bin/env python3
"""Check youth master references and the production competition boundary."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


BATCH_OWNERS = ("C02", "C03", "C04", *(f"C{n:02}" for n in range(6, 26)))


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
    notices = {"EV_YOUTH_LOVER_NOTICE": ("lover", "romance"), "EV_YOUTH_BUDDY_NOTICE": ("buddy", "friendship")}
    assert {row["event_id"] for row in season} == {f"EV_SEASON_{n:02}" for n in range(1, 15)} | {"EV_YOUTH_CALENDAR_INTRO", "NEWTEAM_START", "EV_YOUTH_OUTING_INTRO", "ALBUM_YEAR"} | set(notices)
    occupied = {row["id"]: row for row in read("data/youth_calendar.json")["items"] if row["kind"] == "seasonal"}
    owners = {f"C{n:02}" for n in range(2, 26)}
    festival = next(event for event in season if event["event_id"] == "EV_SEASON_06")
    assert set(festival["cameos"]) == owners
    assert all(set(cameo) == {"romance", "friendship"} for cameo in festival["cameos"].values())
    notice_lengths = []
    for event in season:
        if event["event_id"] in notices:
            period, mode = notices[event["event_id"]]
            assert event["commitment_notice"] == {"period": period, "min_days": 1, "max_days": 3}
            assert event["mode_scope"] == mode and event["slot"] == "fixed" and event["slot_cost"] == 0
            assert [choice["choice_id"] for choice in event["choices"]] == ["tell", "quiet"]
            notice_lengths.append(sum(len(line["text"]) for line in event["lines"]))
            continue
        if event["event_id"] == "EV_YOUTH_OUTING_INTRO":
            assert event["slot_cost"] == 0
            continue
        row = occupied[event["event_id"]]
        assert row["start"] == event["window"]["start"]
        assert row["end"] == event["window"]["end"]
        assert row["slots"] == event["slot_cost"]
    assert len(set(notice_lengths)) == 1
    types = {"date", "lover", "buddy"}
    additions = [event for event in read("game/content/story/C05.json")["events"] if event["type"] in types]
    prototype = {event["event_id"][7:]: event for event in additions}
    assert len(prototype) == 10 and all(event["content_status"] == "integrated" for event in additions)
    profiles = {row["id"]: row for row in read("data/outing_profiles.json")["items"]}
    assert set(profiles) == owners
    shorts = {row["id"]: row for row in read("data/outing_dialogue.json")["items"]}
    assert len(shorts) == 54
    for place in destinations[:9]:
        assert any(profile["group"] in place["groups"] for profile in profiles.values())
        for mode in ("romance", "friendship"):
            for suffix in ("", "_02", "_03"):
                row = shorts[f'OUT_{place["id"]}_{mode}{suffix}']
                assert row["destination_id"] == place["id"] and row["mode"] == mode
                assert 3 <= len(row["lines"]) <= 6
                assert 100 <= sum(len(line["text"]) for line in row["lines"]) <= 220
                assert all(line["speaker_id"] == "NARRATOR" and line["expression_id"] == "placeholder" for line in row["lines"])
    for owner in BATCH_OWNERS:
        document = read(f"game/content/story/{owner}.json")
        events = {event["event_id"][7:]: event for event in document["events"] if event["type"] in types}
        assert events.keys() == prototype.keys(), owner
        for key, event in events.items():
            sample = json.loads(json.dumps(prototype[key]).replace("C05", owner))
            for field in ("type", "window", "slot", "priority", "requires", "mode_scope", "anchor", "guarantee_day", "effects"):
                assert event.get(field) == sample.get(field), (owner, key, field)
            assert event["content_status"] == "integrated", (owner, key)
            if owner in {f"C{n}" for n in range(21, 26)} and event["choices"]:
                ending = next(row for row in document["events"] if row["event_id"] == f'EV_{owner}_END_{"R" if event["type"] == "lover" else "F"}')
                group = next(group for group in ending["result_variants"] if group.get("group_id") == "youth_" + key)
                assert [variant["requires"]["fact"] for variant in group["variants"][:-1]] == [
                    "flag." + choice["effects"][0]["key"] for choice in event["choices"]]
                assert all(choice["response_lines"] for choice in event["choices"])
            assert [choice["effects"] for choice in event["choices"]] == [choice["effects"] for choice in sample["choices"]]
            if key in ("DATE_R_01", "DATE_F_01"):
                assert event["destination_id"] == profiles[owner]["first_destination"]
                assert event["destination_id"] in ({"D09"} if profiles[owner]["group"] == "distant" else {"D01", "D02", "D03", "D04", "D05"})
        additions.extend(events.values())
    assert len(additions) == 240 and len(season) == 20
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
