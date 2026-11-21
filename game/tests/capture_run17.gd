extends SceneTree
## Capture production UI with temporary display fixtures and no save writes.
const Main = preload("res://scenes/main.tscn")
const Art = preload("res://src/ui/art_resources.gd")
const Tournament = preload("res://src/domain/tournament_service.gd")
const Story = preload("res://src/domain/story_resolver.gd")
var output_dir := "res://../reports/rc2/run17_verification"
var resume_capture := false
var capture_sizes := [Vector2i(1280, 720), Vector2i(390, 844)]
var app
var view: SubViewport
var captures: Array = []
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func fixture(day := 0):
	var session = app.Session.new(app.master)
	session.state.day = day
	session.state.focus_character_id = "C05"
	session.state.route_mode = "romance"
	return session

func authored_event(id: String, day: int, cg_id: String, team_result: Variant = null):
	var session = fixture(day)
	var state: Dictionary = session.state
	state.summer.T = team_result
	var event: Dictionary = app.master.events[id]
	var lines := Story.rendered_lines(state, event, app.master)
	var index := 0
	while index < lines.size() and Art.cg_for_line(id, lines[index], index, team_result) != cg_id:
		index += 1
	if index >= lines.size():
		failures.append(id + ": CG cue missing")
		index = 0
	state.phase = "event"
	state.story.active = {"event_id": id, "stage": "lines", "index": index, "choice_id": "", "lines": lines}
	return session

func ensemble():
	var session = fixture(32)
	session.state.phase = "event"
	session.state.story.active = {
		"event_id": "EV_C05_COMMON_04", "stage": "lines", "index": 2, "choice_id": "",
		"lines": [
			{"speaker_id": "C02", "text": "片づけは終わった？", "expression_id": "C02_JOY"},
			{"speaker_id": "C06", "text": "ふたりとも、そろそろ帰ろう。"},
			{"speaker_id": "C05", "text": "先に鍵を返してくる。入口で会おう。",
				"expression_id": "C05_SHY", "background_id": "BG_SHIOKAZE_GYM_EVENING"}
		]
	}
	return session

func capture(label: String, page: String, session, expected_cg := "", cast_count := 0) -> void:
	var name := "%s_%dx%d" % [label, view.size.x, view.size.y]
	var path := output_dir.path_join(name + ".png")
	if resume_capture and FileAccess.file_exists(path):
		var previous := Image.load_from_file(path)
		if previous != null and previous.get_size() == view.size:
			captures.append({"name": name, "png": name + ".png", "width": view.size.x,
				"height": view.size.y, "sha256": FileAccess.get_sha256(path), "resumed": true})
			return
	app.session = session
	app.reset_drafts()
	app.page = page
	app.story_cast = {}
	app.dismissed_cg = ""
	app.render()
	# The cast transition uses a 0.24 s tween. Capture after container layout and after the tween.
	for i in range(4): await process_frame
	var stage: Control = app.content.find_child("StoryStage", true, false)
	await create_timer(1.3 if page == "title" else 0.36).timeout
	await RenderingServer.frame_post_draw
	var issues: Array[String] = []
	var bounds: Dictionary = {}
	if is_instance_valid(stage):
		for sprite in stage.find_children("Cast_*", "Control", false, false):
			var rect: Rect2 = sprite.get_global_rect()
			bounds[str(sprite.name)] = [rect.position.x, rect.position.y, rect.size.x, rect.size.y]
			if not Rect2(-0.5, -0.5, view.size.x + 1, view.size.y + 1).encloses(rect) or not rect.has_area():
				issues.append(str(sprite.name) + " outside viewport after tween")
			if cast_count > 0 and (not sprite is TextureRect or not sprite.texture.resource_path.contains("/cutout/")):
				issues.append(str(sprite.name) + " does not use a cutout")
	if bounds.size() != cast_count: issues.append("Unexpected number of cast sprites")
	if cast_count > 0:
		if not app.story_background.texture.resource_path.ends_with("BG_SHIOKAZE_GYM_EVENING.png"):
			issues.append("Missing actual evening background")
		if not is_instance_valid(app.dialogue) or not app.dialogue.is_visible_in_tree():
			issues.append("Missing conversation window")
	if expected_cg != "":
		if not app.story_background.texture.resource_path.ends_with("/" + expected_cg + ".png"):
			issues.append("Incorrect CG displayed")
		if app.story_background.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
			issues.append("CG crops the source")
		if app.content.find_child("AdvanceEvent", true, false) == null:
			issues.append("CG return affordance missing")
	var image := view.get_texture().get_image()
	if image == null or image.get_size() != view.size or image.save_png(path) != OK:
		issues.append("PNG capture failed")
	captures.append({
		"name": name, "page": page, "bounds": bounds, "issues": issues,
		"sha256": FileAccess.get_sha256(path), "width": view.size.x, "height": view.size.y,
		"png": name + ".png"
	})
	if not issues.is_empty(): failures.append(name + ": " + ", ".join(issues))
	print(name, " ", "PASS" if issues.is_empty() else str(issues))
	if expected_cg != "":
		var dismiss: Button = app.content.find_child("AdvanceEvent", true, false)
		if dismiss != null:
			dismiss.pressed.emit()
			await process_frame
			if app.story_background.texture.resource_path.ends_with("/" + expected_cg + ".png"):
				failures.append(name + ": CG did not dismiss back to the conversation")

