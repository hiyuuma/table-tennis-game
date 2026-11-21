extends RefCounted
const Youth = preload("res://src/domain/youth_service.gd")
const OUTING_INTRO := "EV_YOUTH_OUTING_INTRO"
const YEAR_ALBUM := "ALBUM_YEAR"
const Skill = preload("res://src/domain/skill_service.gd")
## Declarative facts and allowlisted effects. Text is never executable.

static func date(state: Dictionary, master) -> String:
	return master.tables.calendar[mini(int(state.day), 364)].id

static func fact(state: Dictionary, key: String):
	var parts := key.split(".")
	match parts[0]:
		"calendar": return state.day
		"youth":
			var youth: Dictionary = state.youth
			if parts[1] in ["lover", "buddy"]: return youth[parts[1]].owner_id
			if parts[2] == "count": return youth.outing.count_by_owner.get(parts[3], 0)
			return youth.outing.count_by_destination.get(parts[3] + "|" + parts[4], 0) > 0
		"completed": return state.story.completed.has(parts[1])
		"flag": return state.story.flags.get(parts[1], false)
		"relation": return state.relationships.get(parts[1], {}).get(parts[2])
		"skill": return state.skills.get(parts[1], {}).get(parts[2])
		"route": return state.focus_character_id if parts[1] == "owner" else state.route_mode
		"summer":
			if parts[1] == "P": return state.summer.personal[parts[2]].P
			return state.summer.get(parts[1])
		"year": return state.year.get(parts[1])
		"student": return state.year.students.get(parts[1], {}).get(parts[2])
		"entry":
			for record in state.competition_records:
				if record.owner_id == parts[1] and record.get("goal_series",record.get("series_id")) == state.year.goal_series.get(parts[1], ""): return record.entry_status
			return "not_entered"
		"encounter": return encounter_result(state, parts[1], parts[2])
		"school":
			var school: String = parts[1].trim_suffix("_qualified")
			for result in state.year.school_results + state.year.regional_results:
				if result.id != "SUMMER_TEAM_NATIONAL" and result.id.begins_with("SUMMER_TEAM_") and result.ranks.has(school): return result.champion == school
			return false
	return null

static func collect_encounter(result: Dictionary, owner: String, opponent: String, outcomes: Dictionary) -> void:
	# Read actual player-level matches. Tournament totals cannot identify who won a specific duel.
	var home = result.get("home")
	var away = result.get("away")
	if home is Array and away is Array and result.get("entry_status") == "played":
		var side := 0 if owner in home and opponent in away else (1 if owner in away and opponent in home else -1)
		if side >= 0 and typeof(result.get("winner")) in [TYPE_INT, TYPE_FLOAT] and (result.get("winner") == 0 or result.get("winner") == 1): outcomes["won" if result.winner == side else "lost"] = true
	elif result.get("season") == "practice" and result.get("owner_id") == owner and result.get("entry_status") == "played" and opponent in result.get("opponent_ids", []):
		if result.get("outcome") in ["win", "loss"]: outcomes["won" if result.outcome == "win" else "lost"] = true
	var children = result.get("matches", [])
	if children is Array:
		for child in children:
			if child is Dictionary: collect_encounter(child, owner, opponent, outcomes)

static func encounter_result(state: Dictionary, owner: String, opponent: String) -> String:
	var outcomes := {}
	for record in state.competition_records + state.autumn_winter_records + state.practice_records:
		collect_encounter(record, owner, opponent, outcomes)
	for record in state.year.school_results + state.year.regional_results + state.year.seasonal_school_results:
		collect_encounter(record, owner, opponent, outcomes)
	if outcomes.size() == 2: return "mixed"
	return "won" if outcomes.has("won") else ("lost" if outcomes.has("lost") else "not_played")

static func matches(state: Dictionary, condition: Dictionary) -> bool:
	if condition.has("all"):
		return condition.all.all(func(c): return matches(state, c))
	if condition.has("any"):
		return condition.any.any(func(c): return matches(state, c))
	if condition.has("not"): return not matches(state, condition.not)
	var value = fact(state, str(condition.get("fact", "")))
	var wanted = condition.get("value")
	match condition.get("op", ""):
		"exists": return (value != null) == wanted
		"eq": return value == wanted
		"ne": return value != wanted
		"gte": return value != null and value >= wanted
		"lte": return value != null and value <= wanted
		"in": return value in wanted
	return false

