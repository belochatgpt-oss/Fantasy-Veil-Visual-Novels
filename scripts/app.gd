extends Control

const Design = preload("res://scripts/ui/design_system.gd")
const Catalog = preload("res://scripts/data/story_catalog.gd")
const ProjectStore = preload("res://scripts/services/project_store.gd")
const SettingsStore = preload("res://scripts/services/settings_store.gd")
const Backdrop = preload("res://scripts/components/ambient_backdrop.gd")
const PortalArt = preload("res://scripts/components/portal_art.gd")

var _backdrop: Control
var _sidebar_panel: PanelContainer
var _brand_wordmark: Label
var _nav_buttons: Dictionary = {}
var _nav_group_labels: Array[Label] = []
var _page_title: Label
var _status_label: Label
var _page_content: VBoxContainer
var _content_scroll: ScrollContainer

var _current_page := "home"
var _active_library := "official"
var _active_story: Dictionary = {}
var _reader_chapter_index := 0
var _active_project: Dictionary = {}
var _active_chapter_index := 0
var _active_scene_index := 0
var _selected_tool := "Stage"
var _settings: Dictionary = {}

var _story_search: LineEdit
var _story_list: VBoxContainer
var _new_project_name: LineEdit
var _new_project_chapters: SpinBox
var _new_project_background: OptionButton
var _dialogue_speaker: LineEdit
var _dialogue_text: TextEdit
var _dialogue_preview_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings = SettingsStore.load_settings()
	_build_shell()
	_apply_settings()
	_show_page("home")
	_responsive_adjust()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_responsive_adjust()


func _build_shell() -> void:
	_backdrop = Backdrop.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_backdrop)
	move_child(_backdrop, 0)

	var frame := MarginContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_constant_override("margin_left", 22)
	frame.add_theme_constant_override("margin_top", 18)
	frame.add_theme_constant_override("margin_right", 22)
	frame.add_theme_constant_override("margin_bottom", 18)
	add_child(frame)

	var shell := HBoxContainer.new()
	shell.add_theme_constant_override("separation", 18)
	frame.add_child(shell)

	_sidebar_panel = Design.panel(Color("#101a29"), Color("#26364c"), 12)
	_sidebar_panel.custom_minimum_size = Vector2(220, 0)
	shell.add_child(_sidebar_panel)
	var side_margin := Design.add_margins(_sidebar_panel, 12)
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	side_margin.add_child(side)

	var brand_row := HBoxContainer.new()
	brand_row.add_theme_constant_override("separation", 10)
	side.add_child(brand_row)
	var brand_mark := PanelContainer.new()
	brand_mark.custom_minimum_size = Vector2(40, 40)
	brand_mark.add_theme_stylebox_override("panel", Design.style_box(Color("#2a3445"), Color("#806e4e"), 9, 0))
	brand_row.add_child(brand_mark)
	var mark_label := Design.label("FV", 14, Design.GOLD, true)
	mark_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	brand_mark.add_child(mark_label)
	_brand_wordmark = Design.label("FANTASY VEIL\nSTORY STUDIO", 11, Design.TEXT, true)
	brand_row.add_child(_brand_wordmark)

	_nav_group_labels.append(Design.label("WORKSPACE", 10, Design.MUTED, true))
	side.add_child(_nav_group_labels[0])
	_add_nav(side, "Home", "⌂", "home")
	_add_nav(side, "Create", "✧", "create")
	_nav_group_labels.append(Design.label("LIBRARIES", 10, Design.MUTED, true))
	side.add_child(_nav_group_labels[1])
	_add_nav(side, "Read stories", "▤", "library")
	_add_nav(side, "Publish", "⇧", "publish")
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(spacer)
	_nav_group_labels.append(Design.label("PREFERENCES", 10, Design.MUTED, true))
	side.add_child(_nav_group_labels[2])
	_add_nav(side, "Settings", "⚙", "settings")
	var footer := Design.label("LOCAL CREATIVE WORKSPACE\nVersion 0.1 • Foundation", 10, Design.MUTED)
	side.add_child(footer)

	var main_column := VBoxContainer.new()
	main_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_column.add_theme_constant_override("separation", 12)
	shell.add_child(main_column)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 54
	header.add_theme_constant_override("separation", 12)
	main_column.add_child(header)
	_page_title = Design.label("Welcome to the studio", 22, Design.TEXT, true)
	header.add_child(_page_title)
	Design.add_spacer(header)
	_status_label = Design.label("●  SAVED LOCALLY", 10, Design.MINT, true)
	header.add_child(_status_label)
	var version := Design.label("  v0.1", 11, Design.MUTED)
	header.add_child(version)

	var separator := ColorRect.new()
	separator.color = Color("#27364a")
	separator.custom_minimum_size.y = 1
	main_column.add_child(separator)

	_content_scroll = ScrollContainer.new()
	_content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_column.add_child(_content_scroll)

	_page_content = VBoxContainer.new()
	_page_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_content.add_theme_constant_override("separation", 18)
	_content_scroll.add_child(_page_content)


