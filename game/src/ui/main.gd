extends Control
const Master = preload("res://src/infrastructure/master_data.gd")
const Session = preload("res://src/application/game_session.gd")
const Save = preload("res://src/infrastructure/save_repository.gd")
const State = preload("res://src/domain/game_state.gd")
const UI = preload("res://src/ui/ui_theme.gd")
const Home = preload("res://src/ui/home_screen.gd")
const Planning = preload("res://src/ui/planning_screen.gd")
const MatchScreen = preload("res://src/ui/match_screen.gd")
const Records = preload("res://src/ui/records_screen.gd")
const StoryScreen = preload("res://src/ui/story_screen.gd")
const RouteScreen = preload("res://src/ui/route_screen.gd")
const AnnualScreen = preload("res://src/ui/annual_screen.gd")
const Deadlines = preload("res://src/ui/deadline_screen.gd")
const ProfileRepo = preload("res://src/infrastructure/profile_repository.gd")
var profile_repo
var team_draft := {}
var doubles_draft: Array = []
var practice_draft := {}
var substitute_out := "C03"
var substitute_in := "C06"
var memory_key := ""
var memory_index := 0
var master = Master.new()
var session
var saves
var page := "home"
var notice := ""
const Youth = preload("res://src/domain/youth_service.gd")
const Art = preload("res://src/ui/art_resources.gd")
var action_draft: Array = []
var outing_index := -1
var story_hidden := false
var story_event_id := ""
var story_expression := ""
var story_texture: Texture2D
var story_background: TextureRect
var background_tween: Tween
var night_draft := "journal"
var training_draft: Dictionary = {}
var show_individuals := false
var selected_member := "C05"
var selected_contact := "C05"
var save_slot := "manual1"
var auto_play := false
var speed := 1.0
var choosing_cheer := false
var large_text := false
var reduced_motion := false

var timer := Timer.new()
var scroll: ScrollContainer
var content: VBoxContainer
var wide := false
var qa_enabled := false
var rendering := false
var back_stack: Array[String] = []
var rendered_page := ""
var keyboard_mode := false
var render_serial := 0

func _ready() -> void:
	theme = UI.create()
	var error: String = master.load_all()
	if error != "":
		UI.label(self, error)
		return
	profile_repo = ProfileRepo.new(master)
	var viewed: Dictionary = profile_repo.read()
	session = Session.new(master, 20261111, viewed.profile if viewed.ok else {})
	if not viewed.ok: notice = viewed.error
	saves = Save.new(master)
	add_child(timer)
	timer.one_shot = true
	timer.timeout.connect(_auto_point)
	resized.connect(_on_resize)
	qa_enabled = "--ui-test" in OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		qa_enabled = JavaScriptBridge.eval("new URLSearchParams(location.search).has('qa')") == true
	reset_drafts()
	render()

func reset_drafts() -> void:
	team_draft = {}
	doubles_draft = []
	practice_draft = {}
	outing_index = -1
	action_draft = session.state.plan.actions.duplicate()
	if action_draft.is_empty():
		for i in range(Youth.slots(master.tables.calendar[mini(int(session.state.day), 364)], master)):
			action_draft.append("analyze" if i == 0 else "rest")
	night_draft = session.state.plan.night if session.state.plan.night != "" else "journal"
	training_draft = session.state.plan.training.duplicate(true) if not session.state.plan.training.is_empty() else State.training_plan()

func navigate(destination: String) -> void:
	auto_play = false
	timer.stop()
	if destination != page: back_stack.append(page)
	page = destination
	notice = ""
	render()

func go_back() -> void:
	if choosing_cheer:
		choosing_cheer = false
		render()
		return
	auto_play = false
	timer.stop()
	page = back_stack.pop_back() if not back_stack.is_empty() else "home"
	notice = ""
	render()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		keyboard_mode = false
	if not event is InputEventKey: return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
	keyboard_mode = true
	# Dialogs and option popups own their keyboard input, including Escape.
	if get_viewport().gui_get_focus_owner() == null: return
	var focused := get_viewport().gui_get_focus_owner()
	if not is_instance_valid(content) or not content.is_ancestor_of(focused): return
	if event.keycode == KEY_H and page == "event" and event.pressed and not event.echo:
		story_hidden = not story_hidden
		get_viewport().set_input_as_handled()
		render()
		return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and focused is Button and not focused is OptionButton:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and not focused.disabled:
			if focused.toggle_mode: focused.button_pressed = not focused.button_pressed
			focused.pressed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey: return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
	if event.keycode == KEY_H and page == "event" and event.pressed and not event.echo:
		story_hidden = not story_hidden
		get_viewport().set_input_as_handled()
		render()
		return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and page == "event":
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			var next := content.find_child("AdvanceEvent", true, false)
			if next != null: next.pressed.emit()
	elif event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo: go_back()

