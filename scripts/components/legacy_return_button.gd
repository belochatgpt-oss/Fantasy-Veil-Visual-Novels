extends Button
func _ready() -> void:
    text="←  GAME MENU"
    custom_minimum_size=Vector2(154,42)
    focus_mode=Control.FOCUS_ALL
    add_theme_font_override("font",ThemeManager.font("body"))
    add_theme_font_size_override("font_size",12)
    var style:=StyleBoxFlat.new()
    style.bg_color=ThemeManager.color("dashboard_panel")
    style.border_color=ThemeManager.color("glass_border")
    style.set_border_width_all(1)
    style.set_corner_radius_all(999)
    add_theme_stylebox_override("normal",style)
    add_theme_stylebox_override("hover",style)
    add_theme_color_override("font_color",ThemeManager.color("text_primary"))