func _add_nav(parent: VBoxContainer, title: String, glyph: String, page: String) -> void:
	var button := Design.button(glyph + "   " + title, "nav", func() -> void: _show_page(page))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.tooltip_text = title
	parent.add_child(button)
	_nav_buttons[page] = {"button": button, "title": title, "glyph": glyph}


func _responsive_adjust() -> void:
	if not is_node_ready() or _sidebar_panel == null:
		return
	var compact := size.x < 930.0
	_sidebar_panel.custom_minimum_size.x = 76.0 if compact else 220.0
	if _brand_wordmark != null:
		_brand_wordmark.visible = not compact
	for label in _nav_group_labels:
		label.visible = not compact
	for page in _nav_buttons.keys():
		var data: Dictionary = _nav_buttons[page]
		var button: Button = data["button"]
		button.text = str(data["glyph"]) if compact else str(data["glyph"]) + "   " + str(data["title"])
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER if compact else HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_stylebox_override("normal", Design.style_box(Color("#26364b"), Color("#53617a"), 8, 7) if page == _current_page else Design.style_box(Color("#111c2b"), Color("#111c2b"), 8, 7))
		if not compact:
			button.add_theme_stylebox_override("hover", Design.style_box(Color("#1a2a3f"), Color("#2b3b52"), 8, 12))
			button.add_theme_stylebox_override("pressed", Design.style_box(Color("#21334a"), Color("#2b3b52"), 8, 12))


func _show_page(page: String) -> void:
	_current_page = page
	for key in _nav_buttons.keys():
		var info: Dictionary = _nav_buttons[key]
		var button: Button = info["button"]
		var active: bool = str(key) == page
		button.add_theme_stylebox_override("normal", Design.style_box(Color("#26364b"), Color("#53617a"), 8, 10) if active else Design.style_box(Color("#111c2b"), Color("#111c2b"), 8, 10))
		button.add_theme_color_override("font_color", Design.GOLD if active else Design.MUTED)

	for child in _page_content.get_children():
		_page_content.remove_child(child)
		child.queue_free()
	_page_content.add_theme_constant_override("separation", 18)
	_content_scroll.scroll_vertical = 0

	match page:
		"home":
			_page_title.text = "Welcome to the studio"
			_build_home()
		"library":
			_page_title.text = "Story library"
			_build_library()
		"reader":
			_page_title.text = "Reading room"
			_build_reader()
		"create":
			_page_title.text = "Create a story"
			_build_create()
		"editor":
			_page_title.text = "Story editor"
			_build_editor()
		"publish":
			_page_title.text = "Publishing hall"
			_build_publish()
		"settings":
			_page_title.text = "Studio settings"
			_build_settings()
		_:
			_page_title.text = "Welcome to the studio"
			_build_home()

	if not bool(_settings.get("reduce_motion", false)):
		_page_content.modulate.a = 0.0
		var tween := create_tween()
		tween.tween_property(_page_content, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_page_content.modulate.a = 1.0
	_responsive_adjust()


func _panel(parent: Control, heading: String = "", subheading: String = "", padding: int = 18, min_width: float = 0.0) -> VBoxContainer:
	var card := Design.panel()
	card.custom_minimum_size.x = min_width
	parent.add_child(card)
	var margin := Design.add_margins(card, padding)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)
	if not heading.is_empty():
		box.add_child(Design.label(heading, 11, Design.GOLD, true))
	if not subheading.is_empty():
		box.add_child(Design.label(subheading, 12, Design.MUTED))
	return box


func _section_title(parent: Control, title: String, subtitle: String = "") -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 4)
	parent.add_child(group)
	group.add_child(Design.label(title, 19, Design.TEXT, true))
	if not subtitle.is_empty():
		group.add_child(Design.label(subtitle, 12, Design.MUTED))


func _action_button(parent: Control, text: String, action: Callable, kind: String = "secondary") -> Button:
	var button := Design.button(text, kind, action)
	parent.add_child(button)
	return button