func restore_focus(id: String, vertical: int, serial: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if serial != render_serial: return
	if id != "":
		var target := content.find_child(id, true, false)
		if target is BaseButton and not target.disabled: target.grab_focus()
		elif keyboard_mode and page == "event":
			for button in content.find_children("Choice_*", "Button", true, false):
				if not button.disabled:
					button.grab_focus()
					break
	scroll.scroll_vertical = vertical
	if keyboard_mode and get_viewport().gui_get_focus_owner() != null and scroll.is_ancestor_of(get_viewport().gui_get_focus_owner()):
		scroll.ensure_control_visible(get_viewport().gui_get_focus_owner())

func send(cmd: Dictionary, destination: String = "") -> void:
	var response: Dictionary = session.dispatch(cmd)
	if not response.ok:
		notice = response.error
		auto_play = false
	else:
		notice = ""
		if response.get("duplicate", false): return
		if cmd.kind in ["resolve_day", "next_day", "start_match", "point", "cheer", "absent_match", "advance_event", "choose_event", "defer_event", "select_route", "skill", "skip_read", "advance_tournament", "register_team", "register_individual", "substitute", "career", "learn_skill", "start_skill_task", "support_owner", "practice_lineup"]:
			var saved: Dictionary = saves.save("auto%d" % (int(session.state.day) % 3), session.state)
			if not saved.ok:
				notice = "自動保存に失敗しました。" + str(saved.error)
				auto_play = false
		if cmd.kind in ["advance_event", "choose_event", "skip_read", "resolve_day", "learn_skill"]:
			var viewed: Dictionary = profile_repo.save(session.profile)
			if not viewed.ok: notice = viewed.error
		if cmd.kind == "next_day": reset_drafts()
		if destination != "": page = destination
		if session.state.phase in ["daily_result", "match_result"]: page = "result"
		if session.state.phase in ["match_ready", "match"]: page = "match"
		if session.state.phase == "tournament_ready": page = "tournament"
		if session.state.phase == "year_complete": page = "home"
		if session.state.phase == "event": page = "event"
		if session.state.phase != "match": auto_play = false
	render()

func _auto_point() -> void:
	if auto_play and session.state.phase == "match" and page == "match":
		send(session.command("point"))

func toggle_auto() -> void:
	auto_play = not auto_play
	choosing_cheer = false
	render()

func finish_without_cheers() -> void:
	auto_play = false
	choosing_cheer = false
	var count := 0
	while session.state.phase == "match" and count < 10000:
		var response: Dictionary = session.dispatch(session.command("point"))
		if not response.ok:
			notice = response.error
			break
		count += 1
	if session.state.phase == "match_result": page = "result"
	if session.state.phase == "event": page = "event"
	var saved: Dictionary = saves.save("auto%d" % (int(session.state.day) % 3), session.state)
	if not saved.ok: notice = saved.error
	render()

func confirm(text: String, callback: Callable) -> void:
	auto_play = false
	timer.stop()
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = text
	dialog.ok_button_text = "実行する"
	dialog.cancel_button_text = "戻る"
	dialog.size = Vector2i(304, 180)
	dialog.get_ok_button().custom_minimum_size = Vector2(104, 48)
	dialog.get_cancel_button().custom_minimum_size = Vector2(104, 48)
	add_child(dialog)
	dialog.confirmed.connect(func():
		callback.call()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func load_slot(backup: bool = false) -> void:
	var result: Dictionary = saves.read(save_slot, backup, false)
	if result.get("legacy", false):
		confirm("旧形式の保存を変換して復元します。", func():
			var migrated: Dictionary = saves.read(save_slot, backup)
			if migrated.ok:
				restore(migrated.state, migrated.message)
			else:
				notice = migrated.error
				render())
		return
	if not result.ok:
		notice = result.get("error", "移行対象外の保存です。")
		render()
		return
	confirm("現在の進行を、選んだ保存から復元します。", func(): restore(result.state))

func restore(restored: Dictionary, message: String = "保存した状態を復元しました。") -> void:
	back_stack.clear()
	session.state = restored
	session.Profile.collect(session.profile, restored, master)
	reset_drafts()
	page = "home"
	if session.state.phase in ["match", "match_ready"]: page = "match"
	if session.state.phase in ["daily_result", "match_result"]: page = "result"
	if session.state.phase == "event": page = "event"
	if session.state.phase == "tournament_ready": page = "tournament"
	notice = message
	auto_play = false
	render()

func _on_resize() -> void:
	if session != null:
		render.call_deferred()

func render() -> void:
	if rendering or session == null: return
	rendering = true
	render_serial += 1
	var focused := get_viewport().gui_get_focus_owner()
	var focus_id := str(focused.name) if is_instance_valid(content) and focused != null and content.is_ancestor_of(focused) and rendered_page == page else ""
	var vertical := scroll.scroll_vertical if is_instance_valid(scroll) and rendered_page == page else 0
	rendered_page = page
	if page != "event":
		story_hidden = false
		story_texture = null
		story_event_id = ""
		if is_instance_valid(story_background):
			story_background.queue_free()
			story_background = null
	timer.stop()
	wide = size.x >= 700
	theme.default_font_size = 18 if large_text else 16
	if is_instance_valid(scroll):
		remove_child(scroll)
		scroll.queue_free()
	scroll = ScrollContainer.new()
	scroll.name = "PageScroll"
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + side, 24 if wide else 16)
	if wide:
		for side in ["left", "right"]: margin.add_theme_constant_override("margin_" + side, maxi(24, int((size.x - 1232) / 2)))
	scroll.add_child(margin)
	content = UI.column(margin)
	content.add_theme_constant_override("separation", 16)
	var header := UI.row(content)
	UI.label(header, "卓球部育成ゲーム", 18 if wide else 16)
	if page != "home":
		var back := UI.button(header, "戻る", "BackHome", go_back)
		back.size_flags_horizontal = Control.SIZE_SHRINK_END
		back.custom_minimum_size.x = 64
	var save_button := UI.button(header, "保存", "OpenSave", func(): navigate("save"))
	save_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	save_button.custom_minimum_size.x = 64
	UI.label(content, "交流と育成", 16, UI.MUTED)
	if notice != "": UI.label(content, notice, 16, UI.WARM)
	if page == "event" and story_hidden:
		header.hide()
		for child in content.get_children(): child.hide()
	if page in ["home", "result"]: Deadlines.banner(self, content)
	match page:
		"home": Home.build(self, content)
		"actions": Planning.actions(self, content)
		"training": Planning.training(self, content)
		"match": MatchScreen.build(self, content)
		"result": Records.result(self, content)
		"members": Records.members(self, content)
		"save": Records.save_screen(self, content)
		"event": StoryScreen.build(self, content)
		"routes": RouteScreen.build(self, content)
		"records": RouteScreen.records(self, content)
		"tournament": AnnualScreen.tournament(self, content)
		"schools": AnnualScreen.schools(self, content)
		"recollections": AnnualScreen.recollections(self, content)
		"deadlines": Deadlines.build(self, content)
	rendering = false
	restore_focus.call_deferred(focus_id, vertical, render_serial)
	if auto_play and page == "match" and session.state.phase == "match":
		timer.start(1.2 / speed)
	if qa_enabled: publish_qa.call_deferred()

func publish_qa() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not qa_enabled or not is_instance_valid(content): return
	var controls: Array = []
	for node in content.find_children("*", "BaseButton", true, false):
		if not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		controls.append({"name": str(node.name), "text": node.text, "x": rect.position.x, "y": rect.position.y, "width": rect.size.x, "height": rect.size.y, "disabled": node.disabled})
	var payload := {"page": page, "day": session.state.day, "phase": session.state.phase, "revision": session.state.revision,
		"viewport": [size.x, size.y], "controls": controls,
		"state_hash": JSON.stringify(JSON.parse_string(Save.encode(session.state)), "", true, true).sha256_text()}
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.__TT_QA__=" + JSON.stringify(payload))


func new_year() -> void:
	var viewed: Dictionary = profile_repo.save(session.profile)
	if not viewed.ok:
		notice = viewed.error
		render()
		return
	session = Session.new(master,20261111,session.profile)
	back_stack.clear()
	reset_drafts()
	navigate("home")

func export_profile() -> void:
	var raw := JSON.stringify(session.profile,"",true,true)
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(raw.to_utf8_buffer(),"table-tennis-profile.json","application/json")
	else:
		var file := FileAccess.open("user://table-tennis-profile.json",FileAccess.WRITE)
		if file == null:
			notice = "周回プロフィールを書き出せません。"
			render()
			return
		file.store_string(raw)
	notice = "周回プロフィールを書き出しました。"
	render()

func import_profile(raw: String) -> void:
	var checked: Dictionary = profile_repo.decode(raw)
	if not checked.ok:
		notice = checked.error
		render()
		return
	confirm("現在の周回プロフィールへ、読み込んだ閲覧記録を追加します。",func():
		var merged: Dictionary = session.profile.duplicate(true)
		for key in ["memories","segments","skills","endings"]: merged[key].merge(checked.profile[key])
		var saved: Dictionary = profile_repo.save(merged)
		if saved.ok: session.profile = merged
		notice = "閲覧記録を追加しました。" if saved.ok else saved.error
		render())

func restore_profile() -> void:
	var checked: Dictionary = profile_repo.read(true)
	if not checked.ok or checked.get("missing",false):
		notice = checked.get("error","プロフィールの前世代がありません。")
		render()
		return
	import_profile(JSON.stringify(checked.profile,"",true,true))

func show_story_background(id: String, cg: Texture2D = null) -> void:
	var texture := Art.background(id) if cg == null else cg
	if is_instance_valid(story_background) and story_background.texture == texture: return
	if background_tween and background_tween.is_valid(): background_tween.custom_step(1.0)
	var previous := story_background
	story_background = TextureRect.new()
	story_background.texture = texture
	story_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	story_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(story_background)
	move_child(story_background, 1 if is_instance_valid(previous) else 0)
	if not is_instance_valid(previous): return
	if reduced_motion:
		previous.queue_free()
		return
	story_background.modulate.a = 0.0
	background_tween = create_tween()
	background_tween.tween_property(story_background, "modulate:a", 1.0, 0.32)
	background_tween.tween_callback(previous.queue_free)
