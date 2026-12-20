extends Node

const SAVE_PATH := "user://settings.cfg"
const DEFAULTS := {"Master": 1.0, "Music": 1.0, "SFX": 1.0}

signal volume_changed(bus: String, value: float)

var volumes := DEFAULTS.duplicate()
var _store: SaveStore


func _ready() -> void:
	_store = SaveStore.new(SAVE_PATH)
	_load()
	for bus in volumes:
		_apply(bus)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()


func set_volume(bus: String, value: float) -> void:
	if not volumes.has(bus):
		push_warning("Bus de audio desconocido: %s" % bus)
		return
	volumes[bus] = clampf(value, 0.0, 1.0)
	_apply(bus)
	volume_changed.emit(bus, volumes[bus])


func get_volume(bus: String) -> float:
	return float(volumes.get(bus, 0.0))


func save() -> void:
	var err := _get_store().save_section("audio", volumes)
	if err != OK:
		push_warning("No se pudo guardar la configuración de audio (%s)" % error_string(err))


func _get_store() -> SaveStore:
	if _store == null:
		_store = SaveStore.new(SAVE_PATH)
	return _store


func _apply(bus: String) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx == -1:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(volumes[bus], 0.0001)))
	AudioServer.set_bus_mute(idx, volumes[bus] <= 0.001)


func _load() -> void:
	var data := _get_store().load_section("audio", DEFAULTS)
	for bus in DEFAULTS:
		var saved = data[bus]
		if typeof(saved) in [TYPE_INT, TYPE_FLOAT]:
			volumes[bus] = clampf(float(saved), 0.0, 1.0)
		else:
			volumes[bus] = DEFAULTS[bus]
