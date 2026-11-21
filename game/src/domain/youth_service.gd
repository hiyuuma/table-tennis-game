extends RefCounted

const STATS := ["bond", "trust", "affection"]

static func create(owners: Array) -> Dictionary:
	var outing := {"log": [], "count_by_owner": {}, "gain_by_owner": {}, "last_day_by_destination": {}, "count_by_destination": {}}
	for owner in owners:
		outing.count_by_owner[owner] = 0
		outing.gain_by_owner[owner] = {"bond": 0, "trust": 0, "affection": 0}
		for index in range(1, 13):
			var key := "%s|D%02d" % [owner, index]
			outing.last_day_by_destination[key] = -1
			outing.count_by_destination[key] = 0
	return {"outing": outing,
		"lover": {"owner_id": "", "accepted_day": -1, "events_read": []},
		"buddy": {"owner_id": "", "promised_day": -1, "events_read": []},
		"seasonal": {"read": {}, "skipped_by_migration": []},
		"migration": {"from_schema": 0, "original_sha256": "", "migrated": false}}

static func slots(day: Dictionary, master) -> int:
	for entry in master.tables.youth_calendar:
		if entry.kind == "seasonal" and entry.start == day.id:
			return int(day.major_slots - entry.slots)
	return int(day.major_slots)

static func preview(state: Dictionary, owner: String, destination: String, master) -> Dictionary:
	var reason := unavailable(state, owner, destination, master)
	if reason != "": return {"error": reason}
	var day: Dictionary = master.tables.calendar[int(state.day)]
	var place: Dictionary = master.find("outing_destinations", destination)
	var rules: Dictionary = master.tables.youth_rules[0]
	var outing: Dictionary = state.youth.outing
	var relation: Dictionary = state.relationships[owner]
	var mode: String = state.route_mode
	var letter := "R" if mode == "romance" else "F"
	var first_id := "EV_%s_DATE_%s_01" % [owner, letter]
	var second_id := "EV_%s_DATE_%s_02" % [owner, letter]
	var date_event := ""
	var first: Dictionary = master.events.get(first_id, {})
	var second: Dictionary = master.events.get(second_id, {})
	var open: bool = relation.romance_status == "not_confessed" if mode == "romance" else relation.friendship_status == "not_promised"
	if open:
		if not first.is_empty() and not state.story.completed.has(first_id) and day.id >= first.window.start and day.id <= first.window.end and destination == first.destination_id:
			date_event = first_id
		elif not second.is_empty() and state.story.completed.has(first_id) and not state.story.completed.has(second_id) and day.id >= second.window.start and day.id <= second.window.end:
			date_event = second_id
	var pref := "unknown"
	var adjustment := 0
	if state.story.completed.has("EV_%s_COMMON_02" % owner):
		var profile: Dictionary = master.find("outing_profiles", owner)
		var liked: bool = profile.tags.any(func(tag): return tag in place.tags)
		pref = "match" if liked else "mismatch"
		adjustment = int(rules.preference[pref])
	var base: Dictionary = rules.full if place.slots == 2 or date_event != "" else rules.half
	var gain := {}
	for stat in STATS:
		var amount: float = base[stat]
		if stat == "affection" and mode != "romance": amount = 0
		if stat == "bond" and date_event == "":
			var first_visit: float = rules.preference.first if outing.count_by_destination[owner + "|" + destination] == 0 else 0.0
			amount = maxf(rules.preference.minimum, amount + adjustment + first_visit)
		gain[stat] = minf(amount, minf(rules.caps[stat] - outing.gain_by_owner[owner][stat], 100 - relation[stat]))
	var fatigue: float = rules.full.fatigue if place.slots == 2 else rules.half.fatigue
	return {"error": "", "gain": gain, "slots": int(place.slots), "pref": pref,
		"event_id": date_event, "fatigue": fatigue, "remaining": int(rules.limits.year - outing.count_by_owner[owner])}

