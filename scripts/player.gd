extends CharacterBody3D

const LANE_WIDTH := 2.0
const LANE_CHANGE_SPEED := 12.0
const JUMP_VELOCITY := 8.0
const GRAVITY := 25.0
const SWIPE_THRESHOLD := 50.0
const SLIDE_DURATION := 0.4
const NORMAL_HEIGHT := 1.8
const SLIDE_HEIGHT := 0.9
const FAST_FALL_SPEED := -20.0
const CHILI_JUMP_MULTIPLIER := 1.5
const FLY_HEIGHT := 4.0
const AIR_SUSHI_SPACING := 2.0
const AIR_SUSHI_AHEAD := 30.0
const SUSHI_SCENE := preload("res://scenes/collectibles/sushi.tscn")
const FLY_CAR_SCENE := preload("res://assets/models/Coleccionables/Camioneta.glb")
const RUN_ANIM := "mixamo_com"
const ANIM_FILES := {
	"jump": preload("res://assets/models/player/PirataJump.anim"),
	"slide": preload("res://assets/models/player/PirataSlide.anim"),
	"hit": preload("res://assets/models/player/PirataHit.anim"),
	"defeat": preload("res://assets/models/player/PirataLose.anim"),
	"drive": preload("res://assets/models/player/PirataDrive.anim"),
}

const SMOKE_SCENE := preload("res://assets/Particulas/humo/humo/humo.tscn")
const SMOKE_POSITION := Vector3(0, 0.4, 1.8)
const ENGINE_SOUND := preload("res://assets/audio/motor.mp3")
const ENGINE_VOLUME_DB := -12.0

var current_lane := 1
var swipe_start := Vector2.ZERO
var is_swiping := false
var is_sliding := false
var slide_timer := 0.0
var car_visual: Node3D
var smoke: GPUParticles3D
var engine: AudioStreamPlayer
var anim_player: AnimationPlayer
var current_anim := ""
var hit_anim_timer := 0.0
var jump_air_time := 0.7
var air_lane := 1
var air_distance := 0.0
var air_count := 0
var sushi_pool: ObjectPool
var _tutorial_timer: Timer
var _hint_shown := false

@export var pools: PoolSet

@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var visual: Node3D = $Visual


func _ready() -> void:
	car_visual = Node3D.new()
	car_visual.position = Vector3(0.1, 0.3, 0.1)
	car_visual.visible = false
	add_child(car_visual)
	var car := FLY_CAR_SCENE.instantiate() as Node3D
	car.rotation_degrees.y = -90.0
	car_visual.add_child(car)

	_tutorial_timer = Timer.new()
	_tutorial_timer.one_shot = true
	_tutorial_timer.wait_time = 0.5
	_tutorial_timer.timeout.connect(_show_tutorial_hint)
	add_child(_tutorial_timer)
	_tutorial_timer.start()
	smoke = SMOKE_SCENE.instantiate() as GPUParticles3D
	smoke.position = SMOKE_POSITION
	smoke.emitting = false
	var pm := smoke.process_material as ParticleProcessMaterial
	if pm:
		pm.direction = Vector3(0, 0.2, 1)
		pm.spread = 15.0
		pm.initial_velocity_min = 2.0
		pm.initial_velocity_max = 3.0
	car_visual.add_child(smoke)

	engine = AudioStreamPlayer.new()
	engine.stream = ENGINE_SOUND
	engine.bus = "SFX"
	engine.volume_db = ENGINE_VOLUME_DB
	add_child(engine)

	anim_player = visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		AnimationLoader.add_missing_animations(
			anim_player,
			ANIM_FILES,
			{"drive": Animation.LOOP_LINEAR, RUN_ANIM: Animation.LOOP_LINEAR}
		)
	GameManager.player_hit.connect(_on_player_hit)


func _show_tutorial_hint() -> void:
	if _hint_shown or not is_inside_tree() or GameManager.is_game_over:
		return
	_hint_shown = true
	add_child(TutorialHint.new())


func _process(delta: float) -> void:
	var flying := GameManager.has_powerup("fly")
	car_visual.visible = flying
	smoke.emitting = flying

	var engine_on := flying and not GameManager.is_game_over
	if engine_on and not engine.playing:
		engine.play()
	elif not engine_on and engine.playing:
		engine.stop()
	if engine_on:
		engine.pitch_scale = 0.9 + GameManager.get_current_speed() / GameManager.MAX_SPEED * 0.4

	if GameManager.invulnerable_timer > 0.0:
		visual.visible = int(GameManager.invulnerable_timer * 10.0) % 2 == 0
	else:
		visual.visible = true
	if hit_anim_timer > 0.0:
		hit_anim_timer -= delta
	_update_animation()


