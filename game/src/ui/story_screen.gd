extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Art = preload("res://src/ui/art_resources.gd")

static func build(app, body: VBoxContainer) -> void:
	var replay: bool = app.page == "replay"
	var state: Dictionary = app.session.state
	var active: Dictionary = state.story.active
	var team_result: Variant = state.summer.T
	if replay:
		var memory: Dictionary = app.session.profile.memories[app.memory_key]
		team_result = memory.get("context", {}).get("T")
		active = {"event_id": memory.event_id, "index": app.memory_index, "stage": "replay",
			"lines": memory.lines + memory.response_lines, "choice_id": memory.choice_id}
	if active.is_empty():
		UI.button(body, "今日の記録へ", "StoryResult", func(): app.navigate("result"), true)
		return
	var event: Dictionary = app.master.events[active.event_id]
	var selecting: bool = active.stage == "choices"
	var index: int = active.lines.size() - 1 if selecting else int(active.index)
	var history: Array = active.lines.slice(0, index + 1)
	if active.stage == "response":
		history = Story.rendered_lines(state, event, app.master) + history
	var line: Dictionary = active.lines[index]
	var background := "BG_CODE_GYM"
	for seen in history:
		background = seen.get("background_id", background)
	var cg_id := Art.cg_for_line(event.event_id, line, history.size() - 1, team_result)
	var was_shown := false
	for i in history.size() - 1:
		if Art.cg_for_line(event.event_id, history[i], i, team_result) == cg_id:
			was_shown = true
			break
	var cg_key := "%s:%s:%d" % [event.event_id, active.stage, index]
	var cg := Art.cg("" if was_shown or selecting or app.dismissed_cg == cg_key else cg_id, event.event_id)
	app.show_story_background(Art.scene_background(event.event_id, background), cg)
	if cg != null and not app.story_hidden and not app.story_log:
		app.shake_story_cg(cg_key)

	var stage := Control.new()
	stage.name = "StoryStage"
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(stage)
	var dismiss := func():
		app.dismissed_cg = cg_key
		app.render()
	stage.gui_input.connect(func(input: InputEvent):
		if input is InputEventMouseButton and input.button_index == MOUSE_BUTTON_LEFT and input.pressed:
			if app.story_hidden:
				app.story_hidden = false
				app.render()
			elif cg != null: dismiss.call()
			elif not selecting:
				app.advance_story())
	var cast := {}
	if event.owner_id != "" and event.owner_id != "C01":
		cast[event.owner_id] = ""
	for seen in history:
		var owner: String = seen.speaker_id
		if owner == "NARRATOR" : continue
		if not cast.has(owner) and cast.size() >= 3: cast.erase(cast.keys()[0])
		cast[owner] = seen.get("expression_id", cast.get(owner, ""))
	var month: int = app.master.tables.calendar[mini(int(state.day), 364)].month
	if replay:
		var start: String = event.get("window", {}).get("start", "Y1-04-01")
		month = int(start.get_slice("-", 1))
	var outfit := Art.outfit_for(event, month)
	build_cast(app, stage, cast if cg == null else {}, line.speaker_id, event.event_id, outfit)

	if cg != null and not app.story_hidden and not app.story_log:
		var artwork := panel_at(stage, "StoryArtwork", Vector2(0, 1), Vector2(1, 1))
		UI.button(artwork, "会話に戻る", "AdvanceEvent", dismiss)
		return
	if app.story_hidden:
		var reveal := panel_at(stage, "StoryReveal", Vector2(1, 0), Vector2(1, 0))
		UI.button(reveal, "表示", "ShowStoryUI", func(): app.story_hidden = false; app.render())
		return
	var toolbar := panel_at(stage, "StoryTools", Vector2(0, 0), Vector2(1, 0))
	var controls := GridContainer.new()
	controls.columns = 6 if app.wide else 3
	toolbar.add_child(controls)
	UI.button(controls, "履歴", "StoryLog", app.toggle_story_log)
	UI.button(controls, "オート停止" if app.story_auto else "オート", "StoryAuto", app.toggle_story_auto)
	var skip := UI.button(controls, "停止" if app.skipping else "スキップ", "SkipRead", app.skip_story)
	skip.disabled = selecting or (not replay and not app.skip_unread and not app.session.Profile.can_skip(app.session.profile, active))
	UI.button(controls, "非表示", "HideStoryUI", func(): app.story_hidden = true; app.render())
	UI.button(controls, "設定", "StorySettings", func(): app.navigate("settings"))
	UI.button(controls, ("保存・読込" if app.wide else "保存") if not replay else "回想一覧", "OpenSave",
		func(): app.go_back() if replay else app.navigate("save"))
	if app.story_log:
		build_log(app, stage, history, active, replay)
		return
	if selecting:
		build_choices(app, stage, state, event)
		return

	var message := panel_at(stage, "StoryReading", Vector2(0, 1), Vector2(1, 1))
	message.get_parent().mouse_filter = Control.MOUSE_FILTER_PASS
	var speaker: String = event.title if line.speaker_id == "NARRATOR" else app.master.display_name(line.speaker_id)
	var head := UI.row(message)
	UI.label(head, speaker, 20, UI.MINT_400)
	if app.wide:
		var date := UI.label(head, Story.date(state, app.master).substr(3), 16, Color.WHITE)
		date.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if not replay and event.type in ["lover", "buddy"]:
		var gain: Dictionary = app.master.tables.youth_rules[0].period_gain
		var benefit := "読了で 絆 +%d　信頼 +%d" % [gain.bond, gain.trust]
		if event.type == "lover": benefit += "　好意 +%d" % int(gain.affection)
		UI.label(message, benefit, 16, UI.MINT_400)
	var dialogue := UI.label(message, line.text, 18, Color.WHITE)
	dialogue.name = "DialogueText"
	dialogue.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	var footer := UI.row(message)
	footer.alignment = BoxContainer.ALIGNMENT_END
	if active.index == 0 and active.stage == "lines" and event.type not in ["ending", "date", "outing_scene", "lover", "buddy", "seasonal"]:
		UI.button(footer, "明日に保留", "DeferEvent", func(): app.send(app.session.command("defer_event")))
	var prompt := UI.label(footer, "▼", 16, UI.MINT_400)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.size_flags_horizontal = Control.SIZE_SHRINK_END
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not app.reduced_motion:
		var blink := prompt.create_tween().set_loops()
		blink.tween_property(prompt, "modulate:a", 0.25, 0.45)
		blink.tween_property(prompt, "modulate:a", 1.0, 0.45)
	var next := UI.button(footer, "次へ", "AdvanceEvent", func(): app.advance_story(), true)
	next.size_flags_horizontal = Control.SIZE_SHRINK_END
	next.custom_minimum_size.x = 100
	if app.notice != "": UI.label(message, app.notice, 16, Color.WHITE)
	app.present_story_line(dialogue, prompt, "%s:%s:%s:%d" % [event.event_id, active.stage, active.choice_id, index])

