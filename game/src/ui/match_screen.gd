extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Court = preload("res://src/ui/court_view.gd")
const Cheer = preload("res://src/domain/cheer_resolver.gd")
const Skill = preload("res://src/domain/skill_service.gd")
const Story = preload("res://src/domain/story_resolver.gd")
const Rules = preload("res://src/domain/match_rules.gd")

static func build(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	var doubles: bool = Story.date(s, app.master) == app.master.annual.dates.doubles_exchange
	UI.label(body, "夕凪との練習試合", 28)
	UI.label(body, ("汐風 × 夕凪 · ダブルス" if doubles else "汐風 × 夕凪 · シングルス") + "\n11点・2点差、3ゲーム先取。夏の公式成績には加算しません。", 16, UI.MUTED)
	if s.phase == "match_ready":
		var court := Court.new()
		court.match_mode = true
		body.add_child(court)
		UI.label(body, app.master.display_name(app.master.rules.practice_home_id) + " 対 " + app.master.display_name(app.master.rules.practice_away_id), 22)
		UI.label(body, "打球と得点は自動です。声援を選ぶと試合は止まるので、急いで操作する必要はありません。")
		var start: Dictionary = app.session.command("start_match")
		UI.button(body, "試合開始", "StartMatch", func():
			app.auto_play = true
			app.send(start), true)
		UI.button(body, "欠場として記録", "AbsentMatch", func(): app.confirm("この練習試合を欠場します。敗戦には数えません。", func(): app.send(app.session.command("absent_match"))))
		return
	if s.phase != "match":
		UI.label(body, "試合は終了しています。")
		UI.button(body, "結果を見る", "ShowMatchResult", func(): app.navigate("result"))
		return
	var m: Dictionary = s.match
	var names := ["・".join(m.home_pair.map(func(id): return app.master.display_name(id))), "・".join(m.away_pair.map(func(id): return app.master.display_name(id)))]
	var score_panel := PanelContainer.new()
	score_panel.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950, 10))
	body.add_child(score_panel)
	var score_row := UI.row(score_panel)
	for side in range(2):
		var side_column := UI.column(score_row)
		UI.label(side_column, names[side], 18, Color.WHITE)
		UI.label(side_column, str(int(m.points[side])), 42, UI.MINT_400)
		UI.label(side_column, "ゲーム %d" % int(m.games[side]), 16, Color.WHITE)
	var server := Rules.server(m, app.master.rules.match_rules)
	UI.label(body, "サーブ：%s　CP %d / 5" % [names[server], int(m.cp)], 16)
	var layout: Container = UI.row(body) if app.wide else UI.column(body)
	var court := Court.new()
	court.match_mode = true
	court.moving = app.auto_play and not app.reduced_motion and not app.stop_ball
	court.expression = "focused"
	court.custom_minimum_size.y = 220
	layout.add_child(court)
	court.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var desk := UI.column(layout)
	if not m.log.is_empty():
		var last: Dictionary = m.log.back()
		UI.label(desk, "%sの得点 · %s" % [names[int(last.winner)], last.reason], 16, UI.MUTED)
	var controls := UI.row(desk)
	UI.button(controls, "一時停止" if app.auto_play else "自動で進める", "ToggleAuto", app.toggle_auto, true)
	var speed := UI.select(controls, "MatchSpeed", [{"id":"1", "name":"通常"},{"id":"2", "name":"2倍"},{"id":"4", "name":"4倍"}], str(int(app.speed)))
	speed.item_selected.connect(func(item):
		app.speed = float(speed.get_item_metadata(item))
		app.save_settings()
		app.render())
	UI.button(desk, "声援を選ぶ（1CP）", "ChooseCheer", func():
		app.auto_play = false
		app.choosing_cheer = not app.choosing_cheer
		app.render())
	if app.choosing_cheer:
		UI.label(desk, "停止中 · 声援の対象は汐風の選手です", 16, UI.MUTED)
		for effect in app.master.rules.cheers:
			var error := Cheer.unavailable(m, effect.id, m.home_id, app.master)
			var cmd: Dictionary = app.session.command("cheer", {"cheer_id":effect.id, "target":m.home_id})
			var button := UI.button(desk, effect.name, "Cheer_" + str(effect.id), func():
				app.choosing_cheer = false
				app.send(cmd))
			button.disabled = error != ""
			UI.label(desk, error if error != "" else effect.description, 16, UI.MUTED)
	if not m.active_cheer.is_empty():
		UI.label(desk, "%s · あと%d得点" % [m.active_cheer.name, int(m.active_cheer.remaining)], 16)
	for owner in (s.match.home_pair + [s.year.support_owner]):
		if not s.skills[owner].learned: continue
		var reason := Skill.unavailable(s, owner, app.master)
		var cmd: Dictionary = app.session.command("skill", {"owner_id":owner})
		var button := UI.button(desk, app.master.find("skills", "SK" + owner.substr(1)).name_proposal + "（2CP）", "Skill_" + owner, func():
			app.auto_play = false
			app.send(cmd))
		button.disabled = reason != ""
		if reason != "": UI.label(desk, reason, 16, UI.MUTED)
	if not m.skill_history.is_empty():
		var used: Dictionary = m.skill_history.back()
		UI.label(desk, app.master.display_name(used.owner_id) + "が奥義を発動。" + used.observation, 16)
	var point_cmd: Dictionary = app.session.command("point")
	UI.button(body, "次の1得点", "NextPoint", func():
		app.auto_play = false
		app.send(point_cmd))
	var timeout := UI.button(body, "タイムアウト（残り%d回）" % int(m.timeouts_left), "Timeout", func():
		app.auto_play = false
		app.choosing_cheer = true
		app.send(app.session.command("timeout")))
	timeout.disabled = int(m.timeouts_left) == 0
	UI.button(body, "声援なしで最後まで進める", "FinishMatch", func(): app.confirm("ここから声援を追加せず、残りの得点を自動計算します。", app.finish_without_cheers))
