extends Node
## Fachada de estado de la partida. Conserva las señales, métodos, constantes y
## campos públicos que consumen HUD, jugador, cámara, chef y pruebas; la lógica
## pura vive en RunState y la persistencia en SaveStore.

signal sushi_changed(total: int)
signal game_over
signal player_hit
signal zone_changed(zone_name: String)
signal powerup_started(type: String)
signal powerup_ended(type: String)
signal sushi_collected(total: int, combo: int)
signal run_started
signal run_reset

const START_SPEED := RunState.START_SPEED
const MAX_SPEED := RunState.MAX_SPEED
const ACCELERATION := RunState.ACCELERATION
const SUSHI_POINTS := RunState.SUSHI_POINTS
const SAVE_PATH := "user://save.cfg"
const COMBO_WINDOW_MS := RunState.COMBO_WINDOW_MS
const CHEF_CLOSE_TIME := RunState.CHEF_CLOSE_TIME
const INVULNERABLE_TIME := RunState.INVULNERABLE_TIME
const HIT_SLOWDOWN := RunState.HIT_SLOWDOWN
const POWERUP_DURATIONS := PowerUps.DURATIONS
const FLY_SPEED_MULTIPLIER := RunState.FLY_SPEED_MULTIPLIER
const DIFFICULTY_MAX_DISTANCE := RunState.DIFFICULTY_MAX_DISTANCE

var _run := RunState.new()
var _store: SaveStore
var run_active := false
var best_score := 0
var save_path := SAVE_PATH

var sushis: int:
	get:
		return _run.sushis
	set(value):
		_run.sushis = value
var is_game_over: bool:
	get:
		return _run.is_game_over
	set(value):
		_run.is_game_over = value
var speed: float:
	get:
		return _run.speed
	set(value):
		_run.speed = value
var distance: float:
	get:
		return _run.distance
	set(value):
		_run.distance = value
var chef_close: bool:
	get:
		return _run.chef_close
	set(value):
		_run.chef_close = value
var chef_timer: float:
	get:
		return _run.chef_timer
	set(value):
		_run.chef_timer = value
var invulnerable_timer: float:
	get:
		return _run.invulnerable_timer
	set(value):
		_run.invulnerable_timer = value
var powerup_timers: Dictionary:
	get:
		return _run.powerup_timers
	set(value):
		_run.powerup_timers = value
var speed_boost: float:
	get:
		return _run.speed_boost
	set(value):
		_run.speed_boost = value
var _combo: int:
	get:
		return _run._combo
	set(value):
		_run._combo = value
var _last_sushi_ms: int:
	get:
		return _run._last_sushi_ms
	set(value):
		_run._last_sushi_ms = value
var _last_zone: String:
	get:
		return _run._last_zone
	set(value):
		_run._last_zone = value
var _last_zone_distance: float:
	get:
		return _run._last_zone_distance
	set(value):
		_run._last_zone_distance = value


func _ready() -> void:
	_store = SaveStore.new(save_path)
	_load_best()


func _process(delta: float) -> void:
	if not run_active or is_game_over:
		return
	var ended := _run.tick(delta)
	for type in ended:
		powerup_ended.emit(type)


func start_run() -> void:
	reset()
	run_active = true
	run_started.emit()


func get_score() -> int:
	return _run.get_score()


func _get_store() -> SaveStore:
	if _store == null or _store.path != save_path:
		_store = SaveStore.new(save_path)
	return _store


func _save_best() -> void:
	var err := _get_store().save_section("score", {"best": best_score})
	if err != OK:
		push_warning("No se pudo guardar el mejor puntaje (%s)" % error_string(err))


func _load_best() -> void:
	var data := _get_store().load_section("score", {"best": 0})
	var saved = data.get("best", 0)
	if typeof(saved) in [TYPE_INT, TYPE_FLOAT]:
		best_score = maxi(int(saved), 0)


func add_sushi(amount := 1) -> void:
	var combo := _run.add_sushi(amount, Time.get_ticks_msec())
	sushi_collected.emit(sushis, combo)
	sushi_changed.emit(sushis)


func reset() -> void:
	run_active = false
	_run.reset()
	sushi_changed.emit(sushis)
	run_reset.emit()


func end_game() -> void:
	if is_game_over:
		return
	_run.finish()
	run_active = false
	if get_score() > best_score:
		best_score = get_score()
		_save_best()
	game_over.emit()


func hit() -> void:
	match _run.hit():
		RunState.HIT_CHEF_CLOSE:
			player_hit.emit()
		RunState.HIT_GAME_OVER:
			end_game()


func activate_powerup(type: String) -> bool:
	if not _run.activate_powerup(type):
		push_warning("Power-up desconocido: %s" % type)
		return false
	powerup_started.emit(type)
	return true


func has_powerup(type: String) -> bool:
	return _run.has_powerup(type)


func get_time_left(type: String) -> float:
	return _run.get_time_left(type)


func get_current_speed() -> float:
	return _run.get_current_speed()


func announce_zone(zone_name: String) -> void:
	if _run.announce_zone(zone_name):
		zone_changed.emit(zone_name)


func get_difficulty(dist: float) -> float:
	return _run.get_difficulty(dist)
