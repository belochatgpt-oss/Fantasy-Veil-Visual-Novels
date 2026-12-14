extends Control
func _ready() -> void: mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
    var c:=size*0.5
    var r:=minf(size.x,size.y)*0.43
    var gold:=ThemeManager.color("accent_bright")
    for i in range(8):
        var a:float=-PI*0.5+float(i)*TAU/8.0
        var outer:=c+Vector2(cos(a),sin(a))*r
        var mid:=c+Vector2(cos(a+PI/8.0),sin(a+PI/8.0))*r*0.28
        var inner:=c+Vector2(cos(a),sin(a))*r*0.18
        var side:=c+Vector2(cos(a-PI/8.0),sin(a-PI/8.0))*r*0.28
        draw_colored_polygon(PackedVector2Array([c,side,outer,mid]),gold)
        draw_line(c,outer,Color(gold.r,gold.g,gold.b,0.55),0.8)
    draw_circle(c,r*0.1,gold)
