class_name MotorcycleController
extends Node3D

@export var config: RunConfig
@onready var presentation: Node3D = $Presentation
@onready var camera: Camera3D = $Camera3D

var forward_speed_mps: float = 0.0
var steering_input: float = 0.0
var lateral_velocity_mps: float = 0.0
var visual_lean_radians: float = 0.0
var camera_roll_radians: float = 0.0
var camera_kick_radians: float = 0.0
var presentation_time_s: float = 0.0
var camera_base_position: Vector3

func _ready() -> void:
	camera_base_position = camera.position

func reset_motorcycle() -> void:
	forward_speed_mps = config.minimum_speed_mps
	steering_input = 0.0
	lateral_velocity_mps = 0.0
	visual_lean_radians = 0.0
	camera_roll_radians = 0.0
	camera_kick_radians = 0.0
	presentation_time_s = 0.0
	position.x = 0.0
	presentation.rotation.z = 0.0
	camera.rotation.z = 0.0
	camera.position = camera_base_position
	camera.fov = config.camera_base_fov

func simulate(delta: float, accelerate_pressed: bool, brake_pressed: bool, steer_axis: float) -> void:
	forward_speed_mps = calculate_speed(
		forward_speed_mps, delta, accelerate_pressed, brake_pressed,
		config.minimum_speed_mps, config.maximum_speed_mps,
		config.acceleration_mps2, config.brake_strength_mps2, config.passive_drag_mps2
	)
	var target_input: float = config.shaped_steering(steer_axis)
	var input_response: float = config.steering_response_speed if not is_zero_approx(target_input) else config.steering_recovery_speed
	steering_input = smooth_steering(steering_input, target_input, input_response, delta)
	var target_lateral_velocity: float = steering_input * config.steering_speed_mps
	lateral_velocity_mps = move_toward(lateral_velocity_mps, target_lateral_velocity, config.lateral_response_speed * delta)
	var lateral_limit: float = config.road_half_width() - config.player_half_width_m
	position.x = clampf(position.x + lateral_velocity_mps * delta, -lateral_limit, lateral_limit)
	if is_equal_approx(absf(position.x), lateral_limit):
		lateral_velocity_mps = 0.0
	_update_presentation(delta)

func _update_presentation(delta: float) -> void:
	presentation_time_s += delta
	if not config.enable_visual_effects:
		presentation.rotation.z = 0.0
		camera.rotation.z = camera_kick_radians
		camera.position = camera_base_position
		camera.fov = config.camera_base_fov
		return
	var speed_ratio: float = forward_speed_mps / maxf(config.maximum_speed_mps, 0.001)
	var lean_target: float = calculate_lean_radians(steering_input, config.visual_lean_degrees)
	var lean_speed: float = config.lean_response_speed if not is_zero_approx(steering_input) else config.lean_recovery_speed
	visual_lean_radians = move_toward(visual_lean_radians, lean_target, lean_speed * delta)
	var roll_target: float = deg_to_rad(-steering_input * config.maximum_camera_roll_degrees)
	camera_roll_radians = move_toward(camera_roll_radians, roll_target, lean_speed * delta)
	camera_kick_radians = move_toward(camera_kick_radians, 0.0, config.lean_recovery_speed * delta)
	presentation.rotation.z = visual_lean_radians
	camera.rotation.z = camera_roll_radians + camera_kick_radians
	var target_fov: float = calculate_target_fov(forward_speed_mps, config.maximum_speed_mps, config.camera_base_fov, config.camera_max_fov)
	camera.fov = move_toward(camera.fov, target_fov, config.fov_interpolation_speed * delta)
	var vibration_ratio: float = inverse_lerp(config.high_speed_vibration_threshold, 1.0, speed_ratio)
	vibration_ratio = clampf(vibration_ratio, 0.0, 1.0)
	var vibration: float = sin(presentation_time_s * 31.0) * config.high_speed_vibration_strength_m * vibration_ratio
	var bob: float = sin(presentation_time_s * 8.0) * config.cockpit_bob_strength_m * speed_ratio
	camera.position = camera_base_position + Vector3(0.0, vibration + bob, 0.0)

func apply_collision_kick() -> void:
	camera_kick_radians = deg_to_rad(config.collision_camera_kick_degrees)

static func calculate_speed(
	current: float, delta: float, accelerating: bool, braking: bool,
	minimum: float, maximum: float, acceleration: float, brake_strength: float, drag: float
) -> float:
	var result: float = current
	if braking:
		result -= brake_strength * delta
	elif accelerating:
		result += acceleration * delta
	else:
		result -= drag * delta
	return clampf(result, minimum, maximum)

static func calculate_target_fov(speed: float, maximum_speed: float, minimum_fov: float, maximum_fov: float) -> float:
	var ratio: float = clampf(speed / maxf(maximum_speed, 0.001), 0.0, 1.0)
	return clampf(lerpf(minimum_fov, maximum_fov, ratio * ratio), minimum_fov, maximum_fov)

static func calculate_lean_radians(steer: float, maximum_degrees: float) -> float:
	return deg_to_rad(clampf(-steer, -1.0, 1.0) * maximum_degrees)

static func smooth_steering(current: float, target: float, response_speed: float, delta: float) -> float:
	return move_toward(current, clampf(target, -1.0, 1.0), maxf(response_speed, 0.0) * maxf(delta, 0.0))
