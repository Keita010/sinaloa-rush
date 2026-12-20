class_name PowerUps
extends RefCounted
## Catálogo único de poderes: id, duración, índice de pool, sonido y peso de aparición.

const MAGNET := "magnet"
const CHILI := "chili"
const FLY := "fly"
const IDS: Array[String] = [MAGNET, CHILI, FLY]
const DURATIONS := {MAGNET: 8.0, CHILI: 8.0, FLY: 6.0}
const SFX := {
	MAGNET: "powerup_magnet",
	CHILI: "powerup_chili",
	FLY: "powerup_fly",
}
## Pesos por tipo en el orden de IDS: tenedor, chile y camioneta; la camioneta no sale suelta.
const SPAWN_WEIGHTS := [50.0, 50.0, 0.0]


static func is_valid(id: String) -> bool:
	return DURATIONS.has(id)


static func duration(id: String) -> float:
	return float(DURATIONS.get(id, 0.0))


static func index_of(id: String) -> int:
	return IDS.find(id)


static func id_for_index(index: int) -> String:
	if index < 0 or index >= IDS.size():
		return ""
	return IDS[index]


static func sfx(id: String) -> String:
	return str(SFX.get(id, ""))


static func pool_key(id: String) -> String:
	return "powerup:" + id
