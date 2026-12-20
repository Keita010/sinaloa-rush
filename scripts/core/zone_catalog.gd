class_name ZoneCatalog
extends RefCounted
## Definiciones de las zonas del recorrido. Los nombres visibles se conservan.

const CAMPO_ID := "campo"
const MAZATLAN_ID := "mazatlan"

const CAMPO := {
	"id": CAMPO_ID,
	"name": "Campo", "announce": false, "style": "campo",
	"palms": false, "grass_density": 1.0,
	"ground": Color(0.354, 0.627, 0.191), "grass": Color(0.24, 0.50, 0.14),
	"sky_top": Color(0.2901961, 0.5647059, 0.8509804),
	"sky_horizon": Color(0.77254903, 0.8627451, 0.9254902),
	"sky_ground": Color(0.41960785, 0.56078434, 0.3529412),
}
const MAZATLAN := {
	"id": MAZATLAN_ID,
	"name": "Mazatlán", "announce": true, "style": "mazatlan",
	"palms": true, "grass_density": 0.3,
	"ground": Color("e8d3a2"), "grass": Color("c8a96a"),
	"sky_top": Color("3d9be0"), "sky_horizon": Color("ffeccc"), "sky_ground": Color("e0c994"),
	"road": "maza",
	"rocks": true,
}


static func get_zone(id: String) -> Dictionary:
	match id:
		MAZATLAN_ID:
			return MAZATLAN
		_:
			return CAMPO
