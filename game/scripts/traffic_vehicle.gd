class_name TrafficVehicle
extends Node3D

var traffic_speed_mps: float = 0.0
var lane_index: int = 0
var active: bool = false
var previous_z: float = 0.0
var activation_id: int = 0
var near_miss: NearMissDetector = NearMissDetector.new()

func activate(new_lane: int, lane_x: float, spawn_z: float, speed_mps: float) -> void:
	activation_id += 1
	lane_index = new_lane
	traffic_speed_mps = speed_mps
	position = Vector3(lane_x, 0.75, spawn_z)
	previous_z = spawn_z
	active = true
	visible = true
	near_miss.reset(activation_id)

func deactivate() -> void:
	active = false
	visible = false
	traffic_speed_mps = 0.0
	lane_index = -1
	previous_z = 0.0
	position = Vector3.ZERO
	near_miss.invalidate()

func move_relative(player_speed_mps: float, delta: float) -> float:
	previous_z = position.z
	var relative_speed: float = player_speed_mps - traffic_speed_mps
	position.z += relative_speed * delta
	return relative_speed
