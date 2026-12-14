extends Control
@export var large:=false
@export var subtitle_text: String = "V I S U A L   N O V E L S"
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var row:=HBoxContainer.new()
    row.alignment=BoxContainer.ALIGNMENT_CENTER
    row.add_theme_constant_override("separation",10)
    row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(row)
    var compass:=Control.new()
    compass.set_script(load("res://scripts/components/compass_mark.gd"))
    compass.custom_minimum_size=Vector2(78,78) if large else Vector2(54,54)
    row.add_child(compass)
    var col:=VBoxContainer.new()
    col.alignment=BoxContainer.ALIGNMENT_CENTER
    col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    row.add_child(col)
    var title:=Label.new()
    title.text="FANTASY VEIL"
    title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_override("font",ThemeManager.font("title"))
    title.add_theme_font_size_override("font_size",44 if large else 32)
    title.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    col.add_child(title)
    var sub:=Label.new()
    sub.text=subtitle_text
    sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_override("font",ThemeManager.font("title"))
    sub.add_theme_font_size_override("font_size",13 if large else 10)
    sub.add_theme_color_override("font_color",ThemeManager.color("text_secondary"))
    col.add_child(sub)
