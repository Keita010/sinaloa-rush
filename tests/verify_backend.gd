extends Node

const TEST_SAVE := "user://verify_backend_save.cfg"

var _passed := 0
var _failed := 0


func _ready() -> void:
	_test_powerups()
	_test_run_state()
	_test_save_store()
	_test_zone_schedule()
	_test_track_director()
	_test_animation_loader()
	_test_chef_without_player()
	_test_invalid_powerup()
	_test_pool_set()
	_test_game_manager_facade()
	_test_game_flow()
	_remove_file(TEST_SAVE)
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + message)


func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _test_powerups() -> void:
	_check(PowerUps.IDS.size() == 3, "el catálogo tiene tres poderes")
	_check(PowerUps.is_valid("magnet") and PowerUps.is_valid("chili") and PowerUps.is_valid("fly"), "los ids del catálogo son válidos")
	_check(not PowerUps.is_valid("inventado"), "is_valid() rechaza ids desconocidos")
	_check(is_equal_approx(PowerUps.duration("magnet"), 8.0), "el imán dura 8 s en el catálogo")
	_check(is_equal_approx(PowerUps.duration("fly"), 6.0), "el vuelo dura 6 s en el catálogo")
	_check(PowerUps.index_of("chili") == 1, "index_of() devuelve el índice de pool")
	_check(PowerUps.id_for_index(2) == "fly" and PowerUps.id_for_index(1) == "chili", "id_for_index() mapea índice a id")
	_check(PowerUps.id_for_index(-1) == "" and PowerUps.id_for_index(99) == "", "id_for_index() rechaza índices fuera de rango")
	_check(PowerUps.sfx("magnet") == "powerup_magnet" and PowerUps.sfx("otro") == "", "sfx() mapea el sonido del poder")
	_check(PowerUps.pool_key("fly") == "powerup:fly", "pool_key() genera la clave del pool")


func _test_run_state() -> void:
	var s := RunState.new()
	_check(s.speed == RunState.START_SPEED and s.distance == 0.0 and not s.is_game_over, "RunState inicia limpio")
	s.tick(1.0)
	_check(s.speed > RunState.START_SPEED and s.distance > 10.0, "tick() acelera y suma distancia")
	s.reset()
	_check(s.add_sushi(1, 1000) == 0 and s.sushis == 1, "el primer sushi no tiene combo")
	_check(s.add_sushi(1, 1300) == 1, "el segundo sushi dentro de 600 ms sube el combo")
	_check(s.add_sushi(1, 2000) == 0, "el combo se corta tras la ventana de 600 ms")
	_check(s.get_score() == 30, "get_score() suma sushis * 10")

	s.reset()
	s.distance = 2000.0
	_check(s.hit() == RunState.HIT_CHEF_CLOSE, "el primer golpe acerca al chef")
	_check(s.chef_close and is_equal_approx(s.chef_timer, RunState.CHEF_CLOSE_TIME * 2.0), "el tiempo del chef escala con la dificultad")
	_check(s.hit() == RunState.HIT_IGNORED, "el golpe durante la invulnerabilidad se ignora")
	s.invulnerable_timer = 0.0
	_check(s.hit() == RunState.HIT_GAME_OVER, "el segundo golpe devuelve game_over")
	_check(not s.is_game_over, "hit() no marca is_game_over por sí solo")
	s.finish()
	_check(s.is_game_over, "finish() marca is_game_over")
	_check(s.hit() == RunState.HIT_IGNORED, "una partida terminada ignora golpes")

	s.reset()
	_check(s.activate_powerup("fly"), "activate_powerup() acepta un poder válido")
	_check(s.has_powerup("fly") and is_equal_approx(s.get_time_left("fly"), 6.0), "el vuelo queda activo 6 s")
	_check(s.hit() == RunState.HIT_IGNORED, "el vuelo ignora los golpes")
	var ended := s.tick(6.1)
	_check(ended.has("fly") and not s.has_powerup("fly"), "tick() termina el vuelo y lo reporta")
	_check(is_equal_approx(s.invulnerable_timer, RunState.INVULNERABLE_TIME), "al terminar el vuelo hay invulnerabilidad")
	s.tick(1.6)
	_check(s.invulnerable_timer == 0.0, "la invulnerabilidad se limita a cero")
	_check(not s.activate_powerup("inventado"), "activate_powerup() rechaza tipos desconocidos")
	_check(not s.powerup_timers.has("inventado"), "el estado no guarda claves desconocidas")

	s.reset()
	s.hit()
	s.invulnerable_timer = 0.0
	s.chef_timer = 0.1
	s.tick(0.2)
	_check(not s.chef_close and s.chef_timer == 0.0, "el chef se rinde cuando vence su temporizador")

	s.reset()
	s.distance = 100.0
	_check(s.announce_zone("Mazatlán"), "la primera zona se anuncia")
	s.distance = 200.0
	_check(not s.announce_zone("Mazatlán"), "la misma zona no se repite antes de 500 m")
	s.distance = 650.0
	_check(s.announce_zone("Mazatlán"), "la misma zona se repite tras 500 m")
	_check(s.announce_zone("Campo"), "una zona distinta se anuncia de inmediato")
	s.reset()
	_check(s._last_zone == "" and s._last_zone_distance == -9999.0, "reset() limpia la zona anunciada")