static func common_count(state: Dictionary, owner: String) -> int:
	var count := 0
	for i in range(1, 7):
		if state.story.completed.has("EV_%s_COMMON_%02d" % [owner, i]): count += 1
	return count

static func route_error(state: Dictionary, owner: String, mode: String, master) -> String:
	if state.phase != "planning": return "主要ルートは朝に選べます。"
	if state.focus_character_id != "": return "この周回の主対象は確定済みです。"
	if owner not in master.annual.owners or mode not in ["romance", "friendship"]: return "この人物の個別本文は未制作です。"
	var today := date(state, master)
	if today < master.annual.route_open or today > master.annual.route_deadline: return "主要ルートを選べる期間は5月1日から9月30日です。"
	var relation: Dictionary = state.relationships[owner]
	if common_count(state, owner) < int(master.annual.common_required): return "春の共通交流を4件読んでください。"
	if relation.bond < master.annual.bond_required or relation.trust < master.annual.trust_required: return "絆50・信頼40が必要です。交流で相手の話を聞いてください。"
	if mode == "romance" and not state.story.flags.get(owner + "_interest", false): return "共通交流で、個人的にもっと知りたい気持ちを伝えてください。"
	return ""

static func select_route(state: Dictionary, owner: String, mode: String, master) -> String:
	var error := route_error(state, owner, mode, master)
	if error != "": return error
	state.focus_character_id = owner
	state.route_mode = mode
	state.story.route_history.append({"day": state.day, "owner": owner, "mode": mode, "reason": "explicit_selection"})
	return ""

static func eligible(state: Dictionary, event: Dictionary, master) -> bool:
	if state.story.completed.has(event.event_id) and event.type != "outing_scene": return false
	var today := date(state, master)
	if today < event.window.start: return false
	if event.event_id == OUTING_INTRO:
		if state.story.route_history.is_empty(): return false
		var selected_day: int = state.story.route_history.front().day
		var weekday: int = master.tables.calendar[selected_day].weekday
		var first_weekend := selected_day + maxi(0, 5 - weekday)
		if state.day < first_weekend or state.day > first_weekend + (0 if weekday == 6 else 1): return false
	var notice: Dictionary = event.get("commitment_notice", {})
	if not notice.is_empty():
		var period: Dictionary = state.youth[notice.period]
		var start: int = period.get("accepted_day", period.get("promised_day", -1))
		if start < 0 or period.owner_id != state.focus_character_id: return false
		var elapsed: int = state.day - start
		if elapsed < notice.min_days or elapsed > notice.max_days: return false
	var guarantee: String = event.get("guarantee_day", "")
	if today > event.window.end and today != guarantee and event.window.on_expire != "reschedule_equivalent": return false
	if event.type == "seasonal" and event.event_id in state.youth.seasonal.skipped_by_migration: return false
	if event.slot == "major" and event.type in ["lover", "buddy"]:
		var period: Dictionary = state.youth[event.type]
		var start: int = period.get("accepted_day", period.get("promised_day", -1))
		if start < 0 or state.day < start + master.tables.youth_rules[0].period_delay: return false
	if event.type in ["date", "outing_scene"] and not state.youth.outing.log.any(func(entry): return entry.event_id == event.event_id and entry.day == state.day): return false
	if event.get("mode_scope", state.route_mode) != state.route_mode: return false
	if event.event_id.ends_with("_RECONSIDER") and state.relationships[event.owner_id].romance_status == "accepted": return false
	if not matches(state, event.requires): return false
	if event.type == "skill" and event.get("learn", false):
		return skill_ready(state, event.owner_id, master)
	return true

static func skill_ready(state: Dictionary, owner: String, master) -> bool:
	return Skill.ready(state, owner, master)

static func candidates(state: Dictionary, owner: String, master) -> Array:
	var found: Array = []
	for event in master.events.values():
		if event.owner_id == owner and event.slot == "major" and date(state, master) != event.get("guarantee_day", "") and eligible(state, event, master): found.append(event)
	found.sort_custom(func(a, b): return a.priority > b.priority if a.priority != b.priority else a.event_id < b.event_id)
	return found

