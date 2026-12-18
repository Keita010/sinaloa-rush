extends Node

var _passed := 0
var _failed := 0


func _ready() -> void:
	_test_patterns()
	_test_theme()
	_test_game_state()
	_test_reset_state()
	_test_player_input_guard()
	_test_audio_resources()
	_test_scenes()
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + message)


func _test_patterns() -> void:
	_check(TrackPatterns.PATTERNS.size() > 0, "hay patrones de pista")
	for pattern in TrackPatterns.PATTERNS:
		var errors := TrackPatterns.validate(pattern)
		_check(errors.is_empty(), "patrón válido: %s (%s)" % [pattern["name"], ", ".join(errors)])
	var chosen := TrackPatterns.pick(0.5, 3, [], true, true)
	_check(chosen.has("name"), "pick() devuelve un patrón")
	var placements := TrackPatterns.build_placements(TrackPatterns.PATTERNS[0], false)
	_check(placements.size() > 0, "build_placements() genera colocaciones")
	var first := placements[0]
	_check(
		first.has("kind") and first.has("lane") and first.has("z"),
		"cada colocación tiene kind, lane y z"
	)


func _test_theme() -> void:
	var theme := UITheme.build()
	_check(theme is Theme, "UITheme.build() devuelve un Theme")


func _test_game_state() -> void:
	GameManager.reset()
	GameManager.distance = 100.0
	GameManager.sushis = 2
	_check(GameManager.get_score() == 120, "get_score() suma distancia + sushis * 10")
	var half_difficulty := GameManager.get_difficulty(1000.0)
	_check(is_equal_approx(half_difficulty, 0.5), "get_difficulty() escala hasta 2000 m")
	GameManager.activate_powerup("magnet")
	_check(GameManager.has_powerup("magnet"), "activate_powerup() activa el power-up")
	_check(is_equal_approx(GameManager.get_time_left("magnet"), 8.0), "el imán dura 8 s")
	GameManager.reset()
	_check(not GameManager.has_powerup("magnet"), "reset() limpia los power-ups")
	GameManager.best_score = 1_000_000
	GameManager.hit()
	_check(GameManager.chef_close, "hit() acerca al chef")
	GameManager.invulnerable_timer = 0.0
	GameManager.hit()
	_check(GameManager.is_game_over, "un segundo golpe termina la partida")
	GameManager.reset()


func _test_reset_state() -> void:
	GameManager.reset()
	GameManager.distance = 900.0
	GameManager.announce_zone("Mazatlán")
	GameManager._combo = 3
	GameManager._last_sushi_ms = 123
	GameManager.reset()
	_check(GameManager._last_zone == "", "reset() limpia la última zona anunciada")
	_check(GameManager._last_zone_distance == -9999.0, "reset() limpia la distancia de la zona")
	_check(GameManager._combo == 0 and GameManager._last_sushi_ms == 0, "reset() limpia el combo")

	var events: Array[String] = []
	var callback := func(zone: String) -> void: events.append(zone)
	GameManager.zone_changed.connect(callback)
	GameManager.distance = 900.0
	GameManager.announce_zone("Mazatlán")
	GameManager.zone_changed.disconnect(callback)
	_check(events.size() == 1, "el aviso de zona se emite después de reset()")
	GameManager.reset()


func _test_player_input_guard() -> void:
	GameManager.reset()
	GameManager.hit()
	GameManager.invulnerable_timer = 0.0
	GameManager.hit()
	var scene := load("res://scenes/player/player.tscn") as PackedScene
	var player = scene.instantiate()
	player.set_script(load("res://scripts/player.gd"))
	add_child(player)
	var event := InputEventScreenDrag.new()
	event.position = Vector2(100.0, 300.0)
	player.set("is_swiping", true)
	player.set("swipe_start", Vector2(100.0, 100.0))
	player._input(event)
	_check(not bool(player.get("is_sliding")), "el jugador ignora gestos después de game over")
	player.queue_free()
	GameManager.reset()


func _test_audio_resources() -> void:
	_check(AudioManager.streams.has("jump"), "carga el sonido de salto")
	_check(AudioManager.streams.has("sushi"), "carga el sonido de sushi")
	_check(not AudioManager.streams.has("defeat"), "no existe un audio defeat")
	_check(MusicManager.streams.has("game"), "carga la música de juego")


func _test_scenes() -> void:
	for path in [
		"res://scenes/main.tscn",
		"res://scenes/ui/intro.tscn",
		"res://scenes/ui/cinematic.tscn",
		"res://scenes/ui/main_menu.tscn",
		"res://scenes/ui/loading_screen.tscn",
	]:
		_check(ResourceLoader.exists(path), "existe la escena " + path)
	var truck_path := "res://assets/models/Mazatlán/camion.glb"
	_check(ResourceLoader.exists(truck_path), "existe el modelo del camión")
