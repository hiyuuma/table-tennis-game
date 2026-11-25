extends "res://tests/capture_run17.gd"

func take(label: String, delay: float, card_expected := false) -> void:
	await create_timer(delay).timeout
	await RenderingServer.frame_post_draw
	if is_instance_valid(app.title_card) != card_expected:
		failures.append(label + ": unexpected title card visibility")
	if is_instance_valid(app.transition_fade):
		failures.append(label + ": transition still visible")
	var name := "%s_%dx%d.png" % [label, view.size.x, view.size.y]
	var image := view.get_texture().get_image()
	if image == null or image.get_size() != view.size or image.save_png(output_dir.path_join(name)) != OK:
		failures.append(name + ": PNG capture failed")
	else:
		captures.append(name)
	print("CAPTURE ", name)

func run() -> void:
	output_dir = "res://../reports/rc3/captures"
	view = SubViewport.new()
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	app = Main.instantiate()
	view.add_child(app)
	app.reduced_motion = false
	app.text_delay = 0.0
	for resolution in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(390, 844)]:
		view.size = resolution
		await process_frame
		app.navigate("title")
		await take("title", 1.4)
		app.new_year()
		await take("home", 0.4)
		var session = fixture(32)
		var state: Dictionary = session.state
		var event: Dictionary = app.master.events.EV_C05_COMMON_04
		state.phase = "event"
		state.story.active = {"event_id": event.event_id, "stage": "lines", "index": 0,
			"choice_id": "", "lines": Story.rendered_lines(state, event, app.master)}
		app.session = session
		app.navigate("event")
		await take("event_card", 0.5, true)
		await take("event_dialogue", 1.55)
		if app.content.find_child("DialogueText", true, false) == null:
			failures.append("Missing dialogue")
		state.story.active.stage = "choices"
		app.render()
		await take("event_choices", 0.5)
		if app.content.find_children("Choice_*", "Button", true, false).is_empty():
			failures.append("Missing choices")
	print("RC3 CAPTURE ", "PASS" if failures.is_empty() else "FAIL", " ", captures.size(), " images ", failures)
	quit(0 if failures.is_empty() else 1)
