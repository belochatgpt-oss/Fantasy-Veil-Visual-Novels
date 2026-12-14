extends Control
const ROUTES={"loading":"res://scenes/startup/loading_screen.tscn","start":"res://scenes/startup/start_screen.tscn","game_menu":"res://scenes/menu/game_menu.tscn","settings":"res://scenes/settings/settings_screen.tscn","legacy":"res://scenes/legacy/legacy_bridge_screen.tscn"}
var current_screen: Control
var current_route := ""
var current_data: Dictionary={}
var navigation_history: Array[Dictionary]=[]
var _transitioning := false
func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    call_deferred("navigate","loading",{},false,"fade")
func navigate(route: String,data: Dictionary={},push_history: bool=true,transition: String="fade") -> void:
    if _transitioning or not ROUTES.has(route): return
    _transitioning=true
    if push_history and not current_route.is_empty():
        navigation_history.append({"route":current_route,"data":current_data.duplicate(true)})
    if current_screen!=null and current_screen.has_method("exit"): current_screen.call("exit")
    await _transition_out(transition)
    if current_screen!=null:
        current_screen.queue_free()
        current_screen=null
    current_route=route
    current_data=data.duplicate(true)
    var packed:=load(str(ROUTES[route])) as PackedScene
    if packed==null:
        push_error("Could not load screen: "+str(ROUTES[route]))
        _transitioning=false
        return
    current_screen=packed.instantiate() as Control
    current_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(current_screen)
    if current_screen.has_method("enter"): current_screen.call("enter",current_data)
    await _transition_in(transition)
    _transitioning=false
func go_back() -> void:
    if _transitioning or current_screen==null: return
    if current_screen.has_method("on_back"):
        var handled: Variant=current_screen.call("on_back")
        if handled is bool and handled: return
    if navigation_history.is_empty():
        return
    var previous: Dictionary=navigation_history.pop_back()
    navigate(str(previous.get("route","game_menu")),previous.get("data",{}),false,"slide")
func replace(route: String,data: Dictionary={},transition: String="fade") -> void:
    navigate(route,data,false,transition)
func _unhandled_key_input(event: InputEvent) -> void:
    if event.is_pressed() and not event.is_echo():
        if event is InputEventKey and event.keycode==KEY_ESCAPE:
            go_back()
            get_viewport().set_input_as_handled()
        elif event is InputEventJoypadButton and event.button_index==JOY_BUTTON_B:
            go_back()
            get_viewport().set_input_as_handled()
func _notification(what: int) -> void:
    if what==NOTIFICATION_WM_GO_BACK_REQUEST: go_back()
func _transition_out(kind: String) -> void:
    if ThemeManager.reduce_motion or current_screen==null: return
    var tween:=create_tween()
    if kind=="slide":
        tween.tween_property(current_screen,"position:x",-size.x*0.06,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
        tween.parallel().tween_property(current_screen,"modulate:a",0.0,0.25)
    else:
        tween.tween_property(current_screen,"modulate:a",0.0,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    await tween.finished
func _transition_in(kind: String) -> void:
    if ThemeManager.reduce_motion or current_screen==null: return
    if kind=="slide": current_screen.position.x=size.x*0.06
    current_screen.modulate.a=0.0
    var tween:=create_tween()
    tween.tween_property(current_screen,"position:x",0.0,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(current_screen,"modulate:a",1.0,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    await tween.finished
