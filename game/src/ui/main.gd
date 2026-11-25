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
const Front = preload("res://src/ui/front_screen.gd")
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
var page := "title"
var notice := ""
const Youth = preload("res://src/domain/youth_service.gd")
const Art = preload("res://src/ui/art_resources.gd")
var action_draft: Array = []
var outing_index := -1
var story_hidden := false
var story_event_id := ""
var story_cast := {}
var animated_choice := ""
var title_card_shown := {}
var title_card: ColorRect
var title_card_tween: Tween
var transition_fade: ColorRect
var transition_tween: Tween
var story_auto := false
var story_log := false
var story_timer := Timer.new()
var dialogue: Label
var story_prompt: Label
var last_story_input_ms := -150
var dialogue_tween: Tween
var revealed_line := ""
var current_line := ""
var dismissed_cg := ""
var shaken_cg_key := ""
var scroll_shake: Tween
var fading_background: TextureRect
var text_delay := 0.03
var skip_unread := false
var skipping := false
var bgm_volume := 0.8
var se_volume := 0.8
var muted := false
var show_numbers := true
var stop_ball := false
var planning_training := false
var planning_footer: PanelContainer
var skill_cutin: PanelContainer
var audio := preload("res://src/ui/audio_director.gd").new()
var audio_unlocked := false
var gallery_tab := "memories"
var gallery_image := ""
var gallery_cgs := {}
var gallery_hidden := false
var calendar_month := false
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
		# JavaScriptBridge.eval を _ready 内で同期的に呼ぶと、単一スレッドの
		# Web ビルドではエンジン初回反復前にデッドロックし、画面が描画されない
		# （2026-11-25 実測で特定）。QA 判定は初回フレーム後に遅延実行する。
		_detect_web_qa.call_deferred()
	add_child(story_timer)
	story_timer.one_shot = true
	story_timer.timeout.connect(tick_story)
	add_child(audio)
	read_settings()
	audio_unlocked = not OS.has_feature("web")
	if qa_enabled: page = "home"
	reset_drafts()
	render()

func _detect_web_qa() -> void:
	# eval の戻り値は真偽値として直接比較できない場合があるため、文字列で受けて判定する。
	if str(JavaScriptBridge.eval("new URLSearchParams(location.search).has('qa') ? 'yes' : 'no'")) == "yes":
		qa_enabled = true
		page = "home"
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
	story_auto = false
	skipping = false
	story_log = false
	auto_play = false
	timer.stop()
	if destination != page: back_stack.append(page)
	page = destination
	notice = ""
	render()

