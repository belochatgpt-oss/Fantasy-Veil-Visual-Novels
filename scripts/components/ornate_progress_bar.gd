extends Control

var _value := 0.0

func set_progress(value: float) -> void:
    _value = clampf(value, 0.0, 100.0)
    queue_redraw()

func _draw() -> void:
    var left := 13.0
    var right := maxf(left + 1.0, size.x - 15.0)
    var center_y := size.y * 0.5
    var track := Color("#787BAE")
    var fill := Color("#DACABC")
    draw_line(Vector2(left, center_y), Vector2(right, center_y), Color(track.r, track.g, track.b, 0.92), 1.4, true)
    var end_x := lerpf(left, right, _value / 100.0)
    draw_line(Vector2(left, center_y), Vector2(end_x, center_y), Color(fill.r, fill.g, fill.b, 0.98), 2.2, true)
    draw_circle(Vector2(left, center_y), 5.0, Color(fill.r, fill.g, fill.b, 0.10))
    draw_circle(Vector2(left, center_y), 2.0, Color(fill.r, fill.g, fill.b, 0.85))
    var arrow_x := right + 7.0
    draw_line(Vector2(arrow_x - 5.0, center_y - 4.0), Vector2(arrow_x, center_y), fill, 1.1, true)
    draw_line(Vector2(arrow_x, center_y), Vector2(arrow_x - 5.0, center_y + 4.0), fill, 1.1, true)
    var star := Vector2(left, center_y)
    var star_color := Color("#FCF4CC")
    draw_line(star + Vector2(-6, 0), star + Vector2(6, 0), Color(star_color.r, star_color.g, star_color.b, 0.9), 1.25, true)
    draw_line(star + Vector2(0, -6), star + Vector2(0, 6), Color(star_color.r, star_color.g, star_color.b, 0.9), 1.25, true)
    draw_line(star + Vector2(-3, -3), star + Vector2(3, 3), Color(star_color.r, star_color.g, star_color.b, 0.55), 0.8, true)
    draw_line(star + Vector2(-3, 3), star + Vector2(3, -3), Color(star_color.r, star_color.g, star_color.b, 0.55), 0.8, true)