static func panel_at(stage: Control, id: String, from: Vector2, to: Vector2) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.name = id
	var style := UI.box(Color(0.043, 0.125, 0.22, 0.93), 10, true)
	if id == "StoryReading":
		style.shadow_color = Color(0.0, 0.03, 0.09, 0.55)
		style.shadow_size = 8
	panel.add_theme_stylebox_override("panel", style)
	stage.add_child(panel)
	panel.anchor_left = from.x
	panel.anchor_top = from.y
	panel.anchor_right = to.x
	panel.anchor_bottom = to.y
	var margin := maxf(12.0, (stage.get_parent().size.x - 1232.0) / 2.0)
	panel.offset_left = margin if from.x == 0 else -112
	panel.offset_right = -margin
	panel.offset_top = 12
	panel.offset_bottom = -12 if to.y == 1 else 12
	if from.y == 1: panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var column := UI.column(panel)
	column.add_theme_constant_override("separation", 6)
	return column

static func build_choices(app, stage: Control, state: Dictionary, event: Dictionary) -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.name = "StoryChoices"
	panel.custom_minimum_size.x = minf(app.size.x - 28, 580)
	panel.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950, 10, true))
	center.add_child(panel)
	var options := UI.column(panel)
	UI.label(options, "返答を選ぶ", 20, Color.WHITE)
	var animate: bool = not app.reduced_motion and app.animated_choice != event.event_id
	app.animated_choice = event.event_id
	var index := 0
	for choice in event.choices:
		var cmd: Dictionary = app.session.command("choose_event", {"choice_id": choice.choice_id})
		var button := UI.button(options, choice.label, "Choice_" + choice.choice_id, func(): app.send(cmd))
		button.disabled = not Story.matches(state, choice.requires)
		if button.disabled: UI.label(options, choice.unavailable, 16, Color.WHITE)
		if animate:
			button.modulate.a = 0.0
			button.create_tween().tween_property(button, "modulate:a", 1.0, 0.22).set_delay(index * 0.05)
		index += 1

static func build_log(app, stage: Control, history: Array, active: Dictionary, replay: bool) -> void:
	var overlay := PanelContainer.new()
	overlay.name = "StoryBacklog"
	overlay.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950, 10, true))
	stage.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.offset_left = 12
	overlay.offset_right = -12
	overlay.offset_top = 12
	overlay.offset_bottom = -12
	var body := UI.column(overlay)
	var title := UI.row(body)
	UI.label(title, "バックログ", 24, Color.WHITE)
	var close := UI.button(title, "閉じる", "CloseStoryLog", app.toggle_story_log)
	close.custom_minimum_size.x = 80
	close.size_flags_horizontal = Control.SIZE_SHRINK_END
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var entries := UI.column(scroll)
	var read: bool = replay or app.session.Profile.can_skip(app.session.profile, active)
	for i in history.size():
		var item: Dictionary = history[i]
		var who: String = "地の文" if item.speaker_id == "NARRATOR" else app.master.display_name(item.speaker_id)
		UI.label(entries, "%s　%s" % [who, "既読" if read or i < history.size() - 1 else "表示中"], 16, UI.MINT_400)
		UI.label(entries, item.text, 18, Color.WHITE)
	scroll.set_deferred("scroll_vertical", 2147483647)

