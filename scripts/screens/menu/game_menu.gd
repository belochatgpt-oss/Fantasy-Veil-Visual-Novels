extends "res://scripts/screens/screen_base.gd"
const ReaderStore=preload("res://scripts/services/reader_store.gd")
const ResponsiveLayout=preload("res://scripts/ui/responsive_layout.gd")
const Tokens=preload("res://scripts/ui/design_tokens.gd")
var _dialog: Control
func _ready() -> void:
    var sky:=TextureRect.new()
    sky.set_script(load("res://scripts/components/sky_background.gd"))
    add_child(sky)
    var frame:=Control.new()
    frame.set_script(load("res://scripts/components/ornate_frame.gd"))
    add_child(frame)
    var safe_layer:=Control.new()
    safe_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(safe_layer)
    ResponsiveLayout.apply_safe_area(safe_layer,float(Tokens.LAYOUT["safe_margin"]))
    var logo:=Control.new()
    logo.set_script(load("res://scripts/components/veil_logo.gd"))
    logo.set("large",true)
    logo.anchor_left=0.30
    logo.anchor_right=0.70
    logo.anchor_top=0.025
    logo.anchor_bottom=0.23
    safe_layer.add_child(logo)
    var read:=_menu_button("feather_quill","Read")
    read.anchor_left=0.075
    read.anchor_right=0.355
    read.anchor_top=0.40
    read.anchor_bottom=0.52
    safe_layer.add_child(read)
    read.pressed.connect(func(): navigate("legacy",{"page":"library"},"fade"))
    var create:=_menu_button("sparkle","Create")
    create.anchor_left=0.075
    create.anchor_right=0.355
    create.anchor_top=0.555
    create.anchor_bottom=0.675
    safe_layer.add_child(create)
    create.pressed.connect(func(): navigate("legacy",{"page":"create"},"fade"))
    var settings:=_menu_button("gear","Settings")
    settings.anchor_left=0.755
    settings.anchor_right=0.975
    settings.anchor_top=0.465
    settings.anchor_bottom=0.575
    safe_layer.add_child(settings)
    settings.pressed.connect(func(): navigate("settings",{},"slide"))
    var exit:=_menu_button("exit","Exit")
    exit.anchor_left=0.415
    exit.anchor_right=0.585
    exit.anchor_top=0.855
    exit.anchor_bottom=0.965
    safe_layer.add_child(exit)
    exit.pressed.connect(_ask_exit)
    if not ReaderStore.get_continue().is_empty():
        var chip:=Button.new()
        chip.text="Continue"
        chip.anchor_left=0.10
        chip.anchor_right=0.30
        chip.anchor_top=0.335
        chip.anchor_bottom=0.385
        safe_layer.add_child(chip)
        chip.pressed.connect(func(): navigate("legacy",{"page":"reader","continue_record":ReaderStore.get_continue()},"fade"))
    read.grab_focus()
func _menu_button(icon_name: String,label: String) -> Button:
    var b:=Button.new()
    b.set_script(load("res://scripts/components/hex_glass_button.gd"))
    b.set("icon_name",icon_name)
    b.set("title",label)
    return b
func _ask_exit() -> void:
    if _dialog!=null and is_instance_valid(_dialog): return
    _dialog=Control.new()
    _dialog.set_script(load("res://scripts/components/glass_dialog.gd"))
    add_child(_dialog)
    _dialog.call_deferred("set_copy","Leave Fantasy Veil?","","Stay","Exit")
    _dialog.connect("confirmed",func(): get_tree().quit())
    _dialog.connect("cancelled",func(): _dialog=null)
func on_back() -> bool:
    _ask_exit()
    return true
