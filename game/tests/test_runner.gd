extends SceneTree

var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_speed()
	_test_distance()
	_test_lane_centers()
	_test_relative_speed_and_gap()
	_test_swept_collision()
	_test_near_miss()
	_test_pool_reset()
	_test_deterministic_seed()
	print("M1 tests: %d checks, %d failures" % [checks, failures])
	quit(failures)

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("TEST FAILED: " + message)

func _test_speed() -> void:
	_check(is_equal_approx(MotorcycleController.calculate_speed(44.0, 1.0, true, false, 0.0, 45.0, 12.0, 22.0, 2.0), 45.0), "speed clamps to maximum")
	_check(is_equal_approx(MotorcycleController.calculate_speed(10.0, 0.5, true, false, 0.0, 45.0, 12.0, 22.0, 2.0), 16.0), "acceleration integrates")
	_check(is_equal_approx(MotorcycleController.calculate_speed(10.0, 0.5, false, true, 0.0, 45.0, 12.0, 22.0, 2.0), 0.0), "braking clamps to minimum")

func _test_distance() -> void:
	_check(is_equal_approx(RunController.accumulate_distance(5.0, 20.0, 0.5), 15.0), "distance uses metres per second")

func _test_lane_centers() -> void:
	var config := RunConfig.new()
	_check(is_equal_approx(config.lane_center(0), -3.5), "left lane center")
	_check(is_equal_approx(config.lane_center(1), 0.0), "middle lane center")
	_check(is_equal_approx(config.lane_center(2), 3.5), "right lane center")

func _test_relative_speed_and_gap() -> void:
	_check(is_equal_approx(TrafficManager.relative_speed(30.0, 18.0), 12.0), "relative speed")
	_check(TrafficManager.gap_is_valid(-100.0, -130.0, 24.0), "valid spawn gap")
	_check(not TrafficManager.gap_is_valid(-100.0, -115.0, 24.0), "invalid spawn gap")

func _test_swept_collision() -> void:
	_check(TrafficManager.swept_collision(0.0, 0.45, 1.1, 0.0, 0.9, 2.1, -8.0, 8.0), "sweep catches tunnelling")
	_check(not TrafficManager.swept_collision(0.0, 0.45, 1.1, 3.5, 0.9, 2.1, -8.0, 8.0), "adjacent lane does not collide")

func _test_near_miss() -> void:
	var config := RunConfig.new()
	var detector := NearMissDetector.new()
	detector.reset(1)
	_check(not detector.update(-6.0, -3.0, 1.2, 10.0, 0.1, false, config), "near miss enters without scoring")
	_check(not detector.update(-3.0, 1.0, 1.2, 10.0, 0.1, false, config), "near miss passes without early score")
	_check(detector.update(1.0, 6.0, 1.2, 10.0, 0.1, false, config), "near miss scores on valid exit")
	_check(not detector.update(6.0, 7.0, 1.2, 10.0, 0.1, false, config), "near miss is one-shot")
	var fast_detector := NearMissDetector.new()
	fast_detector.reset(2)
	_check(fast_detector.update(-6.0, 6.0, 1.2, 12.0, 0.1, false, config), "swept near miss survives a full-zone crossing")

func _test_pool_reset() -> void:
	var vehicle := TrafficVehicle.new()
	vehicle.activate(1, 0.0, -100.0, 20.0)
	vehicle.deactivate()
	_check(not vehicle.active and not vehicle.visible and vehicle.lane_index == -1, "pooled vehicle resets")

func _test_deterministic_seed() -> void:
	var first := RandomNumberGenerator.new()
	var second := RandomNumberGenerator.new()
	first.seed = 104729
	second.seed = 104729
	for _index in 8:
		_check(first.randi() == second.randi(), "seeded sequences match")
