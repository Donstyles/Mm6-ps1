## Frame-loop story 021: a base change closes every overlay from the top down, telling each owner
## `closed_from_outside`; the stack refuses a repeat and a stack past its depth (GDD rules 3, 10,
## 11 notes, AC-03, AC-39; ADR-0004 Decision 9).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Hears `asker_told` and `mode_changed`, in order, as one list of short words.
class Listener extends RefCounted:
	var heard: Array[String] = []
	var told: Array[Array] = []
	var asked_inside: Array[RequestAnswer] = []
	var flow: GameFlow

	func _init(watched: GameFlow) -> void:
		flow = watched
		flow.asker_told.connect(_on_asker_told)
		flow.mode_changed.connect(_on_mode_changed)

	func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
		heard.append("told:%s:%s" % [mode_id, event])
		told.append([asker, mode_id, event])
		asked_inside.append(flow.request(&"notice", ModeAsker.new(&"handler")))

	func _on_mode_changed(_change: ModeChange) -> void:
		heard.append("mode_changed")


var _flow: GameFlow
var _loop: FrameLoop
var _listener: Listener
var _log: Array[String] = []
var _t_owner: ModeAsker = ModeAsker.new(&"t_owner")
var _pause_owner: ModeAsker = ModeAsker.new(&"pause_owner")
var _crossing_owner: ModeAsker = ModeAsker.new(&"crossing_owner")
var _loader: ModeAsker = ModeAsker.new(&"loader")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


# Game flow over Exploring and the test overlays; `depth` is `max_stack_depth`.
func _build(depth: int = 6) -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch", &"loading"] as Array[StringName]})]
	# T is the test overlay: entered from Exploring, and the pause menu may open over it.
	modes.append(FlowFactory.row(&"conversation", {"pause_menu": true}))
	modes.append_array(FlowFactory.rows([&"pause", &"loading", &"crossing", &"service", &"notice"]
			as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning({"max_stack_depth": depth}), ClockWriter.new(view),
			view, RecordingAppExit.new(), deferrer, logger)
	_listener = Listener.new(_flow)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f0_modes", _flow.step_loading)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)


func _enter(mode_id: StringName, asker: ModeAsker) -> void:
	assert_eq(_flow.request(mode_id, asker).answer, RequestAnswer.Answer.YES, str(mode_id))
	_loop.run_frames(1, FRAME_TIME)


func test_loading_from_pause_leaves_loading_alone_and_tells_each_owner_top_down() -> void:
	_build()
	_enter(&"conversation", _t_owner)
	_enter(&"pause", _pause_owner)
	_listener.heard.clear()
	_listener.told.clear()
	var none: Array[LoadingTask] = []
	var slow_task: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _log,
			[LoadingTask.Status.PROGRESSED] as Array[LoadingTask.Status])]

	assert_eq(_flow.request_loading(none, slow_task, &"exploring", _loader).answer,
			RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"loading")
	assert_eq(_flow.top().base_mode_id, &"loading")
	if not assert_eq(_listener.told.size(), 2):
		return
	assert_true(is_same(_listener.told[0][0], _pause_owner), "Pause's owner first")
	assert_eq(_listener.told[0][1], &"pause")
	assert_eq(_listener.told[0][2], &"closed_from_outside")
	assert_true(is_same(_listener.told[1][0], _t_owner), "then T's owner")
	assert_eq(_listener.told[1][1], &"conversation")
	assert_eq(_listener.heard, ["told:pause:closed_from_outside",
			"told:conversation:closed_from_outside", "mode_changed"] as Array[String])


func test_each_owner_is_told_once_not_again_in_later_frames() -> void:
	_build()
	_enter(&"conversation", _t_owner)
	_enter(&"pause", _pause_owner)
	var none: Array[LoadingTask] = []
	var slow_task: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _log,
			[LoadingTask.Status.PROGRESSED] as Array[LoadingTask.Status])]
	_flow.request_loading(none, slow_task, &"exploring", _loader)

	_loop.run_frames(5, FRAME_TIME)

	assert_eq(_listener.told.size(), 2)


func test_a_handler_told_closed_from_outside_cannot_ask_for_anything() -> void:
	_build()
	_enter(&"crossing", _crossing_owner)
	var none: Array[LoadingTask] = []
	assert_eq(_flow.request_loading(none, none, &"exploring", _loader).answer, RequestAnswer.Answer.YES)

	_loop.run_frames(1, FRAME_TIME)

	if not assert_eq(_listener.asked_inside.size(), 1):
		return
	assert_eq(_listener.asked_inside[0].answer, RequestAnswer.Answer.NO)
	assert_eq(_listener.asked_inside[0].why, GameFlow.WHY_ANNOUNCING)


func test_pause_asked_for_while_on_the_stack_is_refused() -> void:
	_build()
	_enter(&"conversation", _t_owner)
	_enter(&"pause", _pause_owner)

	var answer: RequestAnswer = _flow.request(&"pause", _pause_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"already on the stack")


func test_a_fifth_mode_is_refused_when_the_depth_is_four() -> void:
	_build(4)
	_enter(&"conversation", _t_owner)
	_enter(&"service", _pause_owner)
	_enter(&"notice", _crossing_owner)

	var answer: RequestAnswer = _flow.request(&"pause", _pause_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"stack full")


func test_loading_from_a_crossing_runs_its_task_then_exploring_stands_alone() -> void:
	_build()
	_enter(&"crossing", _crossing_owner)
	var none: Array[LoadingTask] = []
	var one_task: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _log)]

	assert_eq(_flow.request_loading(none, one_task, &"exploring", _crossing_owner).answer,
			RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"loading")
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"exploring")
	assert_eq(_flow.top().base_mode_id, &"exploring")
	assert_eq(_flow.top().mode_id, _flow.top().base_mode_id, "Exploring alone on the stack")
	if assert_eq(_listener.told.size(), 1):
		assert_eq(_listener.told[0][1], &"crossing")
