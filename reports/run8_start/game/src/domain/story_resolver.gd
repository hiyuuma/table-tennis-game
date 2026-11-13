extends RefCounted
const Skill = preload("res://src/domain/skill_service.gd")
## Declarative facts and allowlisted effects. Text is never executable.

static func date(state: Dictionary, master) -> String:
	return master.tables.calendar[mini(int(state.day), 364)].id

static func fact(state: Dictionary, key: String):
	var parts := key.split(".")
	match parts[0]:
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
	if state.story.completed.has(event.event_id): return false
	var today := date(state, master)
	if today < event.window.start: return false
	if today > event.window.end and event.window.on_expire != "reschedule_equivalent": return false
	if not matches(state, event.requires): return false
	if event.type == "skill" and event.get("learn", false):
		return skill_ready(state, event.owner_id, master)
	return true

static func skill_ready(state: Dictionary, owner: String, master) -> bool:
	return Skill.ready(state, owner, master)

static func candidates(state: Dictionary, owner: String, master) -> Array:
	var found: Array = []
	for event in master.events.values():
		if event.owner_id == owner and event.slot == "major" and eligible(state, event, master): found.append(event)
	found.sort_custom(func(a, b): return a.priority > b.priority if a.priority != b.priority else a.event_id < b.event_id)
	return found

static func reserve_visit(state: Dictionary, owner: String, master) -> void:
	for event in candidates(state, owner, master):
		if event.event_id not in state.pending_events:
			state.pending_events.append(event.event_id)
			return
	# Finite, once per daily transaction; does not count as a scripted common event.
	var id := "contact:%d:%s" % [state.day, owner]
	if id not in state.event_history:
		state.relationships[owner].bond = minf(100, state.relationships[owner].bond + 1)
		state.relationships[owner].trust = minf(100, state.relationships[owner].trust + 1)
		state.event_history.append(id)

static func rendered_lines(state: Dictionary, event: Dictionary) -> Array:
	var lines: Array = event.lines.duplicate(true)
	# One mutually exclusive variant per group; special entry state before P.
	for group in event.get("result_variants", []):
		for variant in group.variants:
			if matches(state, variant.requires):
				lines.append_array(variant.lines.duplicate(true))
				break
	return lines

static func begin_pending(state: Dictionary, master) -> void:
	if state.phase not in ["daily_result", "match_result"] or not state.story.active.is_empty(): return
	if state.pending_events.is_empty(): return
	state.pending_events.sort_custom(func(a, b): return master.events[a].priority > master.events[b].priority)
	while not state.pending_events.is_empty():
		var id: String = state.pending_events.pop_front()
		var event: Dictionary = master.events[id]
		if not eligible(state, event, master):
			state.story.deferrals.append({"event_id": id, "day": state.day, "reason": "条件を再確認し、次の交流で再提示"})
			continue
		state.story.resume_phase = state.phase
		state.story.active = {"event_id": id, "stage": "lines", "index": 0, "choice_id": "", "lines": rendered_lines(state, event)}
		state.phase = "event"
		return

static func queue_endings(state: Dictionary, master) -> void:
	if not state.story.ending.is_empty(): return
	for event in master.events.values():
		if event.type == "ending" and eligible(state, event, master):
			if event.event_id not in state.pending_events: state.pending_events.append(event.event_id)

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
		"romance": state.relationships[owner].romance_status = effect.value
		"friendship": state.relationships[owner].friendship_status = effect.value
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
	for choice in event.choices:
		if choice.choice_id == active.choice_id:
			for effect in choice.effects: apply_effect(state, effect)
	for effect in event.effects: apply_effect(state, effect)
	var response: Array = []
	for choice in event.choices:
		if choice.choice_id == active.choice_id: response = choice.response_lines.duplicate(true)
	state.story.completed[event.event_id] = {"day": state.day, "date": date(state, master), "choice_id": active.choice_id, "lines":rendered_lines(state, event), "response_lines":response,"view_context":{"T":state.summer.T,"P":state.summer.personal[event.owner_id].P if event.owner_id != "" else null}}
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
