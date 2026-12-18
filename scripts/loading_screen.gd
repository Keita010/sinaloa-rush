class_name LoadingScreen
extends Control

const LOADING_SCENE := "res://scenes/ui/loading_screen.tscn"
const MIN_TIME := 1.0

static var target_path := ""

@onready var bar: ProgressBar = $VBoxContainer/ProgressBar
@onready var label: Label = $VBoxContainer/Label

var elapsed := 0.0
var real_progress := 0.0
var shown_progress := 0.0
var finished := false


static func go_to(tree: SceneTree, path: String) -> void:
	target_path = path
	tree.change_scene_to_file(LOADING_SCENE)


func _ready() -> void:
	theme = UITheme.build()
	bar.max_value = 100.0
	label.text = "Cargando"
	if ResourceLoader.load_threaded_request(target_path) != OK:
		push_error("No se pudo iniciar la carga: " + target_path)
		label.text = "No se pudo cargar la escena"
		finished = true
		set_process(false)


func _process(delta: float) -> void:
	if finished:
		return
	elapsed += delta

	var progress := []
	var status := ResourceLoader.load_threaded_get_status(target_path, progress)

	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			real_progress = progress[0] if not progress.is_empty() else 0.0
		ResourceLoader.THREAD_LOAD_LOADED:
			real_progress = 1.0
		_:
			push_error("No se pudo cargar: " + target_path)
			label.text = "No se pudo cargar la escena"
			finished = true
			set_process(false)
			return

	shown_progress = move_toward(shown_progress, real_progress, delta * 1.5)
	bar.value = shown_progress * 100.0

	if (
		status == ResourceLoader.THREAD_LOAD_LOADED
		and shown_progress >= 1.0
		and elapsed >= MIN_TIME
	):
		finished = true
		var scene := ResourceLoader.load_threaded_get(target_path) as PackedScene
		if scene == null:
			push_error("El recurso cargado no es una escena: " + target_path)
			label.text = "No se pudo cargar la escena"
			return
		get_tree().change_scene_to_packed(scene)
