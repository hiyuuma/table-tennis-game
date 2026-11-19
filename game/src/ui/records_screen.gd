extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Sheet = preload("res://src/ui/outing_sheet.gd")
const Training = preload("res://src/domain/training_resolver.gd")

static func result(app, body: VBoxContainer) -> void:
	var s: Dictionary = app.session.state
	UI.label(body, "今日の記録", 28)
	if s.daily_history.is_empty():
		UI.label(body, "行動と練習を選ぶと、今日の記録を確認できます。")
		return
	if not s.match.is_empty() and s.match.phase == "finished":
		var m: Dictionary = s.match
		var winner_pair: Array = m.home_pair if m.winner == 0 else m.away_pair
		UI.label(body, "練習試合　%d − %d" % [int(m.games[0]), int(m.games[1])], 26)
		UI.label(body, "・".join(winner_pair.map(func(id): return app.master.display_name(id))) + "の勝利")
		var scores: Array = []
		for pair in m.completed_games: scores.append("%d−%d" % [int(pair[0]), int(pair[1])])
		UI.label(body, "各ゲーム：" + " / ".join(scores), 16, UI.MUTED)
		UI.label(body, "声援%d回 · %d得点を自動計算" % [m.cheer_history.size(), m.log.size()], 16)
		UI.label(body, "この練習試合は、夏の団体Tと本人の成果Pには加算しません。", 16, UI.MUTED)
	elif s.day == app.master.rules.practice_day_index and not s.practice_records.is_empty():
		UI.label(body, "練習試合：欠場。勝敗は記録していません。", 18)
	var last: Dictionary = s.daily_history.back()
	var actions: Array = []
	for id in last.actions: actions.append(Sheet.label_for(id, app.master))
	UI.label(body, "主人公：" + " / ".join(actions), 18)
	UI.label(body, "夜：" + app.master.option("night_actions", last.night).name, 16)
	if "talk" in last.actions:
		UI.label(body, app.master.display_name("C05") + "\n「今の一本、足を戻すところから見てほしい。私がどう動いたか、一緒に確かめよう。」", 16)
		UI.label(body, "練習の振り返り · 絆+2、信頼+1（同日1回）", 16, UI.MUTED)
	for entry in s.youth.outing.log:
		if entry.day == s.day:
			var remaining: int = app.master.tables.youth_rules[0].limits.year - s.youth.outing.count_by_owner[entry.owner_id]
			UI.label(body, "絆 +%d　信頼 +%d　好意 +%d　今年の残り %d回" % [entry.gain.bond, entry.gain.trust, entry.gain.affection, remaining])
	UI.label(body, "練習後の変化", 22)
	for entry in last.growth:
		var total := 0.0
		for value in entry.gains.values(): total += float(value)
		var status := "休養" if entry.resting else "能力合計 +%.2f" % total
		UI.label(body, "%s　%s\n疲労 %.1f → %.1f" % [app.master.display_name(entry.character_id), status, entry.before_fatigue, entry.after_fatigue], 16)
	var cmd: Dictionary = app.session.command("next_day")
	UI.button(body, "年度の記録へ" if int(s.day) == 364 else "翌日へ", "NextDay", func(): app.send(cmd, "home"), true)

static func members(app, body: VBoxContainer) -> void:
	UI.label(body, "部員と能力", 28)
	var choices: Array = []
	for id in app.master.home_ids(): choices.append({"id": id, "name": app.master.display_name(id)})
	var option := UI.select(body, "MemberSelect", choices, app.selected_member)
	option.item_selected.connect(func(item):
		app.selected_member = option.get_item_metadata(item)
		app.render())
	var person: Dictionary = app.master.person(app.selected_member)
	var player: Dictionary = app.session.state.players[app.selected_member]
	UI.label(body, person.name, 26)
	UI.label(body, person.reading + " · " + person.grade_or_age_text, 16, UI.MUTED)
	UI.label(body, person.role_and_playstyle, 18)
	UI.label(body, "疲労 %.1f / 100　%s" % [player.fatigue, "休養が必要" if player.fatigue >= 90 else "活動可能"], 16)
	for key in app.master.balance.attribute_keys:
		var line := UI.row(body)
		UI.label(line, app.master.rules.attribute_names[key], 16)
		var value := UI.label(line, "%.2f" % float(player.attributes[key]), 18)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.label(body, "派生安定性　%.2f" % Training.stability(player.attributes), 16, UI.MUTED)
	var profile: Dictionary = app.master.find("result_profiles", "RP" + app.selected_member.substr(1))
	UI.label(body, "夏の本人目標", 22)
	UI.label(body, "P1：" + profile.P1_text + "\nP2：" + profile.P2_text, 16)
	var result: Dictionary = app.session.state.summer.personal[app.selected_member]
	UI.label(body, "本人の成果：" + (str(result.P) if result.P != null else "未判定"), 16, UI.MUTED)
	if app.selected_member not in app.master.annual.owners: UI.label(body, "この人物の個別本文は未制作です。", 16, UI.MUTED)