func go_back() -> void:
	if is_story() and (story_log or story_hidden):
		story_log = false
		story_hidden = false
		render()
		return
	if page == "title": return
	if page == "cg_view": gallery_hidden = false
	story_auto = false
	skipping = false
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
	if is_instance_valid(title_card) and event.is_pressed() and not event.is_echo():
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton:
			dismiss_title_card()
	if event.is_pressed() and not audio_unlocked:
		audio_unlocked = true
		update_music()
	if event is InputEventKey and event.pressed and not event.echo and is_story():
		if event.keycode == KEY_H or event.keycode == KEY_L:
			get_viewport().set_input_as_handled()
			if event.keycode == KEY_L: toggle_story_log()
			else:
				story_hidden = not story_hidden
				render()
			return
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		keyboard_mode = false
	if not event is InputEventKey: return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
	keyboard_mode = true
	# Dialogs and option popups own their keyboard input, including Escape.
	if get_viewport().gui_get_focus_owner() == null: return
	var focused := get_viewport().gui_get_focus_owner()
	if not is_instance_valid(content) or not content.is_ancestor_of(focused): return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and focused is Button and not focused is OptionButton:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo and not focused.disabled:
			if focused.toggle_mode: focused.button_pressed = not focused.button_pressed
			focused.pressed.emit()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey: return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
	if page == "cg_view" and event.pressed and not event.echo:
		match event.keycode:
			KEY_H:
				gallery_hidden = not gallery_hidden
				render()
			KEY_LEFT, KEY_RIGHT: Front.move_cg(self, -1 if event.keycode == KEY_LEFT else 1)
			KEY_ESCAPE: go_back()
		get_viewport().set_input_as_handled()
		return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and is_story():
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			var next := content.find_child("AdvanceEvent", true, false)
			if next != null: next.pressed.emit()
			elif story_hidden:
				story_hidden = false
				render()
	elif event.keycode == KEY_SPACE and page == "match" and session.state.phase == "match":
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo: toggle_auto()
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
		elif keyboard_mode and is_story():
			for button in content.find_children("Choice_*", "Button", true, false):
				if not button.disabled:
					button.grab_focus()
					break
	if not is_instance_valid(scroll): return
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
		audio.signal_effect(cmd.kind)
		match cmd.kind:
			"skill": show_skill_cutin.call_deferred(str(cmd.payload.get("owner_id", "")))
			"next_day": reset_drafts()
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
	clear_title_card()
	title_card_shown.clear()
	var active: Dictionary = restored.story.active
	if not active.is_empty():
		title_card_shown[active.event_id] = true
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
	if dialogue_tween and dialogue_tween.is_valid(): dialogue_tween.kill()
	render_serial += 1
	var focused := get_viewport().gui_get_focus_owner()
	var page_changed := rendered_page != page
	var previous_event := story_event_id
	if page_changed or reduced_motion: clear_title_card()
	if reduced_motion:
		clear_transition()
		finish_background_fade()
		if is_instance_valid(skill_cutin): skill_cutin.queue_free()
	if page != "match" and is_instance_valid(skill_cutin): skill_cutin.queue_free()
	var focus_id := str(focused.name) if is_instance_valid(content) and focused != null and content.is_ancestor_of(focused) and rendered_page == page else ""
	var vertical := scroll.scroll_vertical if is_instance_valid(scroll) and rendered_page == page else 0
	rendered_page = page
	if not is_story():
		story_auto = false
		skipping = false
		story_hidden = false
		story_cast = {}
		animated_choice = ""
		story_log = false
		current_line = ""
		revealed_line = ""
		story_timer.stop()
		story_event_id = ""
		shaken_cg_key = ""
		if page not in ["title", "cg_view"] and is_instance_valid(story_background):
			finish_background_fade()
			story_background.queue_free()
			story_background = null
	timer.stop()
	wide = size.x >= 700
	theme.default_font_size = 18 if large_text else 16
	if is_instance_valid(planning_footer):
		remove_child(planning_footer)
		planning_footer.queue_free()
		planning_footer = null
	if is_instance_valid(scroll):
		remove_child(scroll)
		scroll.queue_free()
	if is_instance_valid(content) and content.get_parent() == self:
		remove_child(content)
		content.queue_free()
	scroll = null
	if is_story():
		story_timer.stop()
		content = VBoxContainer.new()
		add_child(content)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if page != "event" or session.state.story.active.get("stage") != "choices":
			animated_choice = ""
		StoryScreen.build(self, content)
		if previous_event != story_event_id: clear_title_card()
		if page_changed or previous_event != story_event_id: fade_transition()
		maybe_show_title_card()
		rendering = false
		restore_focus.call_deferred(focus_id, 0, render_serial)
		update_music()
		if qa_enabled: publish_qa.call_deferred()
		return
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
	if page in ["title", "cg_view"]:
		if page == "title": Front.title(self, content, page_changed)
		else: Front.cg_view(self, content)
		if page_changed: fade_transition()
		if qa_enabled: publish_qa.call_deferred()
		rendering = false
		update_music()
		return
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
	if page in ["home", "result"]: Deadlines.banner(self, content)
	match page:
		"home": Home.build(self, content)
		"actions": Planning.actions(self, content)
		"training": Planning.training(self, content)
		"match": MatchScreen.build(self, content)
		"result": Records.result(self, content)
		"members": Records.members(self, content)
		"save": Records.save_screen(self, content)
		"routes": RouteScreen.build(self, content)
		"records": RouteScreen.records(self, content)
		"tournament": AnnualScreen.tournament(self, content)
		"schools": AnnualScreen.schools(self, content)
		"recollections", "gallery": Front.gallery(self, content)
		"settings": Front.settings(self, content)
		"planning":
			Planning.combined(self, content)
			scroll.offset_bottom = -76
			build_planning_footer()
		"deadlines": Deadlines.build(self, content)
	if page_changed: fade_transition()
	rendering = false
	update_music()
	restore_focus.call_deferred(focus_id, vertical, render_serial)
	if auto_play and page == "match" and session.state.phase == "match":
		timer.start(1.2 / speed)
	if qa_enabled: publish_qa.call_deferred()

