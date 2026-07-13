extends SceneTree

var failures: int = 0
var checks: int = 0
var tracked_nodes: Array[Node] = []
var retained_ref_counted: Array[RefCounted] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_speed()
	_test_steering_and_camera_math()
	_test_distance()
	_test_lane_centers()
	_test_relative_speed_and_gap()
	_test_road_recycling_and_geometry_bounds()
	_test_swept_collision()
	_test_near_miss()
	_test_pool_reset()
	_test_crash_transition_and_debug_request()
	_test_restart_cleanup()
	_test_deterministic_seed()
	print("M1 tests: %d checks, %d failures" % [checks, failures])
	_cleanup_test_instances()
	quit(failures)

func _track_node(node: Node) -> Node:
	tracked_nodes.append(node)
	return node

func _retain_ref_counted(value: RefCounted) -> RefCounted:
	retained_ref_counted.append(value)
	return value

func _cleanup_test_instances() -> void:
	for node in tracked_nodes:
		if is_instance_valid(node):
			node.free()
	tracked_nodes.clear()
	retained_ref_counted.clear()

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("TEST FAILED: " + message)

func _test_speed() -> void:
	_check(is_equal_approx(MotorcycleController.calculate_speed(44.0, 1.0, true, false, 0.0, 45.0, 12.0, 22.0, 2.0), 45.0), "speed clamps to maximum")
	_check(is_equal_approx(MotorcycleController.calculate_speed(10.0, 0.5, true, false, 0.0, 45.0, 12.0, 22.0, 2.0), 16.0), "acceleration integrates")
	_check(is_equal_approx(MotorcycleController.calculate_speed(10.0, 0.5, false, true, 0.0, 45.0, 12.0, 22.0, 2.0), 0.0), "braking clamps to minimum")

func _test_steering_and_camera_math() -> void:
	_check(is_equal_approx(MotorcycleController.smooth_steering(0.0, 1.0, 2.0, 0.25), 0.5), "steering response interpolates")
	_check(is_equal_approx(MotorcycleController.smooth_steering(0.8, 0.0, 4.0, 0.25), 0.0), "steering recovers to center")
	_check(is_equal_approx(MotorcycleController.calculate_target_fov(0.0, 40.0, 70.0, 82.0), 70.0), "FOV clamps at minimum")
	_check(is_equal_approx(MotorcycleController.calculate_target_fov(80.0, 40.0, 70.0, 82.0), 82.0), "FOV clamps at maximum")
	_check(is_equal_approx(MotorcycleController.calculate_lean_radians(2.0, 10.0), deg_to_rad(-10.0)), "visual lean clamps")

func _test_distance() -> void:
	_check(is_equal_approx(RunController.accumulate_distance(5.0, 20.0, 0.5), 15.0), "distance uses metres per second")

func _test_lane_centers() -> void:
	var config := _retain_ref_counted(RunConfig.new()) as RunConfig
	_check(is_equal_approx(config.lane_center(0), -3.5), "left lane center")
	_check(is_equal_approx(config.lane_center(1), 0.0), "middle lane center")
	_check(is_equal_approx(config.lane_center(2), 3.5), "right lane center")

func _test_relative_speed_and_gap() -> void:
	_check(is_equal_approx(TrafficManager.relative_speed(30.0, 18.0), 12.0), "relative speed")
	_check(TrafficManager.gap_is_valid(-100.0, -130.0, 24.0), "valid spawn gap")
	_check(not TrafficManager.gap_is_valid(-100.0, -115.0, 24.0), "invalid spawn gap")

func _test_road_recycling_and_geometry_bounds() -> void:
	_check(is_equal_approx(RoadManager.recycle_center_threshold(60.0, 1.0), 29.0), "road recycles before trailing boundary reaches camera")
	_check(is_equal_approx(RoadSegment.nearest_boundary_z(29.0, 60.0), -1.0), "road recycle boundary retains camera margin")
	_check(RoadSegment.geometry_within_safe_bounds(0.0, 60.0, 60.0), "road and shoulders remain inside segment bounds")
	_check(RoadSegment.geometry_within_safe_bounds(24.0, 4.0, 60.0), "lane dash remains inside segment bounds")
	_check(RoadSegment.geometry_within_safe_bounds(23.0, 0.16, 60.0), "roadside post remains inside segment bounds")
	_check(not RoadSegment.geometry_within_safe_bounds(29.0, 4.0, 60.0), "geometry extending across boundary is rejected")