static func unavailable(state: Dictionary, owner: String, destination: String, master) -> String:
	var profile: Dictionary = master.find("outing_profiles", owner)
	var place: Dictionary = master.find("outing_destinations", destination)
	if profile.is_empty() or owner != state.focus_character_id or state.route_mode not in ["romance", "friendship"]:
		return "主対象の個別ルートで選べます。"
	var letter := "R" if state.route_mode == "romance" else "F"
	if not state.story.completed.has("EV_%s_%s_01" % [owner, letter]): return "主対象との最初の個別交流を読んでください。"
	if not place.get("asset_ready", false): return "この行き先は準備中です。"
	if profile.group not in place.groups: return "この相手とは選べない行き先です。"
	var day: Dictionary = master.tables.calendar[int(state.day)]
	if day.major_slots != 2: return "おでかけは土日に選べます。"
	if slots(day, master) != day.major_slots: return "今日は固定行事があります。"
	if day.id in master.annual.dates.values() or day.practice: return "今日は大会・交流試合があります。"
	var meetup: bool = master.tables.youth_calendar.any(func(entry): return entry.kind == "meetup" and entry.start == day.id)
	if meetup != place.get("requires_meetup", false): return "再会日専用の行き先です。" if not meetup else "今日は再会日です。"
	if day.id < place.get("start", "") or day.id > place.get("end", "Z"): return "この季節は選べません。"
	var relation: Dictionary = state.relationships[owner]
	if place.get("requires_commitment", false) and relation.romance_status != "accepted" and relation.friendship_status != "promised":
		return "恋人または相棒になってから選べます。"
	var rules: Dictionary = master.tables.youth_rules[0]
	if state.players.get(owner, {}).get("activity", "active") != "active" and destination not in rules.restricted_destinations:
		return "活動制限中は静かに過ごせる行き先を選べます。"
	var outing: Dictionary = state.youth.outing
	var key := owner + "|" + destination
	var limits: Dictionary = rules.limits
	if outing.count_by_owner[owner] >= limits.year: return "年間の回数上限に達しました。"
	if outing.count_by_destination[key] >= destination_limit(place, rules): return "同じ行き先の年間上限に達しました。"
	var previous: int = outing.last_day_by_destination[key]
	if previous >= 0 and state.day - previous < limits.cooldown: return "前回の訪問から%d日あけてください。" % int(limits.cooldown)
	var remaining := remaining_counts(state, owner, master)
	if remaining.day <= 0: return "今日はおでかけ済みです。"
	if remaining.week <= 0: return "今週はおでかけ済みです。"
	if remaining.month <= 0: return "今月の回数上限に達しました。"
	return ""

static func destination_limit(place: Dictionary, rules: Dictionary) -> int:
	return int(place.get("year_limit", rules.limits.destination))

static func remaining_counts(state: Dictionary, owner: String, master) -> Dictionary:
	var day: Dictionary = master.tables.calendar[mini(int(state.day), 364)]
	var limits: Dictionary = master.tables.youth_rules[0].limits
	var remaining := {"day": int(limits.day), "week": int(limits.week), "month": int(limits.month),
		"year": int(limits.year) - int(state.youth.outing.count_by_owner.get(owner, 0))}
	var monday := int(state.day - day.weekday)
	for entry in state.youth.outing.log:
		if entry.owner_id != owner: continue
		if entry.day == state.day: remaining.day -= 1
		if entry.day >= monday: remaining.week -= 1
		if master.tables.calendar[int(entry.day)].month == day.month: remaining.month -= 1
	return remaining

static func record(outing: Dictionary, entry: Dictionary) -> void:
	var owner: String = entry.owner_id
	var key := owner + "|" + str(entry.destination_id)
	outing.log.append(entry)
	outing.count_by_owner[owner] += 1
	outing.count_by_destination[key] += 1
	outing.last_day_by_destination[key] = entry.day
	for stat in STATS: outing.gain_by_owner[owner][stat] += entry.gain[stat]

static func resolve(state: Dictionary, owner: String, destination: String, master) -> Dictionary:
	var result := preview(state, owner, destination, master)
	var entry := {"day": state.day, "owner_id": owner, "destination_id": destination, "slots": result.slots,
		"mode": state.route_mode, "pref": result.pref, "gain": result.gain, "event_id": result.event_id}
	for stat in STATS: state.relationships[owner][stat] += result.gain[stat]
	if entry.event_id == "":
		entry.event_id = short_scene(state, owner, destination, master)
	record(state.youth.outing, entry)
	if entry.event_id != "": state.pending_events.append(entry.event_id)
	return result


static func short_scene(state: Dictionary, owner: String, destination: String, master) -> String:
	var ids: Array = master.outing_scenes.get("%s|%s" % [destination, state.route_mode], [])
	if ids.is_empty(): return ""
	var log: Array = state.youth.outing.log
	for i in range(log.size() - 1, -1, -1):
		var entry: Dictionary = log[i]
		if entry.owner_id != owner: continue
		var previous := ids.find(entry.event_id)
		if previous >= 0: return ids[(previous + 1) % ids.size()]
	# Keep the original first scene for C05 at destinations that already had one.
	if owner == "C05" and master.events[ids[0]].lines.is_empty(): return ids[0]
	var profile: Dictionary = master.find("outing_profiles", owner)
	var place: Dictionary = master.find("outing_destinations", destination)
	var matches_preference: bool = profile.tags.any(func(tag): return tag in place.tags)
	# A seasonal destination may only be visited once per year. Its first scene can still vary.
	var first := posmod(int(state.day) + owner.substr(1).to_int() + int(matches_preference), ids.size())
	return ids[first]
