## Frame-loop story 015: the level in force is the most stopped level on the stack, and Stopped
## when the stack is empty (GDD rule 4, formula 1, AC-04, AC-26; ADR-0004 Decisions 5 and 9).
## The "left" halves of AC-04 use `leave` (story 022).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _sink: RecordingLogSink
var _asker: ModeAsker = ModeAsker.new(&"test")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows([&"staged", &"pause"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")


# Asks for `mode_id`, runs the frame that applies it and returns the level read after it.
func _enter(mode_id: StringName) -> ClockView.Level:
	assert_eq(_flow.request(mode_id, _asker).answer, RequestAnswer.Answer.YES, str(mode_id))
	_loop.run_frames(1, FRAME_TIME)
	return _view.level_in_force()


func test_exploring_alone_is_running() -> void:
	_build()

	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_view.level_in_force(), ClockView.Level.RUNNING)
	assert_eq(_flow.level_in_force(), ClockView.Level.RUNNING)


func test_a_staged_overlay_makes_the_level_staged() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_enter(&"staged"), ClockView.Level.STAGED)
	assert_eq(_flow.level_in_force(), ClockView.Level.STAGED)


func test_pause_over_a_staged_overlay_makes_the_level_stopped() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	_enter(&"staged")

	assert_eq(_enter(&"pause"), ClockView.Level.STOPPED)


# Leaves `mode_id` as its owner and runs the frame that applies it; returns the level read after it.
func _leave(mode_id: StringName) -> ClockView.Level:
	assert_eq(_flow.leave(mode_id, _asker).answer, RequestAnswer.Answer.YES, str(mode_id))
	_loop.run_frames(1, FRAME_TIME)
	return _view.level_in_force()


func test_leaving_pause_over_a_staged_overlay_makes_the_level_staged() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	_enter(&"staged")
	_enter(&"pause")

	assert_eq(_leave(&"pause"), ClockView.Level.STAGED)
	assert_eq(_flow.level_in_force(), ClockView.Level.STAGED)
	assert_eq(_flow.top().mode_id, &"staged")


func test_leaving_the_staged_overlay_makes_the_level_running() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	_enter(&"staged")
	_enter(&"pause")
	_leave(&"pause")

	assert_eq(_leave(&"staged"), ClockView.Level.RUNNING)
	assert_eq(_flow.level_in_force(), ClockView.Level.RUNNING)
	assert_eq(_flow.top().mode_id, &"exploring")


func test_the_level_is_the_most_stopped_not_the_top() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	_enter(&"staged")
	_enter(&"pause")
	_loop.run_frames(3, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"pause")
	assert_eq(_view.level_in_force(), ClockView.Level.STOPPED)


func test_an_empty_stack_reads_stopped_and_the_fault_is_logged_once() -> void:
	_build()
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_view.level_in_force(), ClockView.Level.RUNNING)
	var before: int = _sink.fault_count()

	_flow._stack.clear()
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_view.level_in_force(), ClockView.Level.STOPPED)
	assert_eq(_flow.level_in_force(), ClockView.Level.STOPPED)
	assert_eq(_sink.fault_count() - before, 1)
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_sink.fault_count() - before, 1, "logged once, not every frame")


func test_start_up_with_no_mode_applied_yet_logs_no_fault() -> void:
	_build()

	assert_eq(_flow.level_in_force(), ClockView.Level.STOPPED)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_sink.fault_count(), 0)
