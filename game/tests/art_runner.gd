extends SceneTree
const Art = preload("res://src/ui/art_resources.gd")
const Portrait = preload("res://src/ui/story_portrait.gd")
const Court = preload("res://src/ui/court_view.gd")
var failures: Array = []
var checks := 0
var loaded: Array = []

func _initialize() -> void: run.call_deferred()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		printerr("ART FAIL: ", message)

func run() -> void:
	ProjectSettings.set_setting("presentation/use_v2_art", false)
	for i in range(1, 32):
		var path := Art.portrait_path("C%02d" % i) if i <= 30 else Art.GYM
		var texture := Art.texture(path)
		check(texture != null, path + " loads as Texture2D")
		if texture == null: continue
		var pixels := texture.get_image()
		check(pixels != null and not pixels.is_empty(), path + " decodes pixels")
		pixels.clear_mipmaps()
		var hash := HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(pixels.get_data())
		var pixel_sha := hash.finish().hex_encode()
		var expected := Vector2(1120, 2240) if i <= 30 else Vector2(1920, 1280)
		check(texture.get_size() == expected, path + " native dimensions")
		loaded.append({"path":path,"width":texture.get_width(),"height":texture.get_height(),"decoded":pixels != null and not pixels.is_empty(),"pixel_sha256":pixel_sha,"format":pixels.get_format()})
	var selected: String = Art.asset_manifest().preferred_expression_method
	for method in ["head_full_replacement", "face_patch"]:
		Art.manifest.preferred_expression_method = method
		for expression in ["JOY", "FRUSTRATED", "UNCERTAIN", "SHY", "FOCUSED"]:
			var texture := Art.expression("C05", "C05_" + expression)
			check(texture != null and texture != Art.portrait("C05") and texture.get_size() == Vector2(1120, 2240), method + " / " + expression)
	Art.manifest.preferred_expression_method = selected
	check(Art.expression("C05", "C05_MISSING") == Art.portrait("C05"), "missing expression selects neutral")
	for id in ["BG_SHIOKAZE_GYM_EVENING", "BG_SCHOOLROAD", "BG_COMMUNITY_HALL", "BG_HOME_LIVING", "BG_CLASSROOM"]:
		check(Art.background(id) != Art.background("BG_CODE_GYM"), id + " resolves through the manifest")
	check(Art.background("BG_MISSING") == Art.background("BG_CODE_GYM"), "missing background selects gym")
	check(Art.textures.size() <= 4, "bounded texture cache")
	for invalid in ["", "NARRATOR", "C00", "C31", "C5", "../C05", "青木 桜"]:
		check(Art.portrait(invalid) == null, "invalid/non-character ID safely falls back: " + invalid)
	check(Art.texture("res://assets/portraits/not_present.png") == null, "absent image safely falls back")
	check(Art.texture("res://src/ui/ui_theme.gd") == null, "non-texture resource safely falls back")
	var broken := "res://../reports/run8_broken_texture.ctex"
	var file := FileAccess.open(broken, FileAccess.WRITE)
	file.store_string("intentional invalid compressed texture for load-failure test")
	file.close()
	check(Art.texture(broken) == null, "unreadable texture safely falls back (expected engine diagnostic)")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(broken))
	var portrait := Portrait.new()
	portrait.character_id = "C31"
	root.add_child(portrait)
	check(portrait.portrait_texture == null, "missing portrait selects procedural branch")
	portrait.character_id = "C26"
	check(portrait.portrait_texture != null, "changing speaker refreshes artwork")
	var court := Court.new()
	root.add_child(court)
	check(court.background_texture != null and court.portrait_texture != null, "home background and C05 both load")
	var match_court := Court.new()
	match_court.match_mode = true
	root.add_child(match_court)
	check(match_court.background_texture == null and match_court.portrait_texture == null, "match retains procedural presentation")
	await process_frame
	var report := {"status":"PASS" if failures.is_empty() else "FAIL","assertions":checks,"textures":loaded,"manifest_sha256":FileAccess.get_sha256("res://assets/ASSET_MANIFEST.json"),"failures":failures,"scope":"Godot resource loading/decoded images and fallback selection; headless is not rendered pixel evidence"}
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else "res://../reports/art_tests.json"
	file = FileAccess.open(output, FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ",true,true)+"\n")
	print("ART RESULT ",report.status," ",checks," checks; ",loaded.size()," textures")
	quit(0 if failures.is_empty() else 1)
