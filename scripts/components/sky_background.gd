extends TextureRect

const SKY_PATH := "res://assets/backgrounds/fantasy_veil_sky.jpg"
var _sparkles: Array[Vector2] = []
var _elapsed := 0.0

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    texture = load(SKY_PATH) as Texture2D
    if texture == null:
        push_error("Required artwork is missing: " + SKY_PATH + ". Place the supplied 1920x1080 sky image at this exact path; no placeholder artwork is substituted.")
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    var rng := RandomNumberGenerator.new()
    rng.seed = 424291
    for i in range(14):
        _sparkles.append(Vector2(rng.randf_range(0.18,0.94),rng.randf_range(0.12,0.86)))
    _apply_grade()
    ThemeManager.theme_changed.connect(_apply_grade)
    ThemeManager.motion_changed.connect(_on_motion_changed)
    ThemeManager.quality_changed.connect(_on_quality_changed)
    set_process(true)

func _process(delta: float) -> void:
    if ThemeManager.reduce_motion:
        return
    _elapsed += delta
    pivot_offset = size * 0.5
    var zoom := 1.0 + 0.006 * sin(_elapsed * 0.08)
    scale = Vector2(zoom,zoom)
    queue_redraw()

func _apply_grade(_theme: String = "") -> void:
    var shader := load("res://resources/shaders/sky_ambient.gdshader") as Shader
    if shader != null:
        var mat := ShaderMaterial.new()
        mat.shader = shader
        mat.set_shader_parameter("dark_grade", ThemeManager.theme_name == "Dark")
        mat.set_shader_parameter("motion_enabled", not ThemeManager.reduce_motion)
        self.material = mat

func _on_motion_changed(enabled: bool) -> void:
    if enabled:
        scale = Vector2.ONE
    if material is ShaderMaterial:
        (material as ShaderMaterial).set_shader_parameter("motion_enabled", not enabled)
    queue_redraw()

func _on_quality_changed(_quality: String) -> void:
    queue_redraw()

func _draw() -> void:
    if ThemeManager.reduce_motion or ThemeManager.quality == "Low":
        return
    var count := 3 if ThemeManager.quality == "Balanced" else _sparkles.size()
    for i in range(count):
        var p := _sparkles[i]
        var phase := _elapsed * 0.25 + float(i) * 2.1
        var alpha := 0.08 + (0.10 * (0.5 + 0.5 * sin(phase)))
        var pos := Vector2(p.x * size.x, p.y * size.y + sin(phase) * 3.0)
        draw_line(pos - Vector2(3,0),pos + Vector2(3,0),Color(1.0,0.91,0.75,alpha),1.0)
        draw_line(pos - Vector2(0,3),pos + Vector2(0,3),Color(1.0,0.91,0.75,alpha),1.0)
