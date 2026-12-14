extends "res://scripts/screens/screen_base.gd"

const SettingsStore = preload("res://scripts/services/settings_store.gd")
const ReaderStore = preload("res://scripts/services/reader_store.gd")
const ResponsiveLayout = preload("res://scripts/ui/responsive_layout.gd")
const Tokens = preload("res://scripts/ui/design_tokens.gd")

var _settings: Dictionary = {}
var _active_category := "Appearance"
var _content: VBoxContainer
var _toast_layer: Control
var _dialog: Control
var _pending_toast_message := ""

func _ready() -> void:
    _settings = SettingsStore.load_settings()
    ThemeManager.theme_changed.connect(_on_theme_changed)
    _build()

func _on_theme_changed(_theme_name: String) -> void:
    call_deferred("_rebuild_for_theme")

func _rebuild_for_theme() -> void:
    if not is_inside_tree():
        return
    var pending_toast := _pending_toast_message
    for child in get_children():
        remove_child(child)
        child.queue_free()
    _content = null
    _toast_layer = null
    _dialog = null
    _build()
    if not ThemeManager.reduce_motion:
        var tint := ColorRect.new()
        tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        tint.color = ThemeManager.color("dashboard_bg")
        tint.modulate.a = 0.28
        tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(tint)
        var tween := create_tween()
        tween.tween_property(tint,"modulate:a",0.0,ThemeManager.transition_duration()).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
        tween.tween_callback(tint.queue_free)
    if not pending_toast.is_empty():
        _pending_toast_message = ""
        call_deferred("_show_toast", pending_toast)

func _build() -> void:
    var backdrop := ColorRect.new()
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    backdrop.color = ThemeManager.color("dashboard_bg")
    add_child(backdrop)
    var root := HBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation",int(Tokens.LAYOUT["settings_gap"]))
    add_child(root)
    ResponsiveLayout.apply_safe_area(root,float(Tokens.LAYOUT["safe_margin"]))
    var rail := PanelContainer.new()
    rail.custom_minimum_size.x=float(Tokens.LAYOUT["settings_rail_width"])
    rail.add_theme_stylebox_override("panel",_panel_style(ThemeManager.color("dashboard_panel"),0.96))
    root.add_child(rail)
    var rail_box := VBoxContainer.new()
    rail_box.add_theme_constant_override("separation",10)
    rail.add_child(rail_box)
    var back := _icon_button("back_arrow","Back to Game Menu")
    back.pressed.connect(func() -> void: navigate("game_menu",{},"slide"))
    rail_box.add_child(back)
    for category in ["Appearance","Reading","Audio","Display","Data"]:
        var button := Button.new()
        button.tooltip_text = category
        button.custom_minimum_size = Vector2(48,48)
        button.focus_mode = Control.FOCUS_ALL
        button.pressed.connect(func() -> void: _select_category(category))
        button.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
        button.add_theme_stylebox_override("normal",_panel_style(ThemeManager.color("dashboard_panel_raised") if _active_category==category else ThemeManager.color("dashboard_panel"),0.8))
        button.add_theme_stylebox_override("hover",_panel_style(ThemeManager.color("dashboard_panel_hover"),0.9))
        var icon := TextureRect.new()
        icon.texture = load(_category_icon(category)) as Texture2D
        icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        icon.offset_left = 12
        icon.offset_top = 12
        icon.offset_right = -12
        icon.offset_bottom = -12
        icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
        icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
        button.add_child(icon)
        rail_box.add_child(button)
    var main := VBoxContainer.new()
    main.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    main.size_flags_vertical=Control.SIZE_EXPAND_FILL
    main.add_theme_constant_override("separation",14)
    root.add_child(main)
    var heading := HBoxContainer.new()
    main.add_child(heading)
    var title := Label.new()
    title.text="SETTINGS"
    title.add_theme_font_override("font",ThemeManager.font("title"))
    title.add_theme_font_size_override("font_size",23)
    title.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    heading.add_child(title)
    var saved := Label.new()
    saved.text="● SAVED LOCALLY"
    saved.add_theme_font_override("font",ThemeManager.font("body"))
    saved.add_theme_font_size_override("font_size",11)
    saved.add_theme_color_override("font_color",ThemeManager.color("success"))
    saved.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    saved.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    heading.add_child(saved)
    var body_row := HBoxContainer.new()
    body_row.size_flags_vertical=Control.SIZE_EXPAND_FILL
    body_row.add_theme_constant_override("separation",14)
    main.add_child(body_row)
    var category_panel := PanelContainer.new()
    category_panel.custom_minimum_size.x=float(Tokens.LAYOUT["settings_category_width"])
    category_panel.add_theme_stylebox_override("panel",_panel_style(ThemeManager.color("dashboard_panel"),0.9))
    body_row.add_child(category_panel)
    var category_box := VBoxContainer.new()
    category_box.add_theme_constant_override("separation",5)
    category_panel.add_child(category_box)
    for category in ["Appearance","Reading","Audio","Display","Data"]:
        var button := Button.new()
        button.text=category
        button.alignment=HORIZONTAL_ALIGNMENT_LEFT
        button.custom_minimum_size.y=42
        button.pressed.connect(func() -> void: _select_category(category))
        button.add_theme_font_override("font",ThemeManager.font("body"))
        button.add_theme_font_size_override("font_size",13)
        button.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
        button.add_theme_stylebox_override("normal",_panel_style(ThemeManager.color("dashboard_panel_hover") if _active_category==category else ThemeManager.color("dashboard_panel"),0.8))
        button.add_theme_stylebox_override("hover",_panel_style(ThemeManager.color("dashboard_panel_hover"),0.9))
        category_box.add_child(button)
    var scroll := ScrollContainer.new()
    scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    body_row.add_child(scroll)
    _content=VBoxContainer.new()
    _content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    _content.add_theme_constant_override("separation",12)
    scroll.add_child(_content)
    _toast_layer=Control.new()
    _toast_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _toast_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(_toast_layer)
    _render_category()