func _build_home() -> void:
	var eyebrow := Design.label("A PLACE FOR WORLDS, CHARACTERS, AND THE STORIES BETWEEN THEM", 10, Design.GOLD, true)
	_page_content.add_child(eyebrow)

	var hero := Design.panel(Color("#17263b"), Color("#3a4b62"), 14)
	hero.custom_minimum_size.y = 250
	_page_content.add_child(hero)
	var hero_margin := Design.add_margins(hero, 24)
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 16)
	hero_margin.add_child(hero_row)
	var hero_copy := VBoxContainer.new()
	hero_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_copy.add_theme_constant_override("separation", 12)
	hero_row.add_child(hero_copy)
	hero_copy.add_child(Design.label("YOUR CREATIVE REALM", 10, Design.MINT, true))
	var title := Design.label("Give your worlds\nsomewhere to live.", 30, Design.TEXT, true)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_copy.add_child(title)
	var description := Design.label("Read stories from Fantasy Veil, shape your own visual novels, and prepare them for a wider audience.", 13, Design.MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_copy.add_child(description)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	hero_copy.add_child(actions)
	_action_button(actions, "✧  Start a story", func() -> void: _show_page("create"), "primary")
	_action_button(actions, "Explore the library", func() -> void: _show_page("library"), "secondary")
	var art := PortalArt.new()
	art.custom_minimum_size = Vector2(260, 205)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_row.add_child(art)

	var projects := ProjectStore.load_projects()
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 10)
	_page_content.add_child(stats)
	_add_stat(stats, str(projects.size()), "LOCAL PROJECTS", Design.GOLD)
	_add_stat(stats, "2", "STORY SHELVES", Design.BLUE)
	_add_stat(stats, "∞", "ROOM TO CREATE", Design.MINT)

	_section_title(_page_content, "Choose your next direction", "Three connected experiences, built to grow together.")
	var feature_row := HBoxContainer.new()
	feature_row.add_theme_constant_override("separation", 10)
	_page_content.add_child(feature_row)
	_add_feature(feature_row, "01  READ", "Enter a story", "Browse the official Fantasy Veil shelf or explore independent community-story previews.", "Open library", func() -> void: _show_page("library"), Design.BLUE)
	_add_feature(feature_row, "02  CREATE", "Build a visual novel", "Start with a project setup, then arrange scenes, dialogue, characters, backgrounds, and effects.", "Open creator", func() -> void: _show_page("create"), Design.GOLD)
	_add_feature(feature_row, "03  PUBLISH", "Share your worlds", "Prepare a story for discovery. Online accounts and publishing services are planned as a separate phase.", "Publishing hub", func() -> void: _show_page("publish"), Design.MINT)

	_section_title(_page_content, "Pick up where you left off", "Your drafts are stored on this device.")
	if projects.is_empty():
		var empty := _panel(_page_content, "NO DRAFTS YET", "Your first project will appear here automatically.")
		_action_button(empty, "Create your first project", func() -> void: _show_page("create"), "primary")
	else:
		for project in projects.slice(0, 3):
			var project_row := HBoxContainer.new()
			project_row.add_theme_constant_override("separation", 12)
			_page_content.add_child(project_row)
			var project_card := _panel(project_row, str(project.get("name", "Untitled project")), "Last saved: " + str(project.get("updated_at", "Just now")))
			_action_button(project_card, "Continue editing", func() -> void: _open_project(project), "secondary")


func _add_stat(parent: Control, value: String, caption: String, accent: Color) -> void:
	var box := _panel(parent, caption, "", 16)
	box.add_child(Design.label(value, 25, accent, true))


func _add_feature(parent: Control, eyebrow: String, title: String, description: String, action_text: String, action: Callable, accent: Color) -> void:
	var box := _panel(parent, eyebrow, "", 16)
	box.add_child(Design.label(title, 16, Design.TEXT, true))
	var body := Design.label(description, 12, Design.MUTED)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)
	var button := Design.button(action_text + "  →", "quiet", action)
	button.add_theme_color_override("font_color", accent)
	box.add_child(button)


func _build_library() -> void:
	_section_title(_page_content, "A shelf for every kind of story", "The two libraries are intentionally separate: Fantasy Veil canon and independent community creations.")
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	_page_content.add_child(tabs)
	_action_button(tabs, "Fantasy Veil stories", func() -> void:
		_active_library = "official"
		_show_page("library")
	, "primary" if _active_library == "official" else "secondary")
	_action_button(tabs, "Community stories", func() -> void:
		_active_library = "community"
		_show_page("library")
	, "primary" if _active_library == "community" else "secondary")

	var shelf_note := "Official Fantasy Veil shelf • main stories, side stories, short tales, and future collections." if _active_library == "official" else "Independent creator shelf • stories may have their own casts, settings, and universes."
	var note := Design.label(shelf_note, 12, Design.MUTED)
	_page_content.add_child(note)

	_story_search = LineEdit.new()
	_story_search.placeholder_text = "Search titles, genres, or creators…"
	_story_search.custom_minimum_size.y = 42
	Design.input_style(_story_search)
	_story_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_content.add_child(_story_search)
	_story_search.text_changed.connect(func(_value: String) -> void: _refresh_story_list())
	_story_list = VBoxContainer.new()
	_story_list.add_theme_constant_override("separation", 10)
	_page_content.add_child(_story_list)
	_refresh_story_list()


func _refresh_story_list() -> void:
	if _story_list == null:
		return
	for child in _story_list.get_children():
		_story_list.remove_child(child)
		child.queue_free()
	var query := _story_search.text.strip_edges().to_lower() if _story_search != null else ""
	var found := 0
	var entries := Catalog.stories(_active_library)
	for index in range(entries.size()):
		var story: Dictionary = entries[index]
		var search_blob := (str(story.get("title", "")) + " " + str(story.get("genre", "")) + " " + str(story.get("author", ""))).to_lower()
		if not query.is_empty() and not search_blob.contains(query):
			continue
		found += 1
		_add_story_row(story, index)
	if found == 0:
		var empty := _panel(_story_list, "NO MATCHES", "Try another title, genre, or creator name.")
		empty.add_child(Design.label("Your search did not match a story on this shelf.", 12, Design.MUTED))


