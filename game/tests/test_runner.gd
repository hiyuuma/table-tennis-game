extends SceneTree
const Master = preload("res://src/infrastructure/master_data.gd")
const Session = preload("res://src/application/game_session.gd")
const State = preload("res://src/domain/game_state.gd")
const Training = preload("res://src/domain/training_resolver.gd")
const Rules = preload("res://src/domain/match_rules.gd")
const MatchSim = preload("res://src/domain/match_simulator.gd")
const Cheer = preload("res://src/domain/cheer_resolver.gd")
const Ledger = preload("res://src/domain/result_ledger.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
var master = Master.new()
var checks := 0
var failures: Array = []
var cases: Array = []
var evidence := {}
var current_case := ""

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, detail: String) -> void:
	checks += 1
	if not condition:
		failures.append({"case":current_case, "detail":detail})
		printerr("FAIL ", current_case, ": ", detail)

func begin_case(name: String) -> void:
	current_case = name
	cases.append(name)
	print("TEST ", name)

func send(session, kind: String, payload: Dictionary = {}) -> bool:
	var result: Dictionary = session.dispatch(session.command(kind, payload))
	check(result.ok, "%s: %s" % [kind, result.get("error", "")])
	return result.ok

func finish_events(session) -> void:
	var bot = preload("res://tests/calendar_bot.gd").new(master)
	bot.session = session
	check(bot.until(func(state): return state.phase != "event", 128), "complete queued daily scenes: " + bot.error)

func canonical(s: Dictionary) -> String:
	return JSON.stringify(JSON.parse_string(Save.encode(s)), "", true, true)

func prepare_day(session, action: String = "analyze", plan: Dictionary = {}) -> void:
	var actions: Array = []
	for index in range(preload("res://src/domain/youth_service.gd").slots(master.tables.calendar[int(session.state.day)], master)): actions.append(action)
	send(session, "plan_actions", {"actions":actions, "night":"journal"})
	send(session, "plan_training", State.training_plan() if plan.is_empty() else plan)

func match_session(seed_value: int = 20261111):
	var session = Session.new(master, seed_value)
	# Explicit fixture: this is a unit-test starting state, not calendar reachability.
	session.state.match = MatchSim.create(session.state, master)
	session.state.phase = "match"
	return session

func run_match(session, batch: int = 1, resume_at: int = -1) -> Dictionary:
	var repo = Save.new(master, "user://test_m1_saves")
	var total := 0
	while session.state.phase == "match" and total < 10000:
		for j in range(batch):
			if session.state.phase != "match": break
			var n := int(session.state.match.point_index)
			if n % 18 == 0 and Cheer.unavailable(session.state.match, "calm", session.state.match.home_id, master) == "":
				send(session, "cheer", {"cheer_id":"calm", "target":session.state.match.home_id})
			if n == resume_at:
				var loaded: Dictionary = repo.decode(Save.encode(session.state))
				check(loaded.ok, "mid-match decode")
				if loaded.ok: session.state = loaded.state
			if not send(session, "point"): return session.state
			total += 1
	check(total < 10000 and session.state.phase == "match_result", "match terminates")
	return session.state

