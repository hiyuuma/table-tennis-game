extends "res://tests/capture_run17.gd"

func _initialize() -> void:
	output_dir = "res://../reports/rc2/run18_verification"
	capture_sizes.push_front(Vector2i(1920, 1080))
	resume_capture = "--resume" in OS.get_cmdline_user_args()
	super._initialize()

func run() -> void:
	if "--design-screens" not in OS.get_cmdline_user_args():
		await super.run()
		return
	view = SubViewport.new()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	app = Main.instantiate()
	view.add_child(app)
	await process_frame
	for resolution in capture_sizes:
		view.size = resolution
		await process_frame
		for page in ["routes", "save"]:
			await capture(page, page, fixture(199))
	var report := FileAccess.open(output_dir.path_join("design_screens.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"captures": captures, "failures": failures}, "  ") + "\n")
	quit(0 if failures.is_empty() else 1)

func extra_captures() -> void:
	for scene in [
		["EV_SEASON_05", 108, "CG_COMMON_02", null],
		["EV_SEASON_06", 143, "CG_COMMON_05", "T2"]
	]:
		await capture(scene[2], "event", authored_event(scene[0], scene[1], scene[2], scene[3]), scene[2])
	for player in [app.audio.music, app.audio.incoming, app.audio.effects]:
		if player.stream != null or player.playing:
			failures.append("Unexpected audio stream")
	if view.size != Vector2i(1280, 720): return
	for scene in [["EV_YOUTH_CALENDAR_INTRO", 0, "CG01"], ["NEWTEAM_START", 157, "CG05"]]:
		var id: String = scene[2]
		var path := Art.V2 + "cg/" + id + ".png"
		var candidate := Image.load_from_file(output_dir.path_join(id + "_anime_candidate.png"))
		if candidate == null or candidate.is_empty():
			failures.append(id + ": comparison candidate could not be loaded")
			continue
		var texture := ImageTexture.create_from_image(candidate)
		texture.resource_path = path
		Art.textures[path] = texture
		await capture(id + "_candidate", "event", authored_event(scene[0], scene[1], id), id)
		Art.textures.erase(path)