func _category_icon(category: String) -> String:
    match category:
        "Appearance": return "res://assets/icons/gear.svg"
        "Reading": return "res://assets/icons/book.svg"
        "Audio": return "res://assets/icons/play.svg"
        "Display": return "res://assets/icons/fullscreen.svg"
        "Data": return "res://assets/icons/save.svg"
    return "res://assets/icons/chevron.svg"

func _panel_style(fill: Color, alpha: float = 0.92) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color=Color(fill.r,fill.g,fill.b,alpha)
    style.border_color=Color(1.0,0.95,0.84,0.32)
    style.set_border_width_all(1)
    style.set_corner_radius_all(18)
    style.shadow_color=Color(0,0,0,0.24)
    style.shadow_size=12
    return style

func _icon_button(icon_name: String, tip: String) -> Button:
    var button := Button.new()
    button.tooltip_text=tip
    button.custom_minimum_size=Vector2(48,48)
    button.add_theme_stylebox_override("normal",_panel_style(ThemeManager.color("dashboard_panel_raised"),0.9))
    button.add_theme_stylebox_override("hover",_panel_style(ThemeManager.color("dashboard_panel_hover"),0.95))
    var icon := TextureRect.new()
    icon.texture=load("res://assets/icons/"+icon_name+".svg") as Texture2D
    icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    icon.offset_left=11
    icon.offset_top=11
    icon.offset_right=-11
    icon.offset_bottom=-11
    icon.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
    button.add_child(icon)
    return button

func _select_category(category: String) -> void:
    _active_category=category
    _render_category()

func _render_category() -> void:
    if _content==null:
        return
    for child in _content.get_children():
        _content.remove_child(child)
        child.queue_free()
    _heading(_active_category.to_upper(),_category_description())
    match _active_category:
        "Appearance": _build_appearance()
        "Reading": _build_reading()
        "Audio": _build_audio()
        "Display": _build_display()
        "Data": _build_data()

