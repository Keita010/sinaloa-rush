class_name UITheme

const FONT := preload("res://assets/fonts/Fuente.ttf")

const RED := Color("e63946")
const RED_DARK := Color("a82633")
const YELLOW := Color("ffb703")
const CREAM := Color("fff1d6")
const NAVY := Color("1b1d2a")


static func _box(color: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(18)
	s.border_color = border
	s.border_width_bottom = 6
	s.content_margin_left = 40
	s.content_margin_right = 40
	s.content_margin_top = 16
	s.content_margin_bottom = 20
	return s


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = FONT
	t.default_font_size = 32

	t.set_stylebox("normal", "Button", _box(RED, RED_DARK))
	t.set_stylebox("hover", "Button", _box(YELLOW, Color("c98a00")))
	t.set_stylebox("pressed", "Button", _box(RED_DARK, RED_DARK))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", NAVY)
	t.set_color("font_pressed_color", "Button", CREAM)
	t.set_font_size("font_size", "Button", 36)

	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_outline_color", "Label", NAVY)
	t.set_constant("outline_size", "Label", 8)

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.35)
	bg.set_corner_radius_all(12)
	var fill := StyleBoxFlat.new()
	fill.bg_color = YELLOW
	fill.set_corner_radius_all(12)
	t.set_stylebox("background", "ProgressBar", bg)
	t.set_stylebox("fill", "ProgressBar", fill)

	return t