func run() -> void:
	view = SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	app = Main.instantiate()
	view.add_child(app)
	await process_frame
	app.reduced_motion = false
	app.text_delay = 0
	for resolution in capture_sizes:
		view.size = resolution
		for i in range(4): await process_frame
		var session = fixture(199)
		for page in ["title", "home", "planning", "training", "members", "gallery", "settings"]:
			await capture(page, page, session)
		var result = fixture(1)
		for step in [
			["plan_actions", {"actions": ["rest"], "night": "journal"}],
			["plan_training", app.State.training_plan()],
			["resolve_day", {}]
		]:
			var response: Dictionary = result.dispatch(result.command(step[0], step[1]))
			if not response.ok: failures.append("daily result fixture: " + response.error)
		await capture("result", "result", result)
		var tournament = fixture(126)
		tournament.state.phase = "tournament_ready"
		tournament.state.tournament = Tournament.bracket(
			["SCH_SHIOKAZE", "SCH_E"], "SUMMER_TEAM_NATIONAL", tournament.state, app.master
		)
		await capture("tournament", "tournament", tournament)
		var match_session = fixture(24)
		match_session.state.phase = "match_ready"
		var started: Dictionary = match_session.dispatch(match_session.command("start_match"))
		if not started.ok: failures.append("match fixture: " + started.error)
		await capture("match", "match", match_session)
		var first = authored_event("EV_YOUTH_CALENDAR_INTRO", 0, "CG01")
		await capture("CG01_spring", "event", first, "CG01")
		first.state.story.active.index += 1
		await capture("ADV_spring_dialogue", "event", first, "", 1)
		var team = authored_event("NEWTEAM_START", 157, "CG05")
		await capture("CG05_new_team", "event", team, "CG05")
		await capture("ADV_ensemble", "event", ensemble(), "", 3)
		app.reduced_motion = true
		await capture("ADV_reduced_motion", "event", ensemble(), "", 3)
		app.reduced_motion = false
		await extra_captures()
	var report := FileAccess.open(output_dir.path_join("rendering.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"captures": captures, "failures": failures}, "  ") + "\n")
	print("RUN17 CAPTURE ", "PASS" if failures.is_empty() else "FAIL", " ", captures.size(), " captures ", failures)
	quit(0 if failures.is_empty() else 1)

func extra_captures() -> void:
	pass