static func save_screen(app, body: VBoxContainer) -> void:
	UI.label(body, "保存・復元", 28)
	UI.label(body, "手動20枠、オート3枠、クイック1枠。正常な前世代を別に保持します。", 16, UI.MUTED)
	var slots: Array = []
	slots.append({"id": "quick", "name": "クイック"})
	for i in range(1, 21): slots.append({"id": "manual%d" % i, "name": "手動 %02d" % i})
	for i in range(3): slots.append({"id": "auto%d" % i, "name": "オート %d" % (i + 1)})
	var option := UI.select(body, "SaveSlot", slots, app.save_slot)
	option.item_selected.connect(func(item):
		app.save_slot = option.get_item_metadata(item)
		app.render())
	var existing: Dictionary = app.saves.read(app.save_slot, false, false)
	if existing.ok:
		var day: Dictionary = app.master.tables.calendar[mini(int(existing.state.day), 364)]
		UI.label(body, "保存内容：%d月%d日 · %s" % [day.month, day.day, phase_name(existing.state.phase)], 16)
	else:
		UI.label(body, "旧形式 · 復元時に変換" if existing.get("legacy", false) else existing.get("error", "旧形式の保存"), 16, UI.MUTED)
	var store := func():
		var response: Dictionary = app.saves.save(app.save_slot, app.session.state)
		app.notice = "保存しました。" if response.ok else response.error
		app.render()
	var save_button := UI.button(body, "この枠へ保存", "SaveSlotNow", func():
		if existing.ok or existing.get("legacy", false): app.confirm("選んだ枠を上書きします。前の正常データは前世代として保持します。", store)
		else: store.call(), true)
	var from_title: bool = app.back_stack.back() == "title" if not app.back_stack.is_empty() else false
	save_button.disabled = from_title or not (app.save_slot.begins_with("manual") or app.save_slot == "quick")
	UI.button(body, "選んだ保存から復元", "LoadSlot", func(): app.load_slot())
	UI.button(body, "この枠の前世代から復元", "LoadBackup", func(): app.load_slot(true))
	UI.button(body, "保存JSONを書き出す", "ExportSave", func():
		var payload: String = app.Save.encode(app.session.state)
		if OS.has_feature("web"):
			JavaScriptBridge.download_buffer(payload.to_utf8_buffer(), "table-tennis-save.json", "application/json")
			app.notice = "保存ファイルのダウンロードを開始しました。"
		else:
			var path := "user://table-tennis-save.json"
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file == null: app.notice = "書出し先を開けません。"
			else:
				file.store_string(payload)
				file.close()
				app.notice = "書き出しました：" + ProjectSettings.globalize_path(path)
		app.render())
	UI.label(body, "保存JSONの読込み", 20)
	UI.label(body, "書き出したJSONを下へ貼り付けます。検証に失敗した場合、現在の進行は変わりません。", 16, UI.MUTED)
	var input := TextEdit.new()
	input.name = "ImportText"
	input.placeholder_text = "保存JSONを貼り付け"
	input.custom_minimum_size.y = 120
	input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	body.add_child(input)
	UI.button(body, "JSONを検証して復元", "ImportSave", func():
		var response: Dictionary = app.saves.decode(input.text)
		if not response.ok:
			app.notice = response.error
			app.render()
		else: app.confirm("現在の進行を、貼り付けた保存から復元します。", func(): app.restore(response.state)))
	UI.button(body, "文字を標準に戻す" if app.large_text else "文字を大きくする", "LargeText", func():
		app.large_text = not app.large_text
		app.render())
	UI.button(body, "演出を通常に戻す" if app.reduced_motion else "演出を簡略にする", "ReducedMotion", func():
		app.reduced_motion = not app.reduced_motion
		app.render())
	UI.label(body, "操作：クリック・タップで選択。Tab・矢印で移動、Enter・Spaceで決定、Escで戻ります。会話はEnter・Spaceでも送れます。", 16, UI.MUTED)
	if OS.has_feature("web"):
		UI.label(body, "ブラウザの保存領域が消去される場合に備え、JSONも書き出して保管できます。", 16, UI.MUTED)

static func phase_name(value: String) -> String:
	return {"planning":"朝の計画", "daily_result":"日次結果", "match_ready":"試合前", "match":"得点間", "match_result":"試合結果", "week_complete":"1週間終了", "event":"会話の途中", "year_complete":"年度終了", "tournament_ready":"団体大会の回戦前"}.get(value, value)
