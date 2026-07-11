class_name DebugOverlay
extends CanvasLayer

@onready var label: Label = $Panel/Margin/Label

func update_values(
	speed_mps: float, distance_m: float, near_misses: int, state_name: String,
	active_traffic: int, available_traffic: int, pool_misses: int, seed_value: int
) -> void:
	var frame_ms: float = 1000.0 / maxf(Engine.get_frames_per_second(), 1.0)
	var restart_text: String = "\nCRASHED — press R to restart" if state_name == "CRASHED" else ""
	label.text = (
		"LOCALTRAFFIC — M1 TECHNICAL POC\n"
		+ "FPS: %d  Frame: %.2f ms\n" % [Engine.get_frames_per_second(), frame_ms]
		+ "Speed: %.1f km/h\n" % (speed_mps * 3.6)
		+ "Distance: %.1f m  Near misses: %d\n" % [distance_m, near_misses]
		+ "Traffic active/free: %d/%d  Pool misses: %d\n" % [active_traffic, available_traffic, pool_misses]
		+ "State: %s  Seed: %d\n" % [state_name, seed_value]
		+ "W/Up accelerate  S/Down brake  A,D/Arrows steer  Esc quit"
		+ restart_text
	)
