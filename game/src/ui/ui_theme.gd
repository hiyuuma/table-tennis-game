extends RefCounted
const INK := Color("14212e")
const MUTED := Color("50636b")
const PAPER := Color("f6f9f8")
const WHITE := Color("ffffff")
const TEAL := Color("12304f")
const SOFT := Color("e3f6f0")
const LINE := Color("bdebdd")
const WARM := Color("a6412e")
const NAVY_950 := Color("0b2038")
const NAVY_700 := Color("1e4a72")
const MINT_400 := Color("7ed6c0")
const ROSE_400 := Color("e58fa3")
const SKY_400 := Color("6daee6")
const WARN := Color("c8553d")

static func box(color: Color, radius: int = 8, border: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	if border:
		style.set_border_width_all(1)
		style.border_color = LINE
	return style

static func create() -> Theme:
	var theme := Theme.new()
	theme.default_font = load("res://assets/fonts/ClubSans.otf")
	theme.default_font_size = 16
	theme.set_color("font_color", "Label", INK)
	theme.set_constant("line_spacing", "Label", 6)
	for type in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		theme.set_color("font_color", type, INK)
		theme.set_color("font_hover_color", type, INK)
		theme.set_color("font_pressed_color", type, INK)
		theme.set_color("font_disabled_color", type, MUTED)
		theme.set_stylebox("normal", type, box(WHITE, 8, true))
		theme.set_stylebox("hover", type, box(SOFT, 8, true))
		theme.set_stylebox("pressed", type, box(SOFT, 8, true))
		theme.set_stylebox("disabled", type, box(PAPER, 8, true))
		var focus := box(Color(0, 0, 0, 0), 8, true)
		focus.border_color = TEAL
		focus.set_border_width_all(2)
		theme.set_stylebox("focus", type, focus)
	theme.set_stylebox("panel", "PopupMenu", box(WHITE, 8, true))
	theme.set_color("font_color", "PopupMenu", INK)
	theme.set_color("font_hover_color", "PopupMenu", INK)
	theme.set_stylebox("hover", "PopupMenu", box(SOFT))
	theme.set_constant("v_separation", "PopupMenu", 16)
	theme.set_stylebox("normal", "TextEdit", box(WHITE, 8, true))
	theme.set_stylebox("focus", "TextEdit", box(WHITE, 8, true))
	theme.set_color("font_color", "TextEdit", INK)
	theme.set_color("font_placeholder_color", "TextEdit", MUTED)
	theme.set_color("caret_color", "TextEdit", TEAL)
	theme.set_constant("separation", "VBoxContainer", 12)
	theme.set_constant("separation", "HBoxContainer", 12)
	theme.set_constant("h_separation", "GridContainer", 12)
	theme.set_constant("v_separation", "GridContainer", 12)
	return theme

static func label(parent: Node, text: String, font_size: int = 16, color: Color = INK) -> Label:
	var node := Label.new()
	node.text = text
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var extra := maxi(0, parent.get_theme_default_font_size() - 16) if parent is Control else 0
	node.add_theme_font_size_override("font_size", font_size + extra)
	node.add_theme_color_override("font_color", color)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(node)
	return node

static func button(parent: Node, text: String, id: String, callback: Callable, primary: bool = false) -> Button:
	var node := Button.new()
	node.name = id
	node.text = text
	node.custom_minimum_size.y = 48
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if primary:
		for state in ["normal", "hover", "pressed"]:
			node.add_theme_stylebox_override(state, box(TEAL if state == "normal" else INK))
			node.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", WHITE)
	parent.add_child(node)
	node.pressed.connect(callback)
	return node

static func column(parent: Node) -> VBoxContainer:
	var box_node := VBoxContainer.new()
	box_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box_node)
	return box_node

static func row(parent: Node) -> HBoxContainer:
	var box_node := HBoxContainer.new()
	box_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box_node)
	return box_node

static func select(parent: Node, id: String, choices: Array, selected_id: String) -> OptionButton:
	var option := OptionButton.new()
	option.name = id
	option.custom_minimum_size.y = 48
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.fit_to_longest_item = false
	parent.add_child(option)
	for entry in choices:
		option.add_item(entry.name)
		option.set_item_metadata(option.item_count - 1, entry.id)
		if entry.id == selected_id: option.select(option.item_count - 1)
	return option

