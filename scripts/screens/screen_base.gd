extends Control

var screen_data: Dictionary = {}

func enter(data: Dictionary = {}) -> void:
    screen_data = data.duplicate(true)

func exit() -> void:
    pass

func on_back() -> bool:
    return false

func navigate(route: String, data: Dictionary = {}, transition: String = "fade") -> void:
    get_tree().current_scene.call("navigate", route, data, true, transition)
