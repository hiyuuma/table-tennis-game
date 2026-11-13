extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Portrait = preload("res://src/ui/story_portrait.gd")

static func build(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	if s.phase != "event":
		UI.label(body, "会話を読み終えました。")
		UI.button(body, "今日の記録へ", "StoryResult", func(): app.navigate("result"), true)
		return
	var active: Dictionary = s.story.active
	var event: Dictionary = app.master.events[active.event_id]
	UI.label(body, event.title, 24)
	# The speaker and the current line are the focus of this screen.
	var scene: Container = UI.row(body) if app.wide else UI.column(body)
	var portrait := Portrait.new()
	portrait.character_id = event.owner_id
	if active.stage != "choices":
		var speaker: String = active.lines[int(active.index)].speaker_id
		if speaker != "NARRATOR": portrait.character_id = speaker
	scene.add_child(portrait)
	if app.wide:
		portrait.custom_minimum_size = Vector2(320, 320)
		portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var reading := UI.column(scene)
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
		if active.index == 0 and active.stage == "lines" and event.type != "ending":
			UI.button(reading, "明日に保留", "DeferEvent", func(): app.send(app.session.command("defer_event")))
	UI.label(reading, "%s · %s" % [Story.date(s, app.master).trim_prefix("Y1-").trim_prefix("Y2-"), "友達ルート" if s.route_mode == "friendship" else ("恋愛ルート" if s.route_mode == "romance" else "共通交流")], 16, UI.MUTED)
