extends Node
const ProjectStore=preload("res://scripts/services/project_store.gd")
const Catalog=preload("res://scripts/data/story_catalog.gd")
const ReaderStore=preload("res://scripts/services/reader_store.gd")
var project_index: Array[Dictionary]=[]
var official_story_index: Array[Dictionary]=[]
var community_story_index: Array[Dictionary]=[]
func _ready() -> void: refresh_indexes()
func refresh_indexes() -> void:
    project_index=ProjectStore.load_projects()
    official_story_index=Catalog.stories("official")
    community_story_index=Catalog.stories("community")
func last_continue() -> Dictionary:
    return ReaderStore.get_continue()
