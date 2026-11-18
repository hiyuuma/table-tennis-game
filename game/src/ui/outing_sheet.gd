extends RefCounted
const Art = preload("res://src/ui/art_resources.gd")
const Icon = preload("res://src/ui/youth_icon.gd")
const UI = preload("res://src/ui/ui_theme.gd")
const Youth = preload("res://src/domain/youth_service.gd")

static func build(app, body: VBoxContainer, index: int) -> void:
	var state: Dictionary = app.session.state
	var owner: String = state.focus_character_id
	var title := "デート" if state.route_mode == "romance" else "おでかけ"
	var heading := UI.row(body)
	var icon := Icon.new()
	icon.kind = "pin"
	heading.add_child(icon)
	UI.label(heading, title + "の行き先", 22)
	var remaining := Youth.remaining_counts(state, owner, app.master)
	UI.label(body, "残り　今週 %d回、今月 %d回、今年 %d回" % [remaining.week, remaining.month, remaining.year], 16, UI.MUTED)
	var caps: Dictionary = app.master.tables.youth_rules[0].caps
	var gain: Dictionary = state.youth.outing.gain_by_owner.get(owner, {})
	UI.label(body, "年間加算の残り　絆 %d　信頼 %d　好意 %d" % [caps.bond - gain.get("bond", 0), caps.trust - gain.get("trust", 0), caps.affection - gain.get("affection", 0)], 16, UI.MUTED)
	for place in app.master.tables.outing_destinations:
		var preview := Youth.preview(state, owner, place.id, app.master)
		var action := "outing_%s:%s" % [owner, place.id]
		var summary: String = preview.error
		if summary == "":
			summary = "%s　絆 +%d　信頼 +%d　好意 +%d　疲労 +%d" % ["半日" if preview.slots == 1 else "終日", preview.gain.bond, preview.gain.trust, preview.gain.affection, preview.fatigue]
			if preview.gain.bond == 0 or preview.gain.trust == 0: summary += "　上限に到達"
			if preview.pref == "unknown": summary += "　好みはまだ分からない"
			elif preview.pref == "match": summary += "　◎"
			else: summary += "　△"
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UI.box(UI.WHITE, 8, true))
		body.add_child(card)
		var contents := UI.column(card)
		var title_row := UI.row(contents)
		if place.asset_ready:
			var thumbnail := TextureRect.new()
			thumbnail.texture = Art.background(place.background_id)
			thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumbnail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			thumbnail.custom_minimum_size = Vector2(72, 52)
			thumbnail.mouse_filter = Control.MOUSE_FILTER_IGNORE
			title_row.add_child(thumbnail)
		var button := UI.button(title_row, place.label, "Outing_" + str(place.id), func():
			for i in app.action_draft.size():
				if str(app.action_draft[i]).begins_with("outing_"): app.action_draft[i] = "rest"
			app.action_draft[index] = action
			app.outing_index = -1
			app.render())
		button.disabled = preview.error != ""
		UI.label(contents, summary, 16, UI.MUTED)

static func label_for(id: String, master) -> String:
	if id.begins_with("outing_"):
		return master.find("outing_destinations", id.get_slice(":", 1)).get("label", "おでかけ")
	return master.option("actions", id).get("name", id)
