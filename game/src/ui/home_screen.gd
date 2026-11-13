extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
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
	UI.label(body, "%d日目 / 365日" % (int(s.day) + 1), 16, UI.MUTED)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var scene := UI.column(area)
	if app.wide: scene.size_flags_stretch_ratio = 1.2
	var court := Court.new()
	court.custom_minimum_size.y = 260 if app.wide else 210
	scene.add_child(court)
	UI.label(scene, "県立汐風高校 · 女子卓球部", 16, UI.MUTED)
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
		for id in s.plan.actions: action_names.append(app.master.option("actions", id).name)
		UI.label(plan, "未確定 · 主要%d枠＋夜1枠" % int(day.major_slots) if action_names.is_empty() else " / ".join(action_names) + "\n夜：" + app.master.option("night_actions", s.plan.night).name, 16, UI.MUTED)
		UI.button(plan, "チームの練習", "OpenTraining", func(): app.navigate("training"))
		UI.label(plan, "未確定 · 行動とは別に決めます" if s.plan.training.is_empty() else app.master.rules.menu_names[s.plan.training.primary] + " · 個別休養%d人" % s.plan.training.rest_ids.size(), 16, UI.MUTED)
		var ready: bool = not s.plan.actions.is_empty() and not s.plan.training.is_empty()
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
