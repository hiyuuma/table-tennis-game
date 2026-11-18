extends Control

var kind := ""

func _ready() -> void:
	custom_minimum_size = Vector2(24, 24)
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var navy := Color("12304f")
	match kind:
		"flag":
			draw_line(Vector2(6, 3), Vector2(6, 21), navy, 2, true)
			draw_colored_polygon(PackedVector2Array([Vector2(7, 4), Vector2(21, 4), Vector2(17, 9), Vector2(21, 14), Vector2(7, 14)]), Color("7ed6c0"))
		"pin":
			draw_colored_polygon(PackedVector2Array([Vector2(5, 10), Vector2(19, 10), Vector2(12, 22)]), navy)
			draw_circle(Vector2(12, 9), 7, navy)
			draw_circle(Vector2(12, 9), 3, Color.WHITE)
		"romance":
			var rose := Color("e58fa3")
			draw_circle(Vector2(7.5, 8), 5, rose)
			draw_circle(Vector2(16.5, 8), 5, rose)
			draw_colored_polygon(PackedVector2Array([Vector2(3, 10), Vector2(21, 10), Vector2(12, 21)]), rose)
		"friendship":
			var blue := Color("6daee6")
			draw_arc(Vector2(8, 10), 5, 0, TAU, 20, blue, 2.5, true)
			draw_arc(Vector2(16, 14), 5, 0, TAU, 20, navy, 2.5, true)