func _heading(title: String, subtitle: String) -> void:
    var label := Label.new()
    label.text=title
    label.add_theme_font_override("font",ThemeManager.font("title"))
    label.add_theme_font_size_override("font_size",16)
    label.add_theme_color_override("font_color",ThemeManager.color("accent"))
    _content.add_child(label)
    var sub := Label.new()
    sub.text=subtitle
    sub.add_theme_font_override("font",ThemeManager.font("body"))
    sub.add_theme_font_size_override("font_size",12)
    sub.add_theme_color_override("font_color",ThemeManager.color("text_secondary"))
    sub.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    _content.add_child(sub)

func _category_description() -> String:
    match _active_category:
        "Appearance": return "Shape the visual atmosphere of Fantasy Veil."
        "Reading": return "Set comfortable reading and dialogue behavior."
        "Audio": return "Control the sound mix for the whole studio."
        "Display": return "Adjust rendering quality, motion, and screen mode."
        "Data": return "Manage local drafts, settings, and reader progress."
    return ""

func _card(title: String, description: String = "") -> VBoxContainer:
    var card := Control.new()
    card.set_script(load("res://scripts/components/glass_panel.gd"))
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _content.add_child(card)
    var box := card.get("content") as VBoxContainer
    if box == null:
        push_error("Glass panel did not create its content container.")
        return VBoxContainer.new()
    _label(box,title,14,true)
    if not description.is_empty():
        var desc := _label(box,description,11,false)
        desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    return box

func _label(parent: Control, value: String, size: int = 13, strong: bool = false) -> Label:
    var label := Label.new()
    label.text=value
    label.add_theme_font_override("font",ThemeManager.font("body"))
    label.add_theme_font_size_override("font_size",size)
    label.add_theme_color_override("font_color",ThemeManager.color("text_primary") if strong else ThemeManager.color("text_secondary"))
    parent.add_child(label)
    return label

func _segmented(parent: Control, title: String, key: String, options: Array[String]) -> void:
    _label(parent,title,12,true)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",6)
    parent.add_child(row)
    for option in options:
        var button := Button.new()
        button.text=option
        button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y=40
        button.add_theme_font_override("font",ThemeManager.font("body"))
        button.add_theme_font_size_override("font_size",12)
        var selected := str(_settings.get(key,options[0]))==option
        button.add_theme_stylebox_override("normal",_panel_style(ThemeManager.color("dashboard_violet") if selected else ThemeManager.color("dashboard_bg"),0.84 if selected else 0.50))
        button.add_theme_stylebox_override("hover",_panel_style(ThemeManager.color("glass_edge"),0.90))
        button.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
        button.pressed.connect(func() -> void:
            _settings[key]=option
            _apply_setting(key,option)
            _save()
            _render_category()
        )
        row.add_child(button)

func _toggle_row(parent: Control, title: String, key: String, default_value: bool = false) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",12)
    parent.add_child(row)
    var label := _label(row,title,13,true)
    label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    var toggle := CheckButton.new()
    toggle.button_pressed=bool(_settings.get(key,default_value))
    toggle.toggled.connect(func(value: bool) -> void:
        _settings[key]=value
        _apply_setting(key,value)
        _save()
    )
    row.add_child(toggle)

func _slider_row(parent: Control, title: String, key: String, min_value: float, max_value: float, step: float, default_value: float, suffix: String = "") -> HSlider:
    var label := _label(parent,title,12,true)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation",10)
    parent.add_child(row)
    var slider := HSlider.new()
    slider.min_value=min_value
    slider.max_value=max_value
    slider.step=step
    slider.value=float(_settings.get(key,default_value))
    slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    slider.custom_minimum_size.y=26
    row.add_child(slider)
    var value_label := _label(row,str(snappedf(slider.value,step))+suffix,11,false)
    value_label.custom_minimum_size.x=50
    slider.value_changed.connect(func(value: float) -> void:
        _settings[key]=value
        value_label.text=str(snappedf(value,step))+suffix
        _apply_setting(key,value)
        _save()
    )
    return slider

