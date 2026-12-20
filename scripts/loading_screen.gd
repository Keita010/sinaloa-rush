class_name LoadingScreen
extends Control

const LOADING_SCENE := "res://scenes/ui/loading_screen.tscn"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const MIN_TIME := 1.0
const FAIL_RETURN_TIME := 1.5

static var target_path := ""

@onready var bar: ProgressBar = $VBoxContainer/ProgressBar
@onready var label: Label = $VBoxContainer/Label

var elapsed := 0.0
var real_progress := 0.0
var shown_progress := 0.0
var finished := false
var failing := false


static func go_to(tree: SceneTree, path: String) -> void:
	target_path = path
	tree.change_scene_to_file(LOADING_SCENE)


func _ready() -> void:
	theme = UITheme.build()
	bar.max_value = 100.0
	label.text = "Cargando"
	if target_path == "" or not ResourceLoader.exists(target_path):
		_fail("No se pudo cargar la escena")
		return
	if ResourceLoader.load_threaded_request(target_path) != OK:
		_fail("No se pudo cargar la escena")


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
			_fail("No se pudo cargar la escena")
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
			_fail("No se pudo cargar la escena")
			return
		target_path = ""
		get_tree().change_scene_to_packed(scene)


## Un fallo no deja al jugador atrapado: muestra el error y vuelve al menú.
func _fail(message: String) -> void:
	if failing:
		return
	failing = true
	finished = true
	label.text = message
	set_process(false)
	push_error("No se pudo cargar la escena: " + target_path)
	target_path = ""
	var tree := get_tree()
	if tree != null:
		tree.create_timer(FAIL_RETURN_TIME).timeout.connect(_return_to_menu)


func _return_to_menu() -> void:
	if is_inside_tree():
		get_tree().change_scene_to_file(MENU_SCENE)
