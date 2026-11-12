extends SceneTree
## Each route's saved command-driven calendar supplies its actual final chapter.
const Bot = preload("res://tests/calendar_bot.gd")
const Scene = preload("res://scenes/main.tscn")
const Validator = preload("res://src/infrastructure/state_validator.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
var dry := false
var captured: Array = []
var failures: Array = []
var app
var view: Viewport
var output := "res://../reports/screenshots_m4"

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
		var record := {"screen":page,"resolution":[dimensions.x,dimensions.y],"day":bot.session.state.day,"phase":bot.session.state.phase,"method":"calendar_commands_only","state_sha256":Save.encode(bot.session.state).sha256_text(),"content_version":bot.master.manifest.content_version,"command_evidence":"reports/playthrough_RT"+bot.owner.substr(1)+("_R" if bot.mode=="romance" else "_F")+".json","horizontal_overflow":overflow,"wide":app.wide,"rendering":"NOT_RUN" if dry else "real_viewport"}
		record["owner_id"] = bot.owner
		record["event_id"] = bot.session.state.story.active.get("event_id", "")
		record["title"] = bot.master.events[record.event_id].title if page == "event" else "ホーム"
		record["first_line"] = bot.session.state.story.active.lines[0].text if page == "event" else ""
		if page == "home":
			record["method"] = "new_session_initial_state"
			record["command_evidence"] = "initial state; no annual playthrough required"
			var labels: Array = app.content.find_children("*", "Label", true, false).map(func(node): return node.text)
			record["subtitle_present"] = "交流と育成 · 絵は仮素材" in labels
			if not record.subtitle_present: failures.append("home subtitle missing")
		if not overflow.is_empty(): failures.append(stem + ": horizontal overflow " + str(overflow))
		if not dry:
			await RenderingServer.frame_post_draw
			var pixels := root.get_texture().get_image()
			if pixels == null or pixels.is_empty() or pixels.save_png(output.path_join(stem + ".png")) != OK: failures.append(stem + ": no PNG")
		var file := FileAccess.open(output.path_join(stem + ("_preparation" if dry else "") + ".json"),FileAccess.WRITE)
		file.store_string(JSON.stringify(record,"  ",true,true) + "\n")
		captured.append({"screen":page,"resolution":record.resolution,"state_sha256":record.state_sha256,"day":record.day,"evidence":output.trim_prefix("res://../") + "/" + stem + ("_preparation" if dry else "") + ".json","rendering":record.rendering,"horizontal_overflow":overflow})

func run() -> void:
	dry = "--prepare-only" in OS.get_cmdline_user_args()
	var second_batch := "--batch=m4-2" in OS.get_cmdline_user_args()
	var third_batch := "--batch=m4-3" in OS.get_cmdline_user_args()
	var fourth_batch := "--batch=m4-4" in OS.get_cmdline_user_args()
	var prefix := "m4_4" if fourth_batch else ("m4_3" if third_batch else ("m4_2" if second_batch else "m4"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	view = root
	if dry:
		view = SubViewport.new()
		view.size = Vector2i(390,844)
		root.add_child(view)
	app = Scene.instantiate()
	view.add_child(app)
	var owners: Array = ["C09","C10","C11","C12","C13","C15"] if second_batch else ["C02","C03","C04","C06","C07","C08"]
	if third_batch: owners = ["C16","C17","C18","C19","C20"]
	if fourth_batch: owners = ["C21","C22","C23","C25"]
	for owner in owners:
		if owner not in app.master.annual.owners: continue
		for mode in ["R","F"]:
			var rid: String = "RT"+owner.substr(1)+"_"+mode
			var repo := Save.new(app.master,"user://m4_capture")
			var decoded: Dictionary = repo.decode(FileAccess.get_file_as_string("res://../reports/m4_capture_"+rid+".json"))
			if not decoded.ok:
				failures.append(rid+": "+decoded.error)
				continue
			var bot := Bot.new(app.master,owner,"romance" if mode=="R" else "friendship")
			bot.session.state=decoded.state
			output="res://../reports/screenshots_"+prefix+"/"+rid
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
			await capture(bot,"event")
	if second_batch:
		var home_bot := Bot.new(app.master)
		output="res://../reports/screenshots_m4_2/home"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
		await capture(home_bot,"home")
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","method":"headless state/Control preparation only; no pixels" if dry else "real X11 viewport capture","content_version":app.master.manifest.content_version,"engine":Engine.get_version_info().string,"captures":captured,"failures":failures}
	var file := FileAccess.open("res://../reports/capture_"+prefix+"_" + ("preparation" if dry else "rendering") + ".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ",true,true) + "\n")
	print("M4 CAPTURE RESULT ",report.status," ",captured.size()," states ",failures)
	quit(0 if failures.is_empty() else 1)
