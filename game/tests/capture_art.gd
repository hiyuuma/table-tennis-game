extends SceneTree
## UI fixtures use unchanged authored lines, never annual reachability evidence.
const Scene = preload("res://scenes/main.tscn")
const Art = preload("res://src/ui/art_resources.gd")
const Court = preload("res://src/ui/court_view.gd")
const Portrait = preload("res://src/ui/story_portrait.gd")
const OWNERS := ["C01", "C05", "C14", "C16", "C18", "C20", "C22", "C24", "C26", "C28"]
var dry := false
var view: Viewport
var app
var captures: Array = []
var failures: Array = []
var output := "res://../reports/screenshots_run8"

func _initialize() -> void: run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok: failures.append(message)

func event_for(speaker: String) -> Dictionary:
	var ids: Array = app.master.events.keys()
	ids.sort()
	for id in ids:
		var event: Dictionary = app.master.events[id]
		for i in range(event.lines.size()):
			if event.lines[i].speaker_id == speaker:
				return {"event":event,"index":i}
	return {}

func settle() -> void:
	for i in range(8): await process_frame

func capture_case(kind: String, speaker: String, dimensions: Vector2i) -> void:
	view.size = dimensions
	await settle()
	app.session = app.Session.new(app.master, 20261111)
	var fixture := {}
	if kind == "event" or kind == "fallback_story":
		fixture = event_for(speaker)
		check(not fixture.is_empty(), speaker + " has an authored speaking line")
		if fixture.is_empty(): return
		app.session.state.phase = "event"
		app.session.state.story.active = {"event_id":fixture.event.event_id,"stage":"lines","index":fixture.index,"choice_id":"","lines":fixture.event.lines.duplicate(true)}
	app.reset_drafts()
	app.navigate("event" if kind in ["event", "fallback_story"] else "home")
	await settle()
	var portrait = app.content.find_child("StoryPortrait", true, false)
	var court = null
	for node in app.content.find_children("*", "Control", true, false):
		if node.get_script() == Court: court = node
	if kind == "fallback_story":
		portrait.character_id = "C31"
	elif kind.begins_with("fallback_home"):
		if kind in ["fallback_home_background", "fallback_home_both"]: court.background_texture = null
		if kind in ["fallback_home_portrait", "fallback_home_both"]: court.portrait_texture = null
		court.queue_redraw()
	elif kind == "match":
		court.match_mode = true
		court.presentation_time = 0.25
		court.queue_redraw()
	await settle()
	var overflow: Array = []
	var missing_glyphs: Array = []
	var labels: Array = []
	for node in app.content.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		if rect.position.x < -0.5 or rect.end.x > dimensions.x + 0.5: overflow.append(str(node.name))
		if node is Label:
			labels.append(node.text)
			var font: Font = node.get_theme_font("font")
			for character in node.text:
				if not character.strip_edges().is_empty() and not font.has_char(character.unicode_at(0)): missing_glyphs.append(character)
	check(overflow.is_empty(), kind + speaker + " horizontal bounds")
	check(missing_glyphs.is_empty(), kind + speaker + " font glyphs")
	check("交流と育成" in labels and not labels.any(func(t): return "絵は仮素材" in t), "current UI subtitle")
	var record := {"kind":kind,"speaker_id":speaker,"resolution":[dimensions.x,dimensions.y],"wide":app.wide,"horizontal_overflow":overflow,"missing_glyphs":missing_glyphs,"rendering":"NOT_RUN" if dry else "real_X11_viewport","method":"UI fixture using existing authored line; not calendar reachability","content_version":app.master.manifest.content_version}
	if portrait != null:
		record["displayed_character_id"] = portrait.character_id
		record["texture_path"] = portrait.portrait_texture.resource_path if portrait.portrait_texture != null else ""
		check(portrait.character_id == ("C31" if kind == "fallback_story" else speaker), speaker + " follows actual speaker")
		check((portrait.portrait_texture != null) == (kind == "event"), speaker + " production/fallback branch")
		record["event_id"] = fixture.event.event_id
		record["event_owner_id"] = fixture.event.owner_id
		record["line_index"] = fixture.index
		record["line_text"] = fixture.event.lines[fixture.index].text
		var area: Rect2 = portrait.get_global_rect()
		check(area.position.y >= 0 and area.end.y <= dimensions.y, "portrait entirely in viewport")
		var source := Art.upper_body(Vector2(1120,2240))
		var fitted := Art.contain(source.size, Rect2(Vector2.ZERO,portrait.size))
		record["source_rect"] = [source.position.x,source.position.y,source.size.x,source.size.y]
		record["display_rect"] = [fitted.position.x,fitted.position.y,fitted.size.x,fitted.size.y]
		check(source.position.y == 0 and source.size.y == 1008, "original headroom preserved")
		check(is_equal_approx(fitted.size.x / fitted.size.y, source.size.x / source.size.y), "portrait aspect ratio preserved")
	else:
		check(court != null, "court found")
		record["background_path"] = court.background_texture.resource_path if court.background_texture != null else ""
		record["portrait_path"] = court.portrait_texture.resource_path if court.portrait_texture != null else ""
		if kind == "home": check(court.background_texture != null and court.portrait_texture != null, "home uses both production images")
	var stem := kind + ("_"+speaker if not speaker.is_empty() else "") + "_%dx%d" % [dimensions.x,dimensions.y]
	if not dry:
		await RenderingServer.frame_post_draw
		var pixels := root.get_texture().get_image()
		var png := output.path_join(stem + ".png")
		check(pixels != null and not pixels.is_empty(), "real viewport pixels exist")
		if pixels != null and not pixels.is_empty():
			check(pixels.get_size() == dimensions, "exact screenshot dimensions")
			check(pixels.save_png(png) == OK, "save PNG")
			record["png"] = png.trim_prefix("res://../")
			record["png_sha256"] = FileAccess.get_sha256(png)
	var file := FileAccess.open(output.path_join(stem + ("_preparation" if dry else "") + ".json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(record,"  ",true,true)+"\n")
	captures.append(record)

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
	await settle()
	for dimensions in [Vector2i(390,844),Vector2i(1280,720)]:
		for speaker in OWNERS: await capture_case("event", speaker, dimensions)
		for kind in ["home", "fallback_home_background", "fallback_home_portrait", "fallback_home_both", "match"]:
			await capture_case(kind, "", dimensions)
		await capture_case("fallback_story", "C05", dimensions)
	# Narration and choices still show the event owner; speaking lines use their ID.
	var fixture := event_for("C01")
	app.session.state.phase = "event"
	app.session.state.story.active = {"event_id":fixture.event.event_id,"stage":"choices","index":0,"choice_id":"","lines":fixture.event.lines.duplicate(true)}
	app.navigate("event")
	await settle()
	check(app.content.find_child("StoryPortrait",true,false).character_id == fixture.event.owner_id, "choices retain event owner")
	for i in range(fixture.event.lines.size()):
		if fixture.event.lines[i].speaker_id == "NARRATOR":
			app.session.state.story.active.stage = "lines"
			app.session.state.story.active.index = i
			app.navigate("event")
			await settle()
			check(app.content.find_child("StoryPortrait",true,false).character_id == fixture.event.owner_id, "narration retains event owner")
			break
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","engine":Engine.get_version_info().string,"scope":"headless layout/resource preparation, not pixels" if dry else "real X11 rendered pixels; visual review separate","captures":captures,"failures":failures}
	var file := FileAccess.open("res://../reports/capture_art_"+("preparation" if dry else "rendering")+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ",true,true)+"\n")
	print("ART CAPTURE RESULT ",report.status," ",captures.size()," states ",failures)
	quit(0 if failures.is_empty() else 1)