func _test_save_store() -> void:
	_remove_file(TEST_SAVE)
	var store := SaveStore.new(TEST_SAVE)
	_check(store.load_section("score", {"best": 0})["best"] == 0, "load_section() usa el valor por defecto si no hay archivo")
	_check(store.save_section("score", {"best": 120}) == OK, "save_section() crea el archivo")
	_check(store.save_section("audio", {"Master": 0.5}) == OK, "save_section() añade otra sección")
	_check(store.load_section("score", {"best": 0})["best"] == 120, "load_section() recupera el valor guardado")
	_check(is_equal_approx(float(store.load_section("audio", {"Master": 1.0})["Master"]), 0.5), "load_section() conserva otras secciones")

	var cfg := ConfigFile.new()
	cfg.load(TEST_SAVE)
	cfg.set_value("score", "best", "corrupto")
	cfg.save(TEST_SAVE)
	_check(store.load_section("score", {"best": 0})["best"] == 0, "load_section() descarta valores con tipo inválido")

	var empty := SaveStore.new("")
	_check(empty.save_section("x", {"a": 1}) == ERR_INVALID_PARAMETER, "save_section() rechaza una ruta vacía")
	_check(empty.load_section("x", {"a": 2})["a"] == 2, "load_section() devuelve defaults con ruta vacía")
	_remove_file(TEST_SAVE)


func _test_zone_schedule() -> void:
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 42
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 42
	var a := ZoneSchedule.new(rng_a)
	var b := ZoneSchedule.new(rng_b)
	var deterministic := true
	for i in 6:
		var ea := a.get_entry(i)
		var eb := b.get_entry(i)
		if ea["def"]["id"] != eb["def"]["id"] or not is_equal_approx(ea["end"], eb["end"]):
			deterministic = false
	_check(deterministic, "ZoneSchedule es determinista con la misma semilla")
	_check(a.get_entry(0)["def"]["id"] == ZoneCatalog.CAMPO_ID, "el calendario empieza en Campo")
	_check(a.get_entry(1)["def"]["id"] == ZoneCatalog.MAZATLAN_ID, "la segunda zona es Mazatlán")
	_check(a.get_entry(2)["def"]["id"] == ZoneCatalog.CAMPO_ID, "la tercera zona vuelve a Campo")
	var contiguous := true
	var snapped := true
	for i in 5:
		var e := a.get_entry(i)
		var nxt := a.get_entry(i + 1)
		var length := float(e["end"]) - float(e["start"])
		if not is_equal_approx(float(e["end"]), float(nxt["start"])):
			contiguous = false
		if fmod(length, ZoneSchedule.LENGTH_STEP) != 0.0 or length < 400.0 or length > 960.0:
			snapped = false
	_check(contiguous, "las zonas del calendario son contiguas")
	_check(snapped, "las longitudes están ajustadas a múltiplos de 40 m")
	_check(a.zone_at(0.0)["id"] == ZoneCatalog.CAMPO_ID, "zone_at(0) devuelve Campo")
	var far := a.zone_at(5000.0)
	_check(far.has("id") and a.entry_count() > 3, "zone_at() extiende el calendario hacia adelante")
	_check(ZoneCatalog.get_zone(ZoneCatalog.MAZATLAN_ID)["name"] == "Mazatlán", "ZoneCatalog conserva el nombre visible")


