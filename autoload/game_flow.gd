extends Node
## Servicio de flujo de partida: pausa/reanudar, pausa al perder foco, reinicio,
## regreso al menú y música asociada. El HUD solo muestra el estado y llama
## intenciones; nunca toca get_tree().paused ni cambia de escena por su cuenta.

signal paused_changed(paused: bool)

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.run_started.connect(_on_run_started)
	GameManager.game_over.connect(_on_run_ended)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if GameManager.run_active and not GameManager.is_game_over:
			pause()


func is_paused() -> bool:
	return get_tree().paused


func pause() -> void:
	if get_tree().paused or not GameManager.run_active or GameManager.is_game_over:
		return
	get_tree().paused = true
	MusicManager.pause()
	paused_changed.emit(true)


func resume() -> void:
	if not get_tree().paused:
		return
	get_tree().paused = false
	MusicManager.resume()
	paused_changed.emit(false)


func toggle_pause() -> void:
	if is_paused():
		resume()
	else:
		pause()


func restart_run() -> void:
	if get_tree().paused:
		get_tree().paused = false
		MusicManager.resume()
		paused_changed.emit(false)
	GameManager.reset()
	get_tree().reload_current_scene()


func go_to_menu() -> void:
	if get_tree().paused:
		get_tree().paused = false
		MusicManager.resume()
		paused_changed.emit(false)
	GameManager.reset()
	MusicManager.stop()
	get_tree().change_scene_to_file(MENU_SCENE)


func _on_run_started() -> void:
	MusicManager.play("game")


func _on_run_ended() -> void:
	MusicManager.stop()
