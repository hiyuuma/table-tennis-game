extends SceneTree
## Real API-driven capture. --dry-run validates preparation without claiming pixels.
## xvfb-run -a <godot> --path game --display-driver x11 --audio-driver Dummy \
##   --resolution 390x844 -s res://tests/capture_screens.gd -- --screen=event --route=RT05_R
const Bot = preload("res://tests/calendar_bot.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Validator = preload("res://src/infrastructure/state_validator.gd")
var options := {"screen":"home", "route":"RT05_R", "event":"", "output-dir":"res://../reports/screenshots", "line":"0", "seed":"20261111", "width":"390", "height":"844"}
var dry_run := false

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--dry-run": dry_run = true
		elif arg.begins_with("--") and "=" in arg:
			var pair := arg.trim_prefix("--").split("=", true, 1)
			if not options.has(pair[0]):
				printerr("Unknown option: ", pair[0]); quit(2); return
			options[pair[0]] = pair[1]
		elif not arg.begins_with("--"): options["output-dir"] = arg # M1 positional compatibility
		else:
			printerr("Invalid argument: ", arg); quit(2); return
	var route: String = options.route
	if route not in ["RT05_R", "RT05_F", "RT14_R", "RT14_F", "RT24_R", "RT24_F"] or options.screen not in ["home", "actions", "training", "match", "result", "members", "records", "routes", "event", "ending", "tournament", "schools", "recollections"]:
		printerr("Invalid route or screen"); quit(2); return
	var scene = load("res://scenes/main.tscn").instantiate()
	var viewport: Viewport = root
	if dry_run:
		var headless_view := SubViewport.new()
		headless_view.size = Vector2i(int(options.width), int(options.height))
		root.add_child(headless_view)
		viewport = headless_view
	viewport.add_child(scene)
	var owner := "C" + route.substr(2, 2)
	var mode := "romance" if route.ends_with("R") else "friendship"
	var bot := Bot.new(scene.master, owner, mode, int(options.seed))
	var event_id: String = options.event
	if event_id == "" and options.screen == "event": event_id = "EV_" + owner + "_" + route.right(1) + "_02"
	if event_id == "" and options.screen == "ending": event_id = "EV_" + owner + "_END_" + route.right(1)
	if event_id != "" and not scene.master.events.has(event_id):
		printerr("Unknown event: ", event_id); quit(2); return
	var ready := false
	for i in range(10000):
		var s: Dictionary = bot.session.state
		match options.screen:
			"home", "actions", "training", "members", "routes": ready = true
			"result": ready = s.phase == "daily_result"
			"match": ready = s.phase == "match" and s.match.point_index >= 4
			"records": ready = s.phase == "planning" and s.day == 153
			"tournament": ready = s.phase == "tournament_ready"
			"schools": ready = s.day >= 335 and s.phase == "planning"
			"recollections": ready = not bot.session.profile.memories.is_empty() and s.phase != "event"
			"event", "ending": ready = s.phase == "event" and s.story.active.event_id == event_id
		if ready or not bot.step(): break
		if i % 50 == 0: await process_frame
	if not ready:
		printerr("Capture state unreachable: ", bot.error, " / ", event_id); quit(3); return
	for i in range(maxi(0, int(options.line))):
		if bot.session.state.phase != "event" or not bot.send("advance_event"):
			printerr("Requested line is outside event"); quit(3); return
	var validation := Validator.validate(bot.session.state, scene.master)
	if validation != "":
		printerr("Capture state invalid: ", validation); quit(3); return
	# This is the session built exclusively by gameplay commands, not a display mock.
	scene.session = bot.session
	scene.selected_contact = owner
	scene.reset_drafts()
	if options.screen == "recollections" and not scene.session.profile.memories.is_empty(): scene.memory_key = scene.session.profile.memories.keys()[0]
	scene.navigate("event" if options.screen == "ending" else options.screen)
	for i in range(12): await process_frame
	var out_dir: String = ProjectSettings.globalize_path(options["output-dir"])
	DirAccess.make_dir_recursive_absolute(out_dir)
	var resolution: Vector2i = viewport.size
	var stem: String = options.screen + ("_" + route if options.screen in ["event", "ending"] else "") + "_%dx%d" % [resolution.x, resolution.y]
	var evidence := {"screen":options.screen,"route":route,"event_id":event_id,"date":Story.date(bot.session.state, scene.master),"phase":bot.session.state.phase,"method":"calendar_commands_only","commands":bot.commands,"content_version":scene.master.manifest.content_version,"state_sha256":scene.Save.encode(bot.session.state).sha256_text(),"rendering":"NOT_RUN" if dry_run else "real_viewport","resolution":[resolution.x,resolution.y]}
	var overflow: Array = []
	for node in scene.content.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		if rect.position.x < -0.5 or rect.end.x > resolution.x + 0.5: overflow.append(str(node.name))
	evidence["horizontal_overflow"] = overflow
	if not overflow.is_empty():
		printerr("Capture layout overflow: ", overflow); quit(5); return
	if not dry_run:
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img == null or img.is_empty():
			printerr("No rendered pixels; use Xvfb/X11"); quit(4); return
		var code := img.save_png(out_dir.path_join(stem + ".png"))
		if code != OK:
			printerr("PNG write failed: ", code); quit(4); return
		print("capture saved: ", out_dir.path_join(stem + ".png"))
	var file := FileAccess.open(out_dir.path_join(stem + ("_preparation" if dry_run else "") + ".json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(evidence, "  ", true, true) + "\n")
	print("CAPTURE PREPARATION PASS ", options.screen, " ", route, " ", evidence.date)
	quit(0)
