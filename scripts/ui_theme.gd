class_name UITheme
## Tema Ruta 15: señalética de carretera sinaloense. Centraliza colores,
## tipografías, placas, botones y sliders para todas las superficies de UI.

const FONT_TITLE := preload("res://assets/fonts/Fuente.ttf")
const FONT_DISPLAY := preload("res://assets/fonts/BarlowCondensed-ExtraBold.ttf")
const FONT_DISPLAY_BOLD := preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
const FONT_DISPLAY_SEMIBOLD := preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
const FONT_BODY := preload("res://assets/fonts/Barlow-Regular.ttf")
const FONT_BODY_MEDIUM := preload("res://assets/fonts/Barlow-Medium.ttf")
const FONT_BODY_SEMIBOLD := preload("res://assets/fonts/Barlow-SemiBold.ttf")
const FONT := FONT_BODY

const ASPHALT := Color("101820")
const ASPHALT_LIGHT := Color("182A36")
const ASPHALT_HOVER := Color("243B4A")
const ASPHALT_DEEP := Color("0B141B")
const ROAD_WHITE := Color("F5F1E6")
const WHITE_DIM := Color("C9C4B8")
const SIGN_GREEN := Color("0B6E4F")
const SIGN_GREEN_HOVER := Color("0E8560")
const SIGN_GREEN_DARK := Color("07523B")
const WARNING_YELLOW := Color("FFC43D")
const WARNING_YELLOW_LIGHT := Color("FFD166")
const WARNING_YELLOW_DARK := Color("D9A324")
const PIRATE_RED := Color("E63946")
const RED_DARK := Color("B52632")
const SKY_BLUE := Color("2E86AB")
const CARD_CREAM := Color("FFF4DC")

const SIZE_HUD_NUMBER := 104
const SIZE_HUD_CAPTION := 36
const SIZE_HUD_SUSHI := 76
const SIZE_BUTTON := 72
const SIZE_LABEL := 44
const TOUCH_MIN := 144
const FOCUS_WIDTH := 5