func _test_track_director() -> void:
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 7
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 7
	var a := TrackDirector.new(2, 10, 1000.0, rng_a)
	var b := TrackDirector.new(2, 10, 1000.0, rng_b)
	var same := true
	var intro_ok := true
	for i in 20:
		var ca := a.choose(0.8, float(i) * 40.0, i)
		var cb := b.choose(0.8, float(i) * 40.0, i)
		if ca["pattern"]["name"] != cb["pattern"]["name"] or ca["is_fly"] != cb["is_fly"]:
			same = false
		if i < 2:
			var p: Dictionary = ca["pattern"]
			if ca["is_fly"] or int(p["tier"]) != 0 or bool(p["obstacles"]):
				intro_ok = false
	_check(same, "TrackDirector es determinista con la misma semilla")
	_check(intro_ok, "la introducción usa patrones suaves sin obstáculos ni vuelo")

	var rng_c := RandomNumberGenerator.new()
	rng_c.seed = 99
	var c := TrackDirector.new(0, 0, 1000.0, rng_c)
	c.on_powerup_started("fly", 0.0)
	_check(is_equal_approx(c.get_fly_lock_until(), 1000.0), "on_powerup_started() fija el bloqueo de vuelo")
	_check(not c.choose(0.9, 500.0, 50)["is_fly"], "el vuelo no sale antes del bloqueo")
	var saw_fly := false
	for i in 60:
		if c.choose(0.9, 1500.0, 50 + i)["is_fly"]:
			saw_fly = true
			break
	_check(saw_fly, "el vuelo aparece cuando pasa el bloqueo y la dificultad es alta")
	c.reset()
	_check(is_equal_approx(c.get_fly_lock_until(), 0.0), "reset() limpia el bloqueo de vuelo")

	var p_rng := RandomNumberGenerator.new()
	p_rng.seed = 11
	var t_rng := RandomNumberGenerator.new()
	t_rng.seed = 11
	_check(
		TrackPatterns.pick(0.8, 3, [], true, true, p_rng)["name"]
		== TrackPatterns.pick(0.8, 3, [], true, true, t_rng)["name"],
		"TrackPatterns.pick() acepta un RNG inyectable"
	)


func _test_animation_loader() -> void:
	var ap := AnimationPlayer.new()
	AnimationLoader.add_missing_animations(
		ap,
		{"jump": load("res://assets/models/player/PirataJump.anim")},
		{"jump": Animation.LOOP_LINEAR}
	)
	_check(ap.has_animation_library(&"") and ap.has_animation("jump"), "AnimationLoader crea la librería y añade animaciones")
	_check(ap.get_animation("jump").loop_mode == Animation.LOOP_LINEAR, "AnimationLoader aplica el loop a animaciones nuevas")
	ap.free()

	var existing := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	lib.add_animation("run", Animation.new())
	existing.add_animation_library("", lib)
	AnimationLoader.add_missing_animations(existing, {}, {"run": Animation.LOOP_LINEAR})
	_check(existing.get_animation("run").loop_mode == Animation.LOOP_LINEAR, "AnimationLoader aplica el loop a animaciones existentes")
	existing.free()


func _test_chef_without_player() -> void:
	var chef_scene := load("res://scenes/enemies/chef.tscn") as PackedScene
	var chef := chef_scene.instantiate()
	add_child(chef)
	var ap := chef.get("anim_player") as AnimationPlayer
	_check(ap != null, "el chef resuelve su AnimationPlayer aunque no tenga player asignado")
	_check(ap != null and ap.has_animation("idle"), "el chef carga la animación idle sin player")
	if ap != null and ap.has_animation("idle"):
		var idle := ap.get_animation("idle")
		_check(idle.loop_mode == Animation.LOOP_LINEAR, "la animación idle del chef es lineal")
		var hips_tracks := 0
		for i in idle.get_track_count():
			var bone := idle.track_get_path(i).get_concatenated_subnames()
			if bone.ends_with("Hips") and idle.track_get_type(i) in [
				Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D,
			]:
				hips_tracks += 1
		_check(hips_tracks == 0, "AnimationLoader quita las pistas de cadera del chef")
	remove_child(chef)
	chef.free()


func _test_invalid_powerup() -> void:
	GameManager.reset()
	var scene := load("res://scenes/collectibles/power_up.tscn") as PackedScene
	var pickup := scene.instantiate() as Area3D
	pickup.set("type", 99)
	add_child(pickup)
	_check(not pickup.visible and not pickup.is_processing(), "un power-up con tipo inválido queda desactivado")
	GameManager.reset()
	pickup.free()


func _test_pool_set() -> void:
	_remove_file(TEST_SAVE)
	var pool_set := PoolSet.new()
	add_child(pool_set)
	var scene := load("res://scenes/collectibles/sushi.tscn") as PackedScene
	var pool := pool_set.register(PoolSet.SUSHI_KEY, scene, 1)
	_check(pool != null and pool_set.has_pool(PoolSet.SUSHI_KEY), "PoolSet registra un pool por clave")
	_check(pool_set.register(PoolSet.SUSHI_KEY, scene, 1) == pool, "register() reutiliza el pool existente")
	_check(pool_set.keys().has(PoolSet.SUSHI_KEY), "keys() lista las claves registradas")
	var first := pool_set.acquire(PoolSet.SUSHI_KEY)
	_check(first != null and first.visible and first.process_mode == Node.PROCESS_MODE_INHERIT, "acquire() activa el nodo")
	pool_set.release(PoolSet.SUSHI_KEY, first)
	_check(not first.visible and first.process_mode == Node.PROCESS_MODE_DISABLED, "release() desactiva y devuelve el nodo")
	var again := pool_set.acquire(PoolSet.SUSHI_KEY)
	_check(again == first, "el pool reutiliza el nodo liberado")
	var free_before := (pool.get("_free") as Array).size()
	var foreign := Node3D.new()
	pool.release(foreign)
	_check((pool.get("_free") as Array).size() == free_before, "release() ignora nodos de otro pool")
	foreign.free()
	pool_set.release(PoolSet.SUSHI_KEY, again)
	_check(pool_set.get_pool("no:existe") == null, "get_pool() devuelve null para claves ausentes")
	remove_child(pool_set)
	pool_set.free()


