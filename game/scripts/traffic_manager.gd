class_name TrafficManager
extends Node3D

signal collision_detected(vehicle: TrafficVehicle)
signal near_miss_scored(vehicle: TrafficVehicle)

@export var config: RunConfig
@export var vehicle_scene: PackedScene

var pool: Array[TrafficVehicle] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var next_spawn_offset_m: float = 0.0
var pool_misses: int = 0
var debug_request_count: int = 0
var debug_status: String = ""
var debug_vehicle: TrafficVehicle
var debug_last_diagnostic: String = ""

func initialize() -> void:
	for child in get_children():
		child.queue_free()
	pool.clear()
	for _index in config.traffic_pool_size:
		var vehicle: TrafficVehicle = vehicle_scene.instantiate() as TrafficVehicle
		add_child(vehicle)
		vehicle.deactivate()
		pool.append(vehicle)
	reset_traffic()

func reset_traffic() -> void:
	rng.seed = config.random_seed
	next_spawn_offset_m = 0.0
	pool_misses = 0
	debug_vehicle = null
	debug_last_diagnostic = ""
	debug_status = ""
	for vehicle in pool:
		vehicle.deactivate()
	var count: int = mini(config.initial_active_traffic, pool.size())
	for index in count:
		var spawn_z: float = -(config.safety_horizon_m + float(index) * config.traffic_minimum_gap_m)
		_spawn_vehicle_at(spawn_z)

func update_traffic(player_speed_mps: float, player_x: float, delta: float) -> void:
	for vehicle in pool:
		if not vehicle.active:
			continue
		var relative_speed: float = vehicle.move_relative(player_speed_mps, delta)
		var collided: bool = swept_collision(
			player_x, config.player_half_width_m, config.player_half_length_m,
			vehicle.position.x, config.traffic_half_width_m, config.traffic_half_length_m,
			vehicle.previous_z, vehicle.position.z
		)
		if collided:
			vehicle.near_miss.invalidate("collision")
			if config.debug_validation_instrumentation_enabled and vehicle == debug_vehicle:
				debug_status = "F9 id=%d state=INVALID: %s" % [vehicle.activation_id, vehicle.near_miss.diagnostic]
				print(debug_status)
			collision_detected.emit(vehicle)
			return
		var scored: bool = vehicle.near_miss.update(
			vehicle.previous_z, vehicle.position.z, absf(vehicle.position.x - player_x),
			relative_speed, delta, false, config
		)
		if config.debug_validation_instrumentation_enabled and vehicle == debug_vehicle \
				and vehicle.near_miss.diagnostic != debug_last_diagnostic:
			debug_last_diagnostic = vehicle.near_miss.diagnostic
			debug_status = "F9 id=%d state=%s: %s" % [
				vehicle.activation_id, NearMissDetector.State.keys()[vehicle.near_miss.state], debug_last_diagnostic
			]
			print(debug_status)
		if scored:
			near_miss_scored.emit(vehicle)
		if vehicle.position.z > config.traffic_despawn_distance_m:
			vehicle.deactivate()
			_spawn_vehicle_at(_next_spawn_z())

func _next_spawn_z() -> float:
	next_spawn_offset_m += config.traffic_minimum_gap_m
	if next_spawn_offset_m > config.traffic_spawn_distance_m:
		next_spawn_offset_m = 0.0
	return -(config.traffic_spawn_distance_m + next_spawn_offset_m)

func _spawn_vehicle_at(spawn_z: float) -> bool:
	var vehicle: TrafficVehicle = _available_vehicle()
	if vehicle == null:
		pool_misses += 1
		return false
	var candidate_lanes: Array[int] = []
	for lane in config.lane_count:
		if lane_has_gap(lane, spawn_z, config.traffic_minimum_gap_m):
			candidate_lanes.append(lane)
	if candidate_lanes.is_empty():
		return false
	var lane_index: int = candidate_lanes[rng.randi_range(0, candidate_lanes.size() - 1)]
	var speed: float = rng.randf_range(config.traffic_min_speed_mps, config.traffic_max_speed_mps)
	vehicle.activate(lane_index, config.lane_center(lane_index), spawn_z, speed, rng.randi_range(0, 3))
	return true