func add_overlay(tint: Color) -> ColorRect:
	var overlay := ColorRect.new()
	overlay.color = tint
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return overlay

func clear_transition() -> void:
	if transition_tween: transition_tween.kill()
	if is_instance_valid(transition_fade): transition_fade.queue_free()
	transition_fade = null

func fade_transition() -> void:
	clear_transition()
	if reduced_motion: return
	transition_fade = add_overlay(Color.BLACK)
	transition_fade.name = "SceneFade"
	transition_fade.z_index = 10
	transition_tween = create_tween()
	transition_tween.tween_property(transition_fade, "modulate:a", 0.0, 0.25)
	transition_tween.tween_callback(transition_fade.queue_free)

func clear_title_card() -> void:
	if title_card_tween: title_card_tween.kill()
	if is_instance_valid(title_card): title_card.queue_free()
	title_card = null

func dismiss_title_card() -> void:
	if title_card.is_queued_for_deletion(): return
	title_card_tween.kill()
	title_card_tween = create_tween()
	title_card_tween.tween_property(title_card, "modulate:a", 0.0, 0.12)
	title_card_tween.tween_callback(title_card.queue_free)

func maybe_show_title_card() -> void:
	if page != "event" or reduced_motion or skipping or story_auto or story_hidden or story_log: return
	var active: Dictionary = session.state.story.active
	if active.is_empty() or active.stage != "lines" or active.index != 0: return
	if title_card_shown.has(active.event_id): return
	var title: String = master.events[active.event_id].title
	if title.is_empty(): return
	title_card_shown[active.event_id] = true
	title_card = add_overlay(Color(0.02, 0.05, 0.09, 0.72))
	title_card.name = "EventTitleCard"
	title_card.z_index = 9
	var caption := UI.label(title_card, title, 32 if wide else 24, Color.WHITE)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 24
	caption.offset_right = -24
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_card.modulate.a = 0.0
	title_card_tween = create_tween()
	title_card_tween.tween_property(title_card, "modulate:a", 1.0, 0.4)
	title_card_tween.tween_interval(1.1)
	title_card_tween.tween_property(title_card, "modulate:a", 0.0, 0.4)
	title_card_tween.tween_callback(title_card.queue_free)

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
	clear_title_card()
	title_card_shown.clear()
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

func finish_background_fade() -> void:
	if background_tween: background_tween.kill()
	if is_instance_valid(fading_background): fading_background.queue_free()
	fading_background = null
	if is_instance_valid(story_background): story_background.modulate.a = 1.0

func shake(node: Control, amplitude: float) -> Tween:
	node.offset_left = 0
	node.offset_right = 0
	var motion := node.create_tween()
	for offset in [amplitude, -amplitude, amplitude * 0.5, 0.0]:
		motion.tween_property(node, "offset_left", offset, 0.045)
		motion.parallel().tween_property(node, "offset_right", offset, 0.045)
	return motion

func shake_story_cg(key: String) -> void:
	if key == shaken_cg_key or skipping or reduced_motion: return
	shaken_cg_key = key
	shake(story_background, 3.0)

