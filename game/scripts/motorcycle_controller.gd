class_name MotorcycleController
extends Node3D

@export var config: RunConfig
@onready var presentation: Node3D = $Presentation
@onready var camera: Camera3D = $Camera3D

var forward_speed_mps: float = 0.0
var steering_input: float = 0.0

func reset_motorcycle() -> void:
	forward_speed_mps = config.minimum_speed_mps
	steering_input = 0.0
	position.x = 0.0
	presentation.rotation.z = 0.0
	camera.fov = config.camera_base_fov

func simulate(delta: float, accelerate_pressed: bool, brake_pressed: bool, steer_axis: float) -> void:
	forward_speed_mps = calculate_speed(
		forward_speed_mps, delta, accelerate_pressed, brake_pressed,
		config.minimum_speed_mps, config.maximum_speed_mps,
		config.acceleration_mps2, config.brake_strength_mps2, config.passive_drag_mps2
	)
	steering_input = clampf(steer_axis, -1.0, 1.0)
	var lateral_limit: float = config.road_half_width() - config.player_half_width_m
	position.x = clampf(position.x + steering_input * config.steering_speed_mps * delta, -lateral_limit, lateral_limit)
	_update_presentation()

func _update_presentation() -> void:
	if not config.enable_visual_effects:
		presentation.rotation.z = 0.0
		camera.fov = config.camera_base_fov
		return
	var speed_ratio: float = forward_speed_mps / maxf(config.maximum_speed_mps, 0.001)
	presentation.rotation.z = deg_to_rad(-steering_input * config.visual_lean_degrees)
	camera.fov = lerpf(config.camera_base_fov, config.camera_max_fov, speed_ratio)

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