func _test_swept_collision() -> void:
	_check(TrafficManager.swept_collision(0.0, 0.45, 1.1, 0.0, 0.9, 2.1, -8.0, 8.0), "sweep catches tunnelling")
	_check(not TrafficManager.swept_collision(0.0, 0.45, 1.1, 3.5, 0.9, 2.1, -8.0, 8.0), "adjacent lane does not collide")

func _test_near_miss() -> void:
	var config := _retain_ref_counted(RunConfig.new()) as RunConfig
	var detector := _retain_ref_counted(NearMissDetector.new()) as NearMissDetector
	detector.reset(1)
	_check(not detector.update(-6.0, -3.0, 1.2, 10.0, 0.1, false, config), "near miss enters without scoring")
	_check(not detector.update(-3.0, 1.0, 1.2, 10.0, 0.1, false, config), "near miss passes without early score")
	_check(detector.update(1.0, 6.0, 1.2, 10.0, 0.1, false, config), "near miss scores on valid exit")
	_check(not detector.update(6.0, 7.0, 1.2, 10.0, 0.1, false, config), "near miss is one-shot")
	var fast_detector := _retain_ref_counted(NearMissDetector.new()) as NearMissDetector
	fast_detector.reset(2)
	_check(fast_detector.update(-6.0, 6.0, 1.2, 12.0, 0.1, false, config), "swept near miss survives a full-zone crossing")
	var collision_detector := _retain_ref_counted(NearMissDetector.new()) as NearMissDetector
	collision_detector.reset(3)
	_check(not collision_detector.update(-4.0, -2.0, 1.2, 10.0, 0.1, true, config), "collision rejects near miss")
	_check(collision_detector.state == NearMissDetector.State.INVALID and collision_detector.diagnostic == "rejected: collision", "collision records rejection reason")

func _test_pool_reset() -> void:
	var vehicle := _track_node(TrafficVehicle.new()) as TrafficVehicle
	vehicle.activate(1, 0.0, -100.0, 20.0)
	vehicle.deactivate()
	_check(not vehicle.active and not vehicle.visible and vehicle.lane_index == -1, "pooled vehicle resets")
	_check(vehicle.appearance_index == 0, "pooled vehicle appearance state resets")

func _test_crash_transition_and_debug_request() -> void:
	_check(RunController.collision_transition(RunController.RunState.RUNNING) == RunController.RunState.CRASHED, "collision enters crash once")
	_check(RunController.collision_transition(RunController.RunState.CRASHED) == RunController.RunState.CRASHED, "repeated collision does not retrigger state")
	_check(InputMap.has_action("debug_near_miss_scenario"), "F9 near-miss action exists in project input map")
	var manager := _track_node(TrafficManager.new()) as TrafficManager
	var config := _retain_ref_counted(RunConfig.new()) as RunConfig
	manager.config = config
	var vehicle := TrafficVehicle.new()
	manager.add_child(vehicle)
	manager.pool.append(vehicle)
	vehicle.deactivate()
	_check(manager.request_debug_near_miss(0.0, 30.0), "debug near-miss request uses available pool")
	_check(manager.debug_request_count == 1, "F9 request reaches traffic manager")
	_check(vehicle.active and manager.debug_vehicle == vehicle, "debug scenario selects the pooled vehicle")
	_check(vehicle.lane_index != TrafficManager.nearest_lane_index(0.0, config), "debug scenario selects an adjacent lane")
	var lateral_distance: float = absf(vehicle.position.x)
	var collision_extent: float = config.player_half_width_m + config.traffic_half_width_m
	_check(lateral_distance > collision_extent and lateral_distance < config.near_miss_lateral_threshold_m, "debug geometry is collision-safe and inside near-miss bounds")
	_check(vehicle.near_miss.state == NearMissDetector.State.ELIGIBLE, "debug request does not directly award near miss")
	var relative_speed: float = TrafficManager.relative_speed(30.0, vehicle.traffic_speed_mps)
	_check(not vehicle.near_miss.update(-6.0, 1.0, lateral_distance, relative_speed, 0.1, false, config), "debug scenario crosses ahead to behind before exit")
	_check(vehicle.near_miss.update(1.0, 6.0, lateral_distance, relative_speed, 0.1, false, config), "debug scenario emits near-miss award")
	_check(not vehicle.near_miss.update(6.0, 8.0, lateral_distance, relative_speed, 0.1, false, config), "debug scenario award emits exactly once")
	var prior_activation: int = vehicle.activation_id
	vehicle.deactivate()
	vehicle.activate(0, -1.5, -42.0, 20.0)
	_check(vehicle.activation_id == prior_activation + 1 and vehicle.near_miss.state == NearMissDetector.State.ELIGIBLE, "restart-style pool reset clears detector state")