static func build_cast(app, stage: Control, cast: Dictionary, speaker: String, event_id: String, outfit := "") -> void:
	var old: Dictionary = app.story_cast if event_id == app.story_event_id else {}
	var current := {}
	var positions: Array = [[0.5], [0.29, 0.71], [0.19, 0.5, 0.81]]
	var index := 0
	for owner in cast:
		var x: float = positions[cast.size() - 1][index]
		index += 1
		var texture := Art.cutout(owner, cast[owner], outfit)
		var cutout := texture != null
		if not cutout: texture = Art.expression(owner, cast[owner], outfit)
		if texture == null:
			var fallback := preload("res://src/ui/story_portrait.gd").new()
			fallback.character_id = owner
			stage.add_child(fallback)
			fallback.name = "Cast_" + owner
			place(stage, fallback, x, false, cast.size())
			continue
		var bright := 1.0 if owner == speaker or speaker == "NARRATOR" else 0.78
		var record := {"texture": texture, "x": x, "bright": bright, "cutout": cutout, "count": cast.size()}
		current[owner] = record
		var previous: Dictionary = old.get(owner, {})
		var changed: bool = not previous.is_empty() and previous.texture != texture
		if not app.reduced_motion and changed:
			sprite(stage, previous, x)
		var figure := sprite(stage, record, x)
		figure.name = "Cast_" + owner
		if not app.reduced_motion and not previous.is_empty() and previous.bright != bright:
			figure.self_modulate = Color(previous.bright, previous.bright, previous.bright)
			figure.create_tween().tween_property(figure, "self_modulate", Color(bright, bright, bright), 0.15)
		if not app.reduced_motion and (previous.is_empty() or changed):
			figure.modulate.a = 0.0
			if changed:
				var underneath := stage.get_child(figure.get_index() - 1) as TextureRect
				var tween := figure.create_tween().set_parallel()
				tween.tween_property(figure, "modulate:a", 1.0, 0.12)
				tween.tween_callback(underneath.queue_free).set_delay(0.12)
			else:
				animate_slide.call_deferred(figure, 18.0 if x >= 0.5 else -18.0, true)
	if not app.reduced_motion:
		for owner in old:
			if current.has(owner): continue
			var leaving := sprite(stage, old[owner], old[owner].x)
			animate_slide.call_deferred(leaving, 24.0, false)
	var speaking := stage.get_node_or_null("Cast_" + speaker)
	if speaking != null: stage.move_child(speaking, -1)
	app.story_cast = current
	app.story_event_id = event_id

static func animate_slide(figure: Control, distance: float, entering: bool) -> void:
	if not is_instance_valid(figure) or not figure.is_inside_tree() or figure.is_queued_for_deletion():
		return
	# Offsets are relative to the anchors and stay valid when the stage is laid out or resized.
	var left := figure.offset_left
	var right := figure.offset_right
	var duration := 0.24 if entering else 0.22
	if entering:
		figure.offset_left = left + distance
		figure.offset_right = right + distance
	var tween := figure.create_tween().set_parallel()
	tween.tween_property(figure, "offset_left", left if entering else left + distance, duration)
	tween.tween_property(figure, "offset_right", right if entering else right + distance, duration)
	tween.tween_property(figure, "modulate:a", 1.0 if entering else 0.0, duration)
	if not entering:
		tween.tween_callback(figure.queue_free).set_delay(duration)

static func sprite(stage: Control, record: Dictionary, x: float) -> TextureRect:
	var node := TextureRect.new()
	node.texture = record.texture
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.self_modulate = Color(record.bright, record.bright, record.bright)
	stage.add_child(node)
	place(stage, node, x, record.cutout, record.count)
	return node

static func place(stage: Control, node: Control, x: float, cutout: bool, count: int) -> void:
	var viewport_width: float = stage.get_parent().size.x
	var viewport_height: float = stage.get_parent().size.y
	var width_ratio: float = [0.72, 0.50, 0.38][count - 1]
	var width := minf(viewport_width * minf(width_ratio, minf(x, 1.0 - x) * 2.0) - 2.0, viewport_height * 0.89)
	node.anchor_left = x
	node.anchor_right = x
	node.anchor_top = 0.13 if viewport_width >= 700 else 0.23
	node.anchor_bottom = 1.0 if cutout else 0.73
	node.offset_left = -width / 2.0
	node.offset_right = width / 2.0
