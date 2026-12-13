extends Control

@export var accent := Color("#d9b878")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var unit := minf(size.x, size.y) * 0.40
	var center := Vector2(size.x * 0.54, size.y * 0.47)
	draw_circle(center, unit * 1.24, Color(accent.r, accent.g, accent.b, 0.035))
	draw_arc(center, unit * 1.16, 0.2, TAU - 0.2, 96, Color(accent.r, accent.g, accent.b, 0.19), 1.2)
	draw_arc(center, unit * 0.98, 0.4, TAU - 0.4, 96, Color(0.55, 0.72, 0.82, 0.21), 1.0)
	draw_arc(center, unit * 0.79, 0.0, TAU, 96, Color(accent.r, accent.g, accent.b, 0.12), 1.0)

	for index in range(8):
		var angle := float(index) * TAU / 8.0
		var inner := center + Vector2(cos(angle), sin(angle)) * unit * 1.03
		var outer := center + Vector2(cos(angle), sin(angle)) * unit * 1.17
		draw_line(inner, outer, Color(accent.r, accent.g, accent.b, 0.42), 1.2)

	# Open-book silhouette: a small original vector mark for the studio's story-first identity.
	var book_y := size.y * 0.77
	var left_page := PackedVector2Array([
		Vector2(center.x - unit * 0.72, book_y - unit * 0.22),
		Vector2(center.x - unit * 0.12, book_y - unit * 0.12),
		Vector2(center.x - unit * 0.12, book_y + unit * 0.25),
		Vector2(center.x - unit * 0.72, book_y + unit * 0.12)
	])
	var right_page := PackedVector2Array([
		Vector2(center.x + unit * 0.72, book_y - unit * 0.22),
		Vector2(center.x + unit * 0.12, book_y - unit * 0.12),
		Vector2(center.x + unit * 0.12, book_y + unit * 0.25),
		Vector2(center.x + unit * 0.72, book_y + unit * 0.12)
	])
	draw_colored_polygon(left_page, Color("#25364a"))
	draw_colored_polygon(right_page, Color("#31445a"))
	draw_polyline(left_page, Color(accent.r, accent.g, accent.b, 0.82), 1.8, true)
	draw_polyline(right_page, Color(accent.r, accent.g, accent.b, 0.82), 1.8, true)
	draw_line(Vector2(center.x, book_y - unit * 0.12), Vector2(center.x, book_y + unit * 0.25), Color(accent.r, accent.g, accent.b, 0.8), 1.4)

	var star := center + Vector2(unit * 0.06, -unit * 0.52)
	draw_line(star + Vector2(-7, 0), star + Vector2(7, 0), Color("#f4dfae", 0.85), 1.3)
	draw_line(star + Vector2(0, -7), star + Vector2(0, 7), Color("#f4dfae", 0.85), 1.3)
