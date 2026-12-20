class_name ZoneSchedule
extends RefCounted
## Calendario de zonas con RNG inyectable. Alterna Campo y Mazatlán en tramos
## de longitud aleatoria y se extiende por delante de la distancia consultada.

const FIRST_CAMPO_LENGTH := Vector2(640.0, 960.0)
const CAMPO_LENGTH := Vector2(480.0, 880.0)
const MAZATLAN_LENGTH := Vector2(400.0, 720.0)
const LENGTH_STEP := 40.0
const SCHEDULE_MARGIN := 1500.0

var _sched: Array[Dictionary] = []
var _rng: RandomNumberGenerator


func _init(p_rng: RandomNumberGenerator = null) -> void:
	if p_rng != null:
		_rng = p_rng
	else:
		_rng = RandomNumberGenerator.new()
		_rng.randomize()
	reset()


func reset() -> void:
	_sched.clear()
	_add_zone(ZoneCatalog.CAMPO, FIRST_CAMPO_LENGTH, 0.0)


func zone_at(distance: float) -> Dictionary:
	_ensure(distance)
	for i in range(_sched.size() - 1, -1, -1):
		if distance >= float(_sched[i]["start"]):
			return _sched[i]["def"]
	return _sched[0]["def"]


func get_entry(i: int) -> Dictionary:
	if _sched.is_empty():
		_add_zone(ZoneCatalog.CAMPO, FIRST_CAMPO_LENGTH, 0.0)
	while _sched.size() <= i:
		_add_next()
	return _sched[i]


func entry_count() -> int:
	return _sched.size()


func _ensure(distance: float) -> void:
	if _sched.is_empty():
		_add_zone(ZoneCatalog.CAMPO, FIRST_CAMPO_LENGTH, 0.0)
	while float(_sched[_sched.size() - 1]["end"]) <= distance + SCHEDULE_MARGIN:
		_add_next()


func _add_next() -> void:
	var last: Dictionary = _sched[_sched.size() - 1]
	var last_def: Dictionary = last["def"]
	if last_def["id"] == ZoneCatalog.CAMPO_ID:
		_add_zone(ZoneCatalog.MAZATLAN, MAZATLAN_LENGTH, last["end"])
	else:
		_add_zone(ZoneCatalog.CAMPO, CAMPO_LENGTH, last["end"])


func _add_zone(zone_def: Dictionary, length_range: Vector2, start: float) -> void:
	var length := snappedf(_rng.randf_range(length_range.x, length_range.y), LENGTH_STEP)
	_sched.append({"def": zone_def, "start": start, "end": start + length})