func _add_story_row(story: Dictionary, index: int) -> void:
	var row_panel := Design.panel(Color("#142135"), Color("#2b3b52"), 10)
	_story_list.add_child(row_panel)
	var margin := Design.add_margins(row_panel, 14)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	margin.add_child(row)

	var accent := Color(str(story.get("accent", "#b89a69")))
	var cover := PanelContainer.new()
	cover.custom_minimum_size = Vector2(72, 88)
	cover.add_theme_stylebox_override("panel", Design.style_box(Color(accent.r * 0.34, accent.g * 0.34, accent.b * 0.34), accent, 7, 0))
	row.add_child(cover)
	var cover_label := Design.label("FV\n✧", 17, accent, true)
	cover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cover_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cover.add_child(cover_label)

	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 4)
	row.add_child(copy)
	copy.add_child(Design.label(str(story.get("category", "STORY")), 9, accent, true))
	copy.add_child(Design.label(str(story.get("title", "Untitled")), 16, Design.TEXT, true))
	var synopsis := Design.label(str(story.get("synopsis", "")), 12, Design.MUTED)
	synopsis.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(synopsis)
	copy.add_child(Design.label("%s   •   %s chapters   •   by %s" % [str(story.get("genre", "Fantasy")), str(story.get("chapters", 1)), str(story.get("author", "Unknown"))], 10, Design.MUTED))
	var action := Design.button("Open story  →", "secondary", func() -> void: _open_story(story))
	action.custom_minimum_size.x = 118
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(action)


func _open_story(story: Dictionary) -> void:
	_active_story = story.duplicate(true)
	_reader_chapter_index = 0
	_show_page("reader")


func _build_reader() -> void:
	if _active_story.is_empty():
		_show_page("library")
		return
	var accent := Color(str(_active_story.get("accent", "#b89a69")))
	var hero := Design.panel(Color("#17263b"), Color("#3a4b62"), 12)
	_page_content.add_child(hero)
	var hero_box := Design.add_margins(hero, 24)
	var book_art := PortalArt.new()
	book_art.custom_minimum_size = Vector2(190, 150)
	hero_box.add_child(book_art)
	hero_box.add_child(Design.label(str(_active_story.get("category", "STORY")), 10, accent, true))
	hero_box.add_child(Design.label(str(_active_story.get("title", "Untitled")), 27, Design.TEXT, true))
	var synopsis := Design.label(str(_active_story.get("synopsis", "")), 13, Design.MUTED)
	synopsis.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero_box.add_child(synopsis)
	hero_box.add_child(Design.label("%s  •  %s chapters  •  %s" % [str(_active_story.get("genre", "Fantasy")), str(_active_story.get("chapters", 1)), str(_active_story.get("author", "Unknown"))], 11, Design.MUTED))
	_action_button(hero_box, "← Back to library", func() -> void: _show_page("library"), "quiet")

	var chapters := int(_active_story.get("chapters", 1))
	var chapter_panel := _panel(_page_content, "READING PROGRESS", "Chapter navigation preview")
	var chapter_row := HBoxContainer.new()
	chapter_row.add_theme_constant_override("separation", 8)
	chapter_panel.add_child(chapter_row)
	_action_button(chapter_row, "← Previous", func() -> void:
		_reader_chapter_index = maxi(0, _reader_chapter_index - 1)
		_show_page("reader")
	, "secondary")
	chapter_row.add_child(Design.label("CHAPTER %02d / %02d" % [_reader_chapter_index + 1, chapters], 12, Design.GOLD, true))
	_action_button(chapter_row, "Next →", func() -> void:
		_reader_chapter_index = mini(chapters - 1, _reader_chapter_index + 1)
		_show_page("reader")
	, "secondary")

	var reading := _panel(_page_content, "READING PREVIEW", "Sample text is illustrative placeholder content until a full story is added.")
	var excerpt := Design.label(str(_active_story.get("preview", "A new story begins here.")), 16, Design.TEXT)
	excerpt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reading.add_child(excerpt)
	reading.add_child(Design.label("The full reader will grow to support chapter navigation, saved progress, typography controls, accessibility options, and scene-aware presentation.", 11, Design.MUTED))


