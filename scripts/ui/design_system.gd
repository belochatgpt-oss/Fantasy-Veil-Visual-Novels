extends RefCounted

# Shared visual language. Keep UI contrast and detail independent from world-effect quality.
const BG := Color("#0b111c")
const SURFACE := Color("#111c2b")
const SURFACE_RAISED := Color("#17253a")
const SURFACE_HOVER := Color("#20324a")
const BORDER := Color("#2b3b52")
const TEXT := Color("#edf2fb")
const MUTED := Color("#9aa9bd")
const GOLD := Color("#d9b878")
const GOLD_DARK := Color("#302a20")
const MINT := Color("#8bc8b6")
const BLUE := Color("#8bb8dc")
const VIOLET := Color("#b3a1df")
const RED := Color("#d98c8c")

static func style_box(background: Color, border: Color = BORDER, radius: int = 10, padding: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = background
	box.border_color = border
	box.border_width_left = 1
	box.border_width_top = 1
	box.border_width_right = 1
	box.border_width_bottom = 1
	box.set_corner_radius_all(radius)
	box.content_margin_left = padding
	box.content_margin_top = padding
	box.content_margin_right = padding
	box.content_margin_bottom = padding
	return box

static func panel(background: Color = SURFACE, border: Color = BORDER, radius: int = 12) -> PanelContainer:
	var result := PanelContainer.new()
	result.add_theme_stylebox_override("panel", style_box(background, border, radius, 0))
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return result

static func label(value: String, font_size: int = 14, color: Color = TEXT, bold: bool = false) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	if bold:
		result.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
		result.add_theme_constant_override("outline_size", 0)
	return result

static func button(value: String, kind: String = "secondary", action: Callable = Callable()) -> Button:
	var result := Button.new()
	result.text = value
	result.custom_minimum_size = Vector2(0, 42)
	result.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	result.focus_mode = Control.FOCUS_ALL
	result.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	result.add_theme_font_size_override("font_size", 13)

	var normal_bg := SURFACE_RAISED
	var hover_bg := SURFACE_HOVER
	var pressed_bg := Color("#263b54")
	var text_color := TEXT
	var border_color := BORDER

	if kind == "primary":
		normal_bg = GOLD
		hover_bg = Color("#ebca8d")
		pressed_bg = Color("#c5a467")
		text_color = Color("#17202b")
		border_color = GOLD
	elif kind == "nav_active":
		normal_bg = Color("#26364b")
		hover_bg = Color("#30445e")
		pressed_bg = Color("#354c67")
		text_color = GOLD
		border_color = Color("#53617a")
	elif kind == "nav":
		normal_bg = Color("#111c2b")
		hover_bg = Color("#1a2a3f")
		pressed_bg = Color("#21334a")
		border_color = Color("#111c2b")
	elif kind == "quiet":
		normal_bg = Color(0, 0, 0, 0)
		hover_bg = Color("#1d2b40")
		pressed_bg = Color("#263850")
		border_color = Color(0, 0, 0, 0)
		text_color = MUTED

	result.add_theme_stylebox_override("normal", style_box(normal_bg, border_color, 8, 12))
	result.add_theme_stylebox_override("hover", style_box(hover_bg, border_color, 8, 12))
	result.add_theme_stylebox_override("pressed", style_box(pressed_bg, border_color, 8, 12))
	result.add_theme_stylebox_override("focus", style_box(hover_bg, GOLD, 8, 12))
	result.add_theme_color_override("font_color", text_color)
	result.add_theme_color_override("font_hover_color", text_color)
	result.add_theme_color_override("font_pressed_color", text_color)
	if action.is_valid():
		result.pressed.connect(action)
	return result

static func input_style(control: Control) -> void:
	var box := style_box(Color("#0e1826"), Color("#34465e"), 8, 10)
	control.add_theme_stylebox_override("normal", box)
	control.add_theme_stylebox_override("focus", style_box(Color("#0e1826"), GOLD, 8, 10))
	control.add_theme_color_override("font_color", TEXT)
	control.add_theme_color_override("font_placeholder_color", MUTED)
	control.add_theme_color_override("caret_color", GOLD)
	control.add_theme_font_size_override("font_size", 13)

static func add_margins(parent: Control, padding: int = 18) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", padding)
	margin.add_theme_constant_override("margin_top", padding)
	margin.add_theme_constant_override("margin_right", padding)
	margin.add_theme_constant_override("margin_bottom", padding)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(margin)
	return margin

static func add_spacer(parent: Control, expand: bool = true) -> Control:
	var spacer := Control.new()
	if expand:
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)
	return spacer
