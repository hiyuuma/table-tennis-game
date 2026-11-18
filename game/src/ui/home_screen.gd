extends RefCounted
const Icon = preload("res://src/ui/youth_icon.gd")
const UI = preload("res://src/ui/ui_theme.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const Sheet = preload("res://src/ui/outing_sheet.gd")
const Portrait = preload("res://src/ui/story_portrait.gd")
const Court = preload("res://src/ui/court_view.gd")

static func build(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	if s.phase == "year_complete":
		UI.label(body, "一年の記録", 28)
		UI.label(body, "4月1日から翌3月31日までの活動を終えました。読んだ結末と夏・秋冬の記録を確認できます。")
		var court := Court.new()
		body.add_child(court)
		UI.label(body, "別の人物や友達ルートを選ぶと、新しい一年を過ごせます。読んだ会話は回想から振り返れます。", 16, UI.MUTED)
		UI.button(body, "結末と成績の記録", "OpenRecords", func(): app.navigate("records"), true)
		UI.button(body, "部員と能力", "OpenMembers", func(): app.navigate("members"), true)
		UI.button(body, "保存して振り返る", "OpenSaveEnd", func(): app.navigate("save"))
		UI.button(body, "新しい一年を始める", "NewWeek", func(): app.confirm("今の進行を残す場合は先に保存してください。新しい一年を始めます。", func():
			app.new_year()))
		UI.button(body, "回想と周回プロフィール", "OpenRecollectionsEnd", func(): app.navigate("recollections"))
		UI.button(body, "学校と進路", "OpenSchoolsEnd", func(): app.navigate("schools"))
		return
	var day: Dictionary = app.master.tables.calendar[int(s.day)]
	var weekdays := ["月", "火", "水", "木", "金", "土", "日"]
	UI.label(body, "%d月%d日（%s）" % [day.month, day.day, weekdays[int(day.weekday)]], 28)
	var dates: Array[String] = []
	for index in range(int(s.day) - int(day.weekday), int(s.day) - int(day.weekday) + 7):
		if index not in range(365): continue
		var cell: Dictionary = app.master.tables.calendar[index]
		dates.append("[%d]" % int(cell.day) if index == int(s.day) else str(int(cell.day)))
	for entry in app.master.tables.youth_calendar:
		if entry.start <= day.id and day.id <= entry.end:
			if entry.kind != "seasonal" or entry.start == day.id:
				var entry_row := UI.row(body)
				var flag := Icon.new()
				flag.kind = "flag"
				entry_row.add_child(flag)
				UI.label(entry_row, entry.label, 19)
		elif entry.start == "Y1-10-17" and day.id == "Y1-10-16":
			UI.label(body, "明日から文化祭。条件が揃うと告白・友情の約束の機会が開きます。", 16)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var scene := UI.column(area)
	if app.wide: scene.size_flags_stretch_ratio = 1.2
	var court := Court.new()
	court.custom_minimum_size.y = 260 if app.wide else 210
	if s.focus_character_id == "":
		scene.add_child(court)
	else:
		court.free()
		var portrait := Portrait.new()
		portrait.character_id = s.focus_character_id
		scene.add_child(portrait)
		var relation: Dictionary = s.relationships[s.focus_character_id]
		var identity := UI.row(scene)
		var mark := Icon.new()
		mark.kind = s.route_mode
		identity.add_child(mark)
		UI.label(identity, "%s　%s" % [app.master.display_name(s.focus_character_id), "恋愛" if s.route_mode == "romance" else "友情"], 18)
		var school: Dictionary = app.master.find("schools", app.master.person(s.focus_character_id).school_id)
		UI.label(scene, school.get("name", ""), 16, UI.MUTED)
		relationship_bar(scene, "絆", relation.bond)
		relationship_bar(scene, "信頼", relation.trust)
		if s.route_mode == "romance": relationship_bar(scene, "好意", relation.affection)
		if not app.master.find("outing_profiles", s.focus_character_id).is_empty():
			var remaining := Youth.remaining_counts(s, s.focus_character_id, app.master)
			UI.label(scene, "おでかけ　今年あと%d回" % remaining.year, 16, UI.MUTED)
	UI.label(scene, "　".join(dates), 16, UI.MUTED)
	if s.day == 0:
		UI.label(scene, "高瀬一毅、高校2年。今日から学生コーチとして、顧問の篠宮先生と12人の練習を支える。")
	else:
		UI.label(scene, app.RouteScreen.next_schedule(s, app.master), 16)
	var plan := UI.column(area)
	UI.label(plan, "今日の計画", 22)
	if s.phase != "planning":
		var destination := "event" if s.phase == "event" else ("match" if s.phase in ["match_ready", "match"] else ("tournament" if s.phase == "tournament_ready" else "result"))
		UI.label(plan, "今日の行動と練習は実行済みです。")
		UI.button(plan, "会話へ戻る" if destination == "event" else ("試合へ戻る" if destination == "match" else "今日の記録へ"), "ContinueDay", func(): app.navigate(destination), true)
	else:
		UI.button(plan, "主人公の行動", "OpenActions", func(): app.navigate("actions"))
		var action_names: Array = []
		for id in s.plan.actions: action_names.append(Sheet.label_for(id, app.master))
		UI.label(plan, "未確定 · 主要%d枠＋夜1枠" % Youth.slots(day, app.master) if s.plan.night.is_empty() else " / ".join(action_names) + "\n夜：" + app.master.option("night_actions", s.plan.night).name, 16, UI.MUTED)
		UI.button(plan, "チームの練習", "OpenTraining", func(): app.navigate("training"))
		UI.label(plan, "未確定 · 行動とは別に決めます" if s.plan.training.is_empty() else app.master.rules.menu_names[s.plan.training.primary] + " · 個別休養%d人" % s.plan.training.rest_ids.size(), 16, UI.MUTED)
		var ready: bool = not s.plan.night.is_empty() and not s.plan.training.is_empty()
		var command: Dictionary = app.session.command("resolve_day")
		var execute := UI.button(plan, "今日の計画を実行", "ResolveDay", func(): app.send(command), true)
		execute.disabled = not ready
		if not ready: UI.label(plan, "行動と練習を確定すると進められます。", 16, UI.MUTED)
	var links := GridContainer.new()
	links.columns = 3 if app.wide else 1
	body.add_child(links)
	UI.button(links, "部員と能力", "OpenMembers", func(): app.navigate("members"))
	UI.button(links, "交流と主要ルート", "OpenRoutes", func(): app.navigate("routes"))
	UI.button(links, "大会と活動の記録", "OpenRecords", func(): app.navigate("records"))

	UI.button(links, "大会の登録とオーダー", "OpenTournament", func(): app.navigate("tournament"))
	UI.button(links, "学校と進路", "OpenSchools", func(): app.navigate("schools"))
	UI.button(links, "回想と周回プロフィール", "OpenRecollections", func(): app.navigate("recollections"))

static func relationship_bar(parent: VBoxContainer, title: String, value: float) -> void:
	var row := UI.row(parent)
	var label := UI.label(row, "%s %d" % [title, value], 16, UI.MUTED)
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	label.custom_minimum_size.x = 80
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.value = value
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size.y = 8
	bar.add_theme_stylebox_override("background", UI.box(UI.SOFT, 4))
	bar.add_theme_stylebox_override("fill", UI.box(UI.MINT_400, 4))
	row.add_child(bar)
