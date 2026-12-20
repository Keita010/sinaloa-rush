extends Area3D

enum Type { MAGNET, CHILI, FLY }

const MODELS := {
	Type.MAGNET: preload("res://assets/Particulas/tenedor/tenedor/power_up_tenedor.tscn"),
	Type.CHILI: preload("res://assets/Particulas/chile/chile/power_up_chile.tscn"),
	Type.FLY: preload("res://assets/models/Coleccionables/Camioneta.glb"),
}

const SCALES := {
	Type.MAGNET: 2.0,
	Type.CHILI: 2.0,
	Type.FLY: 1.0,
}

@export var type: Type = Type.MAGNET

var time := 0.0
var visual: Node3D


func _ready() -> void:
	var id := PowerUps.id_for_index(type)
	if id == "" or not MODELS.has(type) or not SCALES.has(type):
		push_warning("PowerUp: tipo inválido: %s" % str(type))
		visible = false
		set_process(false)
		set_deferred("monitoring", false)
		return
	visual = Node3D.new()
	add_child(visual)

	var model := MODELS[type].instantiate() as Node3D
	model.scale = Vector3.ONE * SCALES[type]
	visual.add_child(model)

	var shape := SphereShape3D.new()
	shape.radius = 0.7
	var collision := CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)

	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	time += delta
	visual.rotate_y(2.5 * delta)
	visual.position.y = sin(time * 3.0) * 0.12


func _on_body_entered(body: Node3D) -> void:
	if not visible or not body.is_in_group("player"):
		return
	var id := PowerUps.id_for_index(type)
	if id == "":
		return
	GameManager.activate_powerup(id)
	# El tramo conserva la propiedad del nodo y lo devuelve al pool al reciclarse.
	pool_release.call_deferred()


func pool_acquire() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT


func pool_release() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
