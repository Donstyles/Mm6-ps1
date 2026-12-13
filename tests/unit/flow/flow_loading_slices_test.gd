## Frame-loop story 012: Loading runs its tasks one at a time, one slice a frame, and ends after
## the last (GDD rule 18, AC-20 no-tasks case; ADR-0004 Decisions 3 and 4, Validation 6).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _log: Array[String] = []
var _asker: ModeAsker = ModeAsker.new(&"test")
var _tops: Array[TopState] = []
var _ask_tasks: Array[LoadingTask] = []
var _answer: RequestAnswer


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [
		FlowFactory.row(&"exploring", {"entered_from": [&"launch", &"loading"] as Array[StringName]}),
		FlowFactory.row(&"loading", {"entered_from": [&"exploring"] as Array[StringName]}),
	]
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _mark_frame)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f0_modes", _flow.step_loading)
	_loop.add_step(&"f2_input", _ask)
	_loop.add_step(&"f7_between", _record)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")


func _mark_frame(_clocks: ClockView) -> void:
	_log.append("frame")


func _ask(clocks: ClockView) -> void:
	if clocks.frame_index() == 2:
		var none: Array[LoadingTask] = []
		_answer = _flow.request_loading(none, _ask_tasks, &"exploring", _asker)


func _record(_clocks: ClockView) -> void:
	_tops.append(_flow.top())


func _two_tasks() -> Array[LoadingTask]:
	var once: Array[LoadingTask.Status] = [LoadingTask.Status.PROGRESSED, LoadingTask.Status.DONE]
	return [RecordingLoadingTask.new(&"t1", _log, once),
			RecordingLoadingTask.new(&"t2", _log, once)] as Array[LoadingTask]


func _tops_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for top: TopState in _tops:
		ids.append(top.mode_id)
	return ids


func test_two_tasks_run_one_slice_a_frame_in_order_and_loading_ends_after_the_last() -> void:
	_build()
	_ask_tasks = _two_tasks()

	_loop.run_frames(7, FRAME_TIME)

	assert_eq(_answer.answer, RequestAnswer.Answer.YES)
	var expected: Array[String] = ["frame", "frame", "frame", "t1:begin", "t1:run_slice",
			"frame", "t1:run_slice", "frame", "t2:begin", "t2:run_slice",
			"frame", "t2:run_slice", "frame"]
	assert_eq(_log, expected)
	assert_eq(_tops_ids(), [&"exploring", &"exploring", &"loading", &"loading", &"loading",
			&"loading", &"exploring"] as Array[StringName])
	assert_eq(_flow.top().reasons, [&"by itself"] as Array[StringName])


func test_loading_with_no_tasks_ends_on_the_next_frame() -> void:
	_build()

	_loop.run_frames(4, FRAME_TIME)

	assert_eq(_tops_ids(), [&"exploring", &"exploring", &"loading", &"exploring"] as Array[StringName])


func test_loading_is_asked_for_only_once_per_run() -> void:
	_build()
	_ask_tasks = _two_tasks()

	_loop.run_frames(12, FRAME_TIME)

	assert_eq(_tops_ids().count(&"loading"), 4)
	assert_eq(_tops_ids()[11], &"exploring")