static func reserve_visit(state: Dictionary, owner: String, master) -> void:
	for event in candidates(state, owner, master):
		if event.event_id not in state.pending_events:
			state.pending_events.append(event.event_id)
			return
	# Finite, once per daily transaction; does not count as a scripted common event.
	if state.youth.outing.log.any(func(entry): return entry.day == state.day and entry.owner_id == owner):
		return
	var id := "contact:%d:%s" % [state.day, owner]
	if id not in state.event_history:
		state.relationships[owner].bond = minf(100, state.relationships[owner].bond + 1)
		state.relationships[owner].trust = minf(100, state.relationships[owner].trust + 1)
		state.event_history.append(id)

static func rendered_lines(state: Dictionary, event: Dictionary, master = null) -> Array:
	var lines: Array = event.lines.duplicate(true)
	var cameo: Dictionary = event.get("cameos", {}).get(state.focus_character_id, {})
	lines.append_array(cameo.get(state.route_mode, []).duplicate(true))
	# One mutually exclusive variant per group; special entry state before P.
	for group in event.get("result_variants", []):
		for variant in group.variants:
			if matches(state, variant.requires):
				lines.append_array(variant.lines.duplicate(true))
				break
	if event.event_id == YEAR_ALBUM and master != null:
		var completed: Dictionary = state.story.completed
		if completed.has(YEAR_ALBUM):
			return completed[YEAR_ALBUM].lines.duplicate(true)
		var ids: Array = completed.keys()
		ids.sort_custom(func(a, b):
			var left_day: int = completed[a].day
			var right_day: int = completed[b].day
			if left_day != right_day: return left_day < right_day
			var left_order: int = state.event_history.find(a)
			var right_order: int = state.event_history.find(b)
			return a < b if left_order == right_order else left_order < right_order)
		for id in ids:
			if not master.events.has(id): continue
			var entry: Dictionary = event.lines[0].duplicate()
			entry.text = "%s　%s" % [completed[id].date, master.events[id].title]
			lines.insert(lines.size() - 1, entry)
	return lines

static func begin_pending(state: Dictionary, master) -> void:
	if state.phase not in ["daily_result", "match_result"] or not state.story.active.is_empty(): return
	if state.pending_events.is_empty(): return
	state.pending_events.sort_custom(func(a, b):
		var left: Dictionary = master.events[a]
		var right: Dictionary = master.events[b]
		return left.priority > right.priority if left.priority != right.priority else a < b)
	while not state.pending_events.is_empty():
		var id: String = state.pending_events.pop_front()
		var event: Dictionary = master.events[id]
		if not eligible(state, event, master):
			state.story.deferrals.append({"event_id": id, "day": state.day, "reason": "条件を再確認し、次の交流で再提示"})
			continue
		state.story.resume_phase = state.phase
		state.story.active = {"event_id": id, "stage": "lines", "index": 0, "choice_id": "", "lines": rendered_lines(state, event, master)}
		state.phase = "event"
		return

static func queue_fixed(state: Dictionary, master) -> void:
	var today := date(state, master)
	var album: Dictionary = master.events.get(YEAR_ALBUM, {})
	for event in master.events.values():
		var fixed := false
		match event.type:
			"ending": fixed = state.story.ending.is_empty() and (album.is_empty() or today >= album.window.start)
			"seasonal", "lover", "buddy":
				fixed = (event.slot == "fixed" or today == event.get("guarantee_day", "")) and not state.phase in ["match_ready", "match", "tournament_ready"]
		if fixed and eligible(state, event, master) and event.event_id not in state.pending_events:
			state.pending_events.append(event.event_id)
		if event.event_id == OUTING_INTRO: continue
		if event.window.on_expire != "notify_and_skip" or state.story.completed.has(event.event_id): continue
		if event.event_id in state.youth.seasonal.skipped_by_migration: continue
		var deadline: String = event.get("guarantee_day", event.window.end)
		if today <= deadline or not matches(state, event.requires): continue
		if not state.story.deferrals.any(func(entry): return entry.event_id == event.event_id and entry.reason == "期限終了"):
			state.story.deferrals.append({"event_id": event.event_id, "day": state.day, "reason": "期限終了"})

static func advance(state: Dictionary, master) -> String:
	if state.phase != "event" or state.story.active.is_empty(): return "会話中ではありません。"
	var active: Dictionary = state.story.active
	if active.stage == "choices": return "返答を選んでください。"
	active.index = int(active.index) + 1
	if active.index < active.lines.size(): return ""
	var event: Dictionary = master.events[active.event_id]
	if active.stage == "lines" and not event.choices.is_empty():
		active.stage = "choices"
		active.index = 0
		return ""
	return complete(state, event, master)

