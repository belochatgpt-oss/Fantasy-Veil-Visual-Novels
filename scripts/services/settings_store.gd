extends RefCounted

const SETTINGS_PATH := "user://settings.json"
const DEFAULTS := {
	"quality": "Balanced",
	"reduce_motion": false,
	"autosave": true,
	"ui_scale": "Comfortable"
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
	return settings

static func save_settings(settings: Dictionary) -> bool:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(settings, "\t"))
	file.close()
	return true
