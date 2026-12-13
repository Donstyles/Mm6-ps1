# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P4b: process delta against real elapsed time (Time.get_ticks_usec, the probe only) after hitches,
# for several max_physics_steps_per_frame and physics_jitter_fix values (set from the command line).
var frame := 0
var out: PackedStringArray = []
class Loop extends Node:
	var rows: PackedStringArray = []
	var last_us := 0
	var n := 0
	var sum_d := 0.0
	var start_us := 0
	func _process(d: float) -> void:
		var now := Time.get_ticks_usec()
		if n == 0: start_us = now
		n += 1
		if n > 1: sum_d += d
		rows.append("%d:d=%.4f real=%.4f" % [n, d, (now - last_us) / 1e6 if last_us > 0 else -1.0])
		last_us = now
		if n == 4: OS.delay_msec(750)
		if n == 8: OS.delay_msec(2000)
var loop: Loop
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() >= 2:
		Engine.max_physics_steps_per_frame = int(args[0]); Engine.physics_jitter_fix = float(args[1])
	loop = Loop.new(); root.add_child(loop)
func _process(_d: float) -> bool:
	frame += 1
	if frame >= 14:
		print("steps=%d jitter=%.2f  " % [Engine.max_physics_steps_per_frame, Engine.physics_jitter_fix], "  ".join(loop.rows))
		print("  sum of deltas frames 2..n = %.4f, real elapsed = %.4f" % [loop.sum_d, (loop.last_us - loop.start_us) / 1e6])
		return true
	return false
