class_name NearMissDetector
extends RefCounted

enum State { ELIGIBLE, PROXIMATE, PASSED, SCORED, INVALID }

var state: State = State.ELIGIBLE
var elapsed_s: float = 0.0
var activation_id: int = 0
var diagnostic: String = "eligible"

func reset(new_activation_id: int) -> void:
	activation_id = new_activation_id
	state = State.ELIGIBLE
	elapsed_s = 0.0
	diagnostic = "eligible"

func invalidate(reason: String = "invalidated") -> void:
	if state != State.SCORED:
		state = State.INVALID
		diagnostic = "rejected: " + reason

func update(
	previous_z: float, current_z: float, lateral_distance: float,
	relative_speed: float, delta: float, collided: bool, config: RunConfig
) -> bool:
	if state == State.SCORED or state == State.INVALID:
		return false
	if collided or relative_speed < config.near_miss_minimum_relative_speed_mps:
		invalidate("collision" if collided else "relative speed")
		return false
	elapsed_s += delta
	if elapsed_s > config.near_miss_timeout_s and state != State.ELIGIBLE:
		invalidate("timeout")
		return false
	var inside_lateral: bool = lateral_distance <= config.near_miss_lateral_threshold_m
	var swept_zone_entry: bool = minf(previous_z, current_z) <= config.near_miss_longitudinal_threshold_m \
		and maxf(previous_z, current_z) >= -config.near_miss_longitudinal_threshold_m
	if state == State.ELIGIBLE and inside_lateral and swept_zone_entry and previous_z < 0.0:
		state = State.PROXIMATE
		elapsed_s = 0.0
		diagnostic = "candidate entered"
	if state == State.PROXIMATE and previous_z <= 0.0 and current_z > 0.0:
		state = State.PASSED
		diagnostic = "longitudinal pass detected"
	if state == State.PASSED and current_z > config.near_miss_longitudinal_threshold_m:
		state = State.SCORED
		diagnostic = "candidate exited; award emitted"
		return true
	return false
