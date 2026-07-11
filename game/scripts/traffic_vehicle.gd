class_name TrafficVehicle
extends Node3D

var traffic_speed_mps: float = 0.0
var lane_index: int = 0
var active: bool = false
var previous_z: float = 0.0
var activation_id: int = 0
var near_miss: NearMissDetector = NearMissDetector.new()
@export var appearance_materials: Array[Material] = []
@onready var body: MeshInstance3D = $Body
@onready var cabin: MeshInstance3D = $Cabin
var appearance_index: int = 0

func activate(new_lane: int, lane_x: float, spawn_z: float, speed_mps: float, new_appearance_index: int = 0) -> void:
	activation_id += 1
	lane_index = new_lane
	traffic_speed_mps = speed_mps
	position = Vector3(lane_x, 0.75, spawn_z)
	previous_z = spawn_z
	active = true
	visible = true
	set_appearance(new_appearance_index)
	near_miss.reset(activation_id)

func deactivate() -> void:
	active = false
	visible = false
	traffic_speed_mps = 0.0
	lane_index = -1
	previous_z = 0.0
	position = Vector3.ZERO
	near_miss.invalidate()
	appearance_index = 0

func set_appearance(new_index: int) -> void:
	appearance_index = new_index % maxi(appearance_materials.size(), 1)
	if not appearance_materials.is_empty() and is_instance_valid(body) and is_instance_valid(cabin):
		body.material_override = appearance_materials[appearance_index]
		cabin.material_override = appearance_materials[appearance_index]

func move_relative(player_speed_mps: float, delta: float) -> float:
	previous_z = position.z
	var relative_speed: float = player_speed_mps - traffic_speed_mps
	position.z += relative_speed * delta
	return relative_speed
