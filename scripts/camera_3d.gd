extends Camera3D

@export var target: Node3D
@export var distance_behind := 6.0
@export var fov_boost_degrees := 10.0

var base_y := 0.0
var base_fov := 75.0


func _ready() -> void:
	base_y = global_position.y
	base_fov = fov


func _process(delta: float) -> void:
	if target:
		global_position.z = target.global_position.z + distance_behind
		var target_y := base_y + target.global_position.y * 0.6
		global_position.y = lerpf(global_position.y, target_y, 4.0 * delta)
	var top := GameManager.MAX_SPEED * GameManager.FLY_SPEED_MULTIPLIER
	var speed_delta := GameManager.get_current_speed() - GameManager.START_SPEED
	var speed_range := top - GameManager.START_SPEED
	var t := clampf(speed_delta / speed_range, 0.0, 1.0)
	var target_fov := base_fov + t * fov_boost_degrees
	fov = lerpf(fov, target_fov, 3.0 * delta)
