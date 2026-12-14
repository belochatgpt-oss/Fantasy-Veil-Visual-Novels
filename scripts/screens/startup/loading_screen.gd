extends "res://scripts/screens/screen_base.gd"
const SettingsStore=preload("res://scripts/services/settings_store.gd")
const ProjectStore=preload("res://scripts/services/project_store.gd")
const Catalog=preload("res://scripts/data/story_catalog.gd")
const ReaderStore=preload("res://scripts/services/reader_store.gd")
const Tokens=preload("res://scripts/ui/design_tokens.gd")
const ResponsiveLayout=preload("res://scripts/ui/responsive_layout.gd")
var _percent: Label
var _progress: Control
var _quick_panel: PanelContainer
func _ready() -> void:
    var sky:=TextureRect.new()
    sky.set_script(load("res://scripts/components/sky_background.gd"))
    add_child(sky)
    var frame:=Control.new()
    frame.set_script(load("res://scripts/components/ornate_frame.gd"))
    add_child(frame)
    var safe_layer:=Control.new()
    safe_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(safe_layer)
    ResponsiveLayout.apply_safe_area(safe_layer,float(Tokens.LAYOUT["safe_margin"]))
    var logo:=Control.new()
    logo.set_script(load("res://scripts/components/veil_logo.gd"))
    logo.position=Vector2(58,34)
    logo.size=Vector2(450,110)
    logo.set("subtitle_text","V I S U A L   N O V E L")
    safe_layer.add_child(logo)
    var gear:=_icon_button("gear","Quick settings")
    gear.anchor_left=0.89
    gear.anchor_right=0.925
    gear.anchor_top=0.045
    gear.anchor_bottom=0.115
    safe_layer.add_child(gear)
    gear.pressed.connect(_toggle_quick_settings)
    var divider:=ColorRect.new()
    divider.anchor_left=0.936
    divider.anchor_right=0.937
    divider.anchor_top=0.048
    divider.anchor_bottom=0.112
    divider.color=ThemeManager.color("accent_bright")
    safe_layer.add_child(divider)
    var fullscreen:=_icon_button("fullscreen","Toggle fullscreen")
    fullscreen.anchor_left=0.945
    fullscreen.anchor_right=0.98
    fullscreen.anchor_top=0.045
    fullscreen.anchor_bottom=0.115
    safe_layer.add_child(fullscreen)
    fullscreen.pressed.connect(_toggle_fullscreen)
    _quick_panel=PanelContainer.new()
    _quick_panel.visible=false
    _quick_panel.anchor_left=0.72
    _quick_panel.anchor_right=0.97
    _quick_panel.anchor_top=0.13
    _quick_panel.anchor_bottom=0.34
    var panel_style:=StyleBoxFlat.new()
    panel_style.bg_color=ThemeManager.color("glass_fill_strong")
    panel_style.border_color=ThemeManager.color("glass_border")
    panel_style.set_border_width_all(1)
    panel_style.set_corner_radius_all(18)
    _quick_panel.add_theme_stylebox_override("panel",panel_style)
    safe_layer.add_child(_quick_panel)
    var quick:=VBoxContainer.new()
    quick.add_theme_constant_override("separation",8)
    _quick_panel.add_child(quick)
    var quick_title:=Label.new()
    quick_title.text="QUICK SETTINGS"
    quick_title.add_theme_font_override("font",ThemeManager.font("title"))
    quick_title.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    quick.add_child(quick_title)
    var theme_button:=Button.new()
    theme_button.text="Switch Light / Dark"
    theme_button.pressed.connect(func(): ThemeManager.set_theme("Dark" if ThemeManager.theme_name=="Light" else "Light"))
    quick.add_child(theme_button)
    var reduce:=CheckButton.new()
    reduce.text="Reduce motion"
    reduce.button_pressed=ThemeManager.reduce_motion
    reduce.toggled.connect(func(v: bool): ThemeManager.set_reduce_motion(v))
    quick.add_child(reduce)
    var quote:=VBoxContainer.new()
    quote.anchor_left=0.035
    quote.anchor_right=0.32
    quote.anchor_top=0.80
    quote.anchor_bottom=0.93
    quote.add_theme_constant_override("separation",0)
    safe_layer.add_child(quote)
    var quote_first_row:=HBoxContainer.new()
    quote_first_row.add_theme_constant_override("separation",6)
    quote.add_child(quote_first_row)
    var quote_first:=Label.new()
    quote_first.text="Somewhere beyond the clouds..."
    quote_first.add_theme_font_override("font",ThemeManager.font("menu"))
    quote_first.add_theme_font_size_override("font_size",25)
    quote_first.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    quote_first_row.add_child(quote_first)
    var quote_sparkle:=TextureRect.new()
    quote_sparkle.texture=load("res://assets/icons/sparkle.svg") as Texture2D
    quote_sparkle.custom_minimum_size=Vector2(14,14)
    quote_sparkle.size_flags_vertical=Control.SIZE_SHRINK_CENTER
    quote_sparkle.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    quote_sparkle.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    quote_sparkle.mouse_filter=Control.MOUSE_FILTER_IGNORE
    quote_first_row.add_child(quote_sparkle)
    var quote_second:=Label.new()
    quote_second.text="— our story awaits."
    quote_second.add_theme_font_override("font",ThemeManager.font("menu"))
    quote_second.add_theme_font_size_override("font_size",25)
    quote_second.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    quote.add_child(quote_second)
    var group:=VBoxContainer.new()
    group.anchor_left=0.65
    group.anchor_right=0.95
    group.anchor_top=0.80
    group.anchor_bottom=0.97
    group.add_theme_constant_override("separation",7)
    safe_layer.add_child(group)
    var loading:=Label.new()
    loading.text="LOADING..."
    loading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    loading.add_theme_font_override("font",ThemeManager.font("title"))
    loading.add_theme_font_size_override("font_size",12)
    loading.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    group.add_child(loading)
    var row:=HBoxContainer.new()
    row.add_theme_constant_override("separation",12)
    group.add_child(row)
    _progress=Control.new()
    _progress.set_script(load("res://scripts/components/ornate_progress_bar.gd"))
    _progress.custom_minimum_size.y=20.0
    _progress.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    row.add_child(_progress)
    _percent=Label.new()
    _percent.text="0%"
    _percent.add_theme_font_override("font",ThemeManager.font("title"))
    _percent.add_theme_color_override("font_color",ThemeManager.color("text_primary"))
    row.add_child(_percent)
    call_deferred("_load_steps")