static func choose(state: Dictionary, choice_id: String, master) -> String:
	if state.phase != "event" or state.story.active.get("stage") != "choices": return "選択肢の場面ではありません。"
	var active: Dictionary = state.story.active
	var event: Dictionary = master.events[active.event_id]
	for choice in event.choices:
		if choice.choice_id != choice_id: continue
		if not matches(state, choice.requires): return choice.get("unavailable", "今はこの返答を選べません。")
		active.choice_id = choice_id
		active.stage = "response"
		active.index = 0
		active.lines = choice.response_lines.duplicate(true)
		return ""
	return "返答IDが不正です。"

static func apply_effect(state: Dictionary, effect: Dictionary) -> void:
	var owner: String = effect.get("owner_id", "")
	match effect.op:
		"relationship":
			state.relationships[owner][effect.stat] = clampf(state.relationships[owner][effect.stat] + effect.delta, 0, 100)
		"flag": state.story.flags[effect.key] = effect.value
		"growth": state.relationships[owner].growth_status = effect.value
		"romance":
			state.relationships[owner].romance_status = effect.value
			if effect.value == "accepted":
				state.story.flags.erase(owner + "_reconsider_requested")
				state.youth.lover.owner_id = owner
				state.youth.lover.accepted_day = state.day
		"friendship":
			state.relationships[owner].friendship_status = effect.value
			if effect.value == "promised":
				state.youth.buddy.owner_id = owner
				state.youth.buddy.promised_day = state.day
		"skill_task": state.skills[owner].skill_task = effect.value
		"learn":
			state.skills[owner].learned = true
			state.skills[owner].skill_task = "completed"
		"reconsider":
			state.story.route_history.append({"day": state.day, "owner": owner, "mode": "friendship", "reason": "mutual_consent", "previous_romance": state.relationships[owner].romance_status})
			state.relationships[owner].romance_status = "reconsidering"
			state.route_mode = "friendship"

static func complete(state: Dictionary, event: Dictionary, master) -> String:
	var active: Dictionary = state.story.active
	if event.type == "outing_scene":
		state.story.active = {}
		state.phase = state.story.resume_phase
		begin_pending(state, master)
		return ""
	for choice in event.choices:
		if choice.choice_id == active.choice_id:
			for effect in choice.effects: apply_effect(state, effect)
	for effect in event.effects: apply_effect(state, effect)
	var response: Array = []
	for choice in event.choices:
		if choice.choice_id == active.choice_id: response = choice.response_lines.duplicate(true)
	state.story.completed[event.event_id] = {"day": state.day, "date": date(state, master), "choice_id": active.choice_id, "lines":rendered_lines(state, event, master), "response_lines":response,"view_context":{"T":state.summer.T,"P":state.summer.personal[event.owner_id].P if event.owner_id != "" else null}}
	if event.type in ["lover", "buddy"]:
		state.youth[event.type].events_read.append(event.event_id)
		for stat in Youth.STATS:
			if stat == "affection" and event.type == "buddy": continue
			state.relationships[event.owner_id][stat] = minf(100, state.relationships[event.owner_id][stat] + master.tables.youth_rules[0].period_gain[stat])
	if event.type == "seasonal":
		state.youth.seasonal.read[event.event_id] = state.day
		for suffix in event.get("focus_chain", []):
			var chained: Dictionary = master.events.get("EV_" + state.focus_character_id + "_" + suffix, {})
			if not chained.is_empty() and eligible(state, chained, master):
				state.pending_events.erase(chained.event_id)
				state.story.active = {"event_id": chained.event_id, "stage": "lines", "index": 0, "choice_id": "", "lines": rendered_lines(state, chained, master)}
				return ""
	if event.event_id not in state.event_history:
		state.event_history.append(event.event_id)
	if event.type == "ending":
		var owner: String = event.owner_id
		var p: String = str(state.summer.personal[owner].P) if owner != "" else "none"
		state.story.ending = {"id": "%s_%s_%s" % [event.ending_id, state.summer.T, p], "event_id": event.event_id,
			"owner_id": owner, "mode": state.route_mode, "T": state.summer.T, "P": p,
			"G": state.relationships[owner].growth_status if owner != "" else "not_applicable", "date": date(state, master),
			"success": event.get("success", false), "choice_id": active.choice_id}
		state.story.ending_read = true
	state.story.active = {}
	state.phase = state.story.resume_phase
	begin_pending(state, master)
	return ""
