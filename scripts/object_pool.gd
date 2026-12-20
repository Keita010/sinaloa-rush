class_name ObjectPool
extends Node3D

var scene: PackedScene
var _free: Array[Node3D] = []
# Se ejecuta antes de add_child(), cuando _ready() aún no corre.
var _before_add := Callable()


func setup(p_scene: PackedScene, prewarm := 0, before_add := Callable()) -> void:
	scene = p_scene
	_before_add = before_add
	for i in prewarm:
		_free.append(_create())


func acquire() -> Node3D:
	var item: Node3D = _free.pop_back() if not _free.is_empty() else _create()
	if item.has_method("pool_acquire"):
		item.call("pool_acquire")
	else:
		item.visible = true
		item.process_mode = Node.PROCESS_MODE_INHERIT
	return item


func release(item: Node3D) -> void:
	if not is_instance_valid(item) or _free.has(item):
		return
	if not item.has_meta("pool") or item.get_meta("pool") != self:
		return
	_hide(item)
	_free.append(item)


static func give_back(item: Node3D) -> void:
	if item.has_meta("pool"):
		var pool = item.get_meta("pool")
		if pool is ObjectPool:
			pool.release(item)
			return
	item.queue_free()


func _create() -> Node3D:
	var item := scene.instantiate() as Node3D
	item.set_meta("pool", self)
	if _before_add.is_valid():
		_before_add.call(item)
	add_child(item)
	_hide(item)
	return item


func _hide(item: Node3D) -> void:
	if item.has_method("pool_release"):
		item.call("pool_release")
	else:
		item.visible = false
		item.process_mode = Node.PROCESS_MODE_DISABLED
