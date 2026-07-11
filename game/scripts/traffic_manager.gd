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
			vehicle.near_miss.invalidate()
			collision_detected.emit(vehicle)
			return
		var scored: bool = vehicle.near_miss.update(
			vehicle.previous_z, vehicle.position.z, absf(vehicle.position.x - player_x),
			relative_speed, delta, false, config
		)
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
	if not config.debug_near_miss_scenario_enabled:
		return false
	var vehicle: TrafficVehicle = _available_vehicle()
	if vehicle == null:
		pool_misses += 1
		return false
	var nearest_lane: int = 0
	var nearest_distance: float = INF
	var found_lane: bool = false
	for lane in config.lane_count:
		var distance: float = absf(config.lane_center(lane) - player_x)
		if distance < nearest_distance and lane_has_gap(lane, -config.debug_near_miss_spawn_distance_m, config.traffic_minimum_gap_m):
			nearest_distance = distance
			nearest_lane = lane
			found_lane = true
	if not found_lane:
		return false
	var scenario_speed: float = minf(config.traffic_min_speed_mps, maxf(player_speed_mps - config.near_miss_minimum_relative_speed_mps, 0.0))
	vehicle.activate(
		nearest_lane, config.lane_center(nearest_lane), -config.debug_near_miss_spawn_distance_m,
		scenario_speed, rng.randi_range(0, 3)
	)
	return true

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
