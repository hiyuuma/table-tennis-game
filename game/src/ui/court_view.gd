extends Control
## Home artwork and procedural match presentation. No gameplay state or RNG.
const UI = preload("res://src/ui/ui_theme.gd")
const Art = preload("res://src/ui/art_resources.gd")
var character_id := "C05"
var background_texture: Texture2D
var portrait_texture: Texture2D
var match_mode := false
var moving := false
var presentation_time := 0.0
var expression := "neutral"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if match_mode or custom_minimum_size.y == 0: custom_minimum_size.y = 220
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if not match_mode:
		background_texture = Art.background("BG_SHIOKAZE_GYM")
		if Art.using_v2(): portrait_texture = Art.cutout(character_id, "")
		if portrait_texture == null: portrait_texture = Art.portrait(character_id)
	resized.connect(queue_redraw)

func _process(delta: float) -> void:
	if moving:
		presentation_time += delta
		queue_redraw()

func _draw() -> void:
	if match_mode:
		draw_procedural()
		return
	if background_texture != null:
		draw_texture_rect_region(background_texture, Rect2(Vector2.ZERO, size), Art.cover_source(background_texture.get_size(), size))
	else:
		draw_procedural(false)
	if portrait_texture != null:
		var source := Art.upper_body(portrait_texture.get_size())
		# The supplied RGB artwork retains its watercolor paper, including white clothing.
		var area := Rect2(size.x * 0.55, 8, size.x * 0.43, size.y - 16)
		draw_texture_rect_region(portrait_texture, Art.contain(source.size, area), source)
	else:
		figure(Vector2(size.x * 0.76, size.y * 0.80), size.y * 0.0078, false, true)

func draw_procedural(with_figure: bool = true) -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), Color("e4eae5"))
	draw_rect(Rect2(0, h * 0.55, w, h * 0.45), Color("d8c3a4"))
	for i in range(5):
		var x := float(i) * w / 4.0
		draw_rect(Rect2(x + 12, 16, w / 4.0 - 24, h * 0.27), Color("f7faf0"))
		draw_line(Vector2(x, h * 0.55), Vector2(w * 0.5 + (x - w * 0.5) * 2.3, h), Color("bca685"), 1.0)
	var table := PackedVector2Array([Vector2(w * 0.19, h * 0.51), Vector2(w * 0.74, h * 0.51), Vector2(w * 0.90, h * 0.83), Vector2(w * 0.07, h * 0.83)])
	draw_line(Vector2(w * 0.22, h * 0.70), Vector2(w * 0.20, h * 0.97), UI.INK, 6)
	draw_line(Vector2(w * 0.76, h * 0.70), Vector2(w * 0.80, h * 0.97), UI.INK, 6)
	draw_colored_polygon(table, Color("2b657b"))
	draw_polyline(PackedVector2Array([table[0], table[1], table[2], table[3], table[0]]), Color("e6eeed"), 2, true)
	draw_line((table[0] + table[1]) * 0.5, (table[2] + table[3]) * 0.5, Color("c1d6d8"), 1.5)
	draw_line(Vector2(w * 0.13, h * 0.65), Vector2(w * 0.81, h * 0.65), UI.INK, 2)
	draw_rect(Rect2(w * 0.13, h * 0.60, w * 0.68, h * 0.055), Color(0.93, 0.96, 0.94, 0.72))
	for i in range(15):
		var x := w * (0.13 + float(i) * 0.68 / 14)
		draw_line(Vector2(x, h * 0.60), Vector2(x, h * 0.655), Color("617f83"), 1)
	if match_mode:
		figure(Vector2(w * 0.76, h * 0.42), h * 0.004, true, false)
		figure(Vector2(w * 0.20, h * 0.84), h * 0.0048, false, true)
		var phase := fmod(presentation_time * 2.4, 2.0)
		var t := phase if phase <= 1.0 else 2.0 - phase
		var ball := Vector2(w * lerpf(0.24, 0.73, t), h * lerpf(0.77, 0.48, t) - sin(t * PI) * 18)
		draw_circle(ball + Vector2(2, 3), 4, Color(0, 0, 0, 0.15))
		draw_circle(ball, 4, UI.WHITE)
	elif with_figure:
		figure(Vector2(w * 0.76, h * 0.80), h * 0.0078, false, true)

func figure(origin: Vector2, scale_value: float, away: bool, left_handed: bool) -> void:
	draw_set_transform(origin, 0, Vector2.ONE * scale_value)
	var hair := Color("874837") if away else Color("23394b")
	var shirt := Color("b55536") if away else Color("233e51")
	var skin := Color("f2d7bf")
	# The racket is on the figure's anatomical left (viewer's right) for C05.
	draw_line(Vector2(-13, 22), Vector2(-18, 48), shirt, 12)
	draw_line(Vector2(13, 22), Vector2(19, 48), shirt, 12)
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-23), Vector2(14,-23), Vector2(23,22), Vector2(-23,22)]), shirt)
	draw_colored_polygon(PackedVector2Array([Vector2(-16,-23), Vector2(14,-23), Vector2(9,-10), Vector2(-6,-4)]), UI.WHITE)
	draw_line(Vector2(-15,-13), Vector2(-25,10), skin, 8)
	draw_line(Vector2(15,-13), Vector2(28,4), skin, 8)
	draw_circle(Vector2(0,-43), 20, hair)
	draw_circle(Vector2(0,-39), 16, skin)
	draw_colored_polygon(PackedVector2Array([Vector2(-20,-43), Vector2(-14,-60), Vector2(8,-63), Vector2(20,-49), Vector2(16,-39), Vector2(9,-51), Vector2(1,-45), Vector2(-5,-51), Vector2(-15,-37)]), hair)
	draw_line(Vector2(-8,-39), Vector2(-4,-39), UI.INK, 2)
	draw_line(Vector2(5,-39), Vector2(9,-39), UI.INK, 2)
	if expression == "focused":
		draw_line(Vector2(-9,-44), Vector2(-3,-42), hair, 2)
		draw_line(Vector2(4,-42), Vector2(10,-44), hair, 2)
	draw_line(Vector2(-3,-30), Vector2(4,-30 if expression == "focused" else -29), Color("8c594b"), 1.5)
	if not away: draw_line(Vector2(11,-50), Vector2(16,-47), UI.WHITE, 3)
	var hand := Vector2(28,4) if left_handed else Vector2(-25,10)
	draw_line(hand, hand + Vector2(8,-8), Color("8e6848"), 5)
	draw_circle(hand + Vector2(13,-14), 10, Color("a94b39"))
	draw_set_transform(Vector2.ZERO)
