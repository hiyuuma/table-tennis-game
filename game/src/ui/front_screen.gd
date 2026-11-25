extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Art = preload("res://src/ui/art_resources.gd")
const Annual = preload("res://src/ui/annual_screen.gd")

static func title(app, body: VBoxContainer, entering: bool) -> void:
	app.show_story_background("BG_SHIOKAZE_GYM")
	if entering and not app.reduced_motion:
		app.story_background.modulate.a = 0.0
		app.story_background.create_tween().tween_property(app.story_background, "modulate:a", 1.0, 1.2)
		petals(app.story_background)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = maxf(80, app.size.y * 0.29)
	body.add_child(spacer)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var lead := UI.column(area)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.box(Color(0.043, 0.125, 0.22, 0.94), 12, true))
	lead.add_child(panel)
	var menu := UI.column(panel)
	UI.label(menu, "RC3", 16, UI.MINT_400)
	UI.label(menu, "卓球部育成ゲーム", 44 if app.wide else 31, Color.WHITE)
	var latest := ""
	var modified := -1
	for slot in slots():
		var path: String = app.saves.slot_path(slot)
		if FileAccess.file_exists(path) and FileAccess.get_modified_time(path) > modified:
			latest = slot
			modified = FileAccess.get_modified_time(path)
	UI.button(menu, "はじめから", "TitleNew", app.new_year, true)
	var resume := UI.button(menu, "つづきから", "TitleContinue", func():
		app.save_slot = latest
		app.navigate("save"))
	resume.disabled = latest.is_empty()
	UI.button(menu, "ギャラリー", "TitleGallery", func(): app.navigate("gallery"))
	UI.button(menu, "設定", "TitleSettings", func(): app.navigate("settings"))
	var summary := menu
	if app.wide:
		var aside := PanelContainer.new()
		aside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		aside.size_flags_vertical = Control.SIZE_SHRINK_END
		aside.add_theme_stylebox_override("panel", UI.box(UI.NAVY_950))
		area.add_child(aside)
		summary = UI.column(aside)
	if latest.is_empty():
		UI.label(summary, "保存データはありません。", 16, Color.WHITE)
	else:
		var saved: Dictionary = app.saves.read(latest, false, false)
		var description := "旧形式（変換して読み込みます）" if saved.get("legacy", false) else "保存データを選んでください。"
		if saved.ok:
			var day: Dictionary = app.master.tables.calendar[mini(int(saved.state.day), 364)]
			description = "%d月%d日" % [day.month, day.day]
			if saved.state.focus_character_id != "":
				description += "　" + app.master.display_name(saved.state.focus_character_id)
				description += "　恋愛" if saved.state.route_mode == "romance" else "　友情"
		UI.label(summary, description, 18, Color.WHITE)

	if entering and not app.reduced_motion:
		for surface in ([panel, summary.get_parent()] if app.wide else [panel]):
			surface.modulate.a = 0.0
			surface.create_tween().tween_property(surface, "modulate:a", 1.0, 0.35)
		var index := 0
		for button in menu.get_children():
			if not button is Button: continue
			button.modulate.a = 0.0
			button.create_tween().tween_property(button, "modulate:a", 1.0, 0.24).set_delay(index * 0.04)
			index += 1

static func petals(background: TextureRect) -> void:
	for i in range(12):
		var petal := Polygon2D.new()
		petal.polygon = PackedVector2Array([Vector2(-5, 0), Vector2(-1, -4), Vector2(5, -3), Vector2(6, 0), Vector2(2, 4)])
		petal.color = Color(1.0, 0.79, 0.84, 0.72)
		petal.position = Vector2(background.size.x * (i + 0.3) / 12.0, -12.0)
		background.add_child(petal)
		var motion := petal.create_tween().set_loops().set_parallel()
		motion.tween_property(petal, "position", petal.position + Vector2(72, background.size.y + 24.0), 10.0 + i * 0.4).set_delay(i * 0.34)
		motion.tween_property(petal, "rotation", TAU * 2.0, 10.0 + i * 0.4).set_delay(i * 0.34)

static func slots() -> Array[String]:
	var result: Array[String] = ["quick", "auto0", "auto1", "auto2"]
	for i in range(1, 21): result.append("manual%d" % i)
	return result

static func settings(app, body: VBoxContainer) -> void:
	UI.label(body, "設定", 30)
	var area: Container = UI.row(body) if app.wide else UI.column(body)
	var sound := UI.column(area)
	var display := UI.column(area)
	UI.label(sound, "音量", 22)
	slider(app, sound, "BGM", "bgm_volume", 1.0, 0.05)
	slider(app, sound, "効果音", "se_volume", 1.0, 0.05)
	switch(app, sound, "ミュート", "muted")
	UI.button(sound, "効果音を試す", "SampleSE", func(): app.audio.signal_effect("ok"))
	UI.label(display, "文字と演出", 22)
	slider(app, display, "文字送り（1文字あたり）", "text_delay", 0.08, 0.005)
	switch(app, display, "大きい文字", "large_text")
	switch(app, display, "演出簡略", "reduced_motion")
	switch(app, display, "球の動き停止", "stop_ball")
	switch(app, display, "関係値の数値を表示", "show_numbers")
	var mode := UI.select(display, "SkipMode", [{"id":"read", "name":"既読のみ"}, {"id":"all", "name":"全て（未読を含む）"}], "all" if app.skip_unread else "read")
	UI.label(display, "会話のスキップ範囲", 16)
	mode.item_selected.connect(func(i):
		app.skip_unread = mode.get_item_metadata(i) == "all"
		app.save_settings())
	UI.label(display, "H：会話UIを隠す　L：バックログ", 16, UI.MUTED)
	UI.button(display, "保存の書き出し・読込み", "SettingsSaves", func(): app.navigate("save"))

