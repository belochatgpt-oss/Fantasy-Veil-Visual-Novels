extends Control

var motion_enabled := true
var quality_level := "Balanced"
var _elapsed := 0.0
var _stars: Array[Vector2] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 481208
	for index in range(48):
		_stars.append(Vector2(rng.randf(), rng.randf()))
	set_process(true)

func _process(delta: float) -> void:
	if motion_enabled:
		_elapsed += delta
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0a101a"))
	var center := Vector2(size.x * 0.86, size.y * 0.08)
	for layer in range(10):
		var radius := 270.0 - float(layer) * 22.0
		var alpha := 0.018 - float(layer) * 0.0011
		draw_circle(center, radius, Color(0.23, 0.34, 0.50, maxf(alpha, 0.004)))

	var lower_glow := Vector2(size.x * 0.16, size.y * 0.93)
	for layer in range(7):
		draw_circle(lower_glow, 210.0 - float(layer) * 24.0, Color(0.20, 0.30, 0.39, 0.012))

	var drift := sin(_elapsed * 0.22) * 3.0 if motion_enabled else 0.0
	var star_limit := 15 if quality_level == "Low" else (30 if quality_level == "Balanced" else _stars.size())
	for index in range(star_limit):
		var point := _stars[index]
		var position := Vector2(point.x * size.x, point.y * size.y + drift)
		var alpha := 0.20 + 0.12 * sin(_elapsed * 0.4 + float(index))
		draw_circle(position, 1.0 if index % 5 else 1.6, Color(0.78, 0.83, 0.91, alpha))

	# Fine architectural lines add texture without costly shaders or large image assets.
	var line_color := Color(0.39, 0.49, 0.62, 0.075)
	for index in range(5):
		var x := size.x * (0.62 + float(index) * 0.055)
		draw_line(Vector2(x, 0), Vector2(x - 100.0, size.y), line_color, 1.0)
	draw_arc(Vector2(size.x * 0.86, size.y * 0.08), 205.0, 0.3, 2.5, 72, Color(0.66, 0.58, 0.41, 0.11), 1.0)
	draw_arc(Vector2(size.x * 0.86, size.y * 0.08), 232.0, 0.3, 2.5, 72, Color(0.66, 0.58, 0.41, 0.06), 1.0)
