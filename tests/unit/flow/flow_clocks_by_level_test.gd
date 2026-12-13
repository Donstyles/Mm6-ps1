## Frame-loop story 016: Staged holds the world clock, Stopped holds world and stage, and a Stopped
## mode accepted in frame N stops the world from frame N+1 (GDD rule 5, AC-05, AC-27; ADR-0004
## Decisions 3 and 5). "Until it is left" uses `leave` (story 022).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0
const TOLERANCE: float = 0.0001

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _asker: ModeAsker = ModeAsker.new(&"test")
var _ask_in_frame: int = -1
var _ask_mode: StringName = &""


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows([&"staged", &"pause", &"conversation"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _ask_step)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)


# Asks for `_ask_mode` while frame number `_ask_in_frame` runs (a request made in F2).
func _ask_step(clocks: ClockView) -> void:
	if clocks.frame_index() == _ask_in_frame:
		assert_eq(_flow.request(_ask_mode, _asker).answer, RequestAnswer.Answer.YES)


# Runs `seconds` of frames and returns how far [world, stage, interface] moved.
func _move_over(seconds: float) -> Array[float]:
	var before: Array[float] = [_view.world_time(), _view.stage_time(), _view.interface_time()]
	_loop.run_frames(roundi(seconds / FRAME_TIME), FRAME_TIME)
	return [_view.world_time() - before[0], _view.stage_time() - before[1],
			_view.interface_time() - before[2]]


func _enter_and_settle(mode_id: StringName) -> void:
	assert_eq(_flow.request(mode_id, _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)


func test_running_moves_all_three_clocks() -> void:
	_build()

	var moved: Array[float] = _move_over(2.0)

	assert_almost_eq(moved[0], 2.0, 0.001)
	assert_almost_eq(moved[1], 2.0, 0.001)
	assert_almost_eq(moved[2], 2.0, 0.001)


func test_a_staged_overlay_holds_the_world_and_moves_stage_and_interface() -> void:
	_build()
	_enter_and_settle(&"staged")

	var moved: Array[float] = _move_over(2.0)

	assert_almost_eq(moved[0], 0.0, TOLERANCE)
	assert_almost_eq(moved[1], 2.0, 0.001)
	assert_almost_eq(moved[2], 2.0, 0.001)


func test_pause_holds_world_and_stage_and_moves_the_interface() -> void:
	_build()
	_enter_and_settle(&"pause")

	var moved: Array[float] = _move_over(2.0)

	assert_almost_eq(moved[0], 0.0, TOLERANCE)
	assert_almost_eq(moved[1], 0.0, TOLERANCE)
	assert_almost_eq(moved[2], 2.0, 0.001)


func test_pause_over_a_staged_overlay_holds_the_stage_too() -> void:
	_build()
	_enter_and_settle(&"staged")
	_enter_and_settle(&"pause")

	var moved: Array[float] = _move_over(1.0)

	assert_almost_eq(moved[1], 0.0, TOLERANCE)
	assert_almost_eq(moved[2], 1.0, 0.001)


func test_a_stopped_overlay_accepted_in_frame_n_moves_the_world_in_n_and_not_after() -> void:
	_build()
	_ask_in_frame = _view.frame_index() + 3
	_ask_mode = &"conversation"
	_loop.run_frames(2, FRAME_TIME)
	var world_before_n: float = _view.world_time()

	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_view.frame_index(), _ask_in_frame)
	assert_almost_eq(_view.world_time() - world_before_n, FRAME_TIME, TOLERANCE, "frame N moves")

	for i: int in 30:
		var world_before: float = _view.world_time()
		_loop.run_frames(1, FRAME_TIME)
		assert_almost_eq(_view.world_time() - world_before, 0.0, TOLERANCE, "frame N+%d" % (i + 1))


func test_the_world_stays_held_until_the_overlay_is_left_then_moves() -> void:
	_build()
	_enter_and_settle(&"pause")
	var held: Array[float] = _move_over(1.0)

	assert_almost_eq(held[0], 0.0, TOLERANCE, "held while open")
	assert_eq(_flow.leave(&"pause", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	var moved: Array[float] = _move_over(1.0)

	assert_almost_eq(moved[0], 1.0, 0.001, "world moves again after the leave")
	assert_almost_eq(moved[1], 1.0, 0.001)
	assert_almost_eq(moved[2], 1.0, 0.001)
