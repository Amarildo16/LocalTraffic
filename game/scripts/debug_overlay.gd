class_name DebugOverlay
extends CanvasLayer

@onready var label: Label = $Panel/Margin/Label
@onready var feedback_label: Label = $FeedbackLabel
@onready var crash_flash: ColorRect = $CrashFlash

var feedback_remaining_s: float = 0.0
var crash_remaining_s: float = 0.0
var crash_duration_s: float = 0.0

func _process(delta: float) -> void:
	feedback_remaining_s = maxf(feedback_remaining_s - delta, 0.0)
	feedback_label.visible = feedback_remaining_s > 0.0
	if crash_remaining_s > 0.0:
		crash_remaining_s = maxf(crash_remaining_s - delta, 0.0)
		var ratio: float = crash_remaining_s / maxf(crash_duration_s, 0.001)
		crash_flash.color.a = 0.22 * ratio
		crash_flash.visible = true
	else:
		crash_flash.visible = false

func show_feedback(message: String, duration_s: float) -> void:
	feedback_label.text = message
	feedback_remaining_s = duration_s

func show_crash(duration_s: float) -> void:
	crash_duration_s = duration_s
	crash_remaining_s = duration_s

func reset_feedback() -> void:
	feedback_remaining_s = 0.0
	crash_remaining_s = 0.0
	feedback_label.visible = false
	crash_flash.visible = false

func crash_feedback_active() -> bool:
	return crash_remaining_s > 0.0

func update_values(
	speed_mps: float, distance_m: float, near_misses: int, state_name: String,
	active_traffic: int, available_traffic: int, pool_misses: int, seed_value: int,
	validation_diagnostic: String = ""
) -> void:
	var frame_ms: float = 1000.0 / maxf(Engine.get_frames_per_second(), 1.0)
	var restart_text: String = "\nCRASHED — press R to restart" if state_name == "CRASHED" else ""
	var diagnostic_text: String = "\n" + validation_diagnostic if not validation_diagnostic.is_empty() else ""
	label.text = (
		"LOCALTRAFFIC — M1.1 FEEL POC\n"
		+ "FPS: %d  Frame: %.2f ms\n" % [Engine.get_frames_per_second(), frame_ms]
		+ "Speed: %.1f km/h\n" % (speed_mps * 3.6)
		+ "Distance: %.1f m  Near misses: %d\n" % [distance_m, near_misses]
		+ "Traffic active/free: %d/%d  Pool misses: %d\n" % [active_traffic, available_traffic, pool_misses]
		+ "State: %s  Seed: %d\n" % [state_name, seed_value]
		+ "W/Up accelerate  S/Down brake  A,D/Arrows steer  F9 near-miss setup  Esc quit"
		+ diagnostic_text
		+ restart_text
	)
