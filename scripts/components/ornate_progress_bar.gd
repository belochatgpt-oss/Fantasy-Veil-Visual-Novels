extends Control

const Tokens = preload("res://scripts/ui/design_tokens.gd")

var _value := 0.0

func set_progress(value: float) -> void:
    _value = clampf(value, 0.0, 100.0)
    queue_redraw()

func _draw() -> void:
    var left := float(Tokens.LAYOUT["progress_left_inset"])
    var right := maxf(left + 1.0, size.x - float(Tokens.LAYOUT["progress_right_inset"]))
    var center_y := size.y * 0.5
    var track := ThemeManager.color("loading_track")
    var fill := ThemeManager.color("loading_fill")
    var track_stroke := float(Tokens.STROKES["progress_track"])
    var fill_stroke := float(Tokens.STROKES["progress_fill"])
    var arrow_stroke := float(Tokens.STROKES["progress_arrow"])
    var star_stroke := float(Tokens.STROKES["progress_star"])
    var detail_stroke := float(Tokens.STROKES["progress_star_detail"])
    draw_line(Vector2(left, center_y), Vector2(right, center_y), Color(track.r, track.g, track.b, 0.92), track_stroke, true)
    var end_x := lerpf(left, right, _value / 100.0)
    draw_line(Vector2(left, center_y), Vector2(end_x, center_y), Color(fill.r, fill.g, fill.b, 0.98), fill_stroke, true)
    draw_circle(Vector2(left, center_y), 5.0, Color(fill.r, fill.g, fill.b, 0.10))
    draw_circle(Vector2(left, center_y), 2.0, Color(fill.r, fill.g, fill.b, 0.85))
    var arrow_x := right + 7.0
    draw_line(Vector2(arrow_x - 5.0, center_y - 4.0), Vector2(arrow_x, center_y), fill, arrow_stroke, true)
    draw_line(Vector2(arrow_x, center_y), Vector2(arrow_x - 5.0, center_y + 4.0), fill, arrow_stroke, true)
    var star := Vector2(left, center_y)
    var star_color := ThemeManager.color("accent_bright")
    draw_line(star + Vector2(-6, 0), star + Vector2(6, 0), Color(star_color.r, star_color.g, star_color.b, 0.9), star_stroke, true)
    draw_line(star + Vector2(0, -6), star + Vector2(0, 6), Color(star_color.r, star_color.g, star_color.b, 0.9), star_stroke, true)
    draw_line(star + Vector2(-3, -3), star + Vector2(3, 3), Color(star_color.r, star_color.g, star_color.b, 0.55), detail_stroke, true)
    draw_line(star + Vector2(-3, 3), star + Vector2(3, -3), Color(star_color.r, star_color.g, star_color.b, 0.55), detail_stroke, true)
