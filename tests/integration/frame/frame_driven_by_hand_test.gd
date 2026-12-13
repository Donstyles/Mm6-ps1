## Frame-loop story 003: a loop set up with `driven_by_engine` false runs only when told to
## (ADR-0004 Decision 10; probe P8: the engine turns processing back on at `_ready`).
extends "res://tests/support/test_case.gd"


## Counts how often its step ran.
class Counter extends RefCounted:
	var ran: int = 0

	func step(_clocks: ClockView) -> void:
		ran += 1


func test_hand_driven_loop_ignores_engine_frames_and_runs_when_asked() -> void:
	var view: ClockView = ClockView.new()
	var loop: FrameLoop = FrameLoop.new()
	var counter: Counter = Counter.new()
	loop.setup(Deferrer.new(1000, NullLog.new()),
			ManualClockSource.new(ClockWriter.new(view)), view, NullLog.new(), false)
	loop.add_step(&"f2_input", counter.step)
	scene_root.add_child(loop)

	await frames(5)
	var during_engine_frames: int = counter.ran
	loop.run_frames(3, 1.0 / 60.0)

	assert_eq(during_engine_frames, 0)
	assert_eq(counter.ran, 3)
	assert_eq(view.frame_index(), 3)
	assert_eq(loop.process_mode, Node.PROCESS_MODE_ALWAYS)


func test_engine_driven_loop_runs_one_frame_per_engine_frame() -> void:
	var view: ClockView = ClockView.new()
	var loop: FrameLoop = FrameLoop.new()
	var counter: Counter = Counter.new()
	loop.setup(Deferrer.new(1000, NullLog.new()),
			ManualClockSource.new(ClockWriter.new(view)), view, NullLog.new(), true)
	loop.add_step(&"f2_input", counter.step)
	scene_root.add_child(loop)

	await frames(4)

	assert_ge(counter.ran, 4)
	assert_eq(loop.process_mode, Node.PROCESS_MODE_ALWAYS)