func _physics_process(delta: float) -> void:
	if GameManager.is_game_over:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		return
	if Input.is_action_just_pressed("move_left"):
		_change_lane(-1)
	if Input.is_action_just_pressed("move_right"):
		_change_lane(1)
	if Input.is_action_just_pressed("jump"):
		_jump()
	if Input.is_action_just_pressed("slide"):
		_slide()

	if is_sliding:
		slide_timer -= delta
		if slide_timer <= 0.0:
			_end_slide()

	if GameManager.has_powerup("fly"):
		velocity.y = (FLY_HEIGHT - global_position.y) * 5.0
		_spawn_air_sushis(delta)
	elif not is_on_floor():
		velocity.y -= GRAVITY * delta

	var target_x := (current_lane - 1) * LANE_WIDTH
	velocity.x = (target_x - global_position.x) * LANE_CHANGE_SPEED
	velocity.z = -GameManager.get_current_speed()

	move_and_slide()


func _input(event: InputEvent) -> void:
	if GameManager.is_game_over or get_tree().paused:
		is_swiping = false
		return
	if event is InputEventScreenTouch:
		is_swiping = event.pressed
		if event.pressed:
			swipe_start = event.position
	elif event is InputEventScreenDrag and is_swiping:
		var diff: Vector2 = event.position - swipe_start
		if diff.length() >= SWIPE_THRESHOLD:
			if abs(diff.x) > abs(diff.y):
				_change_lane(1 if diff.x > 0 else -1)
			elif diff.y < 0:
				_jump()
			else:
				_slide()
			is_swiping = false


func _change_lane(direction: int) -> void:
	current_lane = clampi(current_lane + direction, 0, 2)


func _jump() -> void:
	if is_on_floor():
		if is_sliding:
			_end_slide()
		var multiplier := CHILI_JUMP_MULTIPLIER if GameManager.has_powerup("chili") else 1.0
		velocity.y = JUMP_VELOCITY * multiplier
		jump_air_time = 2.0 * velocity.y / GRAVITY
		AudioManager.play("jump", 0.05)


func _slide() -> void:
	if GameManager.has_powerup("fly"):
		return
	AudioManager.play("slide", 0.05)
	if not is_on_floor():
		velocity.y = FAST_FALL_SPEED
	is_sliding = true
	slide_timer = SLIDE_DURATION
	_set_height(SLIDE_HEIGHT)


func _end_slide() -> void:
	is_sliding = false
	_set_height(NORMAL_HEIGHT)


func _set_height(h: float) -> void:
	collision.shape.height = h
	collision.position.y = h / 2.0


func _spawn_air_sushis(delta: float) -> void:
	# Evita generar sushis que no se alcanzarán antes de que termine el vuelo.
	if GameManager.get_time_left("fly") * GameManager.get_current_speed() < AIR_SUSHI_AHEAD:
		return
	air_distance += GameManager.get_current_speed() * delta
	while air_distance >= AIR_SUSHI_SPACING:
		air_distance -= AIR_SUSHI_SPACING
		if air_count % 8 == 0:
			air_lane = randi_range(0, 2)
		air_count += 1
		var pool := _get_sushi_pool()
		var sushi: Node3D
		if pool:
			sushi = pool.acquire()
		else:
			sushi = SUSHI_SCENE.instantiate() as Node3D
			get_parent().add_child(sushi)
		var x := (air_lane - 1) * LANE_WIDTH
		var y := FLY_HEIGHT + 0.9
		var z := global_position.z - AIR_SUSHI_AHEAD
		sushi.global_position = Vector3(x, y, z)


func _on_player_hit() -> void:
	if anim_player and anim_player.has_animation("hit"):
		hit_anim_timer = minf(anim_player.get_animation("hit").length, 1.0)


func _update_animation() -> void:
	if anim_player == null:
		return

	var wanted := RUN_ANIM
	if GameManager.is_game_over:
		wanted = "defeat"
	elif hit_anim_timer > 0.0:
		wanted = "hit"
	elif GameManager.has_powerup("fly"):
		wanted = "drive"
	elif is_sliding:
		wanted = "slide"
	elif not is_on_floor():
		wanted = "jump"

	if not anim_player.has_animation(wanted):
		wanted = RUN_ANIM
	if not anim_player.has_animation(wanted):
		return

	if wanted != current_anim:
		current_anim = wanted
		anim_player.play(wanted, 0.1)

	match wanted:
		RUN_ANIM:
			var speed_ratio := GameManager.get_current_speed() / GameManager.START_SPEED
			anim_player.speed_scale = clampf(speed_ratio, 1.0, 2.0)
		"jump":
			anim_player.speed_scale = anim_player.get_animation("jump").length / maxf(jump_air_time, 0.3)
		"slide":
			anim_player.speed_scale = anim_player.get_animation("slide").length / SLIDE_DURATION
		_:
			anim_player.speed_scale = 1.0


func _get_sushi_pool() -> ObjectPool:
	if sushi_pool == null and pools != null:
		sushi_pool = pools.get_pool(PoolSet.SUSHI_KEY)
	if sushi_pool == null:
		var tm := get_tree().get_first_node_in_group("track_manager")
		if tm:
			sushi_pool = tm.get("sushi_pool")
	return sushi_pool
