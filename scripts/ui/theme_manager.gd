extends Node
signal theme_changed(theme_name: String)
signal quality_changed(quality_name: String)
signal motion_changed(reduced: bool)
signal scale_changed(scale_name: String)
const SettingsStore = preload("res://scripts/services/settings_store.gd")
const Tokens = preload("res://scripts/ui/design_tokens.gd")
var theme_name := "Light"
var quality := "Balanced"
var reduce_motion := false
var ui_scale := "Comfortable"
var settings: Dictionary = {}
var _fonts: Dictionary = {}
func _ready() -> void:
    settings = SettingsStore.load_settings()
    theme_name = str(settings.get("theme","Light"))
    quality = str(settings.get("quality","Balanced"))
    reduce_motion = bool(settings.get("reduce_motion",false))
    ui_scale = str(settings.get("ui_scale","Comfortable"))
    preload_fonts()
    _apply_ui_scale()
    _apply_runtime_output_settings()

func _apply_runtime_output_settings() -> void:
    if DisplayServer.get_name() != "headless":
        var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if bool(settings.get("fullscreen", false)) else DisplayServer.WINDOW_MODE_WINDOWED
        DisplayServer.window_set_mode(mode)
    _set_audio_bus_volume("Master", float(settings.get("audio_master", 100.0)))
    _set_audio_bus_volume("Music", float(settings.get("audio_music", 80.0)))
    _set_audio_bus_volume("Sound", float(settings.get("audio_sfx", 90.0)))

func _set_audio_bus_volume(bus_name: String, value: float) -> void:
    var index := AudioServer.get_bus_index(bus_name)
    if index < 0:
        return
    var normalized := clampf(value / 100.0, 0.0, 1.0)
    AudioServer.set_bus_volume_db(index, linear_to_db(maxf(normalized, 0.0001)))

func preload_fonts() -> void:
    _fonts.clear()
    for role in Tokens.FONT_PATHS:
        var path := str(Tokens.FONT_PATHS[role])
        var loaded: Font = load(path) as Font
        if loaded == null:
            push_error("Required font is missing: "+path)
        else:
            _fonts[role] = loaded
func font(role: String) -> Font:
    return _fonts.get(role,null)
func has_required_fonts() -> bool:
    return _fonts.size()==Tokens.FONT_PATHS.size()
func active_palette() -> Dictionary:
    return Tokens.DARK.duplicate(true) if theme_name=="Dark" else Tokens.LIGHT.duplicate(true)
func color(token_name: String) -> Color:
    var palette := active_palette()
    if palette.has(token_name):
        return Color(str(palette[token_name]))
    if Tokens.STATUS.has(token_name):
        return Color(str(Tokens.STATUS[token_name]))
    if Tokens.ANCHORS.has(token_name):
        return Color(str(Tokens.ANCHORS[token_name]))
    return Color.WHITE
func set_theme(value: String, persist: bool = true) -> void:
    var next := "Dark" if value.to_lower()=="dark" else "Light"
    if theme_name==next: return
    theme_name=next
    settings["theme"]=theme_name
    if persist: SettingsStore.save_settings(settings)
    theme_changed.emit(theme_name)
func set_quality(value: String, persist: bool = true) -> void:
    var next := value if value in ["High","Balanced","Low"] else "Balanced"
    if quality==next: return
    quality=next
    settings["quality"]=quality
    if persist: SettingsStore.save_settings(settings)
    quality_changed.emit(quality)
func set_reduce_motion(value: bool, persist: bool = true) -> void:
    if reduce_motion==value: return
    reduce_motion=value
    settings["reduce_motion"]=value
    if persist: SettingsStore.save_settings(settings)
    motion_changed.emit(value)
func set_ui_scale(value: String, persist: bool = true) -> void:
    var next := value if value in ["Compact","Comfortable","Large"] else "Comfortable"
    if ui_scale==next: return
    ui_scale=next
    settings["ui_scale"]=next
    _apply_ui_scale()
    if persist: SettingsStore.save_settings(settings)
    scale_changed.emit(next)
func scale_factor() -> float:
    match ui_scale:
        "Compact": return 0.90
        "Large": return 1.12
        _: return 1.0
func _apply_ui_scale() -> void:
    get_tree().root.content_scale_factor=scale_factor()
func apply_all(values: Dictionary, persist: bool = true) -> void:
    settings=values.duplicate(true)
    var old_theme:=theme_name
    var old_quality:=quality
    var old_motion:=reduce_motion
    var old_scale:=ui_scale
    theme_name="Dark" if str(settings.get("theme","Light"))=="Dark" else "Light"
    quality=str(settings.get("quality","Balanced"))
    reduce_motion=bool(settings.get("reduce_motion",false))
    ui_scale=str(settings.get("ui_scale","Comfortable"))
    _apply_ui_scale()
    _apply_runtime_output_settings()
    if persist: SettingsStore.save_settings(settings)
    if old_theme!=theme_name: theme_changed.emit(theme_name)
    if old_quality!=quality: quality_changed.emit(quality)
    if old_motion!=reduce_motion: motion_changed.emit(reduce_motion)
    if old_scale!=ui_scale: scale_changed.emit(ui_scale)
func transition_duration() -> float:
    return 0.0 if reduce_motion else 0.25
