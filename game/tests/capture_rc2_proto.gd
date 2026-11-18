extends SceneTree
## Display fixtures only. Annual route evidence is produced by youth_runner.gd.
const Main = preload("res://scenes/main.tscn")
const Migration = preload("res://src/infrastructure/save_migration.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const OUT := "res://../reports/rc2/captures"
var app
var view: Viewport
var dry: bool
var captures: Array = []
var failures: Array = []

func _initialize() -> void:
	run.call_deferred()

func capture(label: String, screen: String, resolution: Vector2i, session, sheet := false) -> void:
	view.size = resolution
	app.session = session
	app.reset_drafts()
	app.outing_index = 0 if sheet else -1
	app.page = screen
	app.render()
	for i in 8: await process_frame
	var issues: Array = []
	for node in app.content.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		if rect.position.x < -0.5 or rect.end.x > resolution.x + 0.5: issues.append(str(node.name) + ": horizontal overflow")
		if node is BaseButton and (rect.size.x < 44 or rect.size.y < 44): issues.append(str(node.name) + ": target under 44 px")
	var stem := "%s_%dx%d" % [label, resolution.x, resolution.y]
	var record := {"name": stem, "page": screen, "width": resolution.x, "height": resolution.y, "fixture": true, "issues": issues}
	if not issues.is_empty(): failures.append(stem)
	if not dry:
		await RenderingServer.frame_post_draw
		var image := view.get_texture().get_image()
		if image == null or image.get_size() != resolution or image.save_png(OUT.path_join(stem + ".png")) != OK:
			failures.append(stem + ": PNG")
		else:
			record.png = OUT.path_join(stem + ".png")
			record.sha256 = FileAccess.get_sha256(record.png)
	captures.append(record)

func fixture(day: int):
	var session = app.Session.new(app.master)
	session.state.day = day
	session.state.game_year = "Y1" if day < 275 else "Y2"
	session.state.focus_character_id = "C05"
	session.state.route_mode = "romance"
	return session

func event_fixture(id: String, day: int, expression := ""):
	var session = fixture(day)
	var s: Dictionary = session.state
	var e: Dictionary = app.master.events[id]
	s.phase = "event"
	var lines: Array = e.lines.duplicate(true)
	if expression != "":
		lines = [{"speaker_id": "C05", "text": "一毅、先に鍵を返してくるね。あとで入口で会おう", "expression_id": "C05_" + expression, "background_id": "BG_SHIOKAZE_GYM_EVENING"}]
	s.story.active = {"event_id": id, "stage": "lines", "index": 0, "choice_id": "", "lines": lines}
	return session

func run() -> void:
	dry = "--prepare-only" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	view = root
	if dry:
		view = SubViewport.new()
		root.add_child(view)
	app = Main.instantiate()
	view.add_child(app)
	await process_frame
	app.reduced_motion = true
	var compact := Vector2i(390, 844)
	var regular := Vector2i(1280, 720)
	var wide := Vector2i(1920, 1080)
	for expression in ["NEUTRAL", "JOY", "FRUSTRATED", "UNCERTAIN", "SHY", "FOCUSED"]:
		await capture("adv_" + expression, "event", compact, event_fixture("EV_C05_LOVER_02", 268, expression))
	var home = fixture(198)
	await capture("home", "home", compact, home)
	var planning = fixture(52)
	planning.state.story.completed.EV_C05_R_01 = {}
	await capture("outing_sheet", "actions", compact, planning, true)
	var result = fixture(52)
	result.state.story.completed.EV_C05_R_01 = {}
	for command in [
		["plan_actions", {"actions": ["outing_C05:D01", "rest"], "night": "journal"}],
		["plan_training", app.State.training_plan()], ["resolve_day", {}]]:
		if not result.dispatch(result.command(command[0], command[1])).ok: failures.append("fixture command: " + command[0])
	while result.state.phase == "event":
		result.dispatch(result.command("advance_event"))
	await capture("outing_result", "result", compact, result)
	var lover = event_fixture("EV_C05_LOVER_02", 268)
	lover.state.story.active.index = 1
	await capture("lover_02", "event", compact, lover)
	var slots = app.Save.new(app.master, "user://rc2-capture")
	app.saves = slots
	var legacy = app.State.create(app.master)
	legacy.erase("youth")
	legacy.save_schema_version = 3
	legacy.content_version = Migration.RC1
	legacy.game_version = "0.3.0"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(slots.directory))
	var file := FileAccess.open(slots.slot_path("manual1"), FileAccess.WRITE)
	file.store_string(app.Save.encode(legacy))
	file.close()
	app.save_slot = "manual1"
	await capture("save_legacy", "save", compact, home)
	var migrated: Dictionary = slots.read("manual1")
	if migrated.ok:
		app.notice = migrated.message
		await capture("save_migrated", "save", compact, home)
		app.notice = ""
	else:
		failures.append(migrated.error)
	await capture("adv_SHY", "event", regular, event_fixture("EV_C05_LOVER_02", 268, "SHY"))
	await capture("home", "home", regular, home)
	await capture("planning", "actions", regular, planning)
	await capture("lover_02", "event", regular, lover)
	await capture("outing_sheet", "actions", regular, planning, true)
	await capture("home", "home", wide, home)
	await capture("adv_SHY", "event", wide, event_fixture("EV_C05_LOVER_02", 268, "SHY"))
	var report := FileAccess.open(OUT.path_join("preparation.json" if dry else "rendering.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"captures": captures, "failures": failures, "rendered": not dry}, "  ") + "\n")
	print("RC2 CAPTURE ", "PASS" if failures.is_empty() else "FAIL", " ", captures.size())
	quit(0 if failures.is_empty() else 1)