static func switch(app, body: VBoxContainer, label: String, key: String) -> void:
	var button := CheckButton.new()
	button.text = label
	button.name = key
	button.custom_minimum_size.y = 48
	button.set_pressed_no_signal(app.get(key))
	body.add_child(button)
	button.toggled.connect(func(value):
		app.set(key, value)
		app.save_settings()
		if key == "large_text": app.render())

static func slider(app, body: VBoxContainer, label: String, key: String, maximum: float, step: float) -> void:
	var units := "ms" if key == "text_delay" else "%"
	var factor := 1000.0 if key == "text_delay" else 100.0
	var caption := UI.label(body, "%s　%d%s" % [label, roundi(app.get(key) * factor), units])
	var bar := HSlider.new()
	bar.name = key
	bar.max_value = maximum
	bar.step = step
	bar.value = app.get(key)
	bar.custom_minimum_size.y = 44
	body.add_child(bar)
	bar.value_changed.connect(func(value):
		app.set(key, value)
		caption.text = "%s　%d%s" % [label, roundi(value * factor), units]
		app.save_settings())

static func gallery(app, body: VBoxContainer) -> void:
	UI.label(body, "ギャラリー", 30)
	var tabs := GridContainer.new()
	tabs.columns = 4 if app.wide else 2
	body.add_child(tabs)
	for tab in [["memories", "回想"], ["cg", "CG"], ["portraits", "人物"], ["music", "音楽"]]:
		var nav := UI.button(tabs, tab[1], "Gallery_" + tab[0], func():
			app.gallery_tab = tab[0]
			app.gallery_image = ""
			app.render(), app.gallery_tab == tab[0])
		nav.disabled = app.gallery_tab == tab[0]
	if app.gallery_tab == "memories":
		Annual.recollections(app, body)
		return
	var grid := GridContainer.new()
	grid.columns = 4 if app.wide else 2
	body.add_child(grid)
	if app.gallery_tab == "cg":
		var unlocked := {}
		for memory in app.session.profile.memories.values():
			var lines: Array = memory.lines + memory.response_lines
			for i in lines.size():
				var id := Art.cg_for_line(memory.event_id, lines[i], i, memory.get("context", {}).get("T"))
				if id != "" and Art.cg(id, memory.event_id) != null: unlocked[id] = memory.event_id
		app.gallery_cgs = unlocked
		var ids := Art.cg_ids()
		for i in ids.size():
			var id: String = ids[i]
			var button := UI.button(grid, ("CG %02d" % (i + 1)) if unlocked.has(id) else "？？？", "GalleryCG_" + id, func():
				app.gallery_image = id
				app.navigate("cg_view"))
			button.disabled = not unlocked.has(id)
	elif app.gallery_tab == "portraits":
		var seen := {}
		for memory in app.session.profile.memories.values():
			for line in memory.lines + memory.response_lines:
				var owner: String = line.speaker_id
				if owner not in app.master.annual.owners: continue
				if not seen.has(owner): seen[owner] = {}
				seen[owner][line.get("expression_id", owner + "_NEUTRAL")] = true
		for owner in app.master.annual.owners:
			if not seen.has(owner):
				UI.button(grid, "？？？", "Locked_" + owner, func(): pass).disabled = true
				continue
			var character := UI.column(grid)
			UI.label(character, app.master.display_name(owner), 18)
			var expressions: Array = seen[owner].keys()
			UI.button(character, "表情を見る", "Portrait_" + owner, func():
				var index: int = int(app.gallery_image.to_int()) % expressions.size()
				var artwork := Art.cutout(owner, expressions[index])
				if artwork == null: artwork = Art.expression(owner, expressions[index])
				app.gallery_image = str(index + 1)
				var viewer := TextureRect.new()
				viewer.texture = artwork
				viewer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				viewer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				viewer.custom_minimum_size.y = 260
				if character.get_child_count() > 2: character.get_child(2).queue_free()
				character.add_child(viewer))
	else:
		var cues := ["BGM_TITLE","BGM_DAILY","BGM_TRAINING","BGM_TALK","BGM_MATCH","BGM_MATCH_CLOSE","BGM_REFLECT","BGM_YEAR_END"]
		for cue in cues:
			UI.button(grid, "？？？", "Locked_" + cue, func(): pass).disabled = true

static func cg_view(app, body: VBoxContainer) -> void:
	var texture := Art.cg(app.gallery_image, app.gallery_cgs.get(app.gallery_image, ""))
	app.show_story_background("BG_SHIOKAZE_GYM", texture)
	var controls := UI.row(body)
	if app.gallery_hidden:
		UI.button(controls, "表示", "ShowCGTools", func(): app.gallery_hidden = false; app.render())
		return
	UI.button(controls, "前へ", "PreviousCG", func(): move_cg(app, -1))
	UI.button(controls, "戻る", "BackGallery", app.go_back)
	UI.button(controls, "次へ", "NextCG", func(): move_cg(app, 1))

static func move_cg(app, offset: int) -> void:
	var ids: Array = app.gallery_cgs.keys()
	ids.sort()
	if ids.is_empty(): return
	app.gallery_image = ids[posmod(ids.find(app.gallery_image) + offset, ids.size())]
	app.render()
