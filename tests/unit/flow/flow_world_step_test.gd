## Frame-loop story 008: Game flow writes the world step by formula 2 and cuts a frame at 1.0 s
## (GDD AC-07; ADR-0004 Decisions 5 and 6).
extends "res://tests/support/test_case.gd"

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _sink: RecordingLogSink
var _asker: ModeAsker = ModeAsker.new(&"test")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build(start_row: StringName = &"exploring", extra: Array[StringName] = []) -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(start_row, {"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows(extra))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(start_row, no_tasks, &"")


# Runs one frame of `frame_time` and returns [world, stage, interface] steps.
func _frame(frame_time: float) -> Array[float]:
	_loop.run_frames(1, frame_time)
	return [_view.world_step(), _view.stage_step(), _view.interface_step()]


func test_world_steps_follow_formula_2_for_ordinary_and_odd_frames() -> void:
	_build()
	var frames_in: Array[float] = [0.0167, 0.75, 0.0, 2.0, -1.0, NAN, INF]
	var expected_world: Array[float] = [0.0167, 0.10, 0.0, 0.10, 0.0, 0.0, 0.0]
	var faults_before: int = _sink.fault_count()

	for i: int in frames_in.size():
		var steps: Array[float] = _frame(frames_in[i])
		assert_almost_eq(steps[0], expected_world[i], 0.00001, "frame %d" % i)
		if i == 3:
			assert_almost_eq(steps[1], 0.10, 0.00001)
			assert_almost_eq(steps[2], 1.0, 0.00001)

	assert_eq(_sink.fault_count() - faults_before, 3)


func test_each_bad_frame_time_is_one_fault_and_reads_as_zero() -> void:
	_build()
	for bad: float in [-1.0, NAN, INF]:
		var before: int = _sink.fault_count()
		var steps: Array[float] = _frame(bad)

		assert_eq(_sink.fault_count() - before, 1)
		assert_eq(steps[2], 0.0)


func test_a_slow_request_scales_the_world_step_and_not_the_stage() -> void:
	_build()
	_frame(0.0167)
	_flow.slow(0.2, 1.0)

	var steps: Array[float] = _frame(0.0167)

	assert_almost_eq(steps[0], 0.0033, 0.0001)
	assert_almost_eq(steps[1], 0.0167, 0.00001)
	assert_almost_eq(_view.world_speed(), 0.2, 0.00001)


func test_a_stopped_overlay_gives_a_world_step_of_zero() -> void:
	_build(&"exploring", [&"conversation"])
	_frame(0.0167)
	assert_eq(_flow.request(&"conversation", _asker).answer, RequestAnswer.Answer.YES)
	_frame(0.0167)

	var steps: Array[float] = _frame(0.0167)

	assert_eq(steps[0], 0.0)
	assert_eq(steps[1], 0.0)
	assert_almost_eq(steps[2], 0.0167, 0.00001)


func test_ten_frames_of_two_tenths_move_the_world_one_second_and_the_interface_two() -> void:
	_build()

	for i: int in 10:
		_frame(0.2)

	assert_almost_eq(_view.world_time(), 1.0, 0.0001)
	assert_almost_eq(_view.interface_time(), 2.0, 0.0001)


func test_the_cap_constant_is_one_second() -> void:
	assert_eq(GameFlow.MAX_FRAME_TIME, 1.0)
