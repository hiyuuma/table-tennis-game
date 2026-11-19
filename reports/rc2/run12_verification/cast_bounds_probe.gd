extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = load("res://scenes/main.tscn")
	var bot_script = load("res://tests/calendar_bot.gd")
	var save_script = load("res://src/infrastructure/save_repository.gd")
	for reduced_motion in [false, true]:
		for owner in ["C02", "C09", "C16", "C21"]:
			var viewport := SubViewport.new()
			viewport.size = Vector2i(390, 844)
			root.add_child(viewport)
			var app = scene.instantiate()
			viewport.add_child(app)
			app.reduced_motion = reduced_motion
			var repo = save_script.new(app.master, "user://m4_capture")
			var route: String = "RT" + owner.substr(1) + "_R"
			var decoded: Dictionary = repo.decode(FileAccess.get_file_as_string("res://../reports/m4_capture_" + route + ".json"))
			if not decoded.get("ok", false):
				printerr(route, " decode failed ", decoded)
				quit(1)
				return
			var bot = bot_script.new(app.master, owner, "romance")
			bot.session.state = decoded.state
			app.session = bot.session
			app.reset_drafts()
			app.navigate("event")
			var cast_node: Control = app.content.find_child("Cast_" + owner, true, false)
			print(route, " reduced_motion=", reduced_motion, " fixed fps=120; viewport ", viewport.size)
			print("initial ", cast_node.get_global_rect())
			for frame in range(8): await process_frame
			print("after 8 frames ", cast_node.get_global_rect())
			for frame in range(36): await process_frame
			print("after 44 frames ", cast_node.get_global_rect())
			viewport.queue_free()
			await process_frame
	quit()
