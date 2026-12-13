## Frame-loop story 014: a close request begins closing in the frame it is read, in any mode, and
## abandons Loading's begun tasks (GDD rules 11b, 18, 19, AC-21; ADR-0004 Decisions 3 and 8,
## Validation 14). Driven by hand through a `FrameLoop`, with `RecordingAppExit` for the window.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _exit: RecordingAppExit
var _log: Array[String] = []
var _quit_asked: bool = false
var _closing_heard: int = 0
var _phases_run: Array[StringName] = []
var _modes_at_f7: Array[StringName] = []
var _asker: ModeAsker = ModeAsker.new(&"test")
var _sink: RecordingLogSink


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build(ids: Array[StringName], tasks: Array[LoadingTask]) -> void:
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_view = ClockView.new()
	_exit = RecordingAppExit.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	_flow = GameFlow.new(FlowFactory.rows(ids), FlowFactory.tuning(), ClockWriter.new(_view), _view,
			_exit, deferrer, logger)
	_flow.closing_began.connect(_on_closing_began)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.begin_closing_if_asked)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f0_modes", _flow.step_loading)
	_loop.add_step(&"f2_input", _quit_step)
	for phase: StringName in FrameLoop.PHASES:
		_loop.add_step(phase, _note_phase.bind(phase))
	_loop.add_step(&"f7_between", _note_mode)
	_flow.start(&"boot", tasks, &"exploring")


func _on_closing_began() -> void:
	_closing_heard += 1


func _note_phase(_clocks: ClockView, phase: StringName) -> void:
	_phases_run.append(phase)


func _note_mode(_clocks: ClockView) -> void:
	_modes_at_f7.append(_flow.top().mode_id)


# Two launch tasks: `leave` (done at once) and `load` (a fake threaded load that never finishes).
func _loading_tasks() -> Array[LoadingTask]:
	var working: Array[LoadingTask.Status] = [LoadingTask.Status.WORKING]
	return [RecordingLoadingTask.new(&"leave", _log),
			RecordingLoadingTask.new(&"load", _log, working)] as Array[LoadingTask]


func _ids() -> Array[StringName]:
	return [&"boot", &"loading", &"exploring", &"pause", &"notice"] as Array[StringName]


func _close_next_frame() -> void:
	_phases_run.clear()
	_modes_at_f7.clear()
	_exit.close_asked = true
	_loop.run_frames(1, FRAME_TIME)


func _assert_every_phase_ran() -> void:
	assert_eq(_phases_run.size(), FrameLoop.PHASES.size(), str(_phases_run))
	assert_eq(_phases_run[_phases_run.size() - 1], &"f7_between")


func test_close_in_loading_abandons_begun_tasks_runs_no_slice_and_drops_the_accepted_change() -> void:
	_build(_ids(), _loading_tasks())
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_log, ["leave:begin", "leave:run_slice", "load:begin", "load:run_slice"] as Array[String])
	var answer: RequestAnswer = _flow.request(&"notice", _asker)
	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	_log.clear()

	_close_next_frame()

	assert_eq(_log, ["load:abandon", "leave:abandon"] as Array[String])
	assert_eq(_modes_at_f7, [&"loading"] as Array[StringName], "notice was not applied")
	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)
	_assert_every_phase_ran()


func test_closing_is_acted_on_once_over_later_frames() -> void:
	_build(_ids(), _loading_tasks())
	_loop.run_frames(3, FRAME_TIME)
	_log.clear()

	_close_next_frame()
	_loop.run_frames(3, FRAME_TIME)

	assert_eq(_log, ["load:abandon", "leave:abandon"] as Array[String])
	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)


func test_quit_game_from_an_f2_step_does_the_same_and_abandons_the_tasks_itself() -> void:
	_build(_ids(), _loading_tasks())
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_flow.request(&"notice", _asker).answer, RequestAnswer.Answer.YES)
	_log.clear()
	_quit_asked = true

	_loop.run_frames(1, FRAME_TIME)
	var after_quit: Array[String] = _log.duplicate()
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(after_quit, ["load:run_slice", "load:abandon", "leave:abandon"] as Array[String],
			"F0 sliced before F2 asked; the abandons follow in F2")
	assert_eq(_log, after_quit, "no second abandon in later frames")
	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)


func _quit_step(_clocks: ClockView) -> void:
	if _quit_asked:
		_flow.quit_game()


func test_closing_begins_in_the_frame_it_is_read_in_boot() -> void:
	_build(_ids(), _loading_tasks())
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"boot")

	_close_next_frame()

	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)
	assert_eq(_modes_at_f7, [&"boot"] as Array[StringName])
	assert_eq(_log, [] as Array[String])
	_assert_every_phase_ran()


func test_closing_begins_in_the_frame_it_is_read_in_exploring() -> void:
	var none: Array[LoadingTask] = []
	_build(_ids(), none)
	_loop.run_frames(5, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"exploring")

	_close_next_frame()

	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)
	_assert_every_phase_ran()


func test_closing_begins_in_the_frame_it_is_read_with_pause_on_top() -> void:
	var none: Array[LoadingTask] = []
	_build(_ids(), none)
	_loop.run_frames(5, FRAME_TIME)
	assert_eq(_flow.request(&"pause", _asker).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"pause")

	_close_next_frame()

	assert_eq(_closing_heard, 1)
	assert_eq(_exit.exit_wishes, 1)
	assert_eq(_modes_at_f7, [&"pause"] as Array[StringName])
	_assert_every_phase_ran()


func test_requests_after_closing_began_are_answered_and_never_applied() -> void:
	var none: Array[LoadingTask] = []
	_build(_ids(), none)
	_loop.run_frames(5, FRAME_TIME)
	_close_next_frame()

	var answer: RequestAnswer = _flow.request(&"pause", _asker)
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(_flow.top().mode_id, &"exploring")


func test_no_close_request_changes_nothing() -> void:
	_build(_ids(), _loading_tasks())

	_loop.run_frames(4, FRAME_TIME)

	assert_eq(_closing_heard, 0)
	assert_eq(_exit.exit_wishes, 0)
	assert_eq(_flow.top().mode_id, &"loading")


# Rule 19: a quit asked by a listener while Game flow announces is never refused. It is kept and
# acted on by the next F0 close step, the same way as the window's request.
func test_quit_game_asked_while_announcing_is_kept_and_begins_closing_at_the_next_f0() -> void:
	_build(_ids(), [] as Array[LoadingTask])
	_loop.run_frames(3, FRAME_TIME)
	_flow.mode_changed.connect(_quit_from_listener)
	assert_eq(_flow.request(&"pause", _asker).answer, RequestAnswer.Answer.YES)

	_loop.run_frames(1, FRAME_TIME)
	var faults_after_announce: int = _sink.fault_count()
	var heard_after_announce: int = _closing_heard
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(faults_after_announce, 0, "the quit is not refused with a fault")
	assert_eq(heard_after_announce, 0, "closing does not begin inside the announcement")
	assert_eq(_closing_heard, 1, "the next F0 begins closing")
	assert_eq(_exit.exit_wishes, 1)
	assert_true(_flow.is_closing())


func _quit_from_listener(_change: ModeChange) -> void:
	_flow.quit_game()