func _build_appearance() -> void:
    var card := _card("THEME","Switch between the bright sky palette and a softly darkened dusk treatment.")
    _segmented(card,"Appearance","theme",["Light","Dark"])
    var scale := _card("INTERFACE SCALE","Adjust control size without lowering text contrast.")
    _segmented(scale,"UI scale","ui_scale",["Compact","Comfortable","Large"])
    var info := _card("VISUAL IDENTITY","The original sky artwork remains unchanged in Light mode. Dark mode applies a dusk grade while keeping the castle and clouds visible.")
    _label(info,"The same color families are retained across both themes.",11,false)

func _build_reading() -> void:
    var card := _card("TEXT DISPLAY","Preview changes immediately in the sample below.")
    var size_slider := _slider_row(card,"Text size","reader_text_size",12,28,1,18," px")
    var preview := _label(card,"The clouds opened like a page, and a quiet light crossed the horizon.",int(_settings.get("reader_text_size",18)),false)
    preview.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    size_slider.value_changed.connect(func(value: float) -> void:
        preview.add_theme_font_size_override("font_size",int(round(value)))
    )
    _slider_row(card,"Text speed","text_speed",5,80,5,35," cps")
    _slider_row(card,"Auto-advance delay","auto_advance_delay",1,12,0.5,3," s")
    var note := _card("READING BEHAVIOR","Skip is intended for lines already marked as read. Reader runtime will consume these values.")
    _label(note,"Your choices are saved locally as soon as you change them.",11,false)

func _build_audio() -> void:
    var card := _card("VOLUME MIX","Sliders control the Master, Music, and Sound buses.")
    _slider_row(card,"Master","audio_master",0,100,1,100,"%")
    _slider_row(card,"Music","audio_music",0,100,1,80,"%")
    _slider_row(card,"Sound effects","audio_sfx",0,100,1,90,"%")
    _ensure_audio_buses()
    var note := _card("AUDIO STATUS","The bus layout is ready. Audio assets can be connected when supplied.")
    _label(note,"No bundled music or sound files are included yet.",11,false)

func _build_display() -> void:
    var card := _card("RENDER QUALITY","Choose how much visual processing is used for the glass interface.")
    _segmented(card,"Quality","quality",["High","Balanced","Low"])
    _toggle_row(card,"Reduce motion","reduce_motion",false)
    _toggle_row(card,"Fullscreen","fullscreen",false)
    var note := _card("RESPONSIVE DISPLAY","The layout is designed for landscape and adapts to wide phones and 16:9 displays.")
    _label(note,"Safe-area margins are applied by the shared responsive layout system.",11,false)

func _build_data() -> void:
    var card := _card("AUTOSAVE","Automatically preserve your local drafts.")
    _toggle_row(card,"Autosave","autosave",true)
    var reset := _card("RESET SETTINGS","Return all preferences to their defaults.")
    _button(reset,"Reset settings",func() -> void: _confirm("Reset settings?","This will restore default preferences.","Reset",_reset_settings))
    var clear := _card("READER DATA","Reader save slots and global Continue are stored separately from visual-novel drafts.")
    _button(clear,"Clear reader saves",func() -> void: _confirm("Clear reader saves?","This permanently clears saved reading positions and history on this device.","Clear saves",_clear_reader_saves))

func _button(parent: Control, text: String, action: Callable) -> void:
    var button := Button.new()
    button.text=text
    button.custom_minimum_size.y=42
    button.pressed.connect(action)
    button.add_theme_font_override("font",ThemeManager.font("body"))
    button.add_theme_font_size_override("font_size",12)
    button.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    button.add_theme_stylebox_override("normal",_panel_style(ThemeManager.color("dashboard_violet"),0.82))
    button.add_theme_stylebox_override("hover",_panel_style(ThemeManager.color("glass_edge"),0.95))
    parent.add_child(button)

