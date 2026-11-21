extends SceneTree
## v2 catalog contracts, import availability, and runtime fallback selection.
const Art = preload("res://src/ui/art_resources.gd")
const Audio = preload("res://src/ui/audio_director.gd")
const Main = preload("res://scenes/main.tscn")
const BASE := "res://assets/v2/"
var assertions := 0
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	assertions += 1
	if not ok:
		failures.append(message)
		printerr("RUN17 FAIL ", message)

func imported(folder: String, id: String) -> void:
	var path := BASE + folder + "/" + id + ".png"
	check(ResourceLoader.exists(path, "Texture2D"), path + " imports")

func run() -> void:
	var catalog := Art.v2_manifest()
	check(Art.using_v2(), "v2 defaults on")
	for id in catalog.portraits:
		imported("portraits", id)
		imported("portraits/cutout", id)
	for id in catalog.expressions:
		imported("portraits/expr_full", id)
		imported("portraits/cutout/expr_full", id)
	for i in range(1, 31):
		var owner := "C%02d" % i
		var portrait := Art.cutout(owner, "")
		check(portrait != null and portrait.resource_path.begins_with(BASE), owner + " v2 cutout")
		if portrait != null:
			var image := portrait.get_image()
			check(image != null and image.detect_alpha() != Image.ALPHA_NONE, owner + " cutout has alpha")
	var states := ["ANGRY", "FOCUSED", "FRUSTRATED", "JOY", "SAD", "SHY", "SMILE", "SURPRISED", "TEARS", "UNCERTAIN"]
	for i in range(2, 26):
		var owner := "C%02d" % i
		for state in states:
			var id: String = owner + "_" + state
			check(Art.expression_file(owner, id, "UNIFORM") == id, id + " standard expression")
			if owner == "C02":
				check(Art.expression_file(owner, id, "UNIFORM_FRONT") == id + "_FRONT", id + " front expression")
	for outfit in ["CASUAL_SUM1", "YUKATA", "SPORT", "JERSEY"]:
		var sprite := Art.cutout("C05", "C05_JOY", outfit)
		check(sprite != null and sprite.resource_path.ends_with("C05_" + outfit + ".png"), outfit + " keeps neutral outfit")
	check(Art.expression_file("C03", "C03_JOY", "UNIFORM_FRONT").is_empty(), "front pose without matching expression stays neutral")
	var joy := Art.cutout("C05", "C05_JOY")
	check(joy != null and joy.resource_path.ends_with("/expr_full/C05_JOY.png"), "ADV uses the alpha expression")
	check(Art.cutout("C01", "C01_JOY") == Art.cutout("C01", ""), "C01 neutral fallback")
	check(Art.expression("C31", "C31_JOY") == null, "invalid owner fallback")
	check(Art.expression_file("C05", "C02_JOY", "").is_empty(), "wrong owner rejected")
	check(Art.cutout("C05", "C05_NEUTRAL") == Art.cutout("C05", ""), "neutral uses base")
	check(Art.background("BG_CODE_GYM") == Art.background("BG_SHIOKAZE_GYM"), "gym alias")
	check(Art.background("BG_MISSING") == Art.background("BG_SHIOKAZE_GYM"), "v2 missing background fallback")
	for id in catalog.backgrounds:
		imported("backgrounds", id)
		var image := Art.background(id)
		check(image != null and image.resource_path.ends_with("/" + id + ".png"), id + " resolves distinctly")
	for id in catalog.cgs: imported("cg", id)
	var app := Main.instantiate()
	root.add_child(app)
	var assigned := {}
	for event_id in catalog.cg_by_event:
		var id: String = catalog.cg_by_event[event_id]
		var event: Dictionary = app.master.events.get(event_id, {})
		check(event.get("lines", []).any(func(line): return line.get("cg_id") == id), event_id + " authored cue")
		verify_cg(id, event_id, assigned)
	for event_id in catalog.cg_by_line:
		var event: Dictionary = app.master.events.get(event_id, {})
		for index in catalog.cg_by_line[event_id]:
			var id: String = catalog.cg_by_line[event_id][index]
			var lines: Array = event.get("lines", [])
			check(int(index) < lines.size(), event_id + " cue points to a real line")
			if int(index) < lines.size():
				check(Art.cg_for_line(event_id, lines[int(index)], int(index), "T2") == id, id + " injected only for presentation")
			verify_cg(id, event_id, assigned)
	for id in catalog.unassigned_cgs:
		check(id in catalog.cgs and not assigned.has(id), id + " explicitly unassigned")
	check(assigned.size() + catalog.unassigned_cgs.size() == catalog.cgs.size(), "all CGs accounted for")
	check(Art.cg_ids().size() == assigned.size(), "gallery exposes only assigned CG slots")
	var festival: Dictionary = app.master.events.EV_SEASON_06
	app.gallery_tab = "cg"
	app.page = "gallery"
	app.render()
	check(not app.gallery_cgs.has("CG_COMMON_02") and not app.gallery_cgs.has("CG_COMMON_05"), "new common CGs require viewing history")
	app.session.profile.memories["run17_festival"] = {
		"event_id": festival.event_id, "lines": festival.lines, "response_lines": [],
		"context": {"T": "T1"}, "choice_id": ""
	}
	app.render()
	check(app.gallery_cgs.get("CG_SAMPLE_FESTIVAL") == festival.event_id, "completed festival unlocks the injected CG")
	check(not app.gallery_cgs.has("CG_COMMON_05"), "unqualified festival history cannot unlock the national photo")
	for outcome in [null, "T0", "T1", "T2", "T3"]:
		var expected := "CG_COMMON_05" if outcome in ["T2", "T3"] else ""
		check(Art.cg_for_line(festival.event_id, festival.lines[1], 1, outcome) == expected,
			"national photo result gate " + str(outcome))
	app.session.profile.memories.run17_festival.context.T = "T2"
	app.render()
	check(app.gallery_cgs.get("CG_COMMON_05") == festival.event_id, "festival history unlocks the national retrospective CG")
	var celebration: Dictionary = app.master.events.EV_SEASON_05
	app.session.profile.memories["run18_celebration"] = {
		"event_id": celebration.event_id, "lines": celebration.lines, "response_lines": []
	}
	app.render()
	check(app.gallery_cgs.get("CG_COMMON_02") == celebration.event_id, "celebration history unlocks the camp CG")
	app.page = "replay"
	app.memory_key = "run17_festival"
	app.memory_index = 1
	app.session.state.summer.T = "T1"
	app.render()
	check(app.story_background.texture.resource_path.ends_with("/CG_COMMON_05.png"),
		"replay uses a qualifying memory even when the current year did not qualify")
	app.session.profile.memories.run17_festival.context.T = "T1"
	app.session.state.summer.T = "T2"
	app.render()
	check(not app.story_background.texture.resource_path.ends_with("/CG_COMMON_05.png"),
		"replay does not show a national photo from a nonqualifying memory")

	check(Art.outfit_for({"event_id": "EV_C05_DATE_R_01", "type": "date"}, 8).begins_with("CASUAL_SUM"),
		"summer outing resolves to summer casual")
	check(Art.outfit_for(festival, 8) == "YUKATA", "festival resolves to yukata")
	check(Art.scene_background("EV_C11_END_F", "BG_CODE_GYM") == "BG_CLUBROOM", "club room scene")
	for context in catalog.background_by_context:
		var backdrop := Art.context_backdrop(context)
		check(backdrop != null and backdrop.texture.resource_path.ends_with(catalog.background_by_context[context] + ".png"), context + " venue")
		if backdrop != null: backdrop.free()
	var audio := Audio.new()
	root.add_child(audio)
	check(audio.music_id("title", "", "") == "BGM_TITLE", "title audio cue")
	check(audio.music_id("match", "match_close", "") == "BGM_MATCH_CLOSE", "close match audio cue")
	check(audio.music_id("event", "", "ALBUM_YEAR") == "BGM_YEAR_END", "event music override")
	check(audio.music_id("members", "", "") == "BGM_DAILY", "default audio cue")
	audio.scene("event", "", "EV_SEASON_06", true)
	audio.scene("event", "", "EV_SEASON_06", true)
	audio.signal_effect("point")
	check(audio.current_event_key == "event:EV_SEASON_06", "event-entry playback key")
	check(audio.stream("BGM_MISSING") == null, "missing audio is safe")
	ProjectSettings.set_setting("presentation/use_v2_art", false)
	check(Art.portrait_path("C05") == "res://assets/portraits/C05.png", "legacy portrait switch")
	check(Art.cutout("C05", "C05_JOY").resource_path == "res://assets/portraits/cutout/C05_JOY.png", "legacy cutout switch")
	check(Art.cg_for_line("EV_SEASON_06", {}, 0) == "", "legacy mode suppresses new cues")
	check(Art.textures.size() <= 4, "bounded texture cache")
	var status := "PASS" if failures.is_empty() else "FAIL"
	print("RUN17 ART ", status, " ", assertions, " assertions")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var report := FileAccess.open(args[0], FileAccess.WRITE)
		report.store_string(JSON.stringify({
			"status": status, "assertions": assertions, "failures": failures,
			"portraits": catalog.portraits.size(), "expressions": catalog.expressions.size(),
			"backgrounds": catalog.backgrounds.size(), "cgs": catalog.cgs.size(),
			"cg_assignments": assigned
		}, "  ") + "\n")
	quit(0 if failures.is_empty() else 1)

func verify_cg(id: String, event_id: String, assigned: Dictionary) -> void:
	var texture := Art.cg(id, event_id)
	check(texture != null and texture.resource_path == BASE + "cg/" + id + ".png", id + " event binding")
	check(Art.cg(id, "EV_NOT_ALLOWED") == null, id + " cannot appear in another event")
	assigned[id] = event_id
