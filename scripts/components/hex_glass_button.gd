extends Button
@export var icon_name: String="book"
@export var title: String="Read"
var _icon: TextureRect
var _label: Label
var _hovered:=false
func _ready() -> void:
    flat=true
    focus_mode=Control.FOCUS_ALL
    mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    custom_minimum_size=Vector2(250,72)
    _icon=TextureRect.new()
    _icon.texture=load("res://assets/icons/"+icon_name+".svg") as Texture2D
    _icon.anchor_left=0.10
    _icon.anchor_right=0.27
    _icon.anchor_top=0.22
    _icon.anchor_bottom=0.78
    _icon.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    _icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(_icon)
    _label=Label.new()
    _label.text=title
    _label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    _label.add_theme_font_override("font",ThemeManager.font("menu"))
    _label.add_theme_font_size_override("font_size",28)
    _label.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    _label.anchor_left=0.28
    _label.anchor_right=0.92
    _label.anchor_bottom=1.0
    _label.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(_label)
    mouse_entered.connect(func(): _hovered=true; queue_redraw())
    mouse_exited.connect(func(): _hovered=false; queue_redraw())
    focus_entered.connect(func(): _hovered=true; queue_redraw())
    focus_exited.connect(func(): _hovered=false; queue_redraw())
    pressed.connect(_press_feedback)
    ThemeManager.theme_changed.connect(_on_theme)
func _on_theme(_theme: String) -> void:
    _label.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    queue_redraw()
func _press_feedback() -> void:
    if ThemeManager.reduce_motion: return
    var tween:=create_tween()
    tween.tween_property(self,"scale",Vector2(0.97,0.94),0.12)
    tween.tween_property(self,"scale",Vector2.ONE,0.12)
func _draw() -> void:
    var w:=size.x
    var h:=size.y
    var cut:=minf(24.0,w*0.12)
    var points:=PackedVector2Array([Vector2(0,h*0.5),Vector2(cut,0),Vector2(w-cut,0),Vector2(w,h*0.5),Vector2(w-cut,h),Vector2(cut,h)])
    var edge:=ThemeManager.color("glass_border")
    var fill:=ThemeManager.color("glass_violet")
    var alpha:=0.60
    if _hovered or has_focus():
        alpha=0.78
        edge=ThemeManager.color("accent_bright")
    draw_colored_polygon(points,Color(fill.r,fill.g,fill.b,alpha))
    var inset:=PackedVector2Array([Vector2(7,h*0.5),Vector2(cut+5,6),Vector2(w-cut-5,6),Vector2(w-7,h*0.5),Vector2(w-cut-5,h-6),Vector2(cut+5,h-6)])
    inset.append(inset[0])
    draw_polyline(inset,Color(edge.r,edge.g,edge.b,0.92),1.2,true)
