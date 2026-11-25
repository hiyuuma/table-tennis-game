extends "res://tests/pc_runner.gd"

func press_at(position: Vector2) -> void:
	for pressed in [true, false]:
		var input := InputEventMouseButton.new()
		input.position = position
		input.global_position = position
		input.button_index = MOUSE_BUTTON_LEFT
		input.pressed = pressed
		viewport.push_input(input, true)

func run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	app = Scene.instantiate()
	viewport.add_child(app)
	app.text_delay = 0.03
	app.reduced_motion = false
	await first_event()
	check(is_instance_valid(app.title_card), "fresh event opens a title card")
	check(app.title_card.get_parent() == app and app.title_card.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"title card does not intercept input")
	var first_line_state: Dictionary = app.session.state.duplicate(true)
	var line: Label = app.dialogue
	var position := line.get_global_rect().get_center()
	check(line.visible_characters != -1 and not app.story_prompt.visible, "prompt is hidden while text reveals")
	app.story_auto = true
	press_at(position)
	check(line.visible_characters == -1 and app.story_prompt.visible, "message click reveals line and prompt")
	var expected := clampf(0.9 + 0.045 * line.text.length(), 1.0, 6.0)
	check(is_equal_approx(app.story_timer.wait_time, expected), "auto delay uses displayed character count")
	app.story_auto = false
	press_at(position)
	check(app.session.state.story.active.index == 0, "rapid repeat does not consume the revealed line")
	await wait_for_story_input()
	press_at(position)
	check(app.session.state.story.active.index == 1, "message click advances exactly once")
	var cg_key := "%s:lines:1" % first_line_state.story.active.event_id
	check(app.shaken_cg_key == cg_key, "authored CG cue triggers the shake")
	await create_timer(0.24).timeout
	check(app.story_background.offset_left == 0 and app.story_background.offset_right == 0,
		"CG shake restores the background offsets")
	app.render()
	await settle()
	check(app.story_background.offset_left == 0 and app.story_background.offset_right == 0,
		"rebuilding the same CG does not shake again")
	app.navigate("home")
	app.session.state = first_line_state
	app.navigate("event")
	await settle()
	check(not is_instance_valid(app.title_card), "returning to a read event does not show the card")
	for dimensions in [Vector2i(390, 844), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		viewport.size = dimensions
		app.large_text = true
		app.render()
		await settle()
		measure("rc3_dialogue_large_text")
	app.restore(first_line_state)
	await settle()
	check(not is_instance_valid(app.title_card), "restoring an open scene suppresses its title card")
	app.reduced_motion = true
	app.render()
	await settle()
	check(not is_instance_valid(app.transition_fade) and not is_instance_valid(app.title_card),
		"reduced motion clears overlays")
	print("RC3 UI ", "PASS" if failures.is_empty() else "FAIL", " assertions=", checks)
	quit(0 if failures.is_empty() else 1)
