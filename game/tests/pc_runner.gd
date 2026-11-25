extends "res://tests/ui_runner.gd"
## Actual Godot input dispatch and geometry; never claims OS input or pixels.
const Deadlines = preload("res://src/ui/deadline_screen.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Bot = preload("res://tests/calendar_bot.gd")
var keyboard_path: Array = []

func key(code: Key, echo: bool = false, target: Viewport = null) -> void:
	if not echo and app.is_story() and code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		await wait_for_story_input()
	var receiver: Viewport = viewport if target == null else target
	var popup_input := receiver is PopupMenu
	for pressed in [true, false]:
		if not is_instance_valid(receiver): break
		var input := InputEventKey.new()
		input.keycode = code
		input.physical_keycode = code
		input.pressed = pressed
		input.echo = echo and pressed
		# PopupMenu consumes Window events before SubViewport GUI dispatch.
		if popup_input: Input.parse_input_event(input)
		else: receiver.push_input(input, true)
		await process_frame
	await settle()
	keyboard_path.append({"key":OS.get_keycode_string(code),"echo":echo,"popup_window_input":popup_input,"page":app.page,"phase":app.session.state.phase,"revision":app.session.state.revision})

func focus(id: String) -> void:
	var control: Control = app.content.find_child(id, true, false)
	check(control != null, "keyboard control " + id)
	if control != null: control.grab_focus()
	await settle()

func first_event() -> void:
	app.session = app.Session.new(app.master, 20261111)
	for item in [["plan_actions", {"actions":["visit_C05"],"night":"journal"}], ["plan_training",app.State.training_plan()], ["resolve_day",{}]]:
		var response: Dictionary = app.session.dispatch(app.session.command(item[0], item[1]))
		check(response.ok, "ordinary day to story " + item[0])
	app.reset_drafts()
	app.navigate("event")
	await settle()

func deadline_checks() -> void:
	# Explicit condition fixtures, not calendar reachability evidence.
	var state: Dictionary = app.State.create(app.master)
	for date in ["Y1-09-26", "Y1-09-27", "Y1-09-30", "Y1-10-01"]:
		state.day = app.master.tables.calendar.find_custom(func(d): return d.id == date)
		var notices := Deadlines.items(state, app.master)
		check((notices.size() == 0) == (date == "Y1-09-26"), "route deadline notice boundary " + date)
		if not notices.is_empty(): check(notices[0].expired == (date == "Y1-10-01"), "route deadline expiry " + date)
	state.focus_character_id = "C05"
	state.route_mode = "romance"
	for date in ["Y1-12-27", "Y1-12-28", "Y1-12-31", "Y2-01-01"]:
		state.day = app.master.tables.calendar.find_custom(func(d): return d.id == date)
		var notices := Deadlines.items(state, app.master)
		check((notices.size() == 0) == (date == "Y1-12-27"), "friendship deadline notice boundary " + date)
		if not notices.is_empty(): check(notices[0].expired == (date == "Y2-01-01"), "friendship expiry " + date)
	state.relationships.C05.romance_status = "accepted"
	check(Deadlines.items(state, app.master).is_empty(), "accepted romance does not show reconsideration warning")
	state = app.State.create(app.master)
	state.day = 153
	state.phase = "daily_result"
	state.pending_events = ["EV_C16_COMMON_01"]
	Story.begin_pending(state, app.master)
	check(state.pending_events.is_empty() and state.story.deferrals.size() == 1, "expired queue stores existing deferral")
	var notices := Deadlines.items(state, app.master)
	check(notices.size() == 1 and notices[0].expired, "expired deferred scene has a visible notice")
	check("再開できません" in notices[0].next, "expired notice does not promise rescheduling")
	state.story.deferrals.append(state.story.deferrals[0].duplicate())
	check(Deadlines.items(state, app.master).size() == 1, "duplicate deferrals produce one notice")
	state.story.deferrals.append({"event_id":"EV_C05_COMMON_01","day":153,"reason":"保留"})
	check(Deadlines.items(state, app.master).size() == 1, "reschedulable event is not expired")
	app.session.state = state
	var before: String = app.Save.encode(state)
	for page in ["home", "result", "deadlines"]:
		app.navigate(page)
		await settle()
		measure("expiry_" + page)
		if page != "deadlines": check(app.content.find_child("OpenDeadlines", true, false) != null, "persistent deadline entry on " + page)
	check(app.Save.encode(state) == before, "deadline screen never mutates state or RNG")
	# The original Run 8 real saves must still decode, including all 42 M4 routes.
	var count := 0
	for filename in DirAccess.get_files_at(ProjectSettings.globalize_path("res://../reports/run9_start/reports")):
		if filename.begins_with("m4_capture_RT") and filename.ends_with(".json"):
			var original := "res://../reports/run9_start/reports/" + filename
			var decoded: Dictionary = app.saves.decode(FileAccess.get_file_as_string(original), FileAccess.get_sha256(original))
			check(decoded.ok, "existing Run 7/8 save migrates " + filename)
			if decoded.ok:
				check(app.Save.encode(app.saves.decode(app.Save.encode(decoded.state)).state) == app.Save.encode(decoded.state), "existing save exact roundtrip " + filename)
			count += 1
	check(count == 42, "42 previous-content M4 save fixtures checked; actual=" + str(count))

func run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280,720)
	viewport.gui_disable_input = false
	root.add_child(viewport)
	app = Scene.instantiate()
	viewport.add_child(app)
	app.text_delay = 0.0
	app.reduced_motion = false
	app.navigate("home")
	await settle()
	app.saves = app.Save.new(app.master,"user://run9_pc_saves")
	app.profile_repo = app.ProfileRepo.new(app.master,"user://run9_pc_profile.json")
	await first_event()
	var original: Dictionary = app.session.state.duplicate(true)
	await key(KEY_ENTER)
	check(app.session.state.story.active.index == 1, "Enter advances one line without focus")
	await key(KEY_ENTER, true)
	check(app.session.state.story.active.index == 1, "held key echo cannot advance")
	if app.content.find_child("StoryArtwork", true, false) != null:
		await focus("AdvanceEvent")
		await key(KEY_SPACE)
		check(app.session.state.story.active.index == 1 and app.content.find_child("StoryArtwork", true, false) == null,
			"Space dismisses the illustrated scene without advancing its line")
	await focus("AdvanceEvent")
	await key(KEY_SPACE)
	check(app.session.state.story.active.index == 2, "Space advances focused button exactly once")
	check(viewport.gui_get_focus_owner() != null and viewport.gui_get_focus_owner().name == "AdvanceEvent", "focus survives rebuild")
	var before_back: String = app.Save.encode(app.session.state)
	await key(KEY_ESCAPE)
	check(app.page == "home" and app.Save.encode(app.session.state) == before_back, "Escape returns without consuming story")
	await click("ContinueDay")
	check(app.page == "event" and app.Save.encode(app.session.state) == before_back, "mouse resumes the same story line")
	app.session.state = original.duplicate(true)
	app.render()
	await settle()
	await focus("AdvanceEvent")
	await key(KEY_ENTER)
	var by_key: String = app.Save.encode(app.session.state)
	app.session.state = original.duplicate(true)
	app.render()
	await settle()
	await click("AdvanceEvent")
	check(app.Save.encode(app.session.state) == by_key, "mouse and keyboard produce identical command/state/RNG")
	var bot := Bot.new(app.master, "C05", "friendship")
	for i in range(1000):
		if bot.session.state.phase == "event" and bot.session.state.story.active.event_id == "EV_C05_COMMON_04": break
		if not bot.step(): break
	check(bot.error == "" and bot.session.state.story.active.get("event_id") == "EV_C05_COMMON_04", "ordinary commands reach the first important choice")
	app.session = bot.session
	app.navigate("event")
	await settle()
	while app.session.state.phase == "event" and app.session.state.story.active.stage != "choices":
		await focus("AdvanceEvent")
		await key(KEY_ENTER)
	check(viewport.gui_get_focus_owner() != null and str(viewport.gui_get_focus_owner().name).begins_with("Choice_"), "focus moves to choices")
	var first: String = viewport.gui_get_focus_owner().name
	await key(KEY_TAB)
	var second := viewport.gui_get_focus_owner()
	check(second != null and second.name != first and str(second.name).begins_with("Choice_"), "Tab selects another answer")
	var chosen: String = str(second.name).trim_prefix("Choice_")
	await key(KEY_SPACE)
	check(app.session.state.story.active.choice_id == chosen and app.session.state.story.active.stage == "response", "Space selects focused answer")
	app.navigate("save")
	await settle()
	await focus("ImportText")
	var state_before_text: String = app.Save.encode(app.session.state)
	await key(KEY_ENTER)
	check(app.Save.encode(app.session.state) == state_before_text and app.page == "save", "TextEdit Enter is not a game action")
	await key(KEY_ESCAPE)
	check(app.page == "event", "Escape returns to the prior page")
	# A modal owns Escape; cancellation cannot change the underlying page/state.
	app.confirm("操作確認", func(): failures.append("cancel invoked confirmation"))
	await settle()
	var dialog: ConfirmationDialog
	for child in app.get_children():
		if child is ConfirmationDialog: dialog = child
	check(dialog != null, "confirmation dialog exists")
	await key(KEY_ESCAPE, false, dialog)
	check(app.page == "event" and app.Save.encode(app.session.state) == state_before_text, "Escape cancels modal only")
	app.session = app.Session.new(app.master, 20261111)
	app.save_slot = "quick"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(app.saves.slot_path("quick")))
	app.navigate("save")
	await settle()
	await focus("SaveSlotNow")
	await key(KEY_ENTER)
	var saved: Dictionary = app.saves.read("quick")
	check(saved.ok and app.Save.encode(saved.state) == app.Save.encode(app.session.state), "quick slot keyboard write and exact decode")
	var settings_state: String = app.Save.encode(app.session.state)
	await focus("ReducedMotion")
	await key(KEY_SPACE)
	check(app.reduced_motion and app.Save.encode(app.session.state) == settings_state, "reduced motion changes presentation only")
	app.reset_drafts()
	app.show_individuals = true
	app.navigate("training")
	await settle()
	await focus("Rest_C02")
	await key(KEY_SPACE)
	check("C02" in app.training_draft.rest_ids, "Space toggles CheckButton on")
	await key(KEY_ENTER)
	check("C02" not in app.training_draft.rest_ids, "Enter toggles CheckButton off")
	await focus("Intensity")
	await key(KEY_ENTER)
	var option: OptionButton = app.content.find_child("Intensity", true, false)
	var popup := option.get_popup()
	check(popup.visible, "Enter opens OptionButton popup")
	await key(KEY_DOWN, false, popup)
	await key(KEY_ENTER, false, popup)
	check(app.training_draft.intensity == "strong", "arrow and Enter select popup item")
	var draft: Dictionary = app.training_draft.duplicate(true)
	await key(KEY_ESCAPE)
	check(app.training_draft == draft, "back preserves unconfirmed training")
	await deadline_checks()
	for dimensions in [Vector2i(390,844), Vector2i(1280,720), Vector2i(1920,1080)]:
		viewport.size = dimensions
		await settle()
		for enlarge in [false,true]:
			app.large_text = enlarge
			for owner in ["C05","C14","C22","C24","C25"]:
				app.session = app.Session.new(app.master, 20261111)
				var event: Dictionary = app.master.events["EV_" + owner + "_COMMON_01"]
				app.session.state.phase = "event"
				app.session.state.story.active = {"event_id":event.event_id,"stage":"lines","index":0,"choice_id":"","lines":event.lines.duplicate(true)}
				app.navigate("event")
				await settle()
				measure("event_" + owner)
				var reading: Control = app.content.find_child("StoryReading",true,false)
				var stage: Control = app.content.find_child("StoryStage",true,false)
				check(stage != null and stage.size.is_equal_approx(Vector2(dimensions)), "ADV stage covers viewport")
				check(reading != null and absf(reading.get_global_rect().end.y - dimensions.y) <= 24, "message window anchored to bottom")
				check(app.story_background != null and app.story_background.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED, "ADV background uses cover")
				app.session.state.story.active.stage = "choices"
				app.render()
				await settle()
				measure("choices_" + owner)
				var choices: Control = app.content.find_child("StoryChoices",true,false)
				check(choices != null and choices.get_global_rect().get_center().distance_to(Vector2(dimensions) / 2) <= 2, "choices centered")

	var report := {"status":"PASS" if failures.is_empty() else "FAIL", "assertions":checks,"failures":failures,"layouts":layouts,"keyboard_path":keyboard_path,"pointer_path":click_path,
		"scope":"headless Godot geometry and synthetic keyboard/mouse; condition-only deadline fixtures; 42 real prior saves; no OS input or rendered pixels"}
	var file := FileAccess.open("res://../reports/pc_tests.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true))
	print("PC RESULT ", report.status, " assertions=", checks, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
