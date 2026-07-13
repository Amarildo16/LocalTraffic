class_name RoadSegment
extends Node3D

var segment_index: int = 0
@onready var boundary_label: Label3D = $BoundaryLabel

func configure(index: int, segment_length: float) -> void:
	segment_index = index
	position.z = -float(index) * segment_length
	update_boundary_debug(false, segment_length)

func reset_segment(index: int, segment_length: float) -> void:
	configure(index, segment_length)

func update_boundary_debug(enabled: bool, segment_length: float) -> void:
	if not is_instance_valid(boundary_label):
		return
	boundary_label.visible = enabled
	boundary_label.text = "S%d  center %.1f  near %.1f" % [
		segment_index, position.z, nearest_boundary_z(position.z, segment_length)
	]

static func nearest_boundary_z(center_z: float, segment_length: float) -> float:
	return center_z - segment_length * 0.5

static func geometry_within_safe_bounds(local_center_z: float, mesh_length: float, segment_length: float) -> bool:
	return absf(local_center_z) + mesh_length * 0.5 <= segment_length * 0.5 + 0.001
