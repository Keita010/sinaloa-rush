extends Area3D

enum Type { LOW, HIGH, BLOCK, BLOCK2, TRUCK }

@export var type: Type = Type.LOW

const TRUCK_PATH := "res://assets/models/Mazatlán/camion.glb"
const TRUCK_CAST_SHADOWS := false  # ~21 superficies: conviene desactivarlas en móvil

const MODELS := {
	Type.LOW: preload("res://assets/models/Carretera/Cono.glb"),
	Type.HIGH: preload("res://assets/models/Carretera/SeñalConstruccion.glb"),
	Type.BLOCK: preload("res://assets/models/Carretera/CajaTrailer.glb"),
	Type.BLOCK2: preload("res://assets/models/Carretera/CajaBimbo.glb"),
}
const MODEL_SCALES := {
	Type.LOW: 1.5,
	Type.HIGH: 0.9,
	Type.BLOCK: 0.8,
	Type.BLOCK2: 0.55,
	Type.TRUCK: 1.0,
}
# El camión tiene el origen 1.17 m sobre su base y 0.47 m descentrado en Z (medido del .glb).
const MODEL_OFFSETS := {
	Type.TRUCK: Vector3(0.0, 1.17, 0.47),
}

const BLOCK_HEIGHT := 2.6
const TRUCK_HEIGHT := 2.2
const PLATFORM_THICKNESS := 0.2
const PLATFORM_FRONT_INSET := 0.3
const PLATFORM_SIDE_INSET := 0.1

static var _truck_scene: PackedScene


func _ready() -> void:
	var size := Vector3(1.8, 0.8, 0.8)
	var center_y := 0.4

	match type:
		Type.LOW:
			size = Vector3(1.8, 0.8, 0.8)
			center_y = 0.4
		Type.HIGH:
			size = Vector3(1.8, 1.0, 0.8)
			center_y = 1.5
		Type.BLOCK, Type.BLOCK2:
			size = Vector3(1.8, BLOCK_HEIGHT, 7)
			center_y = size.y / 2
		Type.TRUCK:
			size = Vector3(1.8, TRUCK_HEIGHT, 6.7)
			center_y = size.y / 2

	var s: float = MODEL_SCALES[type]
	var model := _get_scene().instantiate() as Node3D
	model.scale = Vector3.ONE * s
	if type == Type.BLOCK or type == Type.BLOCK2 or type == Type.TRUCK:
		var box := _aabb_under(model, model)
		if box.size.x > box.size.z:
			model.rotation_degrees.y += 90.0
	model.position = MODEL_OFFSETS.get(type, Vector3.ZERO) * s
	if type == Type.TRUCK and not TRUCK_CAST_SHADOWS:
		for g in model.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(model)
	# Centra el modelo en el suelo y en X/Z para que coincida con la colisión.
	if type != Type.HIGH:
		var b := _aabb_under(model, self)
		if b.size != Vector3.ZERO:
			model.position.y -= b.position.y
			if type != Type.LOW:
				model.position.x -= b.get_center().x
				model.position.z -= b.get_center().z

	var shape := BoxShape3D.new()
	shape.size = size * Vector3(0.9, 1.0, 0.9)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = center_y
	add_child(collision)
	if type == Type.BLOCK or type == Type.BLOCK2 or type == Type.TRUCK:
		_add_top_platform(size * Vector3(0.9, 1.0, 0.9))
	body_entered.connect(_on_body_entered)


func _aabb_under(model: Node3D, stop: Node) -> AABB:
	var result := AABB()
	var first := true
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := m as MeshInstance3D
		if mesh.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var n: Node = mesh
		while n != null and n != stop:
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var box := xf * mesh.get_aabb()
		result = box if first else result.merge(box)
		first = false
	return result


func _get_scene() -> PackedScene:
	if type == Type.TRUCK:
		if _truck_scene == null and ResourceLoader.exists(TRUCK_PATH):
			_truck_scene = load(TRUCK_PATH)
		if _truck_scene:
			return _truck_scene
		push_warning("Falta el camión en " + TRUCK_PATH + ": se usa CajaTrailer")
		return MODELS[Type.BLOCK]
	return MODELS[type]


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		GameManager.hit()


func _add_top_platform(zone_size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(
		zone_size.x - PLATFORM_SIDE_INSET * 2.0,
		PLATFORM_THICKNESS,
		zone_size.z - PLATFORM_FRONT_INSET
	)
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	body.position = Vector3(0.0, zone_size.y - PLATFORM_THICKNESS / 2.0, -PLATFORM_FRONT_INSET / 2.0)
	add_child(body)


func pool_acquire() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT


func pool_release() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