static func _style(
	bg: Color,
	border: Color,
	border_width: int,
	radius: int,
	margins := Vector4.ZERO
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = border_width
	s.border_width_top = border_width
	s.border_width_right = border_width
	s.border_width_bottom = border_width
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_right = radius
	s.corner_radius_bottom_left = radius
	s.content_margin_left = margins.x
	s.content_margin_top = margins.y
	s.content_margin_right = margins.z
	s.content_margin_bottom = margins.w
	s.anti_aliasing = true
	return s


static func _button_variation(
	t: Theme,
	type_name: String,
	base_type: String,
	bg: Color,
	bg_hover: Color,
	bg_pressed: Color,
	border: Color,
	text: Color,
	text_hover: Color,
	text_pressed: Color,
	focus_border: Color,
	radius: int,
	border_width: int,
	margins: Vector4
) -> void:
	if type_name != base_type:
		t.set_type_variation(type_name, base_type)
	t.set_stylebox("normal", type_name, _style(bg, border, border_width, radius, margins))
	t.set_stylebox("hover", type_name, _style(bg_hover, border, border_width, radius, margins))
	t.set_stylebox("pressed", type_name, _style(bg_pressed, border, border_width, radius, margins))
	t.set_stylebox("disabled", type_name, _style(bg.darkened(0.35), border.darkened(0.4), border_width, radius, margins))
	t.set_stylebox("focus", type_name, _style(Color(0, 0, 0, 0), focus_border, FOCUS_WIDTH, radius + 1))
	t.set_color("font_color", type_name, text)
	t.set_color("font_hover_color", type_name, text_hover)
	t.set_color("font_pressed_color", type_name, text_pressed)
	t.set_color("font_hover_pressed_color", type_name, text_pressed)
	t.set_color("font_focus_color", type_name, text)
	t.set_color("font_disabled_color", type_name, WHITE_DIM)
	t.set_color("icon_normal_color", type_name, text)
	t.set_color("icon_hover_color", type_name, text_hover)
	t.set_color("icon_pressed_color", type_name, text_pressed)
	t.set_color("icon_hover_pressed_color", type_name, text_pressed)
	t.set_color("icon_focus_color", type_name, text)
	t.set_color("icon_disabled_color", type_name, WHITE_DIM)


static func _label_variation(
	t: Theme,
	type_name: String,
	font: Font,
	size: int,
	color: Color,
	extra: Dictionary = {}
) -> void:
	t.set_type_variation(type_name, "Label")
	t.set_font("font", type_name, font)
	t.set_font_size("font_size", type_name, size)
	t.set_color("font_color", type_name, color)
	for key in extra:
		match key:
			"outline_size":
				t.set_constant("outline_size", type_name, int(extra[key]))
			"outline_color":
				t.set_color("font_outline_color", type_name, extra[key])
			"stylebox":
				t.set_stylebox("normal", type_name, extra[key])


static func _panel_variation(t: Theme, type_name: String, box: StyleBoxFlat) -> void:
	t.set_type_variation(type_name, "PanelContainer")
	t.set_stylebox("panel", type_name, box)


static func _make_knob(size: int, fill: Color, border: Color, border_width: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2((size - 1) / 2.0, (size - 1) / 2.0)
	var outer := size / 2.0 - 1.0
	var inner := outer - border_width
	for y in size:
		for x in size:
			var d := Vector2(x, y).distance_to(center)
			var col := Color(0, 0, 0, 0)
			if d <= inner - 0.5:
				col = fill
			elif d <= inner + 0.5:
				col = border.lerp(fill, clampf(inner + 0.5 - d, 0.0, 1.0))
			elif d <= outer - 0.5:
				col = border
			elif d <= outer + 0.5:
				col = Color(border.r, border.g, border.b, clampf(outer + 0.5 - d, 0.0, 1.0))
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = FONT_BODY_MEDIUM
	t.default_font_size = SIZE_LABEL

	# Etiquetas base
	t.set_font("font", "Label", FONT_BODY_SEMIBOLD)
	t.set_font_size("font_size", "Label", SIZE_LABEL)
	t.set_color("font_color", "Label", ROAD_WHITE)
	t.set_color("font_outline_color", "Label", ASPHALT)
	t.set_constant("outline_size", "Label", 0)

	# Botones: secundaria (asfalto), primaria (señal verde), advertencia (amarillo) y pausa
	t.set_font("font", "Button", FONT_DISPLAY_BOLD)
	t.set_font_size("font_size", "Button", SIZE_BUTTON)
	_button_variation(
		t, "Button", "Button",
		ASPHALT_LIGHT, ASPHALT_HOVER, ASPHALT_DEEP,
		ROAD_WHITE, ROAD_WHITE, ROAD_WHITE, WARNING_YELLOW,
		WARNING_YELLOW, 14, 4, Vector4(36, 14, 36, 16)
	)
	_button_variation(
		t, "PrimaryButton", "Button",
		SIGN_GREEN, SIGN_GREEN_HOVER, SIGN_GREEN_DARK,
		ROAD_WHITE, ROAD_WHITE, ROAD_WHITE, WARNING_YELLOW,
		WARNING_YELLOW, 14, 5, Vector4(36, 14, 36, 16)
	)
	_button_variation(
		t, "WarningButton", "Button",
		WARNING_YELLOW, WARNING_YELLOW_LIGHT, WARNING_YELLOW_DARK,
		ASPHALT, ASPHALT, ASPHALT, ASPHALT,
		RED_DARK, 14, 5, Vector4(36, 14, 36, 16)
	)
	_button_variation(
		t, "PauseButton", "Button",
		ROAD_WHITE, WARNING_YELLOW, WARNING_YELLOW_DARK,
		ASPHALT, ASPHALT, ASPHALT, ASPHALT,
		PIRATE_RED, 16, 5, Vector4(16, 16, 16, 16)
	)

	# Paneles
	_panel_variation(
		t, "SettingsCard",
		_style(ASPHALT, ROAD_WHITE, 5, 18, Vector4(48, 40, 48, 44))
	)
	_panel_variation(
		t, "PauseCard",
		_style(ASPHALT, ROAD_WHITE, 5, 18, Vector4(48, 40, 48, 44))
	)
	_panel_variation(
		t, "GameOverCard",
		_style(CARD_CREAM, ASPHALT, 6, 18, Vector4(52, 40, 52, 44))
	)
	_panel_variation(
		t, "ScoreSign",
		_style(SIGN_GREEN, ROAD_WHITE, 5, 12, Vector4(28, 12, 34, 14))
	)
	_panel_variation(
		t, "SushiSign",
		_style(ASPHALT, ROAD_WHITE, 4, 12, Vector4(18, 10, 26, 12))
	)
	_panel_variation(
		t, "PowerupRow",
		_style(Color(0.063, 0.094, 0.125, 0.92), ROAD_WHITE, 3, 10, Vector4(14, 8, 20, 8))
	)
	_panel_variation(
		t, "WarningSign",
		_style(WARNING_YELLOW, ASPHALT, 5, 12, Vector4(20, 10, 28, 12))
	)

	# Variaciones de etiqueta
	t.set_type_variation("RecordLabel", "Label")
	t.set_font("font", "RecordLabel", FONT_DISPLAY_BOLD)
	t.set_font_size("font_size", "RecordLabel", 68)
	t.set_color("font_color", "RecordLabel", WARNING_YELLOW)
	t.set_stylebox(
		"normal",
		"RecordLabel",
		_style(Color(0.063, 0.094, 0.125, 0.94), ROAD_WHITE, 4, 14, Vector4(40, 16, 40, 18))
	)
	t.set_type_variation("ZoneLabel", "Label")
	t.set_font("font", "ZoneLabel", FONT_DISPLAY_BOLD)
	t.set_font_size("font_size", "ZoneLabel", 64)
	t.set_color("font_color", "ZoneLabel", ROAD_WHITE)
	t.set_stylebox(
		"normal",
		"ZoneLabel",
		_style(SIGN_GREEN, ROAD_WHITE, 5, 12, Vector4(44, 14, 44, 16))
	)

	_label_variation(t, "ScreenTitle", FONT_DISPLAY, 112, WARNING_YELLOW)
	_label_variation(t, "GameOverTitle", FONT_TITLE, 128, RED_DARK)
	_label_variation(t, "FieldLabel", FONT_BODY_SEMIBOLD, 46, ROAD_WHITE)
	_label_variation(t, "ValueLabel", FONT_DISPLAY_BOLD, 52, WARNING_YELLOW)
	_label_variation(t, "ScoreCaption", FONT_BODY_SEMIBOLD, SIZE_HUD_CAPTION, ROAD_WHITE)
	_label_variation(t, "ScoreValue", FONT_DISPLAY, SIZE_HUD_NUMBER, ROAD_WHITE)
	_label_variation(t, "SushiValue", FONT_DISPLAY, SIZE_HUD_SUSHI, WARNING_YELLOW)
	_label_variation(t, "PowerupTimerLabel", FONT_DISPLAY_BOLD, 58, ROAD_WHITE)
	_label_variation(t, "ChefWarningLabel", FONT_BODY_SEMIBOLD, 42, ASPHALT)
	_label_variation(t, "GameOverStat", FONT_DISPLAY_BOLD, 72, ASPHALT)
	_label_variation(t, "GameOverValue", FONT_DISPLAY, 84, ASPHALT)
	_label_variation(t, "LoadingTitle", FONT_DISPLAY, 108, ROAD_WHITE)
	_label_variation(
		t, "OverlayLabel", FONT_BODY_SEMIBOLD, 44, ROAD_WHITE,
		{"outline_size": 10, "outline_color": ASPHALT}
	)

	# Barra de progreso
	t.set_stylebox(
		"background",
		"ProgressBar",
		_style(ASPHALT_DEEP, ROAD_WHITE, 4, 10, Vector4(0, 0, 0, 0))
	)
	t.set_stylebox(
		"fill",
		"ProgressBar",
		_style(WARNING_YELLOW, WARNING_YELLOW, 0, 8, Vector4(0, 0, 0, 0))
	)

	# Sliders: carril de carretera y perilla circular grande
	t.set_stylebox(
		"slider",
		"HSlider",
		_style(ASPHALT_DEEP, ROAD_WHITE, 3, 8, Vector4(0, 12, 0, 12))
	)
	t.set_stylebox(
		"grabber_area",
		"HSlider",
		_style(WARNING_YELLOW, WARNING_YELLOW, 0, 8, Vector4(0, 12, 0, 12))
	)
	t.set_stylebox(
		"grabber_area_highlight",
		"HSlider",
		_style(WARNING_YELLOW_LIGHT, WARNING_YELLOW_LIGHT, 0, 8, Vector4(0, 12, 0, 12))
	)
	t.set_icon("grabber", "HSlider", _make_knob(72, WARNING_YELLOW, ASPHALT, 7))
	t.set_icon("grabber_highlight", "HSlider", _make_knob(72, WARNING_YELLOW_LIGHT, ASPHALT, 7))
	t.set_icon("grabber_disabled", "HSlider", _make_knob(72, WHITE_DIM, ASPHALT, 7))

	return t
