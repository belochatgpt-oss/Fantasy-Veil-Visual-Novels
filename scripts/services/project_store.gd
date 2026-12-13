extends RefCounted

const PROJECT_DIR := "user://projects"

static func _ensure_project_dir() -> bool:
	var root := DirAccess.open("user://")
	if root == null:
		return false
	if not root.dir_exists("projects"):
		if root.make_dir("projects") != OK:
			return false
	return true

static func save_project(project: Dictionary) -> bool:
	if not _ensure_project_dir():
		return false
	if not project.has("id") or str(project.get("id", "")).is_empty():
		project["id"] = "draft_" + str(Time.get_ticks_usec())
	project["updated_at"] = Time.get_datetime_string_from_system(true)
	var safe_id := str(project["id"]).replace("/", "_").replace("\\", "_")
	var file := FileAccess.open(PROJECT_DIR + "/" + safe_id + ".json", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(project, "\t"))
	file.close()
	return true

static func load_project(project_id: String) -> Dictionary:
	var safe_id := project_id.replace("/", "_").replace("\\", "_")
	var path := PROJECT_DIR + "/" + safe_id + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {}

static func load_projects() -> Array[Dictionary]:
	var projects: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(PROJECT_DIR)):
		return projects
	var directory := DirAccess.open(PROJECT_DIR)
	if directory == null:
		return projects
	directory.list_dir_begin()
	var filename := directory.get_next()
	while not filename.is_empty():
		if not directory.current_is_dir() and filename.ends_with(".json"):
			var file := FileAccess.open(PROJECT_DIR + "/" + filename, FileAccess.READ)
			if file != null:
				var parsed = JSON.parse_string(file.get_as_text())
				file.close()
				if parsed is Dictionary:
					projects.append(parsed)
		filename = directory.get_next()
	directory.list_dir_end()
	projects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("updated_at", "")) > str(b.get("updated_at", ""))
	)
	return projects