func show_story_background(id: String, cg: Texture2D = null) -> void:
	var texture := Art.background(id) if cg == null else cg
	if is_instance_valid(story_background) and story_background.texture == texture: return
	finish_background_fade()
	var previous := story_background
	story_background = TextureRect.new()
	story_background.texture = texture
	story_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	story_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cg == null else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if cg != null:
		var matte := ColorRect.new()
		matte.color = UI.NAVY_950
		matte.mouse_filter = Control.MOUSE_FILTER_IGNORE
		matte.show_behind_parent = true
		story_background.add_child(matte)
		matte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		matte.offset_left = -4
		matte.offset_right = 4
	story_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	story_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(story_background)
	move_child(story_background, 1 if is_instance_valid(previous) else 0)
	if not is_instance_valid(previous): return
	if reduced_motion:
		previous.queue_free()
		return
	story_background.modulate.a = 0.0
	fading_background = previous
	background_tween = story_background.create_tween()
	background_tween.tween_property(story_background, "modulate:a", 1.0, 0.32)
	background_tween.tween_callback(previous.queue_free)

func is_story() -> bool:
	return page in ["event", "replay"]

func present_story_line(label: Label, prompt: Label, key: String) -> void:
	dialogue = label
	story_prompt = prompt
	current_line = key
	if dialogue_tween and dialogue_tween.is_valid(): dialogue_tween.kill()
	if reduced_motion or text_delay == 0 or revealed_line == key or skipping:
		finish_story_line()
		return
	label.visible_characters = 0
	story_prompt.hide()
	dialogue_tween = label.create_tween()
	dialogue_tween.tween_property(label, "visible_characters", label.text.length(), text_delay * label.text.length())
	dialogue_tween.tween_callback(finish_story_line)

func finish_story_line() -> void:
	dialogue.visible_characters = -1
	story_prompt.show()
	revealed_line = current_line
	if skipping or story_auto: story_timer.start(0.08 if skipping else clampf(0.9 + 0.045 * dialogue.text.length(), 1.0, 6.0))

func advance_story(manual := true) -> void:
	if story_log or story_hidden or not is_instance_valid(dialogue) or not content.is_ancestor_of(dialogue): return
	if manual:
		var now := Time.get_ticks_msec()
		if now - last_story_input_ms < 150: return
		last_story_input_ms = now
	if dialogue.visible_characters != -1:
		if dialogue_tween and dialogue_tween.is_valid(): dialogue_tween.kill()
		finish_story_line()
		return
	revealed_line = ""
	dismissed_cg = ""
	audio.signal_effect("ok")
	if page == "replay":
		var memory: Dictionary = session.profile.memories[memory_key]
		memory_index += 1
		if memory_index >= memory.lines.size() + memory.response_lines.size(): go_back()
		else: render()
	else:
		send(session.command("advance_event"))
		if page != "event" or session.state.story.active.stage == "choices":
			skipping = false

func toggle_story_log() -> void:
	story_log = not story_log
	story_hidden = false
	skipping = false
	render()

func toggle_story_auto() -> void:
	story_auto = not story_auto
	skipping = false
	render()

func skip_story() -> void:
	story_auto = false
	if page == "replay":
		go_back()
		return
	skipping = not skipping
	render()

func tick_story() -> void:
	if not is_story() or story_hidden or story_log: return
	if not skipping and not story_auto: return
	if skipping and not skip_unread and page == "event":
		if session.Profile.can_skip(session.profile, session.state.story.active):
			send(session.command("skip_read"))
		else:
			skipping = false
			render()
		return
	var next := content.find_child("AdvanceEvent", true, false)
	if next != null: advance_story(false)

