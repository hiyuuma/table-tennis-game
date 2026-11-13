extends SceneTree
## One command-driven calendar supplies all capture states. No mocked display state.
const Bot = preload("res://tests/calendar_bot.gd")
const Scene = preload("res://scenes/main.tscn")
const Validator = preload("res://src/infrastructure/state_validator.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
var dry := false
var captured: Array = []
var failures: Array = []
var app
var view: Viewport
var output := "res://../reports/screenshots_m3"

func _initialize() -> void: run.call_deferred()

func capture(bot, page: String) -> void:
	var error := Validator.validate(bot.session.state,bot.master)
	if error != "":
		failures.append(page + ": " + error)
		return
	for dimensions in [Vector2i(390,844),Vector2i(1280,720)]:
		view.size = dimensions
		app.session = bot.session
		app.reset_drafts()
		app.memory_key = bot.session.profile.memories.keys()[0] if not bot.session.profile.memories.is_empty() else ""
		app.navigate(page)
		for i in range(8): await process_frame
		var overflow: Array = []
		for node in app.content.find_children("*","Control",true,false):
			if not node.is_visible_in_tree(): continue
			var rect: Rect2 = node.get_global_rect()
			if rect.position.x < -0.5 or rect.end.x > dimensions.x + 0.5: overflow.append(str(node.name))
		var stem := "%s_%dx%d" % [page,dimensions.x,dimensions.y]
		var record := {"screen":page,"resolution":[dimensions.x,dimensions.y],"day":bot.session.state.day,"phase":bot.session.state.phase,"method":"calendar_commands_only","state_sha256":Save.encode(bot.session.state).sha256_text(),"content_version":bot.master.manifest.content_version,"commands":bot.commands.duplicate(true),"horizontal_overflow":overflow,"wide":app.wide,"rendering":"NOT_RUN" if dry else "real_viewport"}
		if not overflow.is_empty(): failures.append(stem + ": horizontal overflow " + str(overflow))
		if not dry:
			await RenderingServer.frame_post_draw
			var pixels := root.get_texture().get_image()
			if pixels == null or pixels.is_empty() or pixels.save_png(output.path_join(stem + ".png")) != OK: failures.append(stem + ": no PNG")
		var file := FileAccess.open(output.path_join(stem + ("_preparation" if dry else "") + ".json"),FileAccess.WRITE)
		file.store_string(JSON.stringify(record,"  ",true,true) + "\n")
		captured.append({"screen":page,"resolution":record.resolution,"state_sha256":record.state_sha256,"day":record.day,"evidence":"reports/screenshots_m3/" + stem + ("_preparation" if dry else "") + ".json","rendering":record.rendering,"horizontal_overflow":overflow})

func run() -> void:
	dry = "--prepare-only" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	view = root
	if dry:
		view = SubViewport.new()
		view.size = Vector2i(390,844)
		root.add_child(view)
	app = Scene.instantiate()
	view.add_child(app)
	var bot := Bot.new(app.master,"C05","friendship")
	for page in ["home","actions","training","members","routes"]: await capture(bot,page)
	var done := {}
	for i in range(10000):
		var s: Dictionary = bot.session.state
		var candidates := []
		if s.phase == "daily_result": candidates.append("result")
		if s.phase == "match" and s.match.point_index >= 4: candidates.append("match")
		if s.phase == "tournament_ready": candidates.append("tournament")
		if s.day == 153 and s.phase == "planning": candidates.append("records")
		if s.day >= 335 and s.phase == "planning": candidates.append("schools")
		if not bot.session.profile.memories.is_empty() and s.phase != "event": candidates.append("recollections")
		for page in candidates:
			if not done.has(page):
				await capture(bot,page)
				done[page] = true
		if done.size() == 6: break
		if not bot.step():
			failures.append(bot.error)
			break
		if i % 80 == 0: await process_frame
	if done.size() != 6: failures.append("capture targets incomplete")
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","method":"headless state/Control preparation only; no pixels" if dry else "real X11 viewport capture","content_version":app.master.manifest.content_version,"engine":Engine.get_version_info().string,"captures":captured,"failures":failures}
	var file := FileAccess.open("res://../reports/capture_m3_" + ("preparation" if dry else "rendering") + ".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ",true,true) + "\n")
	print("M3 CAPTURE RESULT ",report.status," ",captured.size()," states ",failures)
	quit(0 if failures.is_empty() else 1)
