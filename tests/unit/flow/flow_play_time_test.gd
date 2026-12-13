## Frame-loop story 019: play time adds each frame's time while the level is not Stopped, at most
## 1.0 s a frame (GDD rule 21, formula 4, AC-23; ADR-0004 Decision 5 step 7).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 0.0167
const TOLERANCE: float = 0.0001

var _flow: GameFlow
var _loop: FrameLoop
var _asker: ModeAsker = ModeAsker.new(&"test")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows([&"staged", &"pause"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(1, FRAME_TIME)


# Enters `mode_id`, runs the frame that applies it, and returns play time after that frame.
func _enter(mode_id: StringName) -> float:
	assert_eq(_flow.request(mode_id, _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	return _flow.play_time()


func test_play_time_counts_running_and_staged_frames_and_not_stopped_ones() -> void:
	_build()
	var start: float = _flow.play_time()
	_loop.run_frames(100, FRAME_TIME)
	_enter(&"staged")
	_loop.run_frames(99, FRAME_TIME)
	_enter(&"pause")
	_loop.run_frames(99, FRAME_TIME)

	assert_almost_eq(_flow.play_time() - start, 3.34, TOLERANCE)


func test_a_stopped_frame_adds_nothing() -> void:
	_build()
	_enter(&"pause")
	var held: float = _flow.play_time()

	_loop.run_frames(10, FRAME_TIME)

	assert_eq(_flow.play_time(), held)


func test_one_huge_frame_adds_one_second() -> void:
	_build()
	var before: float = _flow.play_time()

	_loop.run_frames(1, 28800.0)

	assert_almost_eq(_flow.play_time() - before, 1.0, TOLERANCE)


func test_a_bad_frame_time_adds_nothing() -> void:
	_build()
	var before: float = _flow.play_time()

	_loop.run_frames(1, NAN)

	assert_eq(_flow.play_time(), before)
