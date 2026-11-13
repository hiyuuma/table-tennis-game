extends SceneTree
## Run from an absolute path with --main-pack. All res:// reads use the exported PCK.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var expected_path := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--expected-art="): expected_path = argument.trim_prefix("--expected-art=")
	if expected_path.is_empty():
		printerr("PACKAGE_FAIL missing texture evidence argument"); quit(5); return
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(expected_path))
	if expected.get("status") != "PASS" or expected.get("textures", []).size() != 31 or FileAccess.get_sha256("res://assets/ASSET_MANIFEST.json") != expected.get("manifest_sha256"):
		printerr("PACKAGE_FAIL production ledger/evidence mismatch"); quit(5); return
	for item in expected.textures:
		var texture := ResourceLoader.load(item.path, "Texture2D") as Texture2D
		if texture == null or texture.get_width() != item.width or texture.get_height() != item.height:
			printerr("PACKAGE_FAIL texture missing ", item.path); quit(5); return
		var pixels := texture.get_image()
		if pixels == null or pixels.is_empty():
			printerr("PACKAGE_FAIL texture cannot decode ", item.path); quit(5); return
		pixels.clear_mipmaps()
		var hash := HashingContext.new()
		hash.start(HashingContext.HASH_SHA256)
		hash.update(pixels.get_data())
		if hash.finish().hex_encode() != item.pixel_sha256 or pixels.get_format() != item.format:
			printerr("PACKAGE_FAIL texture pixels differ ", item.path); quit(5); return
	print("PACKAGE_ART_PASS 31 production textures: dimensions, decoded pixel hashes and ledger match checked source imports")
	var packed = load("res://scenes/main.tscn")
	if packed == null:
		printerr("PACKAGE_FAIL main scene missing"); quit(2); return
	var app = packed.instantiate()
	root.add_child(app)
	await process_frame
	var authored_owners: Array = ["C02","C03","C04","C05","C06","C07","C08","C09","C10","C11","C12","C13","C14","C15","C16","C17","C18","C19","C20","C21","C22","C23","C24","C25"]
	if app.master.annual.owners != authored_owners:
		printerr("PACKAGE_FAIL M4-4 requires all 24 owners"); quit(2); return
	if app.master.tables.characters.size() != 30 or app.master.tables.routes.size() != 48 or app.master.tables.relationships.size() != 53 or app.master.tables.skills.size() != 24:
		printerr("PACKAGE_FAIL character/route/relationship/skill counts"); quit(2); return
	print("PACKAGE_COUNTS_PASS characters=30 targets=24 routes=48 relationships=53 skills=24 events=",app.master.events.size())
	if app.session == null or app.master.events.size() != 1 + 21 * app.master.annual.owners.size() + 2 * app.master.annual.owners.filter(func(id): return id in ["C02","C03","C04","C16"]).size():
		printerr("PACKAGE_FAIL story or master missing"); quit(2); return
	if app.session.state.save_schema_version != 3 or app.master.tables.skill_runtime.size() != 24 or app.master.tables.objective_runtime.size() != 24 or app.session.state.year.schools.size() != 6:
		printerr("PACKAGE_FAIL M3 systems missing"); quit(2); return
	var commands := [["plan_actions", {"actions":["visit_C05"],"night":"journal"}], ["plan_training", app.State.training_plan()], ["resolve_day", {}]]
	for pair in commands:
		var result: Dictionary = app.session.dispatch(app.session.command(pair[0], pair[1]))
		if not result.ok:
			printerr("PACKAGE_FAIL command ", result); quit(3); return
	if app.session.state.phase != "event" or app.session.state.story.active.event_id != "EV_C05_COMMON_01":
		printerr("PACKAGE_FAIL actual story transition"); quit(3); return
	var restored: Dictionary = app.saves.decode(app.Save.encode(app.session.state))
	if not restored.ok:
		printerr("PACKAGE_FAIL save ", restored); quit(4); return
	print("PACKAGE_CONTENT_PASS ", app.master.events.size(), " events; 24 skills/objectives; six schools; real day command -> common story; schema 3 roundtrip; content=", app.master.manifest.content_version)
	quit(0)
