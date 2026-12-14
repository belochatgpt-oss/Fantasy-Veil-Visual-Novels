extends RefCounted
const SAVE_DIR:="user://reader_saves"
const CONTINUE_PATH:="user://reader_continue.json"
static func _ensure_dir() -> bool:
    var absolute:=ProjectSettings.globalize_path(SAVE_DIR)
    if not DirAccess.dir_exists_absolute(absolute):
        return DirAccess.make_dir_recursive_absolute(absolute)==OK
    return true
static func _safe_id(value: String) -> String:
    return value.strip_edges().replace("/","_").replace("\\","_") if not value.strip_edges().is_empty() else "unknown_story"
static func _read(path: String) -> Dictionary:
    if not FileAccess.file_exists(path): return {}
    var file:=FileAccess.open(path,FileAccess.READ)
    if file==null: return {}
    var parsed=JSON.parse_string(file.get_as_text())
    file.close()
    return parsed if parsed is Dictionary else {}
static func _write(path: String,data: Dictionary) -> bool:
    var file:=FileAccess.open(path,FileAccess.WRITE)
    if file==null: return false
    file.store_string(JSON.stringify(data,"\t"))
    file.close()
    return true
static func save_slot(story_id: String,slot: int,payload: Dictionary) -> bool:
    if slot<1 or slot>6 or not _ensure_dir(): return false
    var safe:=_safe_id(story_id)
    var record:=_read(SAVE_DIR+"/"+safe+".json")
    var slots: Dictionary=record.get("slots",{})
    var entry:=payload.duplicate(true)
    entry["story_id"]=safe
    entry["slot"]=slot
    entry["saved_at"]=Time.get_datetime_string_from_system(true)
    slots[str(slot)]=entry
    record["schema_version"]=1
    record["story_id"]=safe
    record["slots"]=slots
    return _write(SAVE_DIR+"/"+safe+".json",record)
static func load_slot(story_id: String,slot: int) -> Dictionary:
    if slot<1 or slot>6: return {}
    var record:=_read(SAVE_DIR+"/"+_safe_id(story_id)+".json")
    var value=record.get("slots",{}).get(str(slot),{})
    return value.duplicate(true) if value is Dictionary else {}
static func list_slots(story_id: String) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    var record:=_read(SAVE_DIR+"/"+_safe_id(story_id)+".json")
    var slots: Dictionary=record.get("slots",{})
    for i in range(1,7):
        var item=slots.get(str(i),{})
        result.append(item.duplicate(true) if item is Dictionary and not item.is_empty() else {"slot":i,"empty":true})
    return result
static func set_continue(story_id: String,payload: Dictionary) -> bool:
    var entry:=payload.duplicate(true)
    entry["story_id"]=_safe_id(story_id)
    entry["updated_at"]=Time.get_datetime_string_from_system(true)
    entry["schema_version"]=1
    return _write(CONTINUE_PATH,entry)
static func get_continue() -> Dictionary:
    return _read(CONTINUE_PATH)
static func append_history(story_id: String,line: Dictionary) -> bool:
    if not _ensure_dir(): return false
    var safe:=_safe_id(story_id)
    var path:=SAVE_DIR+"/"+safe+".json"
    var record:=_read(path)
    var history: Array=record.get("history",[])
    history.append({"speaker":str(line.get("speaker","")),"text":str(line.get("text","")),"at":Time.get_datetime_string_from_system(true)})
    if history.size()>2000: history=history.slice(history.size()-2000)
    record["schema_version"]=1
    record["story_id"]=safe
    record["history"]=history
    return _write(path,record)
static func get_history(story_id: String) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for item in _read(SAVE_DIR+"/"+_safe_id(story_id)+".json").get("history",[]):
        if item is Dictionary: result.append(item.duplicate(true))
    return result
static func clear_all() -> bool:
    var absolute:=ProjectSettings.globalize_path(SAVE_DIR)
    var dir:=DirAccess.open(SAVE_DIR)
    if dir!=null:
        dir.list_dir_begin()
        var name:=dir.get_next()
        while not name.is_empty():
            if not dir.current_is_dir() and name.ends_with(".json"): dir.remove(name)
            name=dir.get_next()
        dir.list_dir_end()
    if FileAccess.file_exists(CONTINUE_PATH): DirAccess.remove_absolute(ProjectSettings.globalize_path(CONTINUE_PATH))
    return true