func _test_game_manager_facade() -> void:
	var original_path := GameManager.save_path
	var original_best := GameManager.best_score
	_remove_file(TEST_SAVE)
	GameManager.save_path = TEST_SAVE
	GameManager.best_score = 0
	GameManager.reset()

	_check(not GameManager.run_active, "reset() deja la partida inactiva")
	GameManager.distance = 10.0
	GameManager._process(1.0)
	_check(is_equal_approx(GameManager.distance, 10.0), "_process() no avanza si no hay partida activa")
	GameManager.start_run()
	_check(GameManager.run_active and GameManager.distance == 0.0, "start_run() activa y limpia la partida")
	GameManager._process(1.0)
	_check(GameManager.distance > 0.0 and GameManager.speed > GameManager.START_SPEED, "_process() avanza con partida activa")

	var started: Array[String] = []
	var ended: Array[String] = []
	var collected: Array = []
	var on_started := func(type: String) -> void: started.append(type)
	var on_ended := func(type: String) -> void: ended.append(type)
	var on_collected := func(total: int, combo: int) -> void: collected.append([total, combo])
	GameManager.powerup_started.connect(on_started)
	GameManager.powerup_ended.connect(on_ended)
	GameManager.sushi_collected.connect(on_collected)
	_check(GameManager.activate_powerup("fly"), "la fachada activa poderes válidos")
	_check(started == ["fly"], "la fachada reenvía powerup_started")
	GameManager._process(6.1)
	_check(ended.has("fly"), "la fachada reenvía powerup_ended al vencer el poder")
	GameManager.add_sushi()
	GameManager.add_sushi()
	_check(collected.size() == 2 and collected[0][0] == 1 and collected[1][0] == 2, "add_sushi() emite sushi_collected con el total")
	_check(collected.size() == 2 and collected[0][1] == 0 and collected[1][1] == 1, "add_sushi() reporta el combo en sushi_collected")
	GameManager.powerup_started.disconnect(on_started)
	GameManager.powerup_ended.disconnect(on_ended)
	GameManager.sushi_collected.disconnect(on_collected)

	GameManager.reset()
	GameManager.distance = 123.0
	var game_over_count := [0]
	var on_over := func() -> void: game_over_count[0] += 1
	GameManager.game_over.connect(on_over)
	GameManager.end_game()
	GameManager.end_game()
	GameManager.game_over.disconnect(on_over)
	_check(game_over_count[0] == 1, "end_game() es idempotente al emitir game_over")
	_check(GameManager.best_score == 123, "end_game() actualiza el récord")
	_check(FileAccess.file_exists(TEST_SAVE), "end_game() guarda el récord en la ruta configurada")
	_check(
		SaveStore.new(TEST_SAVE).load_section("score", {"best": 0})["best"] == 123,
		"el récord guardado se puede leer con SaveStore"
	)
	GameManager.best_score = 0
	GameManager._load_best()
	_check(GameManager.best_score == 123, "_load_best() restaura el récord desde disco")

	_remove_file(TEST_SAVE)
	GameManager.save_path = original_path
	GameManager.best_score = original_best
	GameManager.reset()


func _test_game_flow() -> void:
	GameManager.reset()
	GameFlow.pause()
	_check(not get_tree().paused, "GameFlow no pausa si no hay partida activa")
	GameManager.start_run()
	GameFlow.pause()
	_check(get_tree().paused and GameFlow.is_paused(), "GameFlow.pause() pausa el árbol")
	GameFlow.resume()
	_check(not get_tree().paused and not GameFlow.is_paused(), "GameFlow.resume() reanuda el árbol")
	GameFlow.toggle_pause()
	_check(GameFlow.is_paused(), "GameFlow.toggle_pause() pausa")
	GameFlow.toggle_pause()
	_check(not GameFlow.is_paused(), "GameFlow.toggle_pause() reanuda")
	GameManager.reset()
	_check(not get_tree().paused, "la pausa termina limpia tras reset()")
