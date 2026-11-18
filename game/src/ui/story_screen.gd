extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Art = preload("res://src/ui/art_resources.gd")
const Portrait = preload("res://src/ui/story_portrait.gd")

static func build(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	if s.phase != "event":
		UI.label(body, "会話を読み終えました。")
		UI.button(body, "今日の記録へ", "StoryResult", func(): app.navigate("result"), true)
		return
	var active: Dictionary = s.story.active
	var event: Dictionary = app.master.events[active.event_id]
	if not app.story_hidden: UI.label(body, event.title, 24)
	# The speaker and the current line are the focus of this screen.
	var scene: Container = UI.row(body) if app.wide else UI.column(body)
	var portrait := Portrait.new()
	portrait.character_id = event.owner_id
	var visual_index: int = active.lines.size() - 1 if active.stage == "choices" else int(active.index)
	var cg_id := ""
	for index in range(visual_index + 1):
		cg_id = active.lines[index].get("cg_id", cg_id)
	var cg_texture := Art.cg(cg_id, event.event_id)
	var current: Dictionary = active.lines[visual_index]
	app.show_story_background(current.get("background_id", "BG_CODE_GYM"), cg_texture)
	if active.stage != "choices":
		var speaker: String = current.speaker_id
		portrait.expression_id = current.get("expression_id", "")
		if speaker != "NARRATOR": portrait.character_id = speaker
	if cg_texture != null: portrait.character_id = ""
	if app.story_event_id == event.event_id and not app.reduced_motion:
		portrait.previous_texture = app.story_texture
	app.story_event_id = event.event_id
	if active.stage == "choices" and app.story_texture != null:
		portrait.expression_id = app.story_expression
	else:
		app.story_expression = portrait.expression_id
	scene.add_child(portrait)
	app.story_texture = Art.expression(portrait.character_id, portrait.expression_id)
	if app.story_hidden: return
	if app.wide:
		portrait.custom_minimum_size = Vector2(420, 390) if app.size.x >= 1600 else Vector2(320, 320)
		portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 8, true))
	scene.add_child(panel)
	var reading := UI.column(panel)
	if event.type in ["lover", "buddy"]:
		var gain: Dictionary = app.master.tables.youth_rules[0].period_gain
		var suffix := "　好意 +%d" % int(gain.affection) if event.type == "lover" else ""
		UI.label(reading, "読了で 絆 +%d　信頼 +%d" % [gain.bond, gain.trust] + suffix, 16, UI.MUTED)
	reading.name = "StoryReading"
	if active.stage == "choices":
		UI.label(reading, "返答を選ぶ", 20)
		for choice in event.choices:
			var cmd: Dictionary = app.session.command("choose_event", {"choice_id": choice.choice_id})
			var button := UI.button(reading, choice.label, "Choice_" + choice.choice_id, func(): app.send(cmd), true)
			button.disabled = not Story.matches(s, choice.requires)
			if button.disabled: UI.label(reading, choice.unavailable, 16, UI.MUTED)
	else:
		var line: Dictionary = active.lines[int(active.index)]
		if line.speaker_id != "NARRATOR": UI.label(reading, app.master.display_name(line.speaker_id), 20)
		UI.label(reading, line.text, 18)
		var cmd: Dictionary = app.session.command("advance_event")
		UI.button(reading, "次へ", "AdvanceEvent", func(): app.send(cmd), true)
		if app.session.Profile.can_skip(app.session.profile, active):
			UI.button(reading, "既読の本文をスキップ", "SkipRead", func(): app.send(app.session.command("skip_read")))
		if active.index == 0 and active.stage == "lines" and event.type not in ["ending", "date", "outing_scene", "lover", "buddy", "seasonal"]:
			UI.button(reading, "明日に保留", "DeferEvent", func(): app.send(app.session.command("defer_event")))
	UI.label(reading, "%s · %s" % [Story.date(s, app.master).trim_prefix("Y1-").trim_prefix("Y2-"), "友達ルート" if s.route_mode == "friendship" else ("恋愛ルート" if s.route_mode == "romance" else "共通交流")], 16, UI.MUTED)
