extends Node

var _passed := 0
var _failed := 0


func _ready() -> void:
	_test_patterns()
	_test_theme()
	_test_game_state()
	_test_reset_state()
	_test_player_input_guard()
	_test_backend_hardening()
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
	_check(UITheme.TOUCH_MIN >= 126, "UITheme.TOUCH_MIN cubre al menos 48 dp en la base 1080")


func _test_game_state() -> void:
	var best_before := GameManager.best_score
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
	GameManager.best_score = best_before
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
	var anim_player := player.get("anim_player") as AnimationPlayer
	_check(anim_player != null and anim_player.has_animation("jump"), "el jugador carga la animación de salto")
	_check(anim_player != null and anim_player.has_animation("drive"), "el jugador carga la animación de manejo")
	var event := InputEventScreenDrag.new()
	event.position = Vector2(100.0, 300.0)
	player.set("is_swiping", true)
	player.set("swipe_start", Vector2(100.0, 100.0))
	player._input(event)
	_check(not bool(player.get("is_sliding")), "el jugador ignora gestos después de game over")
	_check(not bool(player.get("is_swiping")), "el jugador limpia is_swiping tras game over")
	player.queue_free()
	GameManager.reset()


func _test_backend_hardening() -> void:
	GameManager.reset()
	var started: Array[String] = []
	var on_started := func(type: String) -> void: started.append(type)
	GameManager.powerup_started.connect(on_started)
	GameManager.activate_powerup("inventado")
	GameManager.powerup_started.disconnect(on_started)
	_check(started.is_empty(), "activate_powerup() ignora tipos desconocidos")
	_check(not GameManager.has_powerup("inventado"), "has_powerup() devuelve false para tipos desconocidos")
	_check(is_equal_approx(GameManager.get_time_left("inventado"), 0.0), "get_time_left() devuelve 0 para tipos desconocidos")
	_check(not GameManager.powerup_timers.has("inventado"), "no se agregan claves desconocidas a los temporizadores")

	var master_before := SettingsManager.get_volume("Master")
	SettingsManager.set_volume("Master", 2.0)
	_check(is_equal_approx(SettingsManager.get_volume("Master"), 1.0), "set_volume() limita el volumen a 1.0")
	SettingsManager.set_volume("Master", -1.0)
	_check(is_equal_approx(SettingsManager.get_volume("Master"), 0.0), "set_volume() limita el volumen a 0.0")
	SettingsManager.set_volume("NoExiste", 0.5)
	_check(is_equal_approx(SettingsManager.get_volume("NoExiste"), 0.0), "get_volume() devuelve 0 para buses desconocidos")
	_check(not SettingsManager.volumes.has("NoExiste"), "set_volume() ignora buses desconocidos")
	SettingsManager.set_volume("Master", master_before)

	var jump_anim := AnimationLoader.find_animation(load("res://assets/models/player/PirataJump.anim"))
	_check(jump_anim is Animation, "AnimationLoader.find_animation() extrae una Animation directa")
	var player_scene := load("res://scenes/player/player.tscn") as PackedScene
	var player_anim := AnimationLoader.find_animation(player_scene)
	_check(player_anim != null, "AnimationLoader.find_animation() extrae una animación de una escena")

	GameManager.reset()
	GameManager.distance = 500.0
	GameManager.speed = GameManager.MAX_SPEED
	var game_root := Node3D.new()
	game_root.set_script(load("res://scripts/game_root.gd"))
	add_child(game_root)
	_check(
		GameManager.distance == 0.0 and is_equal_approx(GameManager.speed, GameManager.START_SPEED),
		"game_root.gd inicia la partida con el estado limpio"
	)
	game_root.queue_free()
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
		"res://scenes/ui/settings_menu.tscn",
		"res://scenes/ui/hud.tscn",
		"res://scenes/ui/loading_screen.tscn",
	]:
		_check(ResourceLoader.exists(path), "existe la escena " + path)
	var truck_path := "res://assets/models/Mazatlán/camion.glb"
	_check(ResourceLoader.exists(truck_path), "existe el modelo del camión")
	_check(ResourceLoader.exists("res://assets/fonts/BarlowCondensed-Bold.ttf"), "existe la fuente Barlow Condensed del tema")
