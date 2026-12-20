extends Node3D

const SUSHI_SCENE := preload("res://scenes/collectibles/sushi.tscn")
const OBSTACLE_SCENE := preload("res://scenes/world/obstacle.tscn")
const POWERUP_SCENE := preload("res://scenes/collectibles/power_up.tscn")

@export var segment_scene: PackedScene
@export var player: Node3D
@export var pools: PoolSet
# Debe coincidir con TrackPatterns.ROWS * TrackPatterns.ROW_LENGTH.
@export var segment_length := 40.0
@export var segments_ahead := 4
@export var despawn_distance := 20.0

@export_group("Pools")
@export var sushi_prewarm := 60
@export var obstacle_prewarm := 6
@export var powerup_prewarm := 2

@export_group("Ritmo")
@export_range(0.0, 1.0) var powerup_chance := 0.25
@export var intro_segments := 2
@export var fly_cooldown := 10
@export var fly_lockout_distance := 1000.0

var segments: Array[TrackSegment] = []
var next_z := 0.0
var spawned := 0

var sushi_pool: ObjectPool
var obstacle_pools := {}
var powerup_pools: Array[ObjectPool] = []
var director: TrackDirector

var _spare: Array[TrackSegment] = []


func _ready() -> void:
	add_to_group("track_manager")
	if pools == null:
		pools = PoolSet.new()
		pools.name = "Pools"
		add_child(pools)
	director = TrackDirector.new(intro_segments, fly_cooldown, fly_lockout_distance)
	GameManager.powerup_started.connect(_on_powerup_started)
	next_z = segment_length

	if OS.is_debug_build():
		for p in TrackPatterns.PATTERNS:
			for e in TrackPatterns.validate(p):
				push_error("Patrón '%s': %s" % [p["name"], e])

	sushi_pool = pools.register(PoolSet.SUSHI_KEY, SUSHI_SCENE, sushi_prewarm)
	for t in 5:
		var before := (func(n: Node, p_type: int) -> void: n.set("type", p_type)).bind(t)
		var amount := obstacle_prewarm if t < 2 else mini(obstacle_prewarm, 3)
		obstacle_pools[t] = pools.register(PoolSet.obstacle_key(t), OBSTACLE_SCENE, amount, before)
	for id in PowerUps.IDS:
		var index := PowerUps.index_of(id)
		var before := (func(n: Node, p_type: int) -> void: n.set("type", p_type)).bind(index)
		powerup_pools.append(pools.register(PowerUps.pool_key(id), POWERUP_SCENE, powerup_prewarm, before))


func _process(_delta: float) -> void:
	if player == null:
		return

	if segments.size() > 0:
		var first: TrackSegment = segments[0]
		var behind_limit := player.global_position.z + despawn_distance
		if first.global_position.z - segment_length > behind_limit:
			var old: TrackSegment = segments.pop_front()
			old.recycle()
			_spare.append(old)

	# Máximo un tramo por frame para evitar tirones al iniciar.
	if next_z > player.global_position.z - segments_ahead * segment_length:
		_spawn_segment()


func _spawn_segment() -> void:
	var seg: TrackSegment
	if _spare.is_empty():
		seg = segment_scene.instantiate() as TrackSegment
		add_child(seg)
		seg.setup_pools(sushi_pool, obstacle_pools, powerup_pools)
	else:
		seg = _spare.pop_back()
	seg.global_position = Vector3(0, 0, next_z)

	var dist := -next_z
	var difficulty := GameManager.get_difficulty(dist)
	var intro := spawned < intro_segments
	var choice := director.choose(difficulty, dist, spawned)
	var pattern: Dictionary = choice["pattern"]
	var is_fly: bool = choice["is_fly"]
	var placements := TrackPatterns.build_placements(pattern, bool(choice["mirrored"]))
	var zone := ZoneManager.zone_at(dist + segment_length * 0.5)
	seg.build(placements, zone, 0.0 if intro else powerup_chance, is_fly)

	segments.append(seg)
	next_z -= segment_length
	spawned += 1


func _on_powerup_started(type: String) -> void:
	if player:
		director.on_powerup_started(type, player.global_position.z)
