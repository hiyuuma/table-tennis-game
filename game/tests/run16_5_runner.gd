extends SceneTree

const Master = preload("res://src/infrastructure/master_data.gd")
const State = preload("res://src/domain/game_state.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")

class OutingBot extends "res://tests/youth_bot.gd":
	func step() -> bool:
		var state: Dictionary = session.state
		if state.phase == "planning" and state.plan.night.is_empty() and state.focus_character_id == owner:
			var date := Story.date(state, master)
			for destination in ["D08", "D09"]:
				var preview := Youth.preview(state, owner, destination, master)
				if preview.error != "": continue
				if destination == "D09" and preview.event_id == "" and date < "Y1-10-17": continue
				var actions := ["outing_%s:%s" % [owner, destination]]
				if preview.slots == 1: actions.append("visit_" + owner)
				return send("plan_actions", {"actions": actions, "night": "prepare"})
		return super.step()

var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func gates(master) -> void:
	for number in range(2, 26):
		var owner := "C%02d" % number
		var state := State.create(master)
		state.focus_character_id = owner
		state.route_mode = "romance"
		var event: Dictionary = master.events["EV_" + owner + "_R_03"]
		state.story.completed["EV_" + owner + "_R_02"] = {}
		state.day = 199
		check(not Story.eligible(state, event, master), owner + " unprepared October")
		state.day = 214
		check(Story.eligible(state, event, master), owner + " unprepared November")
		state.day = 198
		state.story.flags[owner + "_R_key"] = true
		state.relationships[owner].trust = 60
		state.relationships[owner].affection = 40
		check(not Story.eligible(state, event, master), owner + " ready before opening")
		state.day = 199
		check(Story.eligible(state, event, master), owner + " ready at opening")
		state.route_mode = "friendship"
		event = master.events["EV_" + owner + "_F_03"]
		state.story.completed["EV_" + owner + "_F_02"] = {}
		check(not Story.eligible(state, event, master), owner + " friendship requires key")
		state.story.flags[owner + "_F_key"] = true
		check(Story.eligible(state, event, master), owner + " friendship at opening")
	print("WINDOW GATES owners=24 failures=", failures)

func path(master, owner: String, mode: String, baseline: bool) -> void:
	var distant: bool = master.find("outing_profiles", owner).group == "distant"
	var bot = OutingBot.new(master, owner, mode) if distant else preload("res://tests/youth_bot.gd").new(master, owner, mode)
	bot.use_outings = not distant
	var label := owner + " " + mode
	check(bot.until(func(state): return state.phase == "year_complete"), label + " " + bot.error)
	var state: Dictionary = bot.session.state
	var letter := "R" if mode == "romance" else "F"
	var period := "LOVER" if mode == "romance" else "BUDDY"
	var dates := {}
	for suffix in [letter + "_03", "DATE_" + letter + "_01", "DATE_" + letter + "_02", period + "_01", period + "_02", period + "_03"]:
		var id := "EV_%s_%s" % [owner, suffix]
		var date: String = state.story.completed.get(id, {}).get("date", "")
		var event: Dictionary = master.events[id]
		check(date >= event.window.start and (date <= event.window.end or date == event.get("guarantee_day", "")), label + " window " + id)
		dates[suffix] = date
	var formed: Dictionary = state.story.completed.get("EV_%s_%s_03" % [owner, letter], {})
	var period_first: Dictionary = state.story.completed.get("EV_%s_%s_01" % [owner, period], {})
	var notice: Dictionary = state.story.completed.get("EV_YOUTH_%s_NOTICE" % period, {})
	var formed_day: int = formed.get("day", -1)
	check(formed_day in [199, 200], label + " October opening/chain")
	if owner == "C05":
		check(formed_day == 200, label + " original festival chain")
		for id in ["EV_SEASON_08", "EV_SEASON_09", "EV_SEASON_11"]:
			check(state.story.completed.has(id), label + " shared event " + id)
	check(int(period_first.get("day", -1)) >= formed_day + 3, label + " period delay")
	check(int(notice.get("day", -1)) - formed_day in [1, 2, 3], label + " notice delay")
	check(state.story.ending_read and state.story.ending.get("success", false), label + " successful ending")
	var saved := Save.new(master).decode(Save.encode(state))
	check(saved.ok, label + " save " + saved.get("error", ""))
	var outings := []
	var shorts := {"D08": [], "D09": []}
	for row in state.youth.outing.log:
		outings.append([master.tables.calendar[int(row.day)].id, row.destination_id, row.event_id])
		if row.event_id.begins_with("OUT_") and distant:
			check(bot.transcript.any(func(line): return line.event_id == row.event_id), label + " read " + row.event_id)
			shorts[row.destination_id].append(row.event_id)
	if distant:
		check(shorts.D08.size() == 3, label + " D08 three shorts")
		check(shorts.D09.size() == (1 if baseline else 3), label + " D09 short count")
		check(state.youth.outing.log.size() == (6 if baseline else 8), label + " annual outing count")
		for destination in shorts:
			var distinct := {}
			for id in shorts[destination]: distinct[id] = true
			check(distinct.size() == shorts[destination].size(), label + " " + destination + " distinct shorts")
	print("PATH ", label, " ", JSON.stringify({"dates": dates, "notice": notice.get("date"),
		"T": state.summer.T, "P": state.summer.personal[owner].P,
		"G": state.relationships[owner].growth_status,
		"outings": outings, "save": saved.ok, "ending": state.story.ending.get("event_id"),
		"seed": bot.input_seed, "commands": bot.commands.size()}))

func run() -> void:
	var master := Master.new()
	var error := master.load_all()
	if error != "":
		printerr(error)
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	gates(master)
	print("CONTENT ", master.manifest.content_version)
	var modes := ["romance", "friendship"]
	for argument in args:
		if argument.begins_with("--mode="):
			var mode := argument.trim_prefix("--mode=")
			if not mode in modes:
				printerr("Invalid route mode: ", mode)
				quit(1)
				return
			modes = [mode]
	for owner in args:
		if owner.begins_with("--"): continue
		for mode in modes:
			path(master, owner, mode, "--baseline" in args)
	print("RUN16.5 ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	quit(0 if failures == 0 else 1)
