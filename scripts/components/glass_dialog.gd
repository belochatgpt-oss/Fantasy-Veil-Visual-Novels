extends Control
signal confirmed
signal cancelled
var _title: Label
var _body: Label
var _yes: Button
var _no: Button
func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var dim:=ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color=Color(0.04,0.04,0.09,0.62)
    add_child(dim)
    var card:=PanelContainer.new()
    card.anchor_left=0.5
    card.anchor_right=0.5
    card.anchor_top=0.5
    card.anchor_bottom=0.5
    card.offset_left=-190
    card.offset_right=190
    card.offset_top=-110
    card.offset_bottom=110
    var style:=StyleBoxFlat.new()
    style.bg_color=ThemeManager.color("glass_fill_strong")
    style.border_color=ThemeManager.color("glass_border")
    style.set_border_width_all(1)
    style.set_corner_radius_all(22)
    style.shadow_color=Color(0,0,0,0.4)
    style.shadow_size=20
    card.add_theme_stylebox_override("panel",style)
    add_child(card)
    var box:=VBoxContainer.new()
    box.add_theme_constant_override("separation",14)
    card.add_child(box)
    _title=Label.new()
    _title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _title.add_theme_font_override("font",ThemeManager.font("title"))
    _title.add_theme_font_size_override("font_size",20)
    _title.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    box.add_child(_title)
    _body=Label.new()
    _body.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    _body.add_theme_font_override("font",ThemeManager.font("body"))
    _body.add_theme_color_override("font_color",ThemeManager.color("text_secondary"))
    box.add_child(_body)
    var row:=HBoxContainer.new()
    row.alignment=BoxContainer.ALIGNMENT_CENTER
    box.add_child(row)
    _no=Button.new()
    _yes=Button.new()
    row.add_child(_no)
    row.add_child(_yes)
    _no.pressed.connect(func(): cancelled.emit(); queue_free())
    _yes.pressed.connect(func(): confirmed.emit(); queue_free())
    set_copy("Confirm","Are you sure?","Cancel","Confirm")
func set_copy(title: String,body: String,cancel_text: String="Stay",confirm_text: String="Exit") -> void:
    _title.text=title
    _body.text=body
    _no.text=cancel_text
    _yes.text=confirm_text
