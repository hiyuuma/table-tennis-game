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
var master = Master.new()
var session
var saves
var page := "home"
var notice := ""
var action_draft: Array = []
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
var timer := Timer.new()
var scroll: ScrollContainer
var content: VBoxContainer
var wide := false
var qa_enabled := false
var rendering := false

func _ready() -> void:
	theme = UI.create()
	var error: String = master.load_all()
	if error != "":
		UI.label(self, error)
		return
	session = Session.new(master)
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
	action_draft = session.state.plan.actions.duplicate()
	if action_draft.is_empty():
		for i in range(int(master.tables.calendar[mini(int(session.state.day), 364)].major_slots)):
			action_draft.append("analyze" if i == 0 else "rest")
	night_draft = session.state.plan.night if session.state.plan.night != "" else "journal"
	training_draft = session.state.plan.training.duplicate(true) if not session.state.plan.training.is_empty() else State.training_plan()

func navigate(destination: String) -> void:
	auto_play = false
	timer.stop()
	page = destination
	notice = ""
	render()

func send(cmd: Dictionary, destination: String = "") -> void:
	var response: Dictionary = session.dispatch(cmd)
	if not response.ok:
		notice = response.error
		auto_play = false
	else:
		notice = ""
		if response.get("duplicate", false): return
		if cmd.kind in ["resolve_day", "next_day", "start_match", "point", "cheer", "absent_match", "advance_event", "choose_event", "select_route", "skill"]:
			var saved: Dictionary = saves.save("auto%d" % (int(session.state.day) % 3), session.state)
			if not saved.ok:
				notice = "自動保存に失敗しました。" + str(saved.error)
				auto_play = false
		if cmd.kind == "next_day": reset_drafts()
		if destination != "": page = destination
		if session.state.phase in ["daily_result", "match_result"]: page = "result"
		if session.state.phase in ["match_ready", "match"]: page = "match"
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
	var result: Dictionary = saves.read(save_slot, backup)
	if not result.ok:
		notice = result.error
		render()
		return
	confirm("現在の進行を、選んだ保存から復元します。", func(): restore(result.state))

func restore(restored: Dictionary) -> void:
	session.state = restored
	reset_drafts()
	page = "home"
	if session.state.phase in ["match", "match_ready"]: page = "match"
	if session.state.phase in ["daily_result", "match_result"]: page = "result"
	if session.state.phase == "event": page = "event"
	notice = "保存した状態を復元しました。"
	auto_play = false
	render()

func _on_resize() -> void:
	if session != null:
		var now_wide := size.x >= 700
		if now_wide != wide: render.call_deferred()

func render() -> void:
	if rendering or session == null: return
	rendering = true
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
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + side, 24 if wide else 16)
	scroll.add_child(margin)
	content = UI.column(margin)
	content.add_theme_constant_override("separation", 16)
	var header := UI.row(content)
	UI.label(header, "卓球部育成ゲーム", 18)
	var save_button := UI.button(header, "保存", "OpenSave", func(): navigate("save"))
	save_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	save_button.custom_minimum_size.x = 64
	UI.label(content, "3人の物語 · 絵は仮素材", 16, UI.MUTED)
	if page != "home":
		UI.button(content, "ホームへ", "BackHome", func(): navigate("home"))
	if notice != "": UI.label(content, notice, 16, UI.WARM)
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
	rendering = false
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

