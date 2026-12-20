class_name TrackDirector
extends RefCounted
## Política de selección de patrones con estado y RNG inyectables.

var intro_segments: int
var fly_cooldown: int
var fly_lockout_distance: float

var _rng: RandomNumberGenerator
var _recent: Array[String] = []
var _hard_streak := 0
var _since_fly := 99
var _recent_fly: Array[String] = []
var _fly_lock_until := 0.0


func _init(
	p_intro_segments: int = 2,
	p_fly_cooldown: int = 10,
	p_fly_lockout_distance: float = 1000.0,
	p_rng: RandomNumberGenerator = null
) -> void:
	intro_segments = p_intro_segments
	fly_cooldown = p_fly_cooldown
	fly_lockout_distance = p_fly_lockout_distance
	if p_rng != null:
		_rng = p_rng
	else:
		_rng = RandomNumberGenerator.new()
		_rng.randomize()


func reset() -> void:
	_recent.clear()
	_recent_fly.clear()
	_hard_streak = 0
	_since_fly = 99
	_fly_lock_until = 0.0


## Elige el patrón del siguiente tramo y actualiza el estado de la racha.
func choose(difficulty: float, distance: float, spawned: int) -> Dictionary:
	var intro := spawned < intro_segments
	# Tras 2 tramos difíciles seguidos, uno suave.
	var max_tier := 0 if intro else (1 if _hard_streak >= 2 else 3)
	# Los patrones densos (con camioneta) no salen en la intro ni seguidos.
	var allow_fly := (
		not intro
		and _since_fly >= fly_cooldown
		and distance >= _fly_lock_until
	)
	var recent_names: Array = []
	recent_names.append_array(_recent)
	recent_names.append_array(_recent_fly)
	var pattern := TrackPatterns.pick(
		difficulty,
		max_tier,
		recent_names,
		not intro,
		allow_fly,
		_rng
	)
	var is_fly: bool = pattern.get("fly", false)
	_since_fly = 0 if is_fly else _since_fly + 1
	if is_fly:
		_recent_fly.append(String(pattern["name"]))
		if _recent_fly.size() > 4:
			_recent_fly.pop_front()
	_hard_streak = _hard_streak + 1 if int(pattern["tier"]) >= 2 else 0
	_recent.append(String(pattern["name"]))
	if _recent.size() > 2:
		_recent.pop_front()
	return {
		"pattern": pattern,
		"is_fly": is_fly,
		"mirrored": _rng.randf() < 0.5,
	}


func on_powerup_started(type: String, player_z: float) -> void:
	if type == PowerUps.FLY:
		_fly_lock_until = -player_z + fly_lockout_distance


func get_fly_lock_until() -> float:
	return _fly_lock_until