func _icon_button(icon_name: String,tip: String) -> Button:
    var button:=Button.new()
    button.tooltip_text=tip
    button.flat=true
    button.focus_mode=Control.FOCUS_ALL
    var icon:=TextureRect.new()
    icon.texture=load("res://assets/icons/"+icon_name+".svg") as Texture2D
    icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    icon.offset_left=8
    icon.offset_top=8
    icon.offset_right=-8
    icon.offset_bottom=-8
    icon.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
    icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
    button.add_child(icon)
    return button
func _toggle_quick_settings() -> void:
    _quick_panel.visible=not _quick_panel.visible
func _toggle_fullscreen() -> void:
    var mode:=DisplayServer.window_get_mode()
    var next_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN
    DisplayServer.window_set_mode(next_mode)
func _preload_icons() -> void:
    for icon_name in Tokens.ICON_NAMES:
        var icon_path := "res://assets/icons/" + str(icon_name) + ".svg"
        if ResourceLoader.exists(icon_path):
            load(icon_path)
        else:
            push_error("Required icon is missing: " + icon_path)

func _load_steps() -> void:
    var started:=Time.get_ticks_msec()
    var tasks:Array[Callable]=[
        func(): load("res://assets/backgrounds/fantasy_veil_sky.jpg"),
        func(): ThemeManager.preload_fonts(),
        func(): SettingsStore.load_settings(),
        func(): ProjectStore.load_projects(),
        func(): Catalog.stories("official"),
        func(): Catalog.stories("community"),
        func(): ReaderStore.get_continue(),
        func(): _preload_icons()
    ]
    for i in range(tasks.size()):
        tasks[i].call()
        var progress:=float(i+1)/float(tasks.size())
        _progress.call("set_progress",progress*100.0)
        _percent.text=str(int(round(progress*100.0)))+"%"
        await get_tree().process_frame
    var elapsed:=float(Time.get_ticks_msec()-started)/1000.0
    if elapsed<2.5:
        await get_tree().create_timer(2.5-elapsed).timeout
    navigate("start",{},"fade")
