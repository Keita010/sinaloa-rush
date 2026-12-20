class_name PoolSet
extends Node
## Registro central de ObjectPool por clave. Los nodos de escena piden su pool
## por clave y el prewarm se hace una sola vez.

const SUSHI_KEY := "sushi"
const PALM_KEY := "prop:palm"
const ROCKS_KEY := "prop:rocks"

var _pools := {}


static func obstacle_key(type: int) -> String:
	return "obstacle:%d" % type


static func powerup_key(id: String) -> String:
	return "powerup:" + id


func register(
	key: String,
	scene: PackedScene,
	prewarm: int,
	before_add: Callable = Callable()
) -> ObjectPool:
	if _pools.has(key):
		return _pools[key]
	if scene == null:
		push_warning("PoolSet: falta la escena para el pool '%s'" % key)
		return null
	var pool := ObjectPool.new()
	pool.name = "Pool_" + key.replace(":", "_")
	add_child(pool)
	pool.setup(scene, prewarm, before_add)
	_pools[key] = pool
	return pool


func get_pool(key: String) -> ObjectPool:
	return _pools.get(key) as ObjectPool


func has_pool(key: String) -> bool:
	return _pools.has(key)


func acquire(key: String) -> Node3D:
	var pool := get_pool(key)
	if pool == null:
		push_warning("PoolSet: no existe el pool '%s'" % key)
		return null
	return pool.acquire()


func release(key: String, item: Node3D) -> void:
	var pool := get_pool(key)
	if pool != null:
		pool.release(item)
	elif is_instance_valid(item):
		item.queue_free()


func release_item(item: Node3D) -> void:
	ObjectPool.give_back(item)


func keys() -> Array:
	return _pools.keys()