func _apply_setting(key: String, value: Variant) -> void:
    match key:
        "theme": ThemeManager.set_theme(str(value),false)
        "quality": ThemeManager.set_quality(str(value),false)
        "reduce_motion": ThemeManager.set_reduce_motion(bool(value),false)
        "ui_scale": ThemeManager.set_ui_scale(str(value),false)
        "fullscreen":
            var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if bool(value) else DisplayServer.WINDOW_MODE_WINDOWED
            DisplayServer.window_set_mode(mode)
        "audio_master": _set_bus("Master",float(value))
        "audio_music": _set_bus("Music",float(value))
        "audio_sfx": _set_bus("Sound",float(value))

func _ensure_audio_buses() -> void:
    var layout := AudioServer.get_bus_layout()
    for bus_name in ["Master","Music","Sound"]:
        if AudioServer.get_bus_index(bus_name)<0:
            var bus := AudioBusLayout.new()
            # The master bus is always provided by Godot. Named child buses are created by the project bus resource.
            if bus_name!="Master":
                push_warning("Audio bus '%s' is not present in the current bus layout." % bus_name)

func _set_bus(bus_name: String, value: float) -> void:
    var index := AudioServer.get_bus_index(bus_name)
    if index>=0:
        AudioServer.set_bus_volume_db(index,linear_to_db(maxf(value/100.0,0.0001)))

func _save() -> void:
    _settings["schema_version"]=2
    SettingsStore.save_settings(_settings)
    _show_toast("Saved")

func _show_toast(message: String) -> void:
    _pending_toast_message = message
    var toast := PanelContainer.new()
    toast.add_theme_stylebox_override("panel",_panel_style(ThemeManager.color("dashboard_panel"),0.96))
    toast.anchor_left=0.78
    toast.anchor_right=0.97
    toast.anchor_top=0.91
    toast.anchor_bottom=0.98
    _toast_layer.add_child(toast)
    var label := Label.new()
    label.text=message
    label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_override("font",ThemeManager.font("body"))
    label.add_theme_color_override("font_color",ThemeManager.color("success"))
    toast.add_child(label)
    if not ThemeManager.reduce_motion:
        toast.modulate.a=0
        var tween:=create_tween()
        tween.tween_property(toast,"modulate:a",1.0,0.16)
        tween.tween_interval(1.3)
        tween.tween_property(toast,"modulate:a",0.0,0.2)
        tween.tween_callback(func() -> void:
            toast.queue_free()
            if _pending_toast_message == message:
                _pending_toast_message = ""
        )
    else:
        await get_tree().create_timer(1.5).timeout
        if is_instance_valid(toast):
            toast.queue_free()
        if _pending_toast_message == message:
            _pending_toast_message = ""

func _confirm(title: String, body: String, action_text: String, action: Callable) -> void:
    if _dialog!=null and is_instance_valid(_dialog):
        return
    _dialog=Control.new()
    _dialog.set_script(load("res://scripts/components/glass_dialog.gd"))
    add_child(_dialog)
    _dialog.call_deferred("set_copy",title,body,"Cancel",action_text)
    _dialog.connect("confirmed",func() -> void:
        action.call()
        _dialog=null
    )
    _dialog.connect("cancelled",func() -> void: _dialog=null)

func _reset_settings() -> void:
    _settings=SettingsStore.DEFAULTS.duplicate(true)
    _settings["schema_version"]=2
    ThemeManager.apply_all(_settings,false)
    SettingsStore.save_settings(_settings)
    _show_toast("Saved")
    _render_category()

func _clear_reader_saves() -> void:
    ReaderStore.clear_all()
    _show_toast("Saved")

func on_back() -> bool:
    navigate("game_menu",{},"slide")
    return true
