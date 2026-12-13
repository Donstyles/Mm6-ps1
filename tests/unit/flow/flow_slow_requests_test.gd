## Frame-loop story 017: the slowest live slow request sets world speed, each cut at
## `slow_max_duration` on the interface clock (GDD rule 7, formula 3, AC-08, AC-25; ADR-0004
## Decision 5 step 3).
extends "res://tests/support/test_case.gd"

const STEP: float = 0.05

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _sink: RecordingLogSink
var _asker: ModeAsker = ModeAsker.new(&"test")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


# Builds Game flow over `start_row` (entered from launch) and `extra` rows, and runs 2 frames.
func _build(start_row: StringName = &"exploring", extra: Array[StringName] = []) -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(start_row,
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows(extra))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(start_row, no_tasks, &"")
	_loop.run_frames(2, STEP)


# Runs `n` frames of STEP and returns the world speed the last one wrote.
func _speed_after(n: int) -> float:
	_loop.run_frames(n, STEP)
	return _view.world_speed()


func test_the_slowest_live_request_sets_the_speed_and_each_ends_on_its_time() -> void:
	_build()
	_flow.slow(0.2, 0.08)
	_flow.slow(0.5, 0.30)

	assert_almost_eq(_speed_after(1), 0.2, 0.00001, "at 0.05 s")
	assert_almost_eq(_speed_after(3), 0.5, 0.00001, "at 0.20 s")
	assert_almost_eq(_speed_after(3), 1.0, 0.00001, "at 0.35 s")


func test_a_request_ends_exactly_on_its_duration() -> void:
	_build()
	_flow.slow(0.5, 0.30)

	assert_almost_eq(_speed_after(5), 0.5, 0.00001, "at 0.25 s")
	assert_almost_eq(_speed_after(1), 1.0, 0.00001, "at 0.30 s")


func test_a_speed_above_one_counts_as_one_and_below_zero_as_zero() -> void:
	_build()
	_flow.slow(1.5, 1.0)
	assert_almost_eq(_speed_after(1), 1.0, 0.00001)

	_flow.slow(-1.0, 1.0)
	assert_almost_eq(_speed_after(1), 0.0, 0.00001)
	assert_almost_eq(_view.world_step(), 0.0, 0.00001)


func test_a_long_request_is_cut_at_slow_max_duration() -> void:
	_build()
	_flow.slow(0.5, 60.0)

	assert_almost_eq(_speed_after(19), 0.5, 0.00001, "at 0.95 s")
	assert_almost_eq(_speed_after(1), 1.0, 0.00001, "at 1.00 s")


func test_a_request_made_while_stopped_has_expired_when_the_world_runs_again() -> void:
	_build(&"loading", [&"exploring"] as Array[StringName])
	assert_eq(_view.level_in_force(), ClockView.Level.STOPPED)
	_flow.slow(0.2, 0.5)
	_loop.run_frames(20, STEP)
	assert_eq(_flow.request(&"exploring", _asker).answer, RequestAnswer.Answer.YES)

	_loop.run_frames(1, STEP)

	assert_eq(_view.level_in_force(), ClockView.Level.RUNNING)
	assert_almost_eq(_view.world_speed(), 1.0, 0.00001)
	assert_almost_eq(_view.world_step(), STEP, 0.00001)


func test_a_full_list_drops_the_oldest_with_one_fault() -> void:
	_build()
	_flow.slow(0.1, 1.0)
	for i: int in GameFlow.SLOW_SLOTS - 1:
		_flow.slow(0.9, 1.0)
	assert_eq(_sink.fault_count(), 0)
	assert_almost_eq(_speed_after(1), 0.1, 0.00001)

	_flow.slow(0.8, 1.0)

	assert_eq(_sink.fault_count(), 1)
	assert_almost_eq(_speed_after(1), 0.8, 0.00001, "the oldest, 0.1, is gone")


func test_a_request_made_while_announcing_is_refused() -> void:
	_build()
	_flow._announcing = true
	_flow.slow(0.2, 1.0)
	_flow._announcing = false

	assert_eq(_sink.fault_count(), 1)
	assert_almost_eq(_speed_after(1), 1.0, 0.00001)