func _build_create() -> void:
	_section_title(_page_content, "Start with a world, not a blank wall", "Set the shape of your project first. You can change these choices later.")
	var form := _panel(_page_content, "NEW VISUAL NOVEL", "A local draft is created on this device; nothing is uploaded or published.")
	form.add_child(Design.label("Project name", 12, Design.TEXT, true))
	_new_project_name = LineEdit.new()
	_new_project_name.placeholder_text = "e.g. The Glassbound Crown"
	_new_project_name.text = "Untitled Story"
	_new_project_name.custom_minimum_size.y = 42
	Design.input_style(_new_project_name)
	form.add_child(_new_project_name)

	form.add_child(Design.label("Opening background", 12, Design.TEXT, true))
	_new_project_background = OptionButton.new()
	_new_project_background.custom_minimum_size.y = 40
	for background in ["Moonlit Archive", "Sunlit Courtyard", "Royal Library", "Quiet Harbor", "Unfilled Stage"]:
		_new_project_background.add_item(background)
		_new_project_background.add_theme_font_size_override("font_size", 13)
	form.add_child(_new_project_background)

	form.add_child(Design.label("Starting chapter count", 12, Design.TEXT, true))
	_new_project_chapters = SpinBox.new()
	_new_project_chapters.min_value = 1
	_new_project_chapters.max_value = 30
	_new_project_chapters.step = 1
	_new_project_chapters.value = 1
	_new_project_chapters.custom_minimum_size.y = 40
	form.add_child(_new_project_chapters)

	var template_note := _panel(_page_content, "PROJECT FOUNDATION", "The first milestone creates the project structure, chapter outline, and opening scene.")
	template_note.add_child(Design.label("Prepared for future additions: character library and expressions, poses, backgrounds and maps, dialogue layout, visual effects, audio, scene timeline, variables and branching, transitions, asset management, preview, and export.", 12, Design.MUTED))
	_action_button(template_note, "Create project and open editor  →", _create_project, "primary")


func _create_project() -> void:
	var project_name := _new_project_name.text.strip_edges()
	if project_name.is_empty():
		project_name = "Untitled Story"
	var background := _new_project_background.get_item_text(_new_project_background.selected)
	var chapter_count := int(_new_project_chapters.value)
	var chapters: Array[Dictionary] = []
	for index in range(chapter_count):
		chapters.append({
			"id": "chapter_%02d" % (index + 1),
			"name": "Chapter %02d" % (index + 1),
			"scenes": [{
				"id": "scene_01",
				"name": "Scene 01",
				"background": background if index == 0 else "Unfilled Stage",
				"dialogue": [],
				"characters": [],
				"effects": []
			}]
		})
	_active_project = {
		"id": "draft_" + str(Time.get_ticks_usec()),
		"name": project_name,
		"created_at": Time.get_datetime_string_from_system(true),
		"updated_at": Time.get_datetime_string_from_system(true),
		"version": 1,
		"summary": "",
		"chapters": chapters,
		"characters": [],
		"audio": [],
		"variables": [],
		"assets": []
	}
	_active_chapter_index = 0
	_active_scene_index = 0
	_selected_tool = "Stage"
	if ProjectStore.save_project(_active_project):
		_set_status("●  DRAFT SAVED")
	else:
		_set_status("●  LOCAL SAVE ISSUE")
	_show_page("editor")


func _open_project(project: Dictionary) -> void:
	_active_project = ProjectStore.load_project(str(project.get("id", "")))
	if _active_project.is_empty():
		_active_project = project.duplicate(true)
	_active_chapter_index = 0
	_active_scene_index = 0
	_selected_tool = "Stage"
	_show_page("editor")


func _build_editor() -> void:
	if _active_project.is_empty():
		_show_page("create")
		return
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	_page_content.add_child(toolbar)
	var project_title := Design.label(str(_active_project.get("name", "Untitled Story")), 18, Design.TEXT, true)
	toolbar.add_child(project_title)
	Design.add_spacer(toolbar)
	_action_button(toolbar, "Save draft", _save_active_project, "secondary")
	_action_button(toolbar, "Back to studio", func() -> void: _show_page("home"), "quiet")

	var tools_panel := _panel(_page_content, "CREATION TOOLS", "Choose a part of your scene to work on.", 12)
	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 6)
	tools_panel.add_child(tool_row)
	for tool_name in ["Stage", "Characters", "Backgrounds", "Dialogue", "Effects", "Audio", "Timeline", "Variables"]:
		var captured_tool: String = str(tool_name)
		_action_button(tool_row, tool_name, func() -> void:
			_selected_tool = captured_tool
			_show_page("editor")
		, "primary" if _selected_tool == tool_name else "secondary")

	var compact_workspace := size.x < 1120.0
	var workspace: BoxContainer
	if compact_workspace:
		workspace = VBoxContainer.new()
	else:
		workspace = HBoxContainer.new()
	workspace.add_theme_constant_override("separation", 10)
	_page_content.add_child(workspace)

	_build_outline_panel(workspace, compact_workspace)
	_build_stage_panel(workspace)
	_build_inspector_panel(workspace, compact_workspace)

	var dialogue_panel := _panel(_page_content, "DIALOGUE COMPOSER", "Create a line and see it saved into the active scene.")
	var last_line := _get_last_dialogue()
	_dialogue_preview_label = Design.label(last_line, 13, Design.MINT)
	_dialogue_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_panel.add_child(_dialogue_preview_label)

	_dialogue_speaker = LineEdit.new()
	_dialogue_speaker.placeholder_text = "Character / speaker name"
	_dialogue_speaker.text = "Narrator"
	_dialogue_speaker.custom_minimum_size.y = 40
	Design.input_style(_dialogue_speaker)
	dialogue_panel.add_child(_dialogue_speaker)

	_dialogue_text = TextEdit.new()
	_dialogue_text.placeholder_text = "Write the next line of dialogue…"
	_dialogue_text.custom_minimum_size.y = 88
	_dialogue_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	Design.input_style(_dialogue_text)
	dialogue_panel.add_child(_dialogue_text)
	_action_button(dialogue_panel, "Add dialogue line  +", _append_dialogue, "primary")


