class_name ZoneManager
extends Node

const TRANSITION_LENGTH := 60.0
const PREPARE_DISTANCE := 300.0
const SKY_LOOKAHEAD := 60.0

# Las definiciones y el calendario viven en ZoneCatalog y ZoneSchedule; aquí se
# conservan los alias y la API estática que usa el resto del juego.
const CAMPO := ZoneCatalog.CAMPO
const MAZATLAN := ZoneCatalog.MAZATLAN

const ZONE_SHADER_CODE := """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 color_from : source_color = vec4(0.35, 0.63, 0.19, 1.0);
uniform vec4 color_to : source_color = vec4(0.91, 0.83, 0.64, 1.0);
uniform float blend_start = 0.0;
uniform float blend_end = 1.0;
uniform float variation : hint_range(0.0, 0.5) = 0.07;
uniform float cell_size = 2.0;
uniform bool per_instance = false;
uniform bool use_tex = false;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;

varying vec3 v_world;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world = per_instance ? MODEL_MATRIX[3].xyz : w;
}

void fragment() {
	float t = smoothstep(blend_start, blend_end, -v_world.z);
	vec3 c = mix(color_from.rgb, color_to.rgb, t);
	vec2 cell = mod(floor(v_world.xz / cell_size), 61.0);
	float n = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	c *= 1.0 - variation * n;
	if (use_tex) {
		vec3 tx = texture(albedo_tex, UV).rgb;
		c *= clamp(dot(tx, vec3(0.299, 0.587, 0.114)) * 1.6, 0.2, 1.4);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
"""

@export var player: Node3D
@export var world_environment: WorldEnvironment
@export var use_fog := true
@export var fog_density := 0.0035

static var _shader: Shader
static var _ground_mat: ShaderMaterial
static var _grass_mat: ShaderMaterial
static var _schedule: ZoneSchedule

var _current := 0
var _prepared := false
var _announced := false
var _last_sky_t := -1.0
var _sky: ProceduralSkyMaterial
var _env: Environment


static func _get_schedule() -> ZoneSchedule:
	if _schedule == null:
		_schedule = ZoneSchedule.new()
	return _schedule


static func zone_at(distance: float) -> Dictionary:
	return _get_schedule().zone_at(distance)


static func get_entry(i: int) -> Dictionary:
	return _get_schedule().get_entry(i)


static func reset_schedule() -> void:
	_get_schedule().reset()


static func get_ground_material() -> ShaderMaterial:
	if _ground_mat == null:
		_ground_mat = _make_material(false, 0.07)
	return _ground_mat


static func get_grass_material() -> ShaderMaterial:
	if _grass_mat == null:
		_grass_mat = _make_material(true, 0.2)
	return _grass_mat

static func set_grass_texture(tex: Texture2D) -> void:
	var m := get_grass_material()
	m.set_shader_parameter("albedo_tex", tex)
	m.set_shader_parameter("use_tex", true)


static func _make_material(per_instance: bool, variation: float) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = ZONE_SHADER_CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("per_instance", per_instance)
	m.set_shader_parameter("variation", variation)
	return m


func _ready() -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Node3D
	if world_environment == null:
		push_warning("ZoneManager: falta world_environment; no se aplicará cielo ni niebla")
	if world_environment:
		_env = world_environment.environment
		if _env and _env.sky:
			_sky = _env.sky.sky_material as ProceduralSkyMaterial
		if _env and use_fog:
			_env.fog_enabled = true
			_env.fog_density = fog_density
			_env.fog_sky_affect = 0.0

	# Los recursos y el calendario son estáticos y sobreviven a reload_current_scene().
	reset_schedule()
	var first: Dictionary = get_entry(0)["def"]
	_set_blend(first, first, 0.0, 1.0)
	_apply_sky(first, first, 0.0)


func _process(_delta: float) -> void:
	if player == null:
		return
	var next_i := _current + 1
	var dist := -player.global_position.z
	var cur: Dictionary = get_entry(_current)["def"]
	var nxt: Dictionary = get_entry(next_i)["def"]
	var start: float = get_entry(next_i)["start"]
	var t0 := start - TRANSITION_LENGTH * 0.5
	var t1 := start + TRANSITION_LENGTH * 0.5

	if not _prepared and dist >= t0 - PREPARE_DISTANCE:
		_prepared = true
		_set_blend(cur, nxt, t0, t1)
	if not _prepared:
		return

	var sky_t := smoothstep(t0, t1, dist + SKY_LOOKAHEAD)
	if not is_equal_approx(sky_t, _last_sky_t):
		_last_sky_t = sky_t
		_apply_sky(cur, nxt, sky_t)

	if not _announced and dist >= start:
		_announced = true
		if nxt.get("announce", false) and dist < start + 40.0:
			GameManager.announce_zone(nxt["name"])

	if dist >= t1 + 30.0:
		_current = next_i
		_prepared = false
		_announced = false
		_last_sky_t = -1.0
		_set_blend(nxt, nxt, 0.0, 1.0)


func _set_blend(a: Dictionary, b: Dictionary, z_start: float, z_end: float) -> void:
	var g := get_ground_material()
	g.set_shader_parameter("color_from", a["ground"])
	g.set_shader_parameter("color_to", b["ground"])
	g.set_shader_parameter("blend_start", z_start)
	g.set_shader_parameter("blend_end", z_end)
	var t := get_grass_material()
	t.set_shader_parameter("color_from", a["grass"])
	t.set_shader_parameter("color_to", b["grass"])
	t.set_shader_parameter("blend_start", z_start)
	t.set_shader_parameter("blend_end", z_end)


func _apply_sky(a: Dictionary, b: Dictionary, t: float) -> void:
	var a_top: Color = a["sky_top"]
	var b_top: Color = b["sky_top"]
	var a_hor: Color = a["sky_horizon"]
	var b_hor: Color = b["sky_horizon"]
	var a_gnd: Color = a["sky_ground"]
	var b_gnd: Color = b["sky_ground"]
	var horizon := a_hor.lerp(b_hor, t)
	if _sky:
		_sky.sky_top_color = a_top.lerp(b_top, t)
		_sky.sky_horizon_color = horizon
		_sky.ground_horizon_color = horizon
		_sky.ground_bottom_color = a_gnd.lerp(b_gnd, t)
	if _env and use_fog:
		_env.fog_light_color = horizon
