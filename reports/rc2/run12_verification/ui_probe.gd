extends SceneTree
const Scene = preload("res://scenes/main.tscn")
var failures: Array[String] = []

func _initialize() -> void:
	go.call_deferred()

func expect(condition: bool, label: String) -> void:
	print("PASS " if condition else "FAIL ", label)
	if not condition: failures.append(label)

func go() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390,844)
	root.add_child(viewport)
	var app = Scene.instantiate()
	viewport.add_child(app)
	await process_frame
	expect(app.page == "title", "normal entry opens title")
	app.content.find_child("TitleNew", true, false).pressed.emit()
	expect(app.page == "home", "title starts a year")
	var event: Dictionary = app.master.events.EV_C05_COMMON_04
	var state: Dictionary = app.session.state
	state.phase = "event"
	state.story.active = {"event_id":event.event_id, "index":0, "stage":"lines", "choice_id":"", "lines":event.lines.duplicate(true)}
	app.navigate("event")
	await process_frame
	var text: Label = app.content.find_child("DialogueText", true, false)
	expect(text.visible_characters < text.text.length(), "typewriter initially hides unread glyphs")
	app.advance_story()
	expect(text.visible_characters == -1 and state.story.active.index == 0, "first click completes typing without advancing")
	app.toggle_story_log()
	expect(app.content.find_child("StoryBacklog", true, false) != null, "current line shows in backlog")
	app.toggle_story_log()
	app.story_hidden = true
	app.render()
	expect(app.content.find_child("AdvanceEvent", true, false) == null and app.story_background != null, "hide UI preserves artwork")
	app.story_hidden = false
	app.render()
	expect(app.content.find_child("SkipRead", true, false).disabled, "unread skip disabled by default")
	app.reduced_motion = true
	app.toggle_story_auto()
	app.tick_story()
	expect(app.session.state.story.active.index == 1, "auto invokes normal advance")
	app.navigate("save")
	expect(app.page == "save", "open save from event")
	app.go_back()
	expect(app.page == "event" and app.session.state.story.active.index == 1, "return from save retains cursor")
	var profile: Dictionary = app.session.profile
	var memory := {"event_id":event.event_id, "choice_id":"", "lines":event.lines, "response_lines":[], "context":{}}
	var key := JSON.stringify(memory, "", true, true).sha256_text()
	profile.memories[key] = memory
	var saved: String = app.Save.encode(app.session.state)
	app.navigate("gallery")
	app.content.find_child("Memory_" + key.substr(0,12), true, false).pressed.emit()
	expect(app.page == "replay" and app.content.find_child("StoryStage", true, false) != null, "gallery uses shared ADV")
	app.advance_story()
	expect(app.memory_index == 1 and app.Save.encode(app.session.state) == saved, "replay does not change state")
	app.bgm_volume = 0.35
	app.se_volume = 0.55
	app.muted = true
	app.skip_unread = true
	app.save_settings()
	app.bgm_volume = 1.0
	app.muted = false
	app.skip_unread = false
	app.read_settings()
	expect(is_equal_approx(app.bgm_volume, 0.35) and is_equal_approx(app.se_volume, 0.55) and app.muted and app.skip_unread, "settings survive reloading")
	expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("BGM")) and AudioServer.is_bus_mute(AudioServer.get_bus_index("SE")), "both audio channels receive mute")
	app.session = app.Session.new(app.master)
	app.reset_drafts()
	app.navigate("home")
	app.content.find_child("OpenPlanning", true, false).pressed.emit()
	expect(app.page == "planning", "calendar opens combined plan")
	var resolve: Button = app.find_child("ResolveCombined", true, false)
	expect(resolve != null and not resolve.disabled, "fixed plan action is available")
	app.action_draft[0] = "visit_C05"
	resolve.pressed.emit()
	expect(app.session.state.plan.actions == ["visit_C05"] and not app.session.state.plan.training.is_empty(), "combined plan submits independent inputs")
	expect(app.page == "event" and app.session.state.day == 0, "combined action reaches the day scene")
	var before_skip: int = app.session.state.revision
	app.skip_story()
	for i in 32:
		if app.page != "event" or app.session.state.story.active.stage == "choices": break
		app.tick_story()
	expect(app.session.state.revision > before_skip and (app.page != "event" or app.session.state.story.active.stage == "choices"), "explicit all-skip runs up to the next choice or end")
	print("RUN12 UI RESULT ", "PASS" if failures.is_empty() else "FAIL")
	quit(0 if failures.is_empty() else 1)
