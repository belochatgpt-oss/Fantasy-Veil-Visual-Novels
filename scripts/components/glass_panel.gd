extends Control

var content: VBoxContainer

func _ready() -> void:
    clip_contents = false
    var surface := ColorRect.new()
    surface.name = "GlassSurface"
    surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
    surface.color = ThemeManager.color("glass_fill")
    var shader := load("res://resources/shaders/glass_blur.gdshader") as Shader
    if shader != null:
        var mat := ShaderMaterial.new()
        mat.shader = shader
        mat.set_shader_parameter("glass_color", surface.color)
        mat.set_shader_parameter("glass_alpha", ThemeManager.active_palette().get("glass_fill_alpha",0.52))
        _configure_quality(mat,ThemeManager.quality)
        surface.material = mat
    add_child(surface)
    var margins := MarginContainer.new()
    margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margins.add_theme_constant_override("margin_left",18)
    margins.add_theme_constant_override("margin_top",16)
    margins.add_theme_constant_override("margin_right",18)
    margins.add_theme_constant_override("margin_bottom",16)
    add_child(margins)
    content = VBoxContainer.new()
    content.add_theme_constant_override("separation",12)
    margins.add_child(content)
    ThemeManager.theme_changed.connect(_on_theme_changed)
    ThemeManager.quality_changed.connect(_on_quality_changed)

func _configure_quality(mat: ShaderMaterial, quality: String) -> void:
    var cached := load("res://assets/backgrounds/fantasy_veil_sky_blur.jpg") as Texture2D
    mat.set_shader_parameter("cached_blur_texture",cached)
    mat.set_shader_parameter("use_cached_blur",quality=="Balanced" and cached!=null)
    mat.set_shader_parameter("enable_blur",quality=="High")
    if quality=="Balanced" and cached==null:
        push_warning("Balanced glass blur needs assets/backgrounds/fantasy_veil_sky_blur.jpg; using flat tint until it is supplied.")

func _on_theme_changed(_value: String) -> void:
    var surface := get_node_or_null("GlassSurface") as ColorRect
    if surface != null:
        surface.color=ThemeManager.color("glass_fill")
        if surface.material is ShaderMaterial:
            var mat:=surface.material as ShaderMaterial
            mat.set_shader_parameter("glass_color",surface.color)
            mat.set_shader_parameter("glass_alpha",ThemeManager.active_palette().get("glass_fill_alpha",0.52))
    queue_redraw()

func _on_quality_changed(value: String) -> void:
    var surface := get_node_or_null("GlassSurface") as ColorRect
    if surface != null and surface.material is ShaderMaterial:
        _configure_quality(surface.material as ShaderMaterial,value)

func _draw() -> void:
    var border := ThemeManager.color("glass_border")
    var border_alpha := float(ThemeManager.active_palette().get("glass_border_alpha",0.6))
    var rect := Rect2(Vector2(0.5,0.5),size-Vector2.ONE)
    draw_rect(rect,Color(border.r,border.g,border.b,border_alpha),false,1.0)
    draw_line(Vector2(20,1.5),Vector2(maxf(20.0,size.x-20.0),1.5),Color(1,1,1,0.28 if ThemeManager.theme_name=="Dark" else 0.35),1.0)
