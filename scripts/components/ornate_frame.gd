extends Control
@export var inset:=19.0
func _ready() -> void:
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func _draw() -> void:
    var gold:=ThemeManager.color("accent_bright")
    var rect:=Rect2(Vector2(inset,inset),size-Vector2(inset*2.0,inset*2.0))
    draw_rect(rect,Color(gold.r,gold.g,gold.b,0.74),false,1.1)
    var corners: Array[Vector2]=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
    for i in range(4):
        var c:=corners[i]
        var dx:=1.0 if i==0 or i==3 else -1.0
        var dy:=1.0 if i<2 else -1.0
        var o:=c+Vector2(dx*9.0,dy*9.0)
        var p:=PackedVector2Array([o+Vector2(0,-10*dy),o+Vector2(2*dx,-2*dy),o+Vector2(10*dx,0),o+Vector2(2*dx,2*dy),o+Vector2(0,10*dy),o+Vector2(-2*dx,2*dy),o+Vector2(-10*dx,0),o+Vector2(-2*dx,-2*dy)])
        draw_colored_polygon(p,Color(gold.r,gold.g,gold.b,0.9))
