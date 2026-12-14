extends RefCounted

const SETTINGS_PATH := "user://settings.json"
const CURRENT_SCHEMA_VERSION := 2
const DEFAULTS := {
    "schema_version": CURRENT_SCHEMA_VERSION,
    "theme": "Light",
    "quality": "Balanced",
    "reduce_motion": false,
    "autosave": true,
    "ui_scale": "Comfortable",
    "reader_text_size": 18,
    "text_speed": 35,
    "auto_advance_delay": 3.0,
    "audio_master": 100.0,
    "audio_music": 80.0,
    "audio_sfx": 90.0,
    "fullscreen": false
}

static func load_settings() -> Dictionary:
    var settings: Dictionary = DEFAULTS.duplicate(true)
    if not FileAccess.file_exists(SETTINGS_PATH):
        return settings
    var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
    if file == null:
        return settings
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if parsed is Dictionary:
        for key in parsed.keys():
            settings[key] = parsed[key]
        settings = _migrate(settings)
    return settings

static func _migrate(settings: Dictionary) -> Dictionary:
    var version := int(settings.get("schema_version", 1))
    for key in DEFAULTS.keys():
        if not settings.has(key):
            settings[key] = DEFAULTS[key]
    if version < 2:
        settings["theme"] = str(settings.get("theme", "Light"))
        settings["reader_text_size"] = int(settings.get("reader_text_size", 18))
        settings["text_speed"] = float(settings.get("text_speed", 35))
        settings["auto_advance_delay"] = float(settings.get("auto_advance_delay", 3.0))
        settings["audio_master"] = float(settings.get("audio_master", 100.0))
        settings["audio_music"] = float(settings.get("audio_music", 80.0))
        settings["audio_sfx"] = float(settings.get("audio_sfx", 90.0))
        settings["fullscreen"] = bool(settings.get("fullscreen", false))
    settings["schema_version"] = CURRENT_SCHEMA_VERSION
    return settings

static func save_settings(settings: Dictionary) -> bool:
    var data := settings.duplicate(true)
    data["schema_version"] = CURRENT_SCHEMA_VERSION
    var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(data, "\t"))
    file.close()
    return true
