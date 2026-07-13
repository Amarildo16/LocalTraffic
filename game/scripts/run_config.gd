class_name RunConfig
extends Resource

@export_group("Motorcycle")
@export var minimum_speed_mps: float = 0.0
@export var maximum_speed_mps: float = 45.0
@export var acceleration_mps2: float = 12.0
@export var brake_strength_mps2: float = 22.0
@export var passive_drag_mps2: float = 2.0
@export var steering_speed_mps: float = 7.5
@export var steering_response_speed: float = 10.0
@export var steering_recovery_speed: float = 14.0
@export var lateral_response_speed: float = 12.0
@export_range(0.5, 3.0, 0.05) var steering_response_curve: float = 1.15
@export var player_half_width_m: float = 0.45
@export var player_half_length_m: float = 1.1

@export_group("Road")
@export var lane_count: int = 3
@export var lane_width_m: float = 3.5
@export var road_width_m: float = 10.5
@export var road_segment_length_m: float = 60.0
@export var road_segment_count: int = 5
@export var road_recycle_margin_m: float = 1.0
@export var debug_road_boundaries_enabled: bool = false

@export_group("Traffic")
@export var traffic_pool_size: int = 12
@export var traffic_spawn_distance_m: float = 150.0
@export var traffic_despawn_distance_m: float = 20.0
@export var traffic_minimum_gap_m: float = 24.0
@export var traffic_min_speed_mps: float = 10.0
@export var traffic_max_speed_mps: float = 25.0
@export var traffic_half_width_m: float = 0.9
@export var traffic_half_length_m: float = 2.1
@export var initial_active_traffic: int = 7
@export var safety_horizon_m: float = 80.0
@export var minimum_reaction_time_s: float = 2.0
@export var maximum_closing_speed_mps: float = 35.0

@export_group("Near Miss")
@export var near_miss_lateral_threshold_m: float = 1.70
@export var near_miss_longitudinal_threshold_m: float = 5.0
@export var near_miss_minimum_relative_speed_mps: float = 4.0
@export var near_miss_timeout_s: float = 2.0

@export_group("Camera and presentation")
@export var camera_base_fov: float = 72.0
@export var camera_max_fov: float = 82.0
@export var visual_lean_degrees: float = 10.0
@export var maximum_camera_roll_degrees: float = 3.0
@export var lean_response_speed: float = 8.0
@export var lean_recovery_speed: float = 11.0
@export var fov_interpolation_speed: float = 5.0
@export var high_speed_vibration_threshold: float = 0.72
@export var high_speed_vibration_strength_m: float = 0.008
@export var cockpit_bob_strength_m: float = 0.006
@export var enable_visual_effects: bool = true

@export_group("Feedback and debug")
@export var collision_feedback_duration_s: float = 0.28
@export var collision_camera_kick_degrees: float = 2.5
@export var near_miss_feedback_duration_s: float = 0.7
@export var debug_near_miss_scenario_enabled: bool = true
@export var debug_near_miss_spawn_distance_m: float = 42.0
@export var debug_near_miss_confirmation_duration_s: float = 2.5
@export var debug_validation_instrumentation_enabled: bool = false
@export var environment_fog_enabled: bool = true
@export var environment_fog_density: float = 0.008
@export var procedural_audio_enabled: bool = false

@export_group("Run")
@export var random_seed: int = 104729

func lane_center(lane_index: int) -> float:
	return (float(lane_index) - float(lane_count - 1) * 0.5) * lane_width_m

func road_half_width() -> float:
	return road_width_m * 0.5

func validate() -> bool:
	return lane_count >= 3 and road_segment_count >= 3 and traffic_pool_size > 0 \
		and maximum_speed_mps > minimum_speed_mps and traffic_max_speed_mps >= traffic_min_speed_mps

func shaped_steering(raw_input: float) -> float:
	return signf(raw_input) * pow(absf(clampf(raw_input, -1.0, 1.0)), steering_response_curve)
