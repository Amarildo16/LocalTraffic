class_name RunController
extends Node3D

enum RunState { READY, RUNNING, CRASHED }

@export var config: RunConfig
@onready var motorcycle: MotorcycleController = $Motorcycle
@onready var road_manager: RoadManager = $RoadManager
@onready var traffic_manager: TrafficManager = $TrafficManager
@onready var debug_overlay: DebugOverlay = $DebugOverlay

var run_state: RunState = RunState.READY
var distance_m: float = 0.0
var near_miss_count: int = 0

func _ready() -> void:
	assert(config != null and config.validate(), "RunConfig is missing or invalid")
	motorcycle.config = config
	road_manager.config = config
	traffic_manager.config = config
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
	run_state = RunState.RUNNING

func _on_collision_detected(_vehicle: TrafficVehicle) -> void:
	if run_state != RunState.RUNNING:
		return
	run_state = RunState.CRASHED

func _on_near_miss_scored(_vehicle: TrafficVehicle) -> void:
	if run_state == RunState.RUNNING:
		near_miss_count += 1

func _update_overlay() -> void:
	debug_overlay.update_values(
		motorcycle.forward_speed_mps, distance_m, near_miss_count,
		RunState.keys()[run_state], traffic_manager.active_count(),
		traffic_manager.available_count(), traffic_manager.pool_misses, config.random_seed
	)

static func accumulate_distance(current_distance: float, speed_mps: float, delta: float) -> float:
	return current_distance + maxf(speed_mps, 0.0) * maxf(delta, 0.0)
