extends "res://scripts/screens/screen_base.gd"

const ResponsiveLayout = preload("res://scripts/ui/responsive_layout.gd")
const Tokens = preload("res://scripts/ui/design_tokens.gd")

var _prompt: Label
var _started := false
var _pulse: Tween

func _ready() -> void:
    _build()
    _start_pulse()
    ThemeManager.motion_changed.connect(_motion_changed)

func _build() -> void:
    var sky := TextureRect.new()
    sky.set_script(load("res://scripts/components/sky_background.gd"))
    add_child(sky)
    var frame := Control.new()
    frame.set_script(load("res://scripts/components/ornate_frame.gd"))
    add_child(frame)
    var safe_layer := Control.new()
    safe_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(safe_layer)
    ResponsiveLayout.apply_safe_area(safe_layer,float(Tokens.LAYOUT["safe_margin"]))
    var logo := Control.new()
    logo.set_script(load("res://scripts/components/veil_logo.gd"))
    logo.position=Vector2(56,32)
    logo.size=Vector2(450,110)
    safe_layer.add_child(logo)
    _prompt=Label.new()
    _prompt.text="Click to start"
    _prompt.add_theme_font_override("font",ThemeManager.font("menu"))
    _prompt.add_theme_font_size_override("font_size",44)
    _prompt.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    _prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _prompt.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    _prompt.anchor_left=0.35
    _prompt.anchor_right=0.65
    _prompt.anchor_top=0.76
    _prompt.anchor_bottom=0.91
    safe_layer.add_child(_prompt)
    var click := Button.new()
    click.flat=true
    click.focus_mode=Control.FOCUS_ALL
    click.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    click.tooltip_text="Click to start"
    click.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    click.pressed.connect(_begin)
    safe_layer.add_child(click)
    click.grab_focus()
    ThemeManager.theme_changed.connect(_theme_changed)

func _start_pulse() -> void:
    if ThemeManager.reduce_motion or not is_instance_valid(_prompt):
        _prompt.modulate.a=1.0
        return
    if _pulse != null and _pulse.is_running():
        _pulse.kill()
    _pulse=create_tween().set_loops()
    _pulse.tween_property(_prompt,"modulate:a",0.52,1.25).set_trans(Tween.TRANS_SINE)
    _pulse.tween_property(_prompt,"modulate:a",1.0,1.25).set_trans(Tween.TRANS_SINE)

func _motion_changed(_enabled: bool) -> void:
    _start_pulse()

func _theme_changed(_theme: String) -> void:
    _prompt.add_theme_color_override("font_color",ThemeManager.color("text_primary"))

func _begin() -> void:
    if _started:
        return
    _started=true
    navigate("game_menu",{},"fade")

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_SPACE]:
        _begin()
