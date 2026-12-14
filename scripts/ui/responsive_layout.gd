extends RefCounted
class_name ResponsiveLayout

const DEFAULT_SAFE_MARGIN := 24.0

static func apply_safe_area(control: Control, base_margin: float = DEFAULT_SAFE_MARGIN) -> void:
    if control == null or not control.is_inside_tree():
        return
    var viewport_size := control.get_viewport_rect().size
    var window_size := DisplayServer.window_get_size()
    if window_size.x <= 0 or window_size.y <= 0:
        control.offset_left = base_margin
        control.offset_top = base_margin
        control.offset_right = -base_margin
        control.offset_bottom = -base_margin
        return

    var safe_rect := DisplayServer.get_display_safe_area()
    var left_px := 0
    var top_px := 0
    var right_px := 0
    var bottom_px := 0
    if safe_rect.size.x > 0 and safe_rect.size.y > 0:
        var window_position := DisplayServer.window_get_position()
        left_px = clampi(safe_rect.position.x - window_position.x, 0, window_size.x)
        top_px = clampi(safe_rect.position.y - window_position.y, 0, window_size.y)
        right_px = clampi(window_position.x + window_size.x - safe_rect.end.x, 0, window_size.x)
        bottom_px = clampi(window_position.y + window_size.y - safe_rect.end.y, 0, window_size.y)

    var scale_x := viewport_size.x / float(window_size.x)
    var scale_y := viewport_size.y / float(window_size.y)
    control.offset_left = base_margin + float(left_px) * scale_x
    control.offset_top = base_margin + float(top_px) * scale_y
    control.offset_right = -(base_margin + float(right_px) * scale_x)
    control.offset_bottom = -(base_margin + float(bottom_px) * scale_y)

static func cover_scale(source_size: Vector2, target_size: Vector2) -> float:
    if source_size.x <= 0.0 or source_size.y <= 0.0:
        return 1.0
    return maxf(target_size.x / source_size.x, target_size.y / source_size.y)

static func aspect_ratio(viewport_size: Vector2) -> float:
    if viewport_size.y <= 0.0:
        return 16.0 / 9.0
    return viewport_size.x / viewport_size.y
