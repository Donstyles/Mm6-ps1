# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P4: the first frame's delta after a slow start-up, and delta after a hitch inside _process.
var frame := 0
var out: PackedStringArray = []
class Loop extends Node:
	var deltas: PackedFloat64Array = []
	var ready_seen := false
	var first_process_after_ready := false
	func _ready() -> void:
		ready_seen = true
		OS.delay_msec(300)   # a slow Boot inside _ready (stages 1 to 13)
	func _process(d: float) -> void:
		deltas.append(d)
		if deltas.size() == 5:
			OS.delay_msec(750)   # a hitch inside frame 5
var loop: Loop
func _initialize() -> void:
	loop = Loop.new(); root.add_child(loop)
func _process(_d: float) -> bool:
	frame += 1
	if frame >= 10:
		var s := PackedStringArray()
		for i in loop.deltas.size():
			s.append("%d:%.4f" % [i + 1, loop.deltas[i]])
		print("deltas by frame: ", " ".join(s))
		print("physics ticks per second %d, max_physics_steps_per_frame %d" % [Engine.physics_ticks_per_second, Engine.max_physics_steps_per_frame])
		return true
	return false
