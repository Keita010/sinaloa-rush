class_name RunState
extends RefCounted
## Reglas puras de una partida: velocidad, distancia, sushis, combo, poderes,
## persecución del chef, invulnerabilidad y puntaje. Sin nodos, audio ni IO.

const START_SPEED := 10.0
const MAX_SPEED := 22.0
const ACCELERATION := 0.15
const SUSHI_POINTS := 10
const COMBO_WINDOW_MS := 600
const CHEF_CLOSE_TIME := 10.0
const INVULNERABLE_TIME := 1.5
const HIT_SLOWDOWN := 4.0
const FLY_SPEED_MULTIPLIER := 1.6
const DIFFICULTY_MAX_DISTANCE := 2000.0

const HIT_IGNORED := "ignored"
const HIT_CHEF_CLOSE := "chef_close"
const HIT_GAME_OVER := "game_over"

var sushis := 0
var is_game_over := false
var speed := START_SPEED
var distance := 0.0
var chef_close := false
var chef_timer := 0.0
var invulnerable_timer := 0.0
var powerup_timers := {}
var speed_boost := 1.0
var _combo := 0
var _last_sushi_ms := 0
var _sushi_seen := false
var _last_zone := ""
var _last_zone_distance := -9999.0


func _init() -> void:
	reset()


func reset() -> void:
	sushis = 0
	speed = START_SPEED
	distance = 0.0
	chef_close = false
	chef_timer = 0.0
	invulnerable_timer = 0.0
	is_game_over = false
	speed_boost = 1.0
	_combo = 0
	_last_sushi_ms = 0
	_sushi_seen = false
	_last_zone = ""
	_last_zone_distance = -9999.0
	for id in PowerUps.IDS:
		powerup_timers[id] = 0.0


## Avanza un paso de simulación y devuelve los poderes que terminaron en este tick.
func tick(delta: float) -> Array[String]:
	var ended: Array[String] = []
	if is_game_over:
		return ended
	speed = minf(speed + ACCELERATION * delta, MAX_SPEED)
	speed_boost = lerpf(
		speed_boost,
		FLY_SPEED_MULTIPLIER if has_powerup(PowerUps.FLY) else 1.0,
		2.0 * delta
	)
	distance += get_current_speed() * delta
	if invulnerable_timer > 0.0:
		invulnerable_timer = maxf(invulnerable_timer - delta, 0.0)
	if chef_close:
		chef_timer -= delta
		if chef_timer <= 0.0:
			chef_close = false
			chef_timer = 0.0
	for id in PowerUps.IDS:
		if powerup_timers[id] > 0.0:
			powerup_timers[id] -= delta
			if powerup_timers[id] <= 0.0:
				powerup_timers[id] = 0.0
				ended.append(id)
				if id == PowerUps.FLY:
					invulnerable_timer = INVULNERABLE_TIME
	return ended


func get_score() -> int:
	return int(distance) + sushis * SUSHI_POINTS


## Suma sushi y devuelve el combo resultante (0 = primer sushi o combo vencido).
func add_sushi(amount: int, now_ms: int) -> int:
	sushis += amount
	var in_window := _sushi_seen and now_ms - _last_sushi_ms <= COMBO_WINDOW_MS
	_combo = _combo + 1 if in_window else 0
	_last_sushi_ms = now_ms
	_sushi_seen = true
	return _combo


## Devuelve HIT_IGNORED, HIT_CHEF_CLOSE o HIT_GAME_OVER. No marca is_game_over:
## el llamador debe invocar finish() al recibir HIT_GAME_OVER.
func hit() -> String:
	if is_game_over or invulnerable_timer > 0.0 or has_powerup(PowerUps.FLY):
		return HIT_IGNORED
	if chef_close:
		return HIT_GAME_OVER
	chef_close = true
	chef_timer = CHEF_CLOSE_TIME * (1.0 + get_difficulty(distance))
	invulnerable_timer = INVULNERABLE_TIME
	speed = maxf(speed - HIT_SLOWDOWN, START_SPEED)
	return HIT_CHEF_CLOSE


func finish() -> void:
	is_game_over = true


func activate_powerup(type: String) -> bool:
	if not PowerUps.is_valid(type):
		return false
	powerup_timers[type] = PowerUps.duration(type)
	if type == PowerUps.FLY:
		chef_close = false
		chef_timer = 0.0
	return true


func has_powerup(type: String) -> bool:
	return powerup_timers.has(type) and powerup_timers[type] > 0.0


func get_time_left(type: String) -> float:
	return float(powerup_timers.get(type, 0.0))


func get_current_speed() -> float:
	return speed * speed_boost


## Devuelve true si la zona debe anunciarse (evita repetir la misma zona antes de 500 m).
func announce_zone(zone_name: String) -> bool:
	if zone_name == _last_zone and distance - _last_zone_distance < 500.0:
		return false
	_last_zone = zone_name
	_last_zone_distance = distance
	return true


func get_difficulty(dist: float) -> float:
	return clampf(dist / DIFFICULTY_MAX_DISTANCE, 0.0, 1.0)