func _build_outline_panel(parent: BoxContainer, compact_workspace: bool) -> void:
	var box := _panel(parent, "STORY OUTLINE", "Chapters and scenes", 14, 180.0 if not compact_workspace else 0.0)
	var chapters: Array = _active_project.get("chapters", [])
	for index in range(chapters.size()):
		var chapter: Dictionary = chapters[index]
		var captured_index := index
		_action_button(box, ("▸  " if index == _active_chapter_index else "   ") + str(chapter.get("name", "Chapter")), func() -> void:
			_active_chapter_index = captured_index
			_active_scene_index = 0
			_show_page("editor")
		, "nav_active" if index == _active_chapter_index else "quiet")
	_action_button(box, "+ Add chapter", _add_chapter, "secondary")
	_action_button(box, "+ Add scene", _add_scene, "quiet")


func _build_stage_panel(parent: BoxContainer) -> void:
	var box := _panel(parent, "SCENE STAGE", "A lightweight composition preview", 14)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scene := _current_scene()
	var background_name := str(scene.get("background", "Unfilled Stage"))
	var stage := Design.panel(Color("#101a29"), Color("#394a62"), 9)
	stage.custom_minimum_size.y = 210
	box.add_child(stage)
	var stage_margin := Design.add_margins(stage, 10)
	var stage_content := VBoxContainer.new()
	stage_margin.add_child(stage_content)
	var art := PortalArt.new()
	art.custom_minimum_size.y = 145
	stage_content.add_child(art)
	var stage_caption := Design.label(background_name.to_upper(), 10, Design.GOLD, true)
	stage_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_content.add_child(stage_caption)
	var dialogue_count := _current_dialogue().size()
	box.add_child(Design.label("%d dialogue lines  •  %d characters  •  %d effects" % [dialogue_count, _current_scene().get("characters", []).size(), _current_scene().get("effects", []).size()], 10, Design.MUTED))


func _build_inspector_panel(parent: BoxContainer, compact_workspace: bool) -> void:
	var box := _panel(parent, "INSPECTOR", _selected_tool.to_upper(), 14, 205.0 if not compact_workspace else 0.0)
	match _selected_tool:
		"Stage":
			box.add_child(Design.label("Choose the visual setting for this scene.", 11, Design.MUTED))
			for background in ["Moonlit Archive", "Sunlit Courtyard", "Royal Library", "Quiet Harbor", "Unfilled Stage"]:
				_action_button(box, background, func() -> void: _set_background(background), "secondary")
		"Characters":
			box.add_child(Design.label("Character slots, expressions, and poses are structured for expansion. Custom image upload and sprite atlases are a next-stage feature.", 11, Design.MUTED))
			_action_button(box, "Add character slot  +", _add_character, "primary")
			for character in _active_project.get("characters", []):
				box.add_child(Design.label("• " + str(character.get("name", "Character")), 11, Design.TEXT))
		"Backgrounds":
			box.add_child(Design.label("Scene backgrounds are stored as editable scene data. Map and layered-background tools will build on this.", 11, Design.MUTED))
			for background in ["Moonlit Archive", "Sunlit Courtyard", "Royal Library", "Quiet Harbor"]:
				_action_button(box, "Use " + background, func() -> void: _set_background(background), "secondary")
		"Dialogue":
			box.add_child(Design.label("The composer below stores speaker and line text in the active scene. Advanced text placement, styles, branches, and timing are planned.", 11, Design.MUTED))
		"Effects":
			box.add_child(Design.label("Effect presets are recorded per scene. Rendering will stay budget-aware.", 11, Design.MUTED))
			_action_button(box, "Add soft light effect  +", _add_effect, "primary")
		"Audio":
			box.add_child(Design.label("Music and sound cue structure is prepared. Audio import and track mixing are planned.", 11, Design.MUTED))
			_action_button(box, "Add audio cue  +", _add_audio_cue, "secondary")
		"Timeline":
			box.add_child(Design.label("Scene order and chapter grouping are the foundation for a future timeline.", 11, Design.MUTED))
			_action_button(box, "Add scene  +", _add_scene, "primary")
		"Variables":
			box.add_child(Design.label("Story variables will power choices, routes, and branching conditions.", 11, Design.MUTED))
			_action_button(box, "Add sample variable  +", _add_variable, "secondary")
	for note in ["Local draft", "No cloud upload", "Autosave setting available"]:
		box.add_child(Design.label("· " + note, 9, Design.MUTED))


