extends RefCounted
const UI = preload("res://src/ui/ui_theme.gd")
const Sheet = preload("res://src/ui/outing_sheet.gd")
const Youth = preload("res://src/domain/youth_service.gd")
const Training = preload("res://src/domain/training_resolver.gd")

static func actions(app, body: VBoxContainer, combined := false) -> void:
	UI.label(body, "主人公の行動", 28)
	UI.label(body, "チームの練習は、別の計画で進みます。")
	var day: Dictionary = app.master.tables.calendar[int(app.session.state.day)]
	var slots := Youth.slots(day, app.master)
	if slots < day.major_slots: UI.label(body, "固定行事で主要枠を%d枠使います。" % int(day.major_slots - slots))
	for index in range(slots):
		UI.label(body, "放課後" if day.major_slots == 1 else ["午前", "午後"][index], 20)
		var options: Array = app.master.rules.actions.duplicate()
		if str(app.action_draft[index]).begins_with("outing_"):
			options.append({"id": app.action_draft[index], "name": Sheet.label_for(app.action_draft[index], app.master)})
		var option := UI.select(body, "Action%d" % index, options, app.action_draft[index])
		var detail := UI.label(body, app.master.option("actions", app.action_draft[index]).get("description", "行き先を選択済み"), 16, UI.MUTED)
		option.item_selected.connect(func(item):
			app.action_draft[index] = option.get_item_metadata(item)
			detail.text = app.master.option("actions", app.action_draft[index]).get("description", "行き先を選択済み"))
		if day.major_slots == 2 and app.session.state.focus_character_id == "C05":
			UI.button(body, "デートの行き先" if app.session.state.route_mode == "romance" else "おでかけの行き先", "OpenOuting%d" % index, func():
				app.outing_index = index if app.outing_index != index else -1
				app.render())
			if app.outing_index == index: Sheet.build(app, body, index)
	UI.label(body, "夜の短時間行動", 20)
	var night := UI.select(body, "NightAction", app.master.rules.night_actions, app.night_draft)
	var night_detail := UI.label(body, app.master.option("night_actions", app.night_draft).description, 16, UI.MUTED)
	night.item_selected.connect(func(item):
		app.night_draft = night.get_item_metadata(item)
		night_detail.text = app.master.option("night_actions", app.night_draft).description)
	if not combined: UI.button(body, "行動を確定", "ConfirmActions", func(): app.send(app.session.command("plan_actions", {"actions": app.action_draft, "night": app.night_draft}), "home"), true)

static func training(app, body: VBoxContainer, combined := false) -> void:
	UI.label(body, "チームの練習", 28)
	UI.label(body, "12人の主・補助メニューと負荷を決めます。疲労90以上の部員は自動で休養します。")
	var choices: Array = []
	for menu in app.master.balance.menus:
		choices.append({"id": menu.id, "name": app.master.rules.menu_names[menu.id]})
	UI.label(body, "主メニュー", 20)
	var primary := UI.select(body, "PrimaryMenu", choices, app.training_draft.primary)
	primary.item_selected.connect(func(item):
		app.training_draft.primary = primary.get_item_metadata(item)
		if app.training_draft.primary == "TR_REST" or app.training_draft.primary == app.training_draft.secondary:
			app.training_draft.secondary = ""
		app.render())
	UI.label(body, "補助メニュー · 主の40%", 20)
	var secondary_choices: Array = [{"id": "", "name": "補助なし"}]
	for choice in choices:
		if choice.id != app.training_draft.primary: secondary_choices.append(choice)
	var secondary := UI.select(body, "SecondaryMenu", secondary_choices, app.training_draft.secondary)
	secondary.disabled = app.training_draft.primary == "TR_REST"
	secondary.item_selected.connect(func(item):
		app.training_draft.secondary = secondary.get_item_metadata(item)
		app.render())
	UI.label(body, "負荷", 20)
	var intensity := UI.select(body, "Intensity", [{"id":"light", "name":"軽い"},{"id":"normal", "name":"標準"},{"id":"strong", "name":"強い"}], app.training_draft.intensity)
	intensity.item_selected.connect(func(item):
		app.training_draft.intensity = intensity.get_item_metadata(item)
		app.render())
	var before := 0.0
	var after := 0.0
	for id in app.master.home_ids():
		var player: Dictionary = app.session.state.players[id].duplicate(true)
		before += float(player.fatigue)
		after += float(Training.resolve(player, app.training_draft, 0.0, app.master).after_fatigue)
	UI.label(body, "夜の回復後の平均疲労　%.1f → %.1f / 100" % [before / 12.0, after / 12.0], 16, UI.MUTED)
	UI.button(body, "個別の休養・重点を閉じる" if app.show_individuals else "個別の休養・重点（12人）", "ToggleIndividuals", func():
		app.show_individuals = not app.show_individuals
		app.render())
	if app.show_individuals:
		for id in app.master.home_ids():
			var separator := HSeparator.new()
			body.add_child(separator)
			var player: Dictionary = app.session.state.players[id]
			UI.label(body, app.master.display_name(id) + "　疲労 %.1f" % float(player.fatigue), 18)
			var rest := CheckButton.new()
			rest.name = "Rest_" + str(id)
			rest.text = "今日は休養"
			rest.custom_minimum_size.y = 48
			rest.set_pressed_no_signal(id in app.training_draft.rest_ids)
			body.add_child(rest)
			rest.toggled.connect(func(on):
				if on and id not in app.training_draft.rest_ids: app.training_draft.rest_ids.append(id)
				if not on: app.training_draft.rest_ids.erase(id))
			var focus_choices: Array = [{"id":"", "name":"メニューの配分を使う"}]
			for key in app.master.balance.attribute_keys:
				focus_choices.append({"id":key, "name":"重点：" + app.master.rules.attribute_names[key]})
			var focus := UI.select(body, "Focus_" + str(id), focus_choices, str(app.training_draft.focus.get(id, "")))
			focus.item_selected.connect(func(item):
				var selected: String = focus.get_item_metadata(item)
				if selected == "": app.training_draft.focus.erase(id)
				else: app.training_draft.focus[id] = selected)
		UI.label(body, "重点は、そのメニューで伸びる能力の配分を変えます。", 16, UI.MUTED)
	if not combined: UI.button(body, "練習を確定", "ConfirmTraining", func(): app.send(app.session.command("plan_training", app.training_draft), "home"), true)
	UI.button(body, "この練習を7日分予約", "ReserveWeek", func(): app.send(app.session.command("reserve_week", app.training_draft), "home"))
	var copy := UI.button(body, "前日の練習を複製", "CopyTraining", func():
		app.send(app.session.command("copy_plan"), "training")
		app.training_draft = app.session.state.plan.training.duplicate(true)
		app.render())
	copy.disabled = app.session.state.last_plan.is_empty()


static func combined(app, body: VBoxContainer) -> void:
	UI.label(body, "今日を計画する", 30)
	var timeline: Container = UI.row(body) if app.wide else UI.column(body)
	var action_column := section(timeline)
	actions(app, action_column, true)
	var practice := section(timeline)
	if app.wide or app.planning_training:
		training(app, practice, true)
	else:
		UI.button(practice, "チームの練習を開く", "ExpandTraining", func():
			app.planning_training = true
			app.render())

static func section(parent: Container) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	panel.add_theme_stylebox_override("panel", UI.box(UI.WHITE, 10, true))
	parent.add_child(panel)
	return UI.column(panel)
