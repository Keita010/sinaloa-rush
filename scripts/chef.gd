extends Node3D

const FAR_DISTANCE := 10.0
const CLOSE_DISTANCE := 3.0
const DISTANCE_SMOOTHING := 3.0
const LANE_SMOOTHING := 6.0
const CHEF_FLY_PACE := 0.5
const ANIM_FILES := {
	"idle": preload("res://assets/models/sushero/ChefIdle.anim"),
}

@export var player: Node3D

var current_distance := FAR_DISTANCE

var anim_player: AnimationPlayer
var run_anim := ""
var current_anim := ""


func _ready() -> void:
	if player:
		global_position = Vector3(player.global_position.x, 0.0, player.global_position.z + FAR_DISTANCE)
	anim_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player:
		for anim_name in anim_player.get_animation_list():
			if anim_name != "RESET" and not ANIM_FILES.has(str(anim_name)):
				run_anim = anim_name
				break
		AnimationLoader.add_missing_animations(
			anim_player,
			ANIM_FILES,
			{"idle": Animation.LOOP_LINEAR},
			true,
			true
		)
		if run_anim != "" and anim_player.has_animation(run_anim):
			anim_player.get_animation(run_anim).loop_mode = Animation.LOOP_LINEAR
		GameManager.game_over.connect(_on_game_over)
		if anim_player.has_animation(run_anim):
			_play(run_anim)
		elif anim_player.has_animation("idle"):
			_play("idle")


func _process(delta: float) -> void:
	if player == null:
		return
	if GameManager.has_powerup("fly"):
		current_distance += (GameManager.get_current_speed() - GameManager.speed * CHEF_FLY_PACE) * delta
	else:
		var target := CLOSE_DISTANCE if GameManager.chef_close else FAR_DISTANCE
		current_distance = lerpf(current_distance, target, DISTANCE_SMOOTHING * delta)
	var x := lerpf(global_position.x, player.global_position.x, LANE_SMOOTHING * delta)
	global_position = Vector3(x, 0.0, player.global_position.z + current_distance)
	if anim_player:
		if current_anim == run_anim:
			var speed_ratio := GameManager.get_current_speed() / GameManager.START_SPEED
			anim_player.speed_scale = clampf(speed_ratio, 1.0, 2.0)
		else:
			anim_player.speed_scale = 1.0


func _play(anim_name: String) -> void:
	if anim_player and anim_player.has_animation(anim_name):
		current_anim = anim_name
		anim_player.play(anim_name, 0.15)


func _on_game_over() -> void:
	_play("idle")
