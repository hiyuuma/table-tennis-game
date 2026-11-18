extends SceneTree

const Master = preload("res://src/infrastructure/master_data.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const Bot = preload("res://tests/youth_bot.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const State = preload("res://src/domain/game_state.gd")
const Codec = preload("res://src/domain/deterministic_json.gd")
const Daily = preload("res://src/domain/daily_resolver.gd")
const Story = preload("res://src/domain/story_resolver.gd")

var failures: Array = []

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> void:
	if not condition:
		failures.append(label)
		printerr("YOUTH FAIL: ", label)

func run() -> void:
	var master := Master.new()
	var error := master.load_all()
	if error != "":
		printerr(error)
		quit(1)
		return
	if "--swap-only" in OS.get_cmdline_user_args():
		annual_swap(master)
		return
	swap_test(master)
	confession_gate(master)
	var outcomes := {}
	for mode in ["romance", "friendship", "no_route"]:
		var bot := Bot.new(master, "C05", mode if mode != "no_route" else "romance")
		bot.skip_route = mode == "no_route"
		check(bot.until(func(s): return s.phase == "year_complete"), mode + " " + bot.error)
		var s: Dictionary = bot.session.state
		var completed: Dictionary = s.story.completed
		check(s.story.ending_read, mode + " ending")
		if mode != "no_route":
			var route := "R" if mode == "romance" else "F"
			var period := "LOVER" if mode == "romance" else "BUDDY"
			for suffix in ["DATE_" + route + "_01", "DATE_" + route + "_02", period + "_01", period + "_02", period + "_03"]:
				check(completed.has("EV_C05_" + suffix), suffix)
			check(completed.get("EV_C05_" + route + "_03", {}).get("date") == "Y1-10-18", mode + " festival chain")
			check(s.story.ending.get("success", false), mode + " successful ending")
			check(not bot.preview_mismatch, mode + " preview equals applied")
		var decoded := Save.new(master).decode(Save.encode(s))
		check(decoded.ok, mode + " save " + decoded.get("error", ""))
		outcomes[mode] = {"ending": s.story.ending, "outing": s.youth.outing.log,
			"event_dates": completed.values().map(func(record): return record.date),
			"event_ids": completed.keys(), "error": bot.error, "command_count": bot.commands.size(),
			"period": [s.youth.lover, s.youth.buddy], "save": decoded.ok,
			"commands_sha256": Codec.encode(bot.commands).sha256_text()}
	var control := Bot.new(master, "C05", "romance")
	control.use_outings = false
	control.overrides.EV_C05_R_02 = "postpone"
	check(control.until(func(s): return s.story.completed.has("EV_C05_R_03")), "unready command path " + control.error)
	var confession: Dictionary = control.session.state.story.completed.get("EV_C05_R_03", {})
	check(confession.get("date") == "Y1-11-01", "unready command path opens in November")
	outcomes["unready_control"] = {"confession": confession.get("date"), "command_count": control.commands.size(), "error": control.error}
	var file := FileAccess.open("res://../reports/rc2/youth_runner.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"outcomes": outcomes, "failures": failures}, "  ") + "\n")
	print("YOUTH RESULT ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)

func swap_test(master) -> void:
	# A controlled fixture is used for arithmetic only. The annual reachability run uses commands from a fresh year.
	var left := State.create(master)
	left.day = 52
	left.focus_character_id = "C05"
	left.route_mode = "romance"
	left.story.completed.EV_C05_R_01 = {}
	left.plan.actions = ["outing_C05:D01", "rest"]
	left.plan.night = "prepare"
	left.plan.training = State.training_plan()
	var right := left.duplicate(true)
	right.plan.actions[0] = "visit_C05"
	var rules: Dictionary = master.tables.youth_rules[0]
	var preview := Youth.preview(left, "C05", "D01", master)
	check(preview.error == "", "swap outing can be selected")
	if preview.error != "": return
	var capped := left.duplicate(true)
	capped.youth.outing.gain_by_owner.C05.bond = rules.caps.bond - 1
	check(Youth.preview(capped, "C05", "D01", master).gain.bond == 1, "gain truncates at cap")
	check(Daily.resolve(left, master) == "" and Daily.resolve(right, master) == "", "swap executes")
	for key in ["players", "summer", "tournament", "competition_records", "rng", "visual_rng"]:
		check(left[key] == right[key], "swap identical " + key)
	check(left.coach.fatigue == right.coach.fatigue, "swap identical coach fatigue")
	check(left.youth.outing.log[0].gain == preview.gain, "swap preview matches applied")
	check(Youth.preview(left, "C05", "D01", master).error != "", "same-day reuse is blocked")

func annual_swap(master) -> void:
	var comparisons := {}
	var baseline := {}
	for policy in ["visit", "romance", "friendship", "lover"]:
		var bot := Bot.new(master, "C05", "friendship" if policy == "friendship" else "romance")
		bot.swap_policy = policy
		if policy in ["visit", "romance"]: bot.overrides.EV_C05_R_03 = "hold"
		check(bot.until(func(s): return s.phase == "year_complete"), policy + " full year " + bot.error)
		check(bot.swapped, policy + " comparison selected")
		var state: Dictionary = bot.session.state
		var hashes := {}
		for key in ["players", "summer", "tournament", "competition_records", "year", "rng", "visual_rng"]:
			hashes[key] = Codec.encode(state[key]).sha256_text()
		if baseline.is_empty(): baseline = hashes
		else: check(hashes == baseline, policy + " annual competitive state")
		if policy == "lover": check(state.youth.lover.events_read.size() == 3, "lover reads all three period events")
		comparisons[policy] = {"hashes": hashes, "command_count": bot.commands.size(), "error": bot.error, "outings": state.youth.outing.log.size(),
			"lover_events": state.youth.lover.events_read}
	var file := FileAccess.open("res://../reports/rc2/annual_swap.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"comparisons": comparisons, "failures": failures}, "  ") + "
")
	print("YOUTH ANNUAL SWAP ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)

func confession_gate(master) -> void:
	var state := State.create(master)
	state.focus_character_id = "C05"
	state.route_mode = "romance"
	state.story.completed.EV_C05_R_02 = {}
	var event: Dictionary = master.events.EV_C05_R_03
	state.day = 199
	check(not Story.eligible(state, event, master), "October confession blocked without readiness")
	state.day = 214
	check(Story.eligible(state, event, master), "unready case opens November 1")
	state.day = 199
	state.story.flags.C05_R_key = true
	state.relationships.C05.trust = 60
	state.relationships.C05.affection = 40
	check(Story.eligible(state, event, master), "ready case opens October 17")