func _current_scene() -> Dictionary:
	var chapters: Array = _active_project.get("chapters", [])
	if chapters.is_empty():
		return {}
	var chapter_index := clampi(_active_chapter_index, 0, chapters.size() - 1)
	var chapter: Dictionary = chapters[chapter_index]
	var scenes: Array = chapter.get("scenes", [])
	if scenes.is_empty():
		return {}
	return scenes[clampi(_active_scene_index, 0, scenes.size() - 1)]


func _current_dialogue() -> Array:
	return _current_scene().get("dialogue", [])


func _get_last_dialogue() -> String:
	var lines := _current_dialogue()
	if lines.is_empty():
		return "The active scene has no dialogue yet."
	var last: Dictionary = lines[lines.size() - 1]
	return str(last.get("speaker", "Narrator")) + ": " + str(last.get("text", ""))


func _write_current_scene_field(field: String, value: Variant) -> void:
	var chapters: Array = _active_project.get("chapters", [])
	if chapters.is_empty():
		return
	var chapter_index := clampi(_active_chapter_index, 0, chapters.size() - 1)
	var chapter: Dictionary = chapters[chapter_index]
	var scenes: Array = chapter.get("scenes", [])
	if scenes.is_empty():
		return
	var scene_index := clampi(_active_scene_index, 0, scenes.size() - 1)
	var scene: Dictionary = scenes[scene_index]
	scene[field] = value
	scenes[scene_index] = scene
	chapter["scenes"] = scenes
	chapters[chapter_index] = chapter
	_active_project["chapters"] = chapters


func _append_dialogue() -> void:
	var line_text := _dialogue_text.text.strip_edges() if _dialogue_text != null else ""
	if line_text.is_empty():
		_set_status("Write a line before adding it")
		return
	var lines := _current_dialogue()
	lines.append({
		"speaker": _dialogue_speaker.text.strip_edges() if not _dialogue_speaker.text.strip_edges().is_empty() else "Narrator",
		"text": line_text
	})
	_write_current_scene_field("dialogue", lines)
	_save_or_mark_dirty()
	_dialogue_text.text = ""
	_dialogue_preview_label.text = _get_last_dialogue()


func _set_background(background: String) -> void:
	_write_current_scene_field("background", background)
	_save_or_mark_dirty()
	_show_page("editor")


func _add_character() -> void:
	var characters: Array = _active_project.get("characters", [])
	var new_character := {"id": "character_%02d" % (characters.size() + 1), "name": "New Character %02d" % (characters.size() + 1), "expression": "Neutral", "pose": "Standing"}
	characters.append(new_character)
	_active_project["characters"] = characters
	var scene_characters: Array = _current_scene().get("characters", [])
	scene_characters.append(new_character)
	_write_current_scene_field("characters", scene_characters)
	_save_or_mark_dirty()
	_selected_tool = "Characters"
	_show_page("editor")


func _add_effect() -> void:
	var effects: Array = _current_scene().get("effects", [])
	effects.append({"name": "Soft light", "type": "lighting", "intensity": 0.35})
	_write_current_scene_field("effects", effects)
	_save_or_mark_dirty()
	_show_page("editor")


func _add_audio_cue() -> void:
	var cues: Array = _active_project.get("audio", [])
	cues.append({"name": "New audio cue", "type": "music", "asset": ""})
	_active_project["audio"] = cues
	_save_or_mark_dirty()
	_set_status("Audio cue saved to draft")


func _add_variable() -> void:
	var variables: Array = _active_project.get("variables", [])
	variables.append({"name": "story_flag_%02d" % (variables.size() + 1), "type": "boolean", "value": false})
	_active_project["variables"] = variables
	_save_or_mark_dirty()
	_set_status("Story variable saved")


func _add_chapter() -> void:
	var chapters: Array = _active_project.get("chapters", [])
	chapters.append({
		"id": "chapter_%02d" % (chapters.size() + 1),
		"name": "Chapter %02d" % (chapters.size() + 1),
		"scenes": [{"id": "scene_01", "name": "Scene 01", "background": "Unfilled Stage", "dialogue": [], "characters": [], "effects": []}]
	})
	_active_project["chapters"] = chapters
	_active_chapter_index = chapters.size() - 1
	_active_scene_index = 0
	_save_or_mark_dirty()
	_show_page("editor")


func _add_scene() -> void:
	var chapters: Array = _active_project.get("chapters", [])
	if chapters.is_empty():
		_add_chapter()
		return
	var index := clampi(_active_chapter_index, 0, chapters.size() - 1)
	var chapter: Dictionary = chapters[index]
	var scenes: Array = chapter.get("scenes", [])
	scenes.append({"id": "scene_%02d" % (scenes.size() + 1), "name": "Scene %02d" % (scenes.size() + 1), "background": "Unfilled Stage", "dialogue": [], "characters": [], "effects": []})
	chapter["scenes"] = scenes
	chapters[index] = chapter
	_active_project["chapters"] = chapters
	_active_scene_index = scenes.size() - 1
	_save_or_mark_dirty()
	_show_page("editor")


