extends SceneTree
## Display fixtures only. Annual route evidence is produced by youth_runner.gd.
const Main = preload("res://scenes/main.tscn")
const OUT := "res://../reports/rc2/captures_run12"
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
	for i in 4: await process_frame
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
	view = SubViewport.new()
	var sub := view as SubViewport
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	app = Main.instantiate()
	view.add_child(app)
	await process_frame
	app.reduced_motion = true
	for resolution in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(390, 844)]:
		var home = fixture(198)
		await capture("title", "title", resolution, home)
		await capture("home", "home", resolution, home)
		await capture("planning", "planning", resolution, home)
		await capture("gallery", "gallery", resolution, home)
		var match_session = fixture(24)
		match_session.state.phase = "match_ready"
		var started: Dictionary = match_session.dispatch(match_session.command("start_match"))
		if not started.ok: failures.append("match fixture: " + started.error)
		await capture("match", "match", resolution, match_session)
		await capture("evening_SHY", "event", resolution, event_fixture("EV_C05_LOVER_02", 268, "SHY"))
		await capture("evening_JOY", "event", resolution, event_fixture("EV_C05_LOVER_02", 268, "JOY"))
		var ensemble = event_fixture("EV_C05_COMMON_04", 52, "SHY")
		var lines: Array = ensemble.state.story.active.lines
		lines.push_front({"speaker_id":"C06", "text":"ふたりとも、そろそろ帰ろう。"})
		lines.push_front({"speaker_id":"C02", "text":"片づけは終わった？"})
		ensemble.state.story.active.index = 2
		await capture("ensemble", "event", resolution, ensemble)
		app.story_log = true
		await capture("backlog", "event", resolution, ensemble)
		app.story_log = false
		ensemble.state.story.active.stage = "choices"
		await capture("choices", "event", resolution, ensemble)
	var report := FileAccess.open(OUT.path_join("preparation.json" if dry else "rendering.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"captures": captures, "failures": failures, "rendered": not dry}, "  ") + "\n")
	print("RUN 12 CAPTURE ", "PASS" if failures.is_empty() else "FAIL", " ", captures.size(), " ", failures)
	quit(0 if failures.is_empty() else 1)
