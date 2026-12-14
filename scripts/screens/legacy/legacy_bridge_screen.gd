extends "res://scripts/screens/screen_base.gd"

var _legacy: Control
var _return_button: Button

func enter(data: Dictionary = {}) -> void:
    screen_data=data.duplicate(true)
    call_deferred("_build_legacy")

func _build_legacy() -> void:
    var packed := load("res://scenes/legacy/legacy_studio.tscn") as PackedScene
    if packed == null:
        push_error("Legacy studio scene could not be loaded.")
        return
    _legacy=packed.instantiate() as Control
    _legacy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(_legacy)
    _legacy.call_deferred("_show_page",str(screen_data.get("page","home")))
    _return_button=Button.new()
    _return_button.set_script(load("res://scripts/components/legacy_return_button.gd"))
    _return_button.anchor_left=0.015
    _return_button.anchor_top=0.015
    _return_button.anchor_right=0.16
    _return_button.anchor_bottom=0.07
    _return_button.pressed.connect(func() -> void: navigate("game_menu",{},"fade"))
    add_child(_return_button)

func exit() -> void:
    if _legacy != null:
        _legacy.queue_free()

func on_back() -> bool:
    navigate("game_menu",{},"fade")
    return true
