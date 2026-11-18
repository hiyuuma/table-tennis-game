extends SceneTree
const Master = preload("res://src/infrastructure/master_data.gd")
const Bot = preload("res://tests/calendar_bot.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const Validator = preload("res://src/infrastructure/state_validator.gd")
const Session = preload("res://src/application/game_session.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Annual = preload("res://src/domain/annual_service.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const State = preload("res://src/domain/game_state.gd")
var master = Master.new()
var failures: Array = []
var checks := 0
var saves: Array = []
var paths: Array = []
var baselines := {}
var variants: Array = []
var condition_cases: Array = []

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, detail: String) -> void:
	checks += 1
	if not value:
		failures.append(detail)
		printerr("FAIL ", detail)

func canonical(s: Dictionary) -> String:
	return Save.encode(JSON.parse_string(Save.encode(s)))

func write_report(path: String, data) -> void:
	var file := FileAccess.open("res://../reports/" + path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  ", true, true) + "\n")

func restore_checkpoint(bot, label: String) -> void:
	var repo := Save.new(master, "user://m2_test_saves")
	var before := canonical(bot.session.state)
	var stored := repo.save("manual1", bot.session.state)
	check(stored.ok, label + " native save: " + str(stored.get("error", "")))
	if not stored.ok: return
	var restored := repo.read("manual1")
	check(restored.ok, label + " native read")
	if not restored.ok: return
	check(before == canonical(restored.state), label + " entire state + RNG round trip")
	if before != canonical(restored.state):
		for key in bot.session.state:
			if canonical({"v":bot.session.state[key]}) != canonical({"v":restored.state[key]}):
				print("ROUND TRIP FIELD ", label, " ", key)
		write_report("save_roundtrip_before.json", bot.session.state)
		write_report("save_roundtrip_after.json", restored.state)
	var peer := Session.new(master)
	peer.state = restored.state
	var cmd: Dictionary = bot.session.command("advance_event")
	if bot.session.state.phase == "event" and bot.session.state.story.active.stage != "choices":
		var trial := Session.new(master)
		trial.state = bot.session.state.duplicate(true)
		check(trial.dispatch(cmd).ok and peer.dispatch(cmd).ok, label + " resume command")
		check(canonical(trial.state) == canonical(peer.state), label + " next command deterministic")
	bot.session.state = restored.state
	saves.append({"route":label,"date":Story.date(restored.state, master),"phase":restored.state.phase,"active":restored.state.story.active,"bytes":before.to_utf8_buffer().size(),"sha256":before.sha256_text(),"status":"PASS"})

func run_path(owner: String, mode: String) -> void:
	var bot := Bot.new(master, owner, mode)
	var route: String = "RT" + owner.substr(1) + ("_R" if mode == "romance" else "_F")
	print("PLAY ", route)
	var checkpointed := {}
	var frozen := ""
	for i in range(10000):
		var s: Dictionary = bot.session.state
		if s.phase == "year_complete" or bot.error != "": break
		if s.phase == "planning" and s.day == 153:
			baselines[route] = s.duplicate(true)
			frozen = canonical(s.summer)
		if s.phase == "event" and s.story.active.event_id == "EV_%s_%s_02" % [owner, "R" if mode == "romance" else "F"]:
			var stage: String = s.story.active.stage
			if not checkpointed.has(stage):
				restore_checkpoint(bot, route + ":" + stage)
				checkpointed[stage] = true
		if not bot.step(): break
		if i % 100 == 0: await process_frame
	var s: Dictionary = bot.session.state
	check(bot.error == "", route + ": " + bot.error)
	check(s.day == 365 and s.phase == "year_complete", route + " calendar finished")
	check(s.story.ending_read and s.story.ending.get("success", false), route + " successful ending read")
	check(s.story.ending.get("mode") == mode, route + " independent mode ending")
	check(checkpointed.size() == 3, route + " saved lines, choices, response")
	check(Story.common_count(s, owner) == 6, route + " common six read")
	check(s.skills[owner].learned, route + " skill learned")
	check(frozen == canonical(s.summer), route + " summer unchanged after August")
	check(Validator.validate(s, master) == "", route + " final state: " + Validator.validate(s, master))
	check(s.competition_records.all(func(r): return r.owner_id != "C24"), route + " manager has no competition record")
	var used := false
	for record in s.practice_records:
		for skill in record.get("skill_history", []):
			if skill.owner_id == owner: used = true
	check(used, route + " skill activated in actual calendar match")
	restore_checkpoint(bot, route + ":year_complete")
	var evidence: Dictionary = bot.evidence()
	write_report("playthrough_" + route + ".json", evidence)
	paths.append({"route_id":route,"status":"PASS" if bot.error == "" and s.story.ending.get("success", false) and s.day == 365 else "FAIL", "evidence":"reports/playthrough_" + route + ".json", "command_count":bot.commands.size(),"read_lines":bot.transcript.size(),"ending":s.story.ending,"choices":bot.choices})

func result_fixture(base: Dictionary, owner: String, t: int, p: int) -> Dictionary:
	# CONDITION TEST ONLY: legal synthetic standings, not a played bracket.
	var s: Dictionary = base.duplicate(true)
	s.summer.frozen = false
	s.summer.frozen_date = ""
	s.year.tournaments = []
	var prefecture_champion := "SCH_SHIOKAZE" if t >= 2 else "NPCSCH_01"
	var rank := 1 if t >= 2 else (8 if t == 1 else 32)
	s.year.school_results = [{"id":"FIX_PREF", "discipline":"team", "date":"Y1-06-15", "champion":prefecture_champion,"ranks":{"SCH_SHIOKAZE":rank,"SCH_A":16,"NPCSCH_01":1 if t < 2 else 2},"matches":[]}]
	var national_ranks := {prefecture_champion:1 if t == 3 else 8, "NPCSCH_02":2 if t == 3 else 1}
	s.year.school_results.append({"id":"FIX_NAT", "discipline":"team","date":"Y1-08-10","champion":"SCH_SHIOKAZE" if t == 3 else "NPCSCH_02","ranks":national_ranks,"matches":[]})
	check(Ledger.record_team_summary(s, {"school_id":"SCH_SHIOKAZE","discipline":"team","entry_status":"played","national_champion":t == 3,"national_qualified":t >= 2,"prefecture_rank":rank,"evidence_ids":["FIX_PREF","FIX_NAT"]}) == "", "fixture team accepted")
	if owner == "C24":
		if p == 0:
			s.year.analysis_reports = s.year.analysis_reports.slice(0, 1)
			s.year.analysis_reports[0].verified = false
			s.year.analysis_reports[0].verification = []
			s.year.analysis_stage = 1
		if p < 2: s.year.explanations = []
		if p == 1: s.year.analysis_stage = 4
		s.year.support_prepared = p > 0
		s.activity_records = s.year.analysis_reports.duplicate(true) + s.year.explanations.duplicate(true)
	else:
		s.competition_records = s.competition_records.filter(func(r): return r.owner_id != owner)
		var wins := 0 if p == 0 else (1 if p == 1 else 3)
		var opponents: Array = []
		for i in range(wins + 1): opponents.append("SUP_%02d_1" % (i + 1))
		var record := {"id":"FIX_SINGLES_" + owner,"event_id":"SUMMER_SINGLES","series_id":"SUMMER_SINGLES","owner_id":owner,"school_id":master.person(owner).school_id,"discipline":"singles","entry_status":"played","outcome":"eliminated","opponent_ids":opponents,"actual_wins":wins,"official":true,"season":"summer","prefecture_rank":32 if p == 0 else (16 if p == 1 else 4)}
		check(Ledger.add_competition(s, record, master) == "", "fixture personal accepted")
	for id in master.annual.owners:
		check(Ledger.record_personal_evaluation(s, id, Annual.evaluation(s, id, master), master) == "", "automatic fixture P " + id)
	check(Ledger.freeze_summer(s, "Y1-08-31", master.annual.owners) == "", "fixture freeze")
	check(Validator.validate(s, master) == "", "legal result fixture: " + Validator.validate(s, master))
	check(s.summer.T == "T%d" % t and s.summer.personal[owner].P == "P%d" % p, "result fixture automatic classification")
	return s

func condition_tests() -> void:
	print("CONDITION TESTS (state fixtures; not reachability)")
	for owner in ["C05", "C14", "C24"]:
		var route: String = "RT" + owner.substr(1) + "_R"
		if not baselines.has(route): continue
		var base: Dictionary = baselines[route]
		for t in range(4):
			for p in range(3):
				var s := result_fixture(base, owner, t, p)
				for suffix in ["COMMON_05", "R_02", "F_02", "END_R", "END_F"]:
					var id: String = "EV_" + owner + "_" + suffix
					var text_lines: Array = Story.rendered_lines(s, master.events[id]).map(func(line): return line.text)
					variants.append({"owner_id":owner,"event_id":id,"T":s.summer.T,"P":s.summer.personal[owner].P,"lines":text_lines,"legality":"Validator PASS; synthetic standings + automatic profile evaluation","evidence":s.summer.personal[owner].evidence,"team":s.summer.team})
		for suffix in ["COMMON_05", "R_02", "F_02", "END_R", "END_F"]:
			var id: String = "EV_" + owner + "_" + suffix
			var group: Array = variants.filter(func(v): return v.event_id == id)
			for t in range(4):
				check(group[t * 3].lines != group[t * 3 + 1].lines and group[t * 3 + 1].lines != group[t * 3 + 2].lines, id + " P-only change at fixed T")
			for p in range(3):
				for t in range(3): check(group[t * 3 + p].lines != group[(t + 1) * 3 + p].lines, id + " T-only change at fixed P")
		var fixture: Dictionary = base.duplicate(true)
		fixture.focus_character_id = ""
		fixture.route_mode = "unselected"
		fixture.story.route_history = []
		fixture.day = 29
		check(Story.route_error(fixture, owner, "romance", master) != "", "before May denied")
		fixture.day = 30
		check(Story.select_route(fixture, owner, "romance", master) == "", "May explicit route")
		check(fixture.relationships[owner].romance_status == "not_confessed", "route is not confession")
		check(Story.select_route(fixture, owner, "friendship", master) != "", "second route denied")
		fixture.focus_character_id = ""
		fixture.route_mode = "unselected"
		fixture.day = 182
		check(Story.route_error(fixture, owner, "friendship", master) == "", "September 30 allowed")
		fixture.day = 183
		check(Story.route_error(fixture, owner, "friendship", master) != "", "October 1 denied")
		fixture = base.duplicate(true)
		check(Story.skill_ready(fixture, owner, master), owner + " task ready")
		fixture.relationships[owner].bond = 59
		check(not Story.skill_ready(fixture, owner, master), owner + " bond boundary")
		fixture.relationships[owner].bond = 60
		fixture.relationships[owner].trust = 49
		check(not Story.skill_ready(fixture, owner, master), owner + " trust boundary")
		fixture = base.duplicate(true)
		fixture.skills[owner].skill_task = "not_started"
		check(not Story.skill_ready(fixture, owner, master), owner + " task is separate from G")
		fixture = base.duplicate(true)
		if owner == "C05": fixture.year.training_days.TR_TACTICS = 4
		elif owner == "C14": fixture.year.rival_training_days = 4
		else: fixture.year.analysis_reports = fixture.year.analysis_reports.slice(0, 1)
		check(not Story.skill_ready(fixture, owner, master), owner + " task boundary")
		var effects: Array = []
		for mode in ["romance", "friendship", "unselected"]:
			fixture = base.duplicate(true)
			fixture.route_mode = mode
			if mode == "unselected":
				fixture.focus_character_id = ""
				fixture.story.route_history = []
			fixture.phase = "match"
			fixture.match = MatchSim.create_pairs(fixture, master, ["C05", "C10"] if owner == "C14" else ["C05"], ["C14", "C15"] if owner == "C14" else ["C14"])
			for i in range(4): MatchSim.point(fixture, master)
			# Reset just the AI use for the isolated condition comparison.
			fixture.match.skill_used = {}
			fixture.match.active_skills = []
			fixture.match.away_cp = 3
			fixture.match.cp = 3
			if owner == "C14": check(Skill.unavailable(fixture, owner, master) != "", "opponent is not player-controlled")
			check(Skill.apply(fixture, owner, master, owner == "C14") == "", owner + " apply " + mode)
			effects.append(fixture.match.active_skills.duplicate(true))
			check(Skill.apply(fixture, owner, master, owner == "C14") != "", owner + " once per encounter")
		check(effects[0] == effects[1] and effects[1] == effects[2], owner + " same skill performance R/F/unselected")
		fixture.match.skill_used = {}
		fixture.match.support_used = false
		fixture.match.cp = 1
		fixture.match.away_cp = 1
		check(Skill.unavailable(fixture, owner, master, owner == "C14") != "", owner + " CP1 denied")
		fixture.match.cp = 3
		fixture.match.away_cp = 3
		if owner == "C14":
			fixture.match.coordination[1] = 49
			check(Skill.unavailable(fixture, owner, master, true) != "", "pair coordination 49 denied")
			fixture.match.coordination[1] = 50
			fixture.match.agreed[1] = false
			check(Skill.unavailable(fixture, owner, master, true) != "", "pair requires agreement")
		if owner == "C24":
			fixture.match.point_index = 3
			check(Skill.unavailable(fixture, owner, master) != "", "support needs four observed points")
			fixture.match.point_index = 4
			fixture.year.support_attending = false
			check(Skill.unavailable(fixture, owner, master) != "", "support requires attendance")
		var session := Session.new(master)
		session.state = base.duplicate(true)
		session.state.day = 274
		check(session.dispatch(session.command("request_friendship")).ok, "December 31 reconsider request")
		check(session.state.route_mode == "romance", "request alone never switches")
		var event: Dictionary = master.events["EV_" + owner + "_RECONSIDER"]
		session.state.pending_events.append(event.event_id)
		session.state.phase = "daily_result"
		Story.begin_pending(session.state, master)
		while session.state.story.active.stage == "lines": session.dispatch(session.command("advance_event"))
		var pending_state: Dictionary = session.state.duplicate(true)
		check(session.dispatch(session.command("choose_event", {"choice_id":"wait"})).ok, "reconsider without consent")
		while session.state.phase == "event": session.dispatch(session.command("advance_event"))
		check(session.state.route_mode == "romance", "no consent preserves romance route")
		session.state = pending_state
		session.dispatch(session.command("choose_event", {"choice_id":"consent"}))
		while session.state.phase == "event": session.dispatch(session.command("advance_event"))
		check(session.state.route_mode == "friendship" and session.state.relationships[owner].friendship_status == "not_promised", "consent switches route without auto-success")
		session.state = base.duplicate(true)
		session.state.day = 275
		check(not session.dispatch(session.command("request_friendship")).ok, "January 1 reconsider denied")
		var bad := base.duplicate(true)
		bad.year.school_results[1].ranks.SCH_A = 8
		bad.year.school_results[1].ranks.SCH_SHIOKAZE = 8
		check(Validator.validate(bad, master) != "", "single prefecture slot rejects both schools")
		bad = base.duplicate(true)
		bad.pending_events = ["EV_MISSING"]
		check(Validator.validate(bad, master) != "", "unknown pending event rejected")
		bad = base.duplicate(true)
		bad.year.school_results = [null]
		check(Validator.validate(bad, master) != "", "malformed school record rejected")
		# An unsuccessful confession is independent of both route choice and friendship.
		session.state = base.duplicate(true)
		session.state.day = 214
		session.state.story.flags[owner + "_romance_key"] = true
		var confession: Dictionary = master.events["EV_" + owner + "_R_03"]
		session.state.story.active = {"event_id":confession.event_id,"stage":"choices","index":0,"choice_id":"","lines":Story.rendered_lines(session.state, confession)}
		session.state.phase = "event"
		check(session.dispatch(session.command("choose_event", {"choice_id":"hold"})).ok, "confession hold choice")
		while session.state.phase == "event": session.dispatch(session.command("advance_event"))
		check(session.state.relationships[owner].romance_status == "declined" and session.state.relationships[owner].friendship_status == "not_promised", "no automatic friendship after declined confession")
		session.state.day = 364
		session.state.phase = "daily_result"
		Story.queue_fixed(session.state, master)
		check(session.state.pending_events.size() == 1 and session.state.pending_events[0] == "EV_" + owner + "_END_R_OPEN", "one explicit unfinished ending")
		Story.begin_pending(session.state, master)
		while session.state.phase == "event": session.dispatch(session.command("advance_event"))
		check(session.state.story.ending_read and not session.state.story.ending.success, "unfinished ending resolved")
		# Queue priority, explicit defer, and once-only effects.
		session.state = base.duplicate(true)
		session.state.day = 364
		session.state.phase = "daily_result"
		session.state.pending_events = ["EV_" + owner + "_COMMON_05", "EV_" + owner + "_END_R_OPEN"]
		Story.begin_pending(session.state, master)
		check(session.state.story.active.event_id.ends_with("END_R_OPEN"), "ending has priority over common visit")
		session.state = base.duplicate(true)
		session.state.phase = "daily_result"
		session.state.pending_events = ["EV_" + owner + "_COMMON_05"]
		Story.begin_pending(session.state, master)
		var defer_command: Dictionary = session.command("defer_event")
		check(session.dispatch(defer_command).ok and session.state.pending_events.size() == 1, "event defers with reason")
		check(session.dispatch(defer_command).get("duplicate", false) and session.state.pending_events.size() == 1, "defer retransmit idempotent")
		check(session.dispatch(session.command("next_day")).ok, "deferred event does not block calendar")
		var plan := State.training_plan()
		plan.primary = "TR_REST"
		plan.secondary = ""
		var actions: Array = []
		for slot in preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(session.state.day)], master): actions.append("rest")
		session.dispatch(session.command("plan_actions", {"actions":actions,"night":"journal"}))
		session.dispatch(session.command("plan_training", plan))
		check(session.dispatch(session.command("resolve_day")).ok and session.state.phase == "event", "deferred event resumes next day without second visit")
		condition_cases.append({"owner_id":owner,"classification":"condition tests with state fixtures, not calendar reachability","checks":["T/P independent","route dates","skill boundaries/equality","reconsider consent/deadline","invalid saves"]})
	if baselines.has("RT24_R"):
		var comparison: Array = []
		for enabled in [false, true]:
			var session := Session.new(master)
			session.state = baselines.RT24_R.duplicate(true)
			session.state.skills.C24.learned = enabled
			# Condition fixture below the attribute cap; the real September bot is already at 100.
			session.state.players.C05.attributes.tactics = 50.0
			var plan := State.training_plan()
			plan.primary = "TR_TACTICS"
			plan.secondary = "TR_REVIEW"
			session.dispatch(session.command("plan_actions", {"actions":["analyze"],"night":"journal"}))
			session.dispatch(session.command("plan_training", plan))
			check(session.dispatch(session.command("resolve_day")).ok, "manager growth comparison legal daily transaction")
			comparison.append(session.state)
		check(comparison[1].daily_history.back().manager_bonus == 0.06 and comparison[0].daily_history.back().manager_bonus == 0, "manager support enters training calculation")
		check(comparison[1].players.C05.attributes.tactics > comparison[0].players.C05.attributes.tactics, "manager training changes actual growth")
		check(comparison[1].players.C14 == comparison[0].players.C14, "other school growth independent from manager support")
	write_report("m2_result_variants.json", {"method":"CONDITION_TEST_ONLY; calendar baseline copied; synthetic lawful standings/jobs; automatic profile evaluation; not additional reachability evidence","variants":variants})

func run() -> void:
	check(master.load_all() == "", "masters load")
	for owner in ["C05", "C14", "C24"]:
		for mode in ["romance", "friendship"]: await run_path(owner, mode)
	condition_tests()
	write_report("m2_playthroughs.json", {"method":"calendar_commands_only; new game -> command/dispatch -> save/read restoration only", "paths":paths,"saves":saves,"content_version":master.manifest.content_version})
	write_report("m2_tests.json", {"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"failures":failures,"condition_cases":condition_cases,"content_version":master.manifest.content_version})
	print("M2 RESULT ", "PASS" if failures.is_empty() else "FAIL", " ", checks, " assertions")
	quit(0 if failures.is_empty() else 1)