func _test_restart_cleanup() -> void:
	var controller := _track_node(RunController.new()) as RunController
	var config := _retain_ref_counted(RunConfig.new()) as RunConfig
	config.initial_active_traffic = 1
	controller.config = config
	var motorcycle := MotorcycleController.new()
	motorcycle.config = config
	motorcycle.presentation = Node3D.new()
	motorcycle.camera = Camera3D.new()
	motorcycle.add_child(motorcycle.presentation)
	motorcycle.add_child(motorcycle.camera)
	controller.add_child(motorcycle)
	controller.motorcycle = motorcycle
	var road := RoadManager.new()
	road.config = config
	var segment := RoadSegment.new()
	road.add_child(segment)
	road.segments.append(segment)
	controller.add_child(road)
	controller.road_manager = road
	var traffic := TrafficManager.new()
	traffic.config = config
	for _index in 2:
		var pooled_vehicle := TrafficVehicle.new()
		traffic.add_child(pooled_vehicle)
		traffic.pool.append(pooled_vehicle)
	controller.add_child(traffic)
	controller.traffic_manager = traffic
	var overlay := DebugOverlay.new()
	overlay.label = Label.new()
	overlay.feedback_label = Label.new()
	overlay.crash_flash = ColorRect.new()
	overlay.add_child(overlay.label)
	overlay.add_child(overlay.feedback_label)
	overlay.add_child(overlay.crash_flash)
	controller.add_child(overlay)
	controller.debug_overlay = overlay
	controller.run_state = RunController.RunState.CRASHED
	controller.distance_m = 123.0
	controller.near_miss_count = 4
	motorcycle.forward_speed_mps = 30.0
	motorcycle.position.x = 2.0
	motorcycle.visual_lean_radians = 0.2
	motorcycle.camera_kick_radians = 0.1
	overlay.feedback_remaining_s = 2.0
	overlay.crash_remaining_s = 1.0
	road.segments[0].position.z = 12.0
	traffic.pool[0].activate(1, 0.0, -3.0, 10.0)
	traffic.pool[0].near_miss.update(-6.0, -3.0, 1.5, 10.0, 0.1, false, config)
	controller._start_run()
	_check(controller.run_state == RunController.RunState.RUNNING and is_zero_approx(controller.distance_m) and controller.near_miss_count == 0, "restart restores running score state")
	_check(is_zero_approx(motorcycle.forward_speed_mps) and is_zero_approx(motorcycle.position.x) and is_zero_approx(motorcycle.visual_lean_radians), "restart resets motorcycle position and lean")
	_check(not overlay.crash_feedback_active() and is_zero_approx(motorcycle.camera_kick_radians), "restart clears crash feedback and camera kick")
	_check(is_equal_approx(road.segments[0].position.z, 0.0), "restart keeps road segment pool valid")
	_check(traffic.pool[0].near_miss.state == NearMissDetector.State.ELIGIBLE, "restart resets active traffic detector state")
	motorcycle.forward_speed_mps = 30.0
	_check(controller.request_debug_near_miss_for_test(), "F9 scenario can be requested after restart")

func _test_deterministic_seed() -> void:
	var first := _retain_ref_counted(RandomNumberGenerator.new()) as RandomNumberGenerator
	var second := _retain_ref_counted(RandomNumberGenerator.new()) as RandomNumberGenerator
	first.seed = 104729
	second.seed = 104729
	for _index in 8:
		_check(first.randi() == second.randi(), "seeded sequences match")
