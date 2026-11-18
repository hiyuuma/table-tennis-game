extends RefCounted
## All progression uses the public command API. No condition/state injection.
const Session = preload("res://src/application/game_session.gd")
const State = preload("res://src/domain/game_state.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Skill = preload("res://src/domain/skill_service.gd")
var session
var master
var owner: String
var mode: String
var error := ""
var commands: Array = []
var transcript: Array = []
var choices: Array = []
var overrides := {}
var skip_route := false
var input_seed: int

func _init(data, character: String = "C05", route: String = "romance", seed_value: int = 20261111) -> void:
	master = data
	input_seed = seed_value
	owner = character
	mode = route
	session = Session.new(master, seed_value)

func send(kind: String, payload: Dictionary = {}) -> bool:
	var cmd: Dictionary = session.command(kind, payload)
	var result: Dictionary = session.dispatch(cmd)
	commands.append(cmd)
	if not result.ok: error = "%s %s: %s" % [Story.date(session.state, master), kind, result.error]
	return result.ok

func step() -> bool:
	if error != "" or session.state.phase == "year_complete": return false
	var s: Dictionary = session.state
	match s.phase:
		"planning":
			if not skip_route and s.focus_character_id == "" and Story.route_error(s, owner, mode, master) == "":
				return send("select_route", {"owner_id":owner, "mode":mode})
			if s.plan.night.is_empty():
				var actions: Array = []
				var can_visit: bool = not Story.candidates(s, owner, master).is_empty()
				for slot in range(preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(s.day)], master)):
					if slot == 0 and can_visit: actions.append("visit_" + owner)
					elif s.year.analysis_stage < 6: actions.append("analysis_work")
					else: actions.append("coach" if slot == 0 else "rest")
				return send("plan_actions", {"actions":actions, "night":"prepare"})
			if s.plan.training.is_empty():
				var plan := State.training_plan()
				plan.primary = "TR_TACTICS"
				plan.secondary = "TR_REVIEW"
				plan.intensity = "light"
				# Rest before exchanges and whenever fatigue reaches 65.
				if s.players.C05.fatigue >= 65 or int(s.day) in [5, 104, 227]:
					plan.primary = "TR_REST"
					plan.secondary = ""
				return send("plan_training", plan)
			return send("resolve_day")
		"tournament_ready": return send("advance_tournament")
		"event":
			var active: Dictionary = s.story.active
			var event: Dictionary = master.events[active.event_id]
			if active.stage == "choices":
				var desired: String = overrides.get(event.event_id, "")
				if desired == "" and event.event_id.ends_with("COMMON_04"): desired = "interest" if mode == "romance" else "friend"
				for choice in event.choices:
					if (desired == "" or choice.choice_id == desired) and Story.matches(s, choice.requires):
						choices.append({"date":Story.date(s, master), "event_id":event.event_id, "choice_id":choice.choice_id, "text":choice.label})
						return send("choose_event", {"choice_id":choice.choice_id})
				error = "No legal choice: " + event.event_id + " / " + desired
				return false
			var line: Dictionary = active.lines[int(active.index)]
			transcript.append({"date":Story.date(s, master), "event_id":event.event_id, "stage":active.stage, "index":active.index, "speaker_id":line.speaker_id, "text":line.text})
			return send("advance_event")
		"match_ready":
			return send("start_match")
		"match":
			for id in ["C05", "C24"]:
				if Skill.unavailable(s, id, master) == "": return send("skill", {"owner_id":id})
			return send("point")
		"daily_result", "match_result": return send("next_day")
	error = "Unsupported phase: " + str(s.phase)
	return false

func until(predicate: Callable, limit: int = 10000) -> bool:
	for i in range(limit):
		if predicate.call(session.state): return true
		if not step(): return predicate.call(session.state)
	error = "Bot command limit"
	return false

func evidence() -> Dictionary:
	var s: Dictionary = session.state
	return {"method":"calendar_commands_only", "input_seed":input_seed, "rng_initial_state":s.rng.seed, "owner_id":owner, "mode":mode, "command_count":commands.size(), "commands":commands,
		"choices":choices, "completed_events":s.story.completed, "ending":s.story.ending, "ending_read":s.story.ending_read, "final_day":s.day,
		"phase":s.phase, "T":s.summer.T, "P":s.summer.personal[owner].P, "G":s.relationships[owner].growth_status,
		"transcript":transcript, "skill":s.skills[owner], "practice_records":s.practice_records, "error":error}