func request_debug_near_miss(player_x: float, player_speed_mps: float) -> bool:
	debug_request_count += 1
	debug_status = "F9 request received"
	if not config.debug_near_miss_scenario_enabled:
		debug_status = "F9 rejected: scenario disabled"
		return false
	var vehicle: TrafficVehicle = _available_vehicle()
	if vehicle == null:
		pool_misses += 1
		debug_status = "F9 rejected: no pooled vehicle available"
		return false
	var player_lane: int = nearest_lane_index(player_x, config)
	var adjacent_lane: int = select_adjacent_debug_lane(player_lane, player_x, config, -config.debug_near_miss_spawn_distance_m)
	if adjacent_lane < 0:
		debug_status = "F9 rejected: no adjacent lane with a valid spawn gap"
		return false
	var required_relative_speed: float = debug_required_relative_speed(config)
	if player_speed_mps < required_relative_speed:
		debug_status = "F9 rejected: accelerate above %.1f km/h" % (required_relative_speed * 3.6)
		return false
	var direction: float = signf(config.lane_center(adjacent_lane) - player_x)
	var lateral_separation: float = debug_lateral_separation(config)
	var scenario_x: float = player_x + direction * lateral_separation
	var scenario_speed: float = maxf(player_speed_mps - required_relative_speed, 0.0)
	vehicle.activate(
		adjacent_lane, scenario_x, -config.debug_near_miss_spawn_distance_m,
		scenario_speed, rng.randi_range(0, 3)
	)
	debug_vehicle = vehicle
	debug_last_diagnostic = vehicle.near_miss.diagnostic
	debug_status = "F9 pool selected: lane=%d x=%.2f z=%.1f rel=%.1f id=%d state=%s" % [
		adjacent_lane, scenario_x, vehicle.position.z, required_relative_speed,
		vehicle.activation_id, NearMissDetector.State.keys()[vehicle.near_miss.state]
	]
	if config.debug_validation_instrumentation_enabled:
		print(debug_status)
	return true

func select_adjacent_debug_lane(player_lane: int, player_x: float, run_config: RunConfig, spawn_z: float) -> int:
	var candidates: Array[int] = []
	if player_lane > 0:
		candidates.append(player_lane - 1)
	if player_lane + 1 < run_config.lane_count:
		candidates.append(player_lane + 1)
	for lane in candidates:
		var direction: float = signf(run_config.lane_center(lane) - player_x)
		var target_x: float = player_x + direction * debug_lateral_separation(run_config)
		if absf(target_x) <= run_config.road_half_width() - run_config.traffic_half_width_m \
				and lane_has_gap(lane, spawn_z, run_config.traffic_minimum_gap_m):
			return lane
	return -1

static func nearest_lane_index(player_x: float, run_config: RunConfig) -> int:
	return clampi(roundi(player_x / run_config.lane_width_m + float(run_config.lane_count - 1) * 0.5), 0, run_config.lane_count - 1)

static func debug_lateral_separation(run_config: RunConfig) -> float:
	var collision_extent: float = run_config.player_half_width_m + run_config.traffic_half_width_m
	return lerpf(collision_extent, run_config.near_miss_lateral_threshold_m, 0.5)

static func debug_required_relative_speed(run_config: RunConfig) -> float:
	var zone_traversal_speed: float = (2.0 * run_config.near_miss_longitudinal_threshold_m) \
		/ maxf(run_config.near_miss_timeout_s, 0.001)
	return maxf(run_config.near_miss_minimum_relative_speed_mps, zone_traversal_speed * 1.1)

func _available_vehicle() -> TrafficVehicle:
	for vehicle in pool:
		if not vehicle.active:
			return vehicle
	return null

func lane_has_gap(lane_index: int, spawn_z: float, minimum_gap: float) -> bool:
	for vehicle in pool:
		if vehicle.active and vehicle.lane_index == lane_index and absf(vehicle.position.z - spawn_z) < minimum_gap:
			return false
	return true

func active_count() -> int:
	var count: int = 0
	for vehicle in pool:
		if vehicle.active:
			count += 1
	return count

func available_count() -> int:
	return pool.size() - active_count()

static func relative_speed(player_speed: float, traffic_speed: float) -> float:
	return player_speed - traffic_speed

static func gap_is_valid(existing_z: float, candidate_z: float, minimum_gap: float) -> bool:
	return absf(existing_z - candidate_z) >= minimum_gap

static func swept_collision(
	player_x: float, player_half_width: float, player_half_length: float,
	traffic_x: float, traffic_half_width: float, traffic_half_length: float,
	previous_z: float, current_z: float
) -> bool:
	var lateral_overlap: bool = absf(player_x - traffic_x) <= player_half_width + traffic_half_width
	if not lateral_overlap:
		return false
	var combined_half_length: float = player_half_length + traffic_half_length
	var swept_min: float = minf(previous_z, current_z)
	var swept_max: float = maxf(previous_z, current_z)
	return swept_min <= combined_half_length and swept_max >= -combined_half_length
