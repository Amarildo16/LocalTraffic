class_name RoadManager
extends Node3D

@export var config: RunConfig
@export var segment_scene: PackedScene

var segments: Array[RoadSegment] = []

func initialize() -> void:
	for child in get_children():
		child.queue_free()
	segments.clear()
	for index in config.road_segment_count:
		var segment: RoadSegment = segment_scene.instantiate() as RoadSegment
		add_child(segment)
		segment.configure(index, config.road_segment_length_m)
		segments.append(segment)

func reset_road() -> void:
	for index in segments.size():
		segments[index].reset_segment(index, config.road_segment_length_m)

func update_road(player_speed_mps: float, delta: float) -> void:
	var furthest_z: float = -INF
	for segment in segments:
		furthest_z = minf(furthest_z, segment.position.z) if furthest_z != -INF else segment.position.z
	for segment in segments:
		segment.position.z += player_speed_mps * delta
		if segment.position.z > config.road_segment_length_m:
			segment.position.z = furthest_z - config.road_segment_length_m
			furthest_z = segment.position.z

func segment_count() -> int:
	return segments.size()