func run() -> void:
	begin_case("M0_MASTER_COUNTS_AND_IDENTITIES")
	check(master.load_all() == "", "load hashes and masters")
	if master.tables.is_empty(): quit(1); return
	check(master.tables.characters.size() == 30, "30 characters")
	check(master.home_ids().size() == 12, "12 home players")
	check(master.tables.relationships.size() == 53, "53 relationships")
	check(master.tables.skills.size() == 24, "24 skills")
	check(master.tables.result_profiles.size() == 24, "24 profiles")
	check(master.person("C04").name == "香枦園 琴子", "枦 glyph preserved")
	check(master.person("C24").reading == "くろやなぎ かえでこ", "specified reading preserved")

	begin_case("M1_48_ROUTE_STRUCTURAL_FOUNDATIONS_NOT_PLAYTHROUGHS")
	check(master.tables.routes.size() == 48 and master.tables.route_foundations.size() == 48, "48 route foundations")
	var seen := {}
	for route in master.tables.route_foundations:
		check(not seen.has(route.route_id), "unique route ID")
		seen[route.route_id] = true
		check(not master.person(route.owner_id).is_empty(), "owner reference")
		check(master.find("skills", route.skill_id).owner_id == route.owner_id, "own skill")
		check(master.find("result_profiles", route.result_profile_id).owner_id == route.owner_id, "own objective")
		check(not route.requires_team_victory and not route.requires_nationals and not route.requires_other_romance, "no victory or other-romance dependency")
		check(not route.playthrough_verified, "not claiming real route completion")
	for i in range(2,26): check(seen.has("RT%02d_R" % i) and seen.has("RT%02d_F" % i), "both modes for each owner")
	evidence["route_scope"] = "48 structural references only; 0 authored route playthroughs"

	begin_case("QA01_INDEPENDENT_INPUT_AND_DAY_IDEMPOTENCY")
	var session = Session.new(master)
	var before: Dictionary = session.state.duplicate(true)
	prepare_day(session)
	check(session.state.plan.actions == ["analyze"] and session.state.plan.training.primary == "TR_BASIC", "independent plans")
	var cmd: Dictionary = session.command("resolve_day")
	check(session.dispatch(cmd).ok, "resolve once")
	var after := canonical(session.state)
	check(session.dispatch(cmd).get("duplicate", false), "same command deduplicated")
	check(canonical(session.state) == after, "duplicate has no effects")
	check(not session.dispatch(session.command("resolve_day")).ok, "new ID cannot repeat day")
	check(canonical(session.state) == after, "rejected command is atomic")
	check(session.state.coach.observation == 3.0, "analysis and night both applied")
	check(session.state.players.C05.attributes.receive > before.players.C05.attributes.receive, "team grows while coach analyzes")
	finish_events(session)
	var next: Dictionary = session.command("next_day")
	check(session.dispatch(next).ok, "next day")
	check(session.dispatch(next).get("duplicate", false) and session.state.day == 1, "double next moves just one day")
	check(not session.dispatch({"id":"stale-new-id", "day":0, "revision":0, "kind":"resolve_day", "payload":{}}).ok, "stale day/revision rejected")
	evidence["daily_before"] = before
	evidence["daily_after"] = session.state.duplicate(true)

	begin_case("QA02_TRAINING_FATIGUE_REST_FOCUS_AND_RESERVATION")
	var base: Dictionary = State.create(master).players.C05
	var fresh := base.duplicate(true)
	var tired := base.duplicate(true)
	tired.fatigue = 80.0
	var plan: Dictionary = State.training_plan()
	var fresh_result := Training.resolve(fresh, plan, 0.0, master)
	var tired_result := Training.resolve(tired, plan, 0.0, master)
	check(fresh_result.gains.receive > tired_result.gains.receive, "fatigue reduces growth")
	check(fresh.attributes.receive > 70.0 and fresh.attributes.receive < 71.0, "fraction retained")
	var expected := 2.0 * 0.35 * (1.0 - 70.0 / 120.0)
	check(absf(fresh_result.gains.receive - expected) < 0.00000001, "contract formula")
	var restricted := base.duplicate(true)
	restricted.fatigue = 95.0
	var restricted_result := Training.resolve(restricted, plan, 0.0, master)
	check(restricted.attributes == base.attributes and restricted_result.resting and restricted.fatigue == 50.0, "restriction automatically rests")
	var strong := base.duplicate(true)
	plan.intensity = "strong"
	Training.resolve(strong, plan, 0.0, master)
	check(strong.fatigue > fresh.fatigue, "strong load has fatigue cost")
	session = Session.new(master)
	plan = State.training_plan()
	plan.rest_ids = ["C05"]
	send(session, "reserve_week", plan)
	prepare_day(session, "analyze", plan)
	send(session, "resolve_day")
	check(session.state.players.C05.attributes == base.attributes, "individual rests")
	check(session.state.players.C06.attributes.receive > master.balance.player_initials[4].attributes.receive, "other players train")
	finish_events(session)
	send(session, "next_day")
	check(session.state.plan.training.rest_ids == ["C05"], "reservation carried forward")
	plan.rest_ids = []
	send(session, "plan_training", plan)
	check(session.state.plan.training.rest_ids.is_empty(), "reservation editable")
	var romance := base.duplicate(true)
	var friendship := base.duplicate(true)
	Training.resolve(romance, plan, 0.12, master)
	Training.resolve(friendship, plan, 0.12, master)
	check(romance == friendship, "growth API has no romance dependency")
	check(Training.effective(tired, master).receive < Training.effective(fresh, master).receive, "fatigue affects match capability")
	check(not is_equal_approx(MatchSim.weighted(base.attributes, master.balance.match.style_weights.chop), MatchSim.weighted(base.attributes, master.balance.match.style_weights.attack)), "style weights change evaluation")

	begin_case("QA03_DEUCE_GAME_WIN_AND_SERVICE")
	var m: Dictionary = MatchSim.create(State.create(master), master)
	m.points = [10,10]
	m.games = [2,2]
	check(Rules.server(m, master.rules.match_rules) == 0, "10-10 service")
	check(not Rules.award(m,0,master.rules.match_rules), "11-10 is not game end")
	check(Rules.server(m, master.rules.match_rules) == 1, "deuce service alternates")
	check(not Rules.award(m,1,master.rules.match_rules), "11-11 continues")
	check(not Rules.award(m,0,master.rules.match_rules), "12-11 continues")
	check(Rules.award(m,0,master.rules.match_rules), "13-11 wins")
	check(m.games == [3,2] and m.phase == "finished" and m.winner == 0, "fifth game decides match")
	m = MatchSim.create(State.create(master), master)
	m.points = [1,0]
	check(Rules.server(m,master.rules.match_rules) == 0, "first two serves same")
	m.points = [2,0]
	check(Rules.server(m,master.rules.match_rules) == 1, "switch every two")
	m.points = [10,8]
	check(Rules.award(m,0,master.rules.match_rules) and m.points == [0,0] and m.games == [1,0], "11-8 next game")
	check(Rules.server(m,master.rules.match_rules) == 1, "first server switches per game")

	begin_case("QA05_CHEER_CP_INTERVAL_TARGET_TIMEOUT")
	session = match_session()
	cmd = session.command("cheer", {"cheer_id":"calm", "target":"C05"})
	check(session.dispatch(cmd).ok and session.state.match.cp == 2, "cheer costs 1 from 3")
	check(session.dispatch(cmd).get("duplicate", false) and session.state.match.cp == 2, "cheer double tap")
	check(not session.dispatch(session.command("cheer", {"cheer_id":"calm", "target":"C05"})).ok and session.state.match.cp == 2, "active effect/cooldown blocks")
	send(session,"point")
	check(session.state.match.active_cheer.remaining == 1, "one point left")
	send(session,"point")
	check(session.state.match.active_cheer.is_empty(), "effect expires after two")
	send(session,"cheer", {"cheer_id":"rhythm", "target":"C05"})
	check(session.state.match.cp == 1, "next legal cheer")
	var snapshot := canonical(session.state)
	check(not session.dispatch(session.command("cheer", {"cheer_id":"calm", "target":"C14"})).ok, "opponent intervention denied")
	check(canonical(session.state) == snapshot, "invalid target costs nothing")
	session.state.match.cp = 0
	session.state.match.active_cheer = {}
	session.state.match.next_cheer_point = 0
	check(not session.dispatch(session.command("cheer", {"cheer_id":"calm", "target":"C05"})).ok and session.state.match.cp == 0, "CP0 denied")
	session.state.match.cp = 5
	Cheer.finish_point(session.state.match,true,master)
	check(session.state.match.cp == 5, "CP upper cap")
	send(session,"timeout")
	check(not session.dispatch(session.command("timeout")).ok, "timeout limited to one")
	snapshot = canonical(session.state)
	check(not session.dispatch(session.command("lose_intentionally")).ok and canonical(session.state) == snapshot, "no intentional loss command")

	begin_case("QA06_DETERMINISM_BATCH_SPEED_AND_SAVE_RESUME")
	var normal: Dictionary = run_match(match_session(4351),1)
	var fast: Dictionary = run_match(match_session(4351),4)
	var summary: Dictionary = run_match(match_session(4351),100)
	var resumed: Dictionary = run_match(match_session(4351),4,17)
	check(canonical(normal) == canonical(fast), "same commands with 1/4 point batching")
	check(canonical(normal) == canonical(summary), "same commands with summary batching")
	check(canonical(normal) == canonical(resumed), "midpoint JSON resume exact")
	check(normal.rng.position == normal.match.point_index, "one gameplay draw per point")
	check(normal.visual_rng.position == 0, "presentation never consumes gameplay stream")
	check(normal.summer.T == null and normal.summer.personal.C05.P == null, "practice never changes official results")
	check(normal.practice_records.size() == 2, "both actual participants recorded once")
	evidence["replay"] = normal
	evidence["replay_seed"] = 4351
	evidence["comparison_hashes"] = [canonical(normal).sha256_text(), canonical(fast).sha256_text(), canonical(summary).sha256_text(), canonical(resumed).sha256_text()]
	for seed_value in range(12):
		var generated: Dictionary = run_match(match_session(seed_value),100)
		check(generated.match.games.max() == 3, "3-game winner seed %d" % seed_value)
		for score in generated.match.completed_games: check(score.max() >= 11 and absi(int(score[0])-int(score[1])) >= 2, "valid game margin")

	begin_case("QA17_SAVE_FULL_ROUNDTRIP_BACKUP_AND_REJECT_INVALID")
	var repo = Save.new(master,"user://test_m1_saves")
	var load_result: Dictionary = repo.decode(Save.encode(normal))
	check(load_result.ok, "decode complete state")
	if load_result.ok: check(canonical(normal) == canonical(load_result.state), "all fields/logs/fractions retained")
	var pristine: Dictionary = State.create(master)
	check(repo.save("manual1", pristine).ok, "save first generation")
	check(repo.save("manual1", normal).ok, "atomic replace")
	check(canonical(repo.read("manual1").state) == canonical(normal), "disk current generation")
	check(canonical(repo.read("manual1",true).state) == canonical(pristine), "previous good generation")
	var corrupt := FileAccess.open(repo.slot_path("manual1"),FileAccess.WRITE)
	corrupt.store_string("{corrupt")
	corrupt.close()
	check(not repo.read("manual1").ok, "corruption reported")
	check(repo.read("manual1",true).ok, "backup remains")
	for key in ["bad_version", "bad_id", "bad_range", "bad_cp"]:
		var invalid: Dictionary = normal.duplicate(true)
		match key:
			"bad_version": invalid.save_schema_version = 999
			"bad_id": invalid.players["C99"] = invalid.players.C05
			"bad_range": invalid.players.C05.attributes.serve = 101
			"bad_cp": invalid.match.cp = -1
		check(not repo.decode(Save.encode(invalid)).ok, key)
	check(not repo.decode(" ".repeat(Save.MAX_BYTES + 1)).ok,"oversized input")
	check(not repo.save("../../escape", pristine).ok,"slot traversal rejected")
	for field in pristine:
		var invalid: Dictionary = pristine.duplicate(true)
		invalid[field] = null
		check(not repo.decode(Save.encode(invalid)).ok, "missing/null root field: " + str(field))
	for field in ["owner_id", "opponent_ids", "entry_status", "actual_wins", "official"]:
		var invalid: Dictionary = normal.duplicate(true)
		invalid.practice_records[0][field] = null
		check(not repo.decode(Save.encode(invalid)).ok, "malformed competition: " + str(field))
	var invalid_history: Dictionary = normal.duplicate(true)
	invalid_history.match.first_server = []
	check(not repo.decode(Save.encode(invalid_history)).ok, "invalid nested service field")
	invalid_history = normal.duplicate(true)
	invalid_history.last_plan = {"training":null}
	check(not repo.decode(Save.encode(invalid_history)).ok, "invalid previous plan")
	check(repo.save("manual1", normal).ok and repo.read("manual1",true).ok, "new save does not overwrite backup with corrupt data")
	session = Session.new(master)
	prepare_day(session)
	cmd = session.command("resolve_day")
	session.dispatch(cmd)
	load_result = repo.decode(Save.encode(session.state))
	check(load_result.ok,"day result serializable")
	if load_result.ok:
		session.state = load_result.state
		snapshot = canonical(session.state)
		check(session.dispatch(cmd).get("duplicate",false) and canonical(session.state) == snapshot, "reload cannot reapply day")

	begin_case("QA09_QA11_TP_INDEPENDENT_STORAGE_AND_PARTICIPATION")
	session = Session.new(master)
	var team := {"school_id":"SCH_SHIOKAZE", "discipline":"team", "entry_status":"played", "national_champion":true, "national_qualified":true, "prefecture_rank":1, "evidence_ids":["fixture_national_final"]}
	check(Ledger.record_team_summary(session.state,team) == "", "team T3 fixture")
	var activity := {"kind":master.find("result_profiles","RP24").result_kind, "p1_met":true, "p2_met":true,
		"evidence":[{"owner_id":"C24", "kind":"activity", "id":"fixture_analysis_verified"}]}
	check(Ledger.record_personal_evaluation(session.state,"C24",activity,master) == "", "manager P2 evidence fixture")
	check(session.state.summer.T == "T3" and session.state.summer.personal.C24.P == "P2", "T/P independent slots")
	team.national_champion = false
	team.national_qualified = false
	team.prefecture_rank = 32
	check(Ledger.record_team_summary(session.state,team) == "" and session.state.summer.personal.C24.P == "P2", "T only changes T")
	activity.p2_met = false
	check(Ledger.record_personal_evaluation(session.state,"C24",activity,master) == "" and session.state.summer.T == "T0", "P only changes P")
	activity.p1_met = false
	activity.p2_met = true
	check(Ledger.record_personal_evaluation(session.state,"C24",activity,master) != "", "P2 requires P1")
	for status in ["bench","absent","not_entered"]:
		var record: Dictionary = session.practice_entry("C11",status,"not_played",[])
		record.id += ":" + status
		check(Ledger.add_competition(session.state,record,master) == "", "preserve " + status)
		record.outcome = "loss"
		check(Ledger.validate_competition(record,master) != "", "unplayed defeat rejected")
	var record: Dictionary = session.practice_entry("C11","played","eliminated",["C15"])
	check(Ledger.add_competition(session.state,record,master) == "", "actual elimination stored")
	record = session.practice_entry("C24","played","win",["C15"])
	check(Ledger.add_competition(session.state,record,master) != "", "manager cannot play")
	record = session.practice_entry("C14","played","loss",["C05"])
	record.school_id = "SCH_SHIOKAZE"
	check(Ledger.add_competition(session.state,record,master) != "", "rival school not overwritten")
	for owner in session.state.summer.personal:
		var profile: Dictionary = master.find("result_profiles","RP" + str(owner).substr(1))
		check(Ledger.record_personal_evaluation(session.state,owner,{"kind":profile.result_kind,"p1_met":false,"p2_met":false,"evidence":[]},master) == "", "24 objective storage slots")
	check(Ledger.freeze_summer(session.state,"Y1-08-31") == "", "summer freezes once")
	snapshot = canonical(session.state.summer)
	check(Ledger.record_team_summary(session.state,team) != "", "frozen summer immutable")
	check(canonical(session.state.summer) == snapshot,"rejected rewrite leaves summer intact")
	check(session.state.relationships.C24.growth_status == "not_started" and not session.state.skills.C24.learned and session.state.relationships.C24.romance_status == "not_confessed", "P never implies G, skill or romance")
	evidence["result_test_scope"] = "Synthetic record/evaluation fixtures only. Full objective predicates and summer calendar gameplay are not implemented."

	begin_case("M1_SEVEN_DAY_LEGAL_COMMAND_PLAYTHROUGH")
	session = Session.new(master,852)
	var days: Array = []
	for day_index in range(7):
		prepare_day(session, "coach" if day_index % 2 else "analyze")
		send(session,"resolve_day")
		if session.state.phase == "match_ready":
			send(session,"start_match")
			run_match(session,4)
		finish_events(session)
		days.append({"day":session.state.day,"date":master.tables.calendar[int(session.state.day)].id,"phase":session.state.phase,"transactions":session.state.day_transactions.size()})
		send(session,"next_day")
	check(session.state.day == 7 and session.state.phase == "planning", "first seven days completed; year continues")
	check(session.state.daily_history.size() == 7 and session.state.day_transactions.size() == 7, "exactly seven daily transactions")
	check(session.state.daily_history.size() >= 5 and session.state.daily_history[3].actions.size() == 2 and session.state.daily_history[4].actions.size() == 2,"weekend major slots")
	check(repo.decode(Save.encode(session.state)).ok,"week completion saves")
	evidence["seven_day_path"] = days
	evidence["seven_day_final"] = session.state
	var result := {"status":"PASS" if failures.is_empty() else "FAIL", "engine":Engine.get_version_info().string,
		"cases":cases,"assertions":checks,"failures":failures,"evidence":evidence}
	var target := ProjectSettings.globalize_path("res://../reports/m1_tests.json")
	var file := FileAccess.open(target,FileAccess.WRITE)
	if file == null: printerr("Cannot write test report"); quit(2); return
	file.store_string(JSON.stringify(result,"\t",true,true))
	file.close()
	print("RESULT ",result.status," | cases=",cases.size()," assertions=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
