# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P7: a prototype FrameLoop and clock adapter against Game flow's ACs 07, 08, 15, 23, 27, and the
# loop's own cost per frame with 25 empty steps.
var fails := 0
var keep: Array = []
func check(label: String, got: float, want: float) -> void:
	var ok := absf(got - want) <= 0.0001
	if not ok: fails += 1
	print("%s %s: got %.6f want %.6f" % ["ok  " if ok else "FAIL", label, got, want])
class Rec extends RefCounted:
	var log: PackedStringArray = []
	var d: Deferrer
	func mark(_c: ClockView, tag: String) -> void:
		log.append(tag)
		if tag == "w1": d.defer(answer.bind("ans_from_w1"))
	func answer(tag: String) -> void: log.append(tag)
	func noop(_c: ClockView) -> void: pass
func _initialize() -> void:
	var view := ClockView.new(); var writer := ClockWriter.new(view); var fc := FlowClock.new(view, writer)
	var dfr := Deferrer.new(); var loop := FrameLoop.new(); root.add_child(loop)
	loop.setup(dfr, fc, view, false)
	fc.level = ClockView.Level.RUNNING
	# AC-07
	for ft in [0.0167, 0.75, 0.0]:
		loop.run_frames(1, ft); check("AC-07 world_step at frame_time %.4f" % ft, view.world_step(), minf(ft, 0.1))
	fc.slow(0.2, 10.0); loop.run_frames(1, 0.0167); check("AC-07 speed 0.2", view.world_step(), 0.00334)
	fc._slows.clear()
	var w0 := view.world_time(); var i0 := view.interface_time()
	loop.run_frames(10, 0.2); check("AC-07 ten 0.2 s frames, world", view.world_time() - w0, 1.0); check("AC-07 interface", view.interface_time() - i0, 2.0)
	# AC-08: two requests in one frame; elapsed measured on the interface clock
	fc.slow(0.2, 0.08); fc.slow(0.5, 0.30)
	var t0 := view.interface_time()
	var seen := {}
	for k in 30:
		loop.run_frames(1, 0.0125)
		var el := int(round((view.interface_time() - t0) * 10000.0))
		seen[el] = view.world_speed()
	check("AC-08 speed at 0.05", seen.get(500, -1.0), 0.2); check("AC-08 speed at 0.20", seen.get(2000, -1.0), 0.5); check("AC-08 speed at 0.35", seen.get(3500, -1.0), 1.0)
	# AC-15: resume_delay 0.5, frames of 0.1
	fc.resume_delay = 0.5; fc.level = ClockView.Level.STOPPED; loop.run_frames(3, 0.1)
	fc.level = ClockView.Level.RUNNING
	var moved := PackedStringArray()
	for k in 7:
		loop.run_frames(1, 0.1); moved.append("R+%d:%.2f" % [k, view.world_step()])
	print("AC-15 world_step from frame R: ", " ".join(moved))
	if view.world_step() == 0.0 or moved[4] != "R+4:0.00" or moved[5] != "R+5:0.10": fails += 1; print("FAIL AC-15")
	else: print("ok   AC-15: 0 in R..R+4, first moves in R+5")
	fc.resume_delay = 0.0
	# AC-27: Stopped accepted in N (applied at N+1's F0 before F1): N moves, N+1 does not
	loop.run_frames(1, 0.0167); check("AC-27 frame N world_step", view.world_step(), 0.0167)
	fc.level = ClockView.Level.STOPPED; loop.run_frames(1, 0.0167); check("AC-27 frame N+1 world_step", view.world_step(), 0.0)
	# AC-23 play time
	fc.play_time = 0.0
	fc.level = ClockView.Level.RUNNING; loop.run_frames(100, 0.0167)
	fc.level = ClockView.Level.STAGED; loop.run_frames(100, 0.0167)
	fc.level = ClockView.Level.STOPPED; loop.run_frames(100, 0.0167)
	check("AC-23 play time", fc.play_time, 3.34)
	fc.play_time = 0.0; fc.level = ClockView.Level.RUNNING; loop.run_frames(1, 28800.0); check("AC-23 one 28,800 s frame", fc.play_time, 1.0)
	loop.run_frames(1, -1.0); check("negative frame_time read as 0", view.interface_step(), 0.0)
	# order and drains
	var loop2 := FrameLoop.new(); root.add_child(loop2); var d2 := Deferrer.new(); var r := Rec.new(); r.d = d2; keep.append(r)
	loop2.setup(d2, fc, view, false)
	for p in FrameLoop.PHASES:
		var tag := String(p).get_slice("_", 0)
		loop2.add_step(p, r.mark.bind(tag))
	loop2.add_step(&"f1_clock", r.noop)
	loop2.run_frames(1, 0.0167)
	print("order: ", " ".join(r.log), "   faults: ", loop2.faults)
	loop2.add_step(&"f2_input", r.noop); print("add_step after the first frame -> faults: ", loop2.faults)
	# cost
	var loop3 := FrameLoop.new(); root.add_child(loop3); loop3.setup(Deferrer.new(), fc, view, false)
	var phases := FrameLoop.PHASES
	for k in 25: loop3.add_step(phases[k % phases.size()], r.noop)
	var t := Time.get_ticks_usec(); loop3.run_frames(10000, 0.0167)
	print("loop cost: %.2f us per frame (25 empty steps, 12 phases, probe machine)" % ((Time.get_ticks_usec() - t) / 10000.0))
	print("fails: %d" % fails)
	set_meta("loops", [loop, loop2, loop3])
	quit(1 if fails > 0 else 0)
