class_name RunController
extends Node3D

enum RunState { READY, RUNNING, CRASHED }

@export var config: RunConfig
@onready var motorcycle: MotorcycleController = $Motorcycle
@onready var road_manager: RoadManager = $RoadManager
@onready var traffic_manager: TrafficManager = $TrafficManager
@onready var debug_overlay: DebugOverlay = $DebugOverlay
@onready var world_environment: WorldEnvironment = $WorldEnvironment

var run_state: RunState = RunState.READY
var distance_m: float = 0.0
var near_miss_count: int = 0

func _ready() -> void:
	assert(config != null and config.validate(), "RunConfig is missing or invalid")
	motorcycle.config = config
	road_manager.config = config
	traffic_manager.config = config
	world_environment.environment.fog_enabled = config.environment_fog_enabled
	world_environment.environment.fog_density = config.environment_fog_density
	traffic_manager.collision_detected.connect(_on_collision_detected)
	traffic_manager.near_miss_scored.connect(_on_near_miss_scored)
	road_manager.initialize()
	traffic_manager.initialize()
	_start_run()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	if run_state == RunState.CRASHED:
		if Input.is_action_just_pressed("restart"):
			_start_run()
		_update_overlay()
		return
	if Input.is_action_just_pressed("debug_near_miss_scenario") and config.debug_near_miss_scenario_enabled:
		var requested: bool = traffic_manager.request_debug_near_miss(motorcycle.position.x, motorcycle.forward_speed_mps)
		var message: String = "F9 RECEIVED — NEAR-MISS VEHICLE ACTIVE" if requested else traffic_manager.debug_status
		debug_overlay.show_feedback(message, config.debug_near_miss_confirmation_duration_s)
	var steer_axis: float = Input.get_axis("steer_left", "steer_right")
	motorcycle.simulate(delta, Input.is_action_pressed("accelerate"), Input.is_action_pressed("brake"), steer_axis)
	var speed: float = motorcycle.forward_speed_mps
	distance_m = accumulate_distance(distance_m, speed, delta)
	road_manager.update_road(speed, delta)
	traffic_manager.update_traffic(speed, motorcycle.position.x, delta)
	_update_overlay()

func _start_run() -> void:
	run_state = RunState.READY
	distance_m = 0.0
	near_miss_count = 0
	motorcycle.reset_motorcycle()
	road_manager.reset_road()
	traffic_manager.reset_traffic()
	debug_overlay.reset_feedback()
	run_state = RunState.RUNNING

func _on_collision_detected(_vehicle: TrafficVehicle) -> void:
	var next_state: RunState = collision_transition(run_state)
	if next_state == run_state:
		return
	run_state = next_state
	motorcycle.apply_collision_kick()
	debug_overlay.show_crash(config.collision_feedback_duration_s)

func _on_near_miss_scored(_vehicle: TrafficVehicle) -> void:
	if run_state == RunState.RUNNING:
		near_miss_count += 1
		debug_overlay.show_feedback("NEAR MISS", config.near_miss_feedback_duration_s)

func request_debug_near_miss_for_test() -> bool:
	if run_state != RunState.RUNNING:
		return false
	return traffic_manager.request_debug_near_miss(motorcycle.position.x, motorcycle.forward_speed_mps)

func _update_overlay() -> void:
	debug_overlay.update_values(
		motorcycle.forward_speed_mps, distance_m, near_miss_count,
		RunState.keys()[run_state], traffic_manager.active_count(),
		traffic_manager.available_count(), traffic_manager.pool_misses, config.random_seed,
		traffic_manager.debug_status if config.debug_validation_instrumentation_enabled else ""
	)

static func accumulate_distance(current_distance: float, speed_mps: float, delta: float) -> float:
	return current_distance + maxf(speed_mps, 0.0) * maxf(delta, 0.0)

static func collision_transition(current_state: RunState) -> RunState:
	return RunState.CRASHED if current_state == RunState.RUNNING else current_state
