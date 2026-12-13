## Frame-loop story 018: after Running returns, the world clock waits `resume_delay` on the
## interface clock (GDD rules 14 and 15, AC-15; ADR-0004 Decision 5 step 5). The level turns
## Running here by a base change from Loading, and for Pause by leaving it (story 022).
extends "res://tests/support/test_case.gd"

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _asker: ModeAsker = ModeAsker.new(&"test")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


# Builds Game flow over `start_row` (Loading, Stopped, by default) and Exploring, with `resume_delay`.
func _build(resume_delay: float, start_row: StringName = &"loading") -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(start_row,
			{"entered_from": [&"launch"] as Array[StringName]})]
	var others: Array[StringName] = [&"exploring"]
	if start_row != &"loading":
		others.append(&"loading")
	others.append(&"pause")
	modes.append_array(FlowFactory.rows(others))
	_flow = GameFlow.new(modes, FlowFactory.tuning({"resume_delay": resume_delay}), ClockWriter.new(_view),
			_view, RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(start_row, no_tasks, &"")
	_loop.run_frames(3, 0.1)


# Asks for Exploring and runs the frame that applies it: frame R, the first at Running.
func _return_to_running(frame_time: float) -> void:
	assert_eq(_flow.request(&"exploring", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, frame_time)


func test_with_no_delay_the_first_running_frame_moves_the_world_by_at_most_the_cap() -> void:
	_build(0.0)

	_return_to_running(0.5)

	assert_eq(_view.level_in_force(), ClockView.Level.RUNNING)
	assert_true(_view.world_running())
	assert_almost_eq(_view.world_step(), 0.1, 0.00001, "cut at max_world_step")


func test_a_delay_holds_the_world_clock_for_frames_r_to_r_plus_4_and_frame_r_plus_5_moves_it() -> void:
	_build(0.5)
	var world_before: float = _view.world_time()

	_return_to_running(0.1)
	for frame: int in 5:
		assert_eq(_view.level_in_force(), ClockView.Level.RUNNING, "frame R+%d" % frame)
		assert_false(_view.world_running(), "frame R+%d" % frame)
		assert_eq(_view.world_time(), world_before, "frame R+%d" % frame)
		assert_eq(_view.world_step(), 0.0, "frame R+%d" % frame)
		_loop.run_frames(1, 0.1)

	assert_true(_view.world_running(), "frame R+5")
	assert_almost_eq(_view.world_step(), 0.1, 0.00001)
	assert_almost_eq(_view.world_time() - world_before, 0.1, 0.00001)


func test_the_delay_counts_from_the_frame_the_level_turned_running() -> void:
	_build(0.5)
	_loop.run_frames(4, 0.1)
	_return_to_running(0.1)
	_loop.run_frames(3, 0.1)

	assert_false(_view.world_running(), "R+3 is still held")
	_loop.run_frames(2, 0.1)
	assert_true(_view.world_running(), "R+5 moves")


func test_starting_in_exploring_waits_the_delay_from_the_first_frame() -> void:
	_build(0.5, &"exploring")

	assert_false(_view.world_running(), "frame 3 starts 0.2 s after frame 1")
	_loop.run_frames(3, 0.1)
	assert_true(_view.world_running(), "frame 6 starts 0.5 s after frame 1")


func test_stage_and_interface_clocks_are_not_held_by_the_delay() -> void:
	_build(0.5)
	var stage_before: float = _view.stage_time()

	_return_to_running(0.1)

	assert_almost_eq(_view.stage_time() - stage_before, 0.1, 0.00001)
	assert_almost_eq(_view.interface_step(), 0.1, 0.00001)


# Exploring running, Pause opened and settled; returns after the frame that left Pause (frame R).
func _leave_pause(frame_time: float) -> void:
	assert_eq(_flow.request(&"pause", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(2, frame_time)
	assert_eq(_view.level_in_force(), ClockView.Level.STOPPED)
	assert_eq(_flow.leave(&"pause", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, frame_time)


func test_leaving_pause_with_no_delay_runs_the_world_in_the_next_frame_by_at_most_the_cap() -> void:
	_build(0.0, &"exploring")
	_loop.run_frames(2, 0.1)

	_leave_pause(0.5)

	assert_eq(_view.level_in_force(), ClockView.Level.RUNNING)
	assert_true(_view.world_running())
	assert_almost_eq(_view.world_step(), 0.1, 0.00001, "cut at max_world_step")


func test_leaving_pause_with_a_delay_holds_the_world_for_five_frames() -> void:
	_build(0.5, &"exploring")
	_loop.run_frames(2, 0.1)

	_leave_pause(0.1)
	var world_before: float = _view.world_time()
	for frame: int in 5:
		assert_eq(_view.level_in_force(), ClockView.Level.RUNNING, "frame R+%d" % frame)
		assert_false(_view.world_running(), "frame R+%d" % frame)
		assert_eq(_view.world_time(), world_before, "frame R+%d" % frame)
		_loop.run_frames(1, 0.1)

	assert_true(_view.world_running(), "frame R+5")
	assert_almost_eq(_view.world_time() - world_before, 0.1, 0.00001)
