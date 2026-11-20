extends SceneTree

const Master = preload("res://src/infrastructure/master_data.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const Bot = preload("res://tests/youth_bot.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const State = preload("res://src/domain/game_state.gd")
const Codec = preload("res://src/domain/deterministic_json.gd")
const Daily = preload("res://src/domain/daily_resolver.gd")
const Profile = preload("res://src/domain/profile_service.gd")
const Story = preload("res://src/domain/story_resolver.gd")

const RUN13_OWNERS := ["C02", "C03", "C04", "C06", "C07", "C08"]

const RUN14_OWNERS := ["C09", "C10", "C11", "C12", "C13", "C14"]
const RUN14_SHARED := ["EV_SEASON_06", "EV_SEASON_07", "EV_SEASON_10", "EV_YOUTH_CALENDAR_INTRO", "NEWTEAM_START"]

const RUN15_OWNERS := ["C15", "C16", "C17", "C18", "C19", "C20"]
const RUN15_SHARED := ["EV_SEASON_12", "EV_SEASON_13", "EV_SEASON_14", "EV_YOUTH_OUTING_INTRO", "ALBUM_YEAR"]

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
	var args := OS.get_cmdline_user_args()
	if "--album-only" in args:
		album_fixture(master)
		return
	if "--run13" in args:
		run_batch(master, args.slice(args.find("--run13") + 1), RUN13_OWNERS, ["EV_SEASON_01", "EV_SEASON_02", "EV_SEASON_03", "EV_SEASON_04", "EV_SEASON_05"], 13)
		return
	if "--run14" in args:
		run_batch(master, args.slice(args.find("--run14") + 1), RUN14_OWNERS, RUN14_SHARED, 14)
		return
	if "--run15" in args:
		run_batch(master, args.slice(args.find("--run15") + 1), RUN15_OWNERS, RUN15_SHARED, 15)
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

func run_batch(master, requested: Array, batch_owners: Array, shared: Array, run_number: int) -> void:
	var owners: Array = batch_owners if requested.is_empty() else requested
	var results := {}
	var reached := {}
	var expected := {}
	for owner in owners:
		check(owner in batch_owners, "Batch owner " + owner)
		if owner not in batch_owners: continue
		for mode in ["romance", "friendship"]:
			var bot := Bot.new(master, owner, mode)
			var label: String = owner + "_" + mode
			var initial_failures := failures.size()
			check(bot.until(func(state): return state.phase == "year_complete"), label + " " + bot.error)
			var state: Dictionary = bot.session.state
			var completed: Dictionary = state.story.completed
			var letter := "R" if mode == "romance" else "F"
			var period := "LOVER" if mode == "romance" else "BUDDY"
			var ids: Array = []
			for suffix in ["DATE_" + letter + "_01", "DATE_" + letter + "_02", period + "_01", period + "_02", period + "_03"]:
				ids.append("EV_" + owner + "_" + suffix)
			ids.append_array(shared)
			var event_dates := {}
			for id in ids:
				expected[id] = true
				check(completed.has(id), label + " reaches " + id)
				if not completed.has(id): continue
				reached[id] = true
				var date: String = completed[id].date
				var event: Dictionary = master.events[id]
				check(date >= event.window.start and (date <= event.window.end or date == event.get("guarantee_day", "")), label + " date " + id)
				event_dates[id] = date
			var outings: Array = state.youth.outing.log.filter(func(entry): return entry.event_id in ids.slice(0, 2))
			check(outings.size() == 2 and not bot.preview_mismatch, label + " date outing count and preview")
			var rules: Dictionary = master.tables.youth_rules[0]
			for entry in outings:
				var before: Dictionary = bot.date_previews.get(entry.event_id, {})
				check(not before.is_empty(), label + " captured preview " + entry.event_id)
				if before.is_empty(): continue
				for stat in Youth.STATS:
					var base: float = 0.0 if stat == "affection" and mode == "friendship" else rules.full[stat]
					var expected_gain := minf(base, minf(rules.caps[stat] - before.outing_total[stat], 100.0 - before.before[stat]))
					check(entry.gain[stat] == expected_gain, "%s %s %s gain %s != %s" % [label, entry.event_id, stat, entry.gain[stat], expected_gain])
			var decoded := Save.new(master).decode(Save.encode(state))
			check(state.story.ending_read, label + " ending read")
			check(decoded.ok, label + " save decodes: " + decoded.get("error", ""))
			results[label] = {"event_dates": event_dates, "command_count": bot.commands.size(),
				"commands_sha256": Codec.encode(bot.commands).sha256_text(), "seed": bot.input_seed,
				"outing": outings, "outing_log": state.youth.outing.log,
				"date_previews": bot.date_previews, "preview_mismatch": bot.preview_mismatch,
				"ending": state.story.ending, "ending_read": state.story.ending_read,
				"save": decoded.ok, "save_error": decoded.get("error", ""), "error": bot.error}
			if run_number == 15:
				var festival: Dictionary = completed.get("EV_SEASON_06", {})
				var festival_event: Dictionary = master.events.EV_SEASON_06
				var cameo: Array = festival_event.cameos[owner][mode]
				var first_line: int = festival_event.lines.size()
				var actual_cameo: Array = festival.get("lines", []).slice(first_line, first_line + cameo.size())
				check(actual_cameo == cameo, label + " summer festival cameo")
				check(state.youth.outing.log.any(func(entry): return entry.owner_id == owner and entry.day < festival.get("day", -1)), label + " outing before summer festival")
				var intro: Dictionary = completed.get("EV_YOUTH_OUTING_INTRO", {})
				if not intro.is_empty():
					var selected: int = state.story.route_history[0].day
					var weekday: int = master.tables.calendar[selected].weekday
					check(int(intro.day) == selected + maxi(0, 5 - weekday), label + " intro on first weekend")
				var album: Dictionary = completed.get("ALBUM_YEAR", {})
				if not album.is_empty():
					var history: Array = state.event_history
					var before: Array = completed.keys().filter(func(id): return id != "ALBUM_YEAR" and master.events[id].type != "ending" and completed[id].day <= album.day)
					check(album.lines.size() == before.size() + master.events.ALBUM_YEAR.lines.size(), label + " album lists this year's story")
					check(history.find("ALBUM_YEAR") < history.find(state.story.ending.get("event_id", "")), label + " album before ending")
				var profile_error := Profile.validate(bot.session.profile, master)
				check(profile_error == "", label + " gallery: " + profile_error)
				results[label]["gallery_valid"] = profile_error == ""
				results[label]["festival_cameo"] = actual_cameo
				results[label]["album_lines"] = album.get("lines", []).size()
			print("RUN", run_number, " PATH ", label, " events=", event_dates.size(), " errors=", failures.size() - initial_failures)
	var suffix := "_".join(requested) if not requested.is_empty() else "all"
	var file := FileAccess.open("res://../reports/rc2/run%d_verification/youth_%s.json" % [run_number, suffix], FileAccess.WRITE)
	file.store_string(JSON.stringify({"paths": results, "reached": reached.keys(), "expected_count": expected.size(),
		"content_version": master.manifest.content_version, "failures": failures}, "  ") + "\n")
	print("YOUTH RUN", run_number, " ", "PASS" if failures.is_empty() else "FAIL", " reached=", reached.size(), "/", expected.size())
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

func album_fixture(master) -> void:
	var state := State.create(master)
	var event: Dictionary = master.events.ALBUM_YEAR
	var festival: Dictionary = master.events.EV_SEASON_09
	var opening: Dictionary = master.events.EV_YOUTH_CALENDAR_INTRO
	var chained: Dictionary = master.events.EV_C19_R_03
	state.story.completed[chained.event_id] = {"day": 200, "date": "Y1-10-18"}
	state.story.completed[festival.event_id] = {"day": 200, "date": "Y1-10-18"}
	state.story.completed[opening.event_id] = {"day": 0, "date": "Y1-04-01"}
	# The chain can mark the festival complete and go directly to the chosen route scene.
	state.event_history = [opening.event_id, chained.event_id]
	var lines := Story.rendered_lines(state, event, master)
	check(lines.size() == event.lines.size() + 3, "album includes chained completion")
	check(lines[1].text.ends_with(opening.title) and lines[2].text.ends_with(festival.title) and lines[3].text.ends_with(chained.title), "album uses chronological order")
	print("RUN15 ALBUM FIXTURE entries: ", lines.slice(1, -1).map(func(line): return line.text))
	check(Profile.valid_lines(lines, event, master), "album accepted by gallery")
	state.story.completed.ALBUM_YEAR = {"lines": lines}
	check(Story.rendered_lines(state, event, master) == lines, "album keeps its first rendering")
	print("RUN15 ALBUM FIXTURE ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)