func _save_or_mark_dirty() -> void:
	if bool(_settings.get("autosave", true)):
		_save_active_project()
	else:
		_set_status("●  UNSAVED CHANGES")


func _save_active_project() -> void:
	if _active_project.is_empty():
		return
	if ProjectStore.save_project(_active_project):
		_set_status("●  DRAFT SAVED")
	else:
		_set_status("●  SAVE FAILED")


func _build_publish() -> void:
	_section_title(_page_content, "From private draft to shared story", "Publishing is designed as a real platform feature, not a pretend upload button.")
	var local := _panel(_page_content, "READY NOW • LOCAL", "Your projects can already be created, edited, and saved on this device.")
	local.add_child(Design.label("Drafts remain yours and are stored locally. You can continue developing the story before any publishing service exists.", 12, Design.MUTED))
	_action_button(local, "Open your projects", func() -> void: _show_page("home"), "secondary")

	var future := _panel(_page_content, "PLANNED • GLOBAL PUBLISHING", "A safe, free-tier-first service will be evaluated before implementation.")
	future.add_child(Design.label("A true global library needs accounts, remote database and file storage, moderation and reporting, creator permissions, content review, backups, and abuse prevention. Godot by itself does not provide those cloud services.", 12, Design.MUTED))
	future.add_child(Design.label("No paid hosting or subscription will become a requirement without being disclosed and agreed first. The first online prototype should use a free tier with clear storage, bandwidth, and usage limits.", 12, Design.MUTED))
	_action_button(future, "Review project options", func() -> void: _show_page("settings"), "quiet")


func _build_settings() -> void:
	_section_title(_page_content, "Make the studio fit your device", "Visual quality controls should protect performance without making the interface feel unfinished.")
	var graphics := _panel(_page_content, "RENDERING & EFFECTS", "The interface keeps its detail at every quality level.")
	graphics.add_child(Design.label("World-effect quality", 12, Design.TEXT, true))
	var quality := OptionButton.new()
	quality.custom_minimum_size.y = 40
	for value in ["Low", "Balanced", "High"]:
		quality.add_item(value)
	quality.select(["Low", "Balanced", "High"].find(str(_settings.get("quality", "Balanced"))))
	graphics.add_child(quality)
	quality.item_selected.connect(func(index: int) -> void:
		_settings["quality"] = quality.get_item_text(index)
		_save_settings()
	)
	graphics.add_child(Design.label("Low reduces ambient decoration; Balanced is the default; High enables the full lightweight backdrop detail. More expensive scene effects will receive their own controls as they are added.", 11, Design.MUTED))

	var accessibility := _panel(_page_content, "COMFORT & ACCESSIBILITY", "Keep motion and reading options under the user's control.")
	var reduce_motion := CheckButton.new()
	reduce_motion.text = "Reduce interface motion"
	reduce_motion.button_pressed = bool(_settings.get("reduce_motion", false))
	reduce_motion.add_theme_color_override("font_color", Design.TEXT)
	accessibility.add_child(reduce_motion)
	reduce_motion.toggled.connect(func(enabled: bool) -> void:
		_settings["reduce_motion"] = enabled
		_save_settings()
	)
	var autosave := CheckButton.new()
	autosave.text = "Autosave project changes"
	autosave.button_pressed = bool(_settings.get("autosave", true))
	autosave.add_theme_color_override("font_color", Design.TEXT)
	accessibility.add_child(autosave)
	autosave.toggled.connect(func(enabled: bool) -> void:
		_settings["autosave"] = enabled
		_save_settings()
	)
	accessibility.add_child(Design.label("Autosave is currently applied when you add or change editor content. More advanced interval and recovery controls can be added with the document-history system.", 11, Design.MUTED))

	var ui := _panel(_page_content, "INTERFACE", "Readable and detailed at every rendering quality.")
	ui.add_child(Design.label("UI scale: " + str(_settings.get("ui_scale", "Comfortable")), 12, Design.MUTED))
	ui.add_child(Design.label("Compact / Comfortable / Large scale choices are reserved in the settings model. Interface scaling will be applied when the responsive layout system is expanded.", 11, Design.MUTED))
	ui.add_child(Design.label("Settings are saved locally in user://settings.json.", 10, Design.MUTED))


func _save_settings() -> void:
	SettingsStore.save_settings(_settings)
	_apply_settings()
	_set_status("●  SETTINGS SAVED")


func _apply_settings() -> void:
	if _backdrop != null:
		_backdrop.motion_enabled = not bool(_settings.get("reduce_motion", false))
		_backdrop.quality_level = str(_settings.get("quality", "Balanced"))
		_backdrop.queue_redraw()


func _set_status(message: String) -> void:
	if _status_label != null:
		_status_label.text = message


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.ctrl_pressed and event.keycode == KEY_S and not _active_project.is_empty():
			_save_active_project()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE and _current_page == "editor":
			_show_page("home")
			get_viewport().set_input_as_handled()
