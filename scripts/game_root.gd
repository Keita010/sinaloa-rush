extends Node3D
## Raíz de la escena de juego: garantiza que cada partida arranque con el estado
## limpio de GameManager, incluso en el primer inicio de la aplicación.


func _ready() -> void:
	GameManager.start_run()
