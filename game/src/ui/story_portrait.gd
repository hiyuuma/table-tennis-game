extends Control
## Code-drawn placeholders, not final character art.
var character_id := "C05"

func _ready() -> void:
	custom_minimum_size = Vector2(0, 184)
	resized.connect(queue_redraw)

func _draw() -> void:
	var cx := size.x / 2.0
	draw_style_box(preload("res://src/ui/ui_theme.gd").box(Color("e5eeeb")), Rect2(Vector2.ZERO, size))
	draw_line(Vector2(0, 142), Vector2(size.x, 142), Color("c9d5d2"), 2)
	var hair := Color("263947") if character_id == "C05" else (Color("81503d") if character_id == "C14" else Color("273951"))
	var shirt := Color("294657") if character_id != "C14" else Color("9b4c33")
	draw_circle(Vector2(cx, 75), 46, hair)
	draw_polygon(PackedVector2Array([Vector2(cx-59,184),Vector2(cx-32,119),Vector2(cx+32,119),Vector2(cx+59,184)]),PackedColorArray([shirt]))
	draw_circle(Vector2(cx, 80), 32, Color("edceba"))
	draw_arc(Vector2(cx, 63), 35, PI, TAU, 30, hair, 23, true)
	for x in [cx-12,cx+12]: draw_circle(Vector2(x, 80), 2.5, Color("183544"))
	draw_arc(Vector2(cx, 91), 9, 0.2, PI-0.2, 16, Color("754e45"), 2, true)
	if character_id == "C05": draw_line(Vector2(cx+20,50),Vector2(cx+35,58),Color.WHITE,5,true)
	if character_id == "C24":
		for x in [cx-21,cx+4]: draw_rect(Rect2(x,73,18,15),Color("183544"),false,1.5)
		draw_line(Vector2(cx-3,79),Vector2(cx+4,79),Color("183544"),1.5)
		draw_rect(Rect2(cx-25,137,50,40),Color("f4f4ee"))
		for y in [147,155,163]: draw_line(Vector2(cx-19,y),Vector2(cx+19,y),Color("50636b"),1)
