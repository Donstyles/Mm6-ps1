## Frame-loop story 002: `add_step` refuses an unknown phase and a late step, and `run_frames`
## refuses a call during a frame (ADR-0004 Decisions 2 and 10).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Records what ran; one step re-enters `run_frames`, one adds a step late.
class Steps extends RefCounted:
	var ran: int = 0
	var loop: FrameLoop = null

	func recording(_clocks: ClockView) -> void:
		ran += 1

	func reenters(_clocks: ClockView) -> void:
		loop.run_frames(1, FRAME_TIME)


func _make(sink: RecordingLogSink, view: ClockView) -> FrameLoop:
	var loop: FrameLoop = FrameLoop.new()
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(view))
	loop.setup(Deferrer.new(1000, NullLog.new()), source, view, Log.new(sink), false)
	return loop


func test_misspelt_late_and_nested_calls_are_three_faults_and_do_nothing() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var view: ClockView = ClockView.new()
	var loop: FrameLoop = _make(sink, view)
	var steps: Steps = Steps.new()
	steps.loop = loop
	loop.add_step(&"w1_heroes", steps.recording)

	loop.add_step(&"w1_hero", steps.recording)
	loop.add_step(&"w2_creatures", steps.reenters)
	loop.run_frames(1, FRAME_TIME)
	loop.add_step(&"w1_heroes", steps.recording)
	loop.run_frames(1, FRAME_TIME)

	assert_eq(sink.fault_count(), 4, "misspelt, nested run_frames (twice, one per frame), late")
	assert_eq(steps.ran, 2, "the first recording step ran once a frame; the late one never")
	assert_eq(view.frame_index(), 2, "the nested run_frames ran no frame")
	loop.free()


func test_the_story_sequence_gives_exactly_three_faults() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var view: ClockView = ClockView.new()
	var loop: FrameLoop = _make(sink, view)
	var steps: Steps = Steps.new()
	steps.loop = loop
	loop.add_step(&"w1_heroes", steps.recording)
	loop.add_step(&"w1_hero", steps.recording)
	loop.add_step(&"w2_creatures", steps.reenters)

	loop.run_frames(1, FRAME_TIME)
	loop.add_step(&"w1_heroes", steps.recording)

	assert_eq(sink.fault_count(), 3)
	assert_eq(steps.ran, 1)
	assert_eq(view.frame_index(), 1)
	loop.free()


func test_a_fault_names_the_phase_and_the_step_method() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var loop: FrameLoop = _make(sink, ClockView.new())
	var steps: Steps = Steps.new()

	loop.add_step(&"w1_hero", steps.recording)

	assert_true(String(sink.entries[0][2]).contains("w1_hero"))
	assert_true(String(sink.entries[0][2]).contains("recording"))
	loop.free()


## A step whose target is freed after it was added.
class Doomed extends RefCounted:
	func step(_clocks: ClockView) -> void:
		pass


func test_a_null_step_is_refused_with_one_fault() -> void:
	# Arrange (code review, 2026-12-13)
	var sink: RecordingLogSink = RecordingLogSink.new()
	var loop: FrameLoop = _make(sink, ClockView.new())

	# Act
	loop.add_step(&"w1_heroes", Callable())
	loop.run_frames(1, FRAME_TIME)

	# Assert: refused when added, nothing called later.
	assert_eq(sink.fault_count(), 1)
	loop.free()


func test_a_step_whose_target_is_gone_is_skipped_with_one_fault_a_frame() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var view: ClockView = ClockView.new()
	var loop: FrameLoop = _make(sink, view)
	var steps: Steps = Steps.new()
	var doomed: Doomed = Doomed.new()
	loop.add_step(&"w1_heroes", doomed.step)
	loop.add_step(&"w1_heroes", steps.recording)
	doomed = null

	# Act
	loop.run_frames(2, FRAME_TIME)

	# Assert: the dead step is skipped and faulted each frame; the next step still runs.
	assert_eq(sink.fault_count(), 2)
	assert_eq(steps.ran, 2)
	assert_eq(view.frame_index(), 2)
	loop.free()
