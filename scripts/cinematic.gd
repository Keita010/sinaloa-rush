extends Control

const NEXT_SCENE := "res://scenes/ui/main_menu.tscn"
const FADE_TIME := 0.8
const FADE_IN_TIME := 0.6
const INPUT_GRACE_MS := 600
const MIN_PLAY_MS := 1500

@onready var video: VideoStreamPlayer = $AspectRatioContainer/VideoStreamPlayer
@onready var skip_label: Label = $Label

var changing := false
var fade_rect: ColorRect
var start_ms := 0


func _ready() -> void:
	theme = UITheme.build()
	start_ms = Time.get_ticks_msec()
	var touch := OS.has_feature("mobile")
	skip_label.text = "Toca para omitir" if touch else "Clic para omitir"
	skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip_label.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_WIDE,
		Control.PRESET_MODE_MINSIZE,
		80
	)

	fade_rect = ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade_rect)

	fade_rect.modulate.a = 1.0
	create_tween().tween_property(fade_rect, "modulate:a", 0.0, FADE_IN_TIME)

	video.finished.connect(_on_video_finished)
	video.play()


func _process(_delta: float) -> void:
	if changing or not video.is_playing():
		return
	if Time.get_ticks_msec() - start_ms < MIN_PLAY_MS:
		return
	var length := video.get_stream_length()
	if length > 2.0 and length - video.stream_position <= FADE_TIME:
		_go_next()


func _input(event: InputEvent) -> void:
	var touched: bool = event is InputEventScreenTouch and event.pressed
	var key: bool = (
		OS.has_feature("pc")
		and event is InputEventKey
		and event.pressed
		and not event.echo
	)
	if not (touched or key):
		return
	if Time.get_ticks_msec() - start_ms < INPUT_GRACE_MS:
		return
	get_viewport().set_input_as_handled()
	_go_next()


func _on_video_finished() -> void:
	var played := Time.get_ticks_msec() - start_ms
	if played < MIN_PLAY_MS:
		push_warning("[cinematica] el video terminó a los %d ms: falló o no decodifica" % played)
	_go_next()


func _go_next() -> void:
	if changing:
		return
	changing = true

	var tween := create_tween().set_parallel(true)
	tween.tween_property(fade_rect, "modulate:a", 1.0, FADE_TIME)
	tween.tween_property(video, "volume", 0.0, FADE_TIME)
	tween.chain().tween_callback(func():
		get_tree().change_scene_to_file(NEXT_SCENE)
	)