func update_music() -> void:
	if not audio_unlocked: return
	var state := ""
	var event_id := ""
	if page == "match" and session.state.phase == "match":
		var match_state: Dictionary = session.state.match
		if mini(match_state.points[0], match_state.points[1]) >= 10 or (match_state.games == [2, 2] and mini(match_state.points[0], match_state.points[1]) >= 8):
			state = "match_close"
	elif session.state.phase == "year_complete" and page == "home":
		state = "year_end"
	elif page == "event":
		event_id = session.state.story.active.get("event_id", "")
	elif page == "replay":
		event_id = session.profile.memories.get(memory_key, {}).get("event_id", "")
	audio.scene(page, state, event_id, reduced_motion)

func read_settings() -> void:
	var raw = JSON.parse_string(FileAccess.get_file_as_string("user://settings.json")) if FileAccess.file_exists("user://settings.json") else null
	if raw is Dictionary:
		for key in ["reduced_motion", "large_text", "muted", "skip_unread", "show_numbers", "stop_ball"]:
			if raw.get(key) is bool: set(key, raw[key])
		for entry in [["bgm_volume", 0.0, 1.0], ["se_volume", 0.0, 1.0], ["text_delay", 0.0, 0.08], ["speed", 0.5, 4.0]]:
			var value = raw.get(entry[0])
			if (value is float or value is int) and is_finite(value): set(entry[0], clampf(value, entry[1], entry[2]))
	audio.levels(bgm_volume, se_volume, muted)

func save_settings() -> void:
	audio.levels(bgm_volume, se_volume, muted)
	var output := {}
	for key in ["reduced_motion", "large_text", "muted", "skip_unread", "show_numbers", "stop_ball", "bgm_volume", "se_volume", "text_delay", "speed"]:
		output[key] = get(key)
	var file := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(output))

func build_planning_footer() -> void:
	planning_footer = PanelContainer.new()
	planning_footer.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950, 0))
	add_child(planning_footer)
	planning_footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	planning_footer.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var execute := UI.button(planning_footer, "今日の計画を実行", "ResolveCombined", commit_plan)
	execute.disabled = session.state.phase != "planning"

func commit_plan() -> void:
	if session.state.phase != "planning": return
	var previous: Dictionary = session.state
	for item in [["plan_actions", {"actions": action_draft, "night": night_draft}], ["plan_training", training_draft]]:
		var response: Dictionary = session.dispatch(session.command(item[0], item[1]))
		if not response.ok:
			session.state = previous
			notice = response.error
			render()
			return
	send(session.command("resolve_day"))

func show_skill_cutin(owner: String) -> void:
	if page != "match" or not session.state.skills.has(owner): return
	if is_instance_valid(skill_cutin): skill_cutin.queue_free()
	skill_cutin = PanelContainer.new()
	var cutin := skill_cutin
	cutin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cutin.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950, 8, true))
	add_child(cutin)
	cutin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	cutin.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cutin.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cutin.offset_bottom = -76
	var strip := UI.row(cutin)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var figure := TextureRect.new()
	figure.texture = Art.cutout(owner, owner + "_FOCUSED")
	if figure.texture == null: figure.texture = Art.expression(owner, owner + "_FOCUSED")
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	figure.custom_minimum_size = Vector2(64, 92)
	strip.add_child(figure)
	var captions := UI.column(strip)
	captions.mouse_filter = Control.MOUSE_FILTER_IGNORE
	captions.custom_minimum_size.x = minf(size.x - 132, 324)
	var name := UI.label(captions, master.display_name(owner), 18, UI.MINT_400)
	name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var technique := UI.label(captions, master.find("skills", session.state.skills[owner].skill_id).name_proposal, 24, Color.WHITE)
	technique.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := cutin.create_tween()
	if not reduced_motion:
		if is_instance_valid(scroll):
			if scroll_shake: scroll_shake.kill()
			scroll_shake = shake(scroll, 5.0)
		cutin.modulate.a = 0.0
		tween.tween_property(cutin, "modulate:a", 1.0, 0.2)
		tween.tween_interval(0.8)
		tween.tween_property(cutin, "modulate:a", 0.0, 0.2)
	else: tween.tween_interval(0.8)
	tween.tween_callback(cutin.queue_free)
