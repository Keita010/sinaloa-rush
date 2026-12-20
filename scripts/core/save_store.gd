class_name SaveStore
extends RefCounted
## Envoltorio de ConfigFile con ruta inyectable, valores por defecto y errores reportados.

var path: String


func _init(p_path: String = "") -> void:
	path = p_path


func load_section(section: String, defaults: Dictionary) -> Dictionary:
	var result := defaults.duplicate(true)
	if path == "":
		return result
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return result
	for key in defaults:
		var fallback = defaults[key]
		var saved = cfg.get_value(section, key, fallback)
		if _compatible(saved, fallback):
			result[key] = saved
	return result


func save_section(section: String, values: Dictionary) -> Error:
	if path == "":
		return ERR_INVALID_PARAMETER
	var cfg := ConfigFile.new()
	# Conserva otras secciones si el archivo ya existía; si no existe, se crea.
	cfg.load(path)
	for key in values:
		cfg.set_value(section, key, values[key])
	return cfg.save(path)


static func _compatible(saved: Variant, fallback: Variant) -> bool:
	if typeof(fallback) in [TYPE_INT, TYPE_FLOAT]:
		return typeof(saved) in [TYPE_INT, TYPE_FLOAT]
	return typeof(saved) == typeof(fallback)
