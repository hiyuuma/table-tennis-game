extends SceneTree
## Run from an absolute path with --main-pack. All res:// reads use the exported PCK.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var packed = load("res://scenes/main.tscn")
	if packed == null:
		printerr("PACKAGE_FAIL main scene missing"); quit(2); return
	var app = packed.instantiate()
	root.add_child(app)
	await process_frame
	if app.session == null or app.master.events.size() != 1 + 21 * app.master.annual.owners.size() + 2 * app.master.annual.owners.filter(func(id): return id in ["C02","C03","C04"]).size():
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
