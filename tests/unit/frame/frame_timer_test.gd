## Frame-loop story 039: FrameTimer times every step, phase and frame when on and costs nothing
## but marks when off (ADR-0013 Decision 7, Validation 1, 2 and 6). Asserts facts, never a time.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0
## `second` waits this long, so a working timer must show at least it (a floor, never a limit).
const DELAY_USEC: int = 300


## Three recording steps; the label of each is "FrameTimerTest.Steps.<method>" or its script's name.
class Steps extends RefCounted:
	var ran: int = 0

	func first(_clocks: ClockView) -> void:
		ran += 1

	func second(_clocks: ClockView) -> void:
		ran += 1
		OS.delay_usec(DELAY_USEC)

	func third(_clocks: ClockView) -> void:
		ran += 1


var _loop: FrameLoop


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build(timer: FrameTimer, steps: Steps) -> void:
	var view: ClockView = ClockView.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_loop = FrameLoop.new()
	_loop.setup(Deferrer.new(1000, logger), ManualClockSource.new(ClockWriter.new(view)), view,
			logger, false, timer)
	_loop.add_step(&"w1_heroes", steps.first)
	_loop.add_step(&"f0_modes", steps.second)
	_loop.add_step(&"f4_stage", steps.third)


func test_off_by_default_it_times_nothing_but_still_records_marks() -> void:
	var timer: FrameTimer = FrameTimer.new()
	var steps: Steps = Steps.new()
	_build(timer, steps)
	timer.set_step_labels(_loop.step_labels())

	_loop.run_frames(2, FRAME_TIME)
	timer.mark(&"boot_done")

	assert_eq(steps.ran, 6)
	assert_eq(timer.last_frame_usec(), 0)
	assert_eq(timer.last_frame_ticks(), 0)
	var out: PackedInt64Array = PackedInt64Array()
	timer.last_frame_steps_usec(out)
	assert_eq(out.size(), 3, "a slot per label, all 0 while off")
	assert_eq(out.count(0), 3)
	assert_true(timer.mark_usec(&"boot_done") >= 0)


func test_on_it_times_each_step_phase_and_the_frame() -> void:
	var timer: FrameTimer = FrameTimer.new()
	var steps: Steps = Steps.new()
	_build(timer, steps)
	timer.set_step_labels(_loop.step_labels())
	_loop.run_frames(2, FRAME_TIME)
	timer.set_enabled(true)

	_loop.run_frames(2, FRAME_TIME)

	var labels: PackedStringArray = timer.step_labels()
	if assert_eq(labels.size(), 3):
		assert_true(labels[0].ends_with(".second"), "run order: f0_modes first")
		assert_true(labels[1].ends_with(".first"), "then w1_heroes")
		assert_true(labels[2].ends_with(".third"), "then f4_stage")
		assert_true(labels[0].contains("."), "Script.method")
	var step_times: PackedInt64Array = PackedInt64Array()
	timer.last_frame_steps_usec(step_times)
	var phase_times: PackedInt64Array = PackedInt64Array()
	timer.last_frame_phases_usec(phase_times)
	assert_eq(step_times.size(), 3)
	assert_eq(phase_times.size(), FrameLoop.PHASES.size())
	var steps_sum: int = 0
	for value: int in step_times:
		assert_true(value >= 0)
		steps_sum += value
	var phases_sum: int = 0
	for value: int in phase_times:
		assert_true(value >= 0)
		phases_sum += value
	assert_true(phases_sum >= steps_sum, "a phase holds its steps")
	assert_true(timer.last_frame_usec() >= phases_sum, "the frame holds its phases")
	assert_true(step_times[0] >= DELAY_USEC, "the waiting step shows its wait")
	assert_true(phase_times[0] >= DELAY_USEC, "and so does its phase")
	assert_true(timer.last_frame_usec() >= DELAY_USEC)
	assert_true(timer.last_frame_ticks() >= 0)
	assert_eq(timer.mark_usec(&"never_marked"), -1)


func test_a_loop_without_a_timer_runs_as_before() -> void:
	var steps: Steps = Steps.new()
	_build(null, steps)

	_loop.run_frames(3, FRAME_TIME)

	assert_eq(steps.ran, 9)
	assert_eq(_loop.step_labels().size(), 3)
