class_name RoadSegment
extends Node3D

var segment_index: int = 0

func configure(index: int, segment_length: float) -> void:
	segment_index = index
	position.z = -float(index) * segment_length

func reset_segment(index: int, segment_length: float) -> void:
	configure(index, segment_length)
