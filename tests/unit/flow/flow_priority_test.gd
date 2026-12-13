## Frame-loop story 023: two requests in one frame are settled by priority, a displaced asker is
## told once, and a held Defeat is never lost except to a base change (GDD rules 8, 8a, 9, AC-10;
## ADR-0004 Decision 9).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0


## Records what `asker_told` and `mode_changed` say.
class Listener extends RefCounted:
	var told: Array[Array] = []
	var changes: Array[ModeChange] = []

	func _init(watched: GameFlow) -> void:
		watched.asker_told.connect(_on_asker_told)
		watched.mode_changed.connect(_on_mode_changed)

	func _on_asker_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
		told.append([asker, mode_id, event])

	func _on_mode_changed(change: ModeChange) -> void:
		changes.append(change)


var _flow: GameFlow
var _loop: FrameLoop
var _view: ClockView
var _listener: Listener
var _a: ModeAsker = ModeAsker.new(&"a")
var _b: ModeAsker = ModeAsker.new(&"b")
var _defeat_owner: ModeAsker = ModeAsker.new(&"defeat_owner")
var _notice_owner: ModeAsker = ModeAsker.new(&"notice_owner")
var _base_owner: ModeAsker = ModeAsker.new(&"base_owner")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


# Exploring over launch, test overlays of priority 90, 30 (twice) and 50, Defeat, Notice and a test
# base mode `arena` enterable from Notice.
func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	_view = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append(FlowFactory.row(&"conversation", {"mode_id": &"p90", "priority": 90}))
	modes.append(FlowFactory.row(&"conversation", {"mode_id": &"p30", "priority": 30}))
	modes.append(FlowFactory.row(&"conversation", {"mode_id": &"p30b", "priority": 30}))
	modes.append(FlowFactory.row(&"conversation"))
	modes.append(FlowFactory.row(&"service", {"mode_id": &"p30c", "priority": 30,
			"entered_from": [&"conversation"] as Array[StringName]}))
	modes.append(FlowFactory.row(&"exploring", {"mode_id": &"arena",
			"entered_from": [&"notice"] as Array[StringName]}))
	modes.append(FlowFactory.row(&"defeat",
			{"entered_from": [&"exploring", &"arena"] as Array[StringName]}))
	modes.append(FlowFactory.row(&"notice"))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(_view), _view,
			RecordingAppExit.new(), deferrer, logger)
	_listener = Listener.new(_flow)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), _view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)


func _yes(answer: RequestAnswer) -> bool:
	return answer.answer == RequestAnswer.Answer.YES


func _told_events() -> Array[String]:
	var events: Array[String] = []
	for entry: Array in _listener.told:
		events.append("%s:%s" % [entry[1], entry[2]])
	return events


func test_higher_priority_asked_first_wins_and_the_lower_is_refused() -> void:
	_build()

	var first: RequestAnswer = _flow.request(&"p90", _a)
	var second: RequestAnswer = _flow.request(&"p30", _b)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(first.answer, RequestAnswer.Answer.YES)
	assert_eq(second.answer, RequestAnswer.Answer.NO)
	assert_eq(second.why, &"lower priority")
	assert_eq(_flow.top().mode_id, &"p90")
	assert_eq(_listener.told.size(), 0, "a refusal is an answer, never an event")


func test_higher_priority_asked_later_displaces_and_tells_the_first_asker_once() -> void:
	_build()

	var first: RequestAnswer = _flow.request(&"p30", _a)
	var second: RequestAnswer = _flow.request(&"p90", _b)
	_loop.run_frames(3, FRAME_TIME)

	assert_eq(first.answer, RequestAnswer.Answer.YES)
	assert_eq(second.answer, RequestAnswer.Answer.YES)
	assert_eq(_flow.top().mode_id, &"p90")
	if assert_eq(_listener.told.size(), 1, "told once"):
		assert_true(is_same(_listener.told[0][0], _a))
		assert_eq(_listener.told[0][1], &"p30")
		assert_eq(_listener.told[0][2], &"displaced")


func test_of_two_equal_priorities_the_first_asked_is_entered() -> void:
	_build()

	var first: RequestAnswer = _flow.request(&"p30", _a)
	var second: RequestAnswer = _flow.request(&"p30b", _b)
	_loop.run_frames(1, FRAME_TIME)

	assert_eq(first.answer, RequestAnswer.Answer.YES)
	assert_eq(second.answer, RequestAnswer.Answer.NO)
	assert_eq(second.why, &"same priority, asked later")
	assert_eq(_flow.top().mode_id, &"p30")


func test_a_leave_of_higher_priority_displaces_a_pending_request() -> void:
	_build()
	assert_true(_yes(_flow.request(&"conversation", _a)))
	_loop.run_frames(1, FRAME_TIME)

	var entering: RequestAnswer = _flow.request(&"p30c", _b)
	var leaving: RequestAnswer = _flow.leave(&"conversation", _a)
	_loop.run_frames(1, FRAME_TIME)

	assert_true(_yes(entering))
	assert_true(_yes(leaving), "the leave has the priority of the mode left (50 over 30)")
	assert_eq(_flow.top().mode_id, &"exploring")
	assert_eq(_told_events(), ["p30c:displaced"] as Array[String])


func test_a_second_leave_in_one_frame_is_refused_same_priority_asked_later() -> void:
	_build()
	assert_true(_yes(_flow.request(&"conversation", _a)))
	_loop.run_frames(1, FRAME_TIME)

	var entering: RequestAnswer = _flow.request(&"p30c", _b)
	var other: RequestAnswer = _flow.leave(&"conversation", _a)

	assert_true(_yes(entering))
	assert_true(_yes(other))
	var again: RequestAnswer = _flow.leave(&"conversation", _a)
	assert_eq(again.answer, RequestAnswer.Answer.NO)
	assert_eq(again.why, &"same priority, asked later")


func test_defeat_asked_under_a_higher_notice_is_held_and_told_held() -> void:
	_build()

	var notice: RequestAnswer = _flow.request(&"notice", _notice_owner)
	var defeat: RequestAnswer = _flow.request(&"defeat", _defeat_owner)
	_loop.run_frames(1, FRAME_TIME)

	assert_true(_yes(notice))
	assert_eq(defeat.answer, RequestAnswer.Answer.HELD)
	assert_eq(_flow.top().mode_id, &"notice")
	if assert_eq(_listener.told.size(), 1):
		assert_true(is_same(_listener.told[0][0], _defeat_owner))
		assert_eq(_listener.told[0][1], &"defeat")
		assert_eq(_listener.told[0][2], &"held")


func test_leaving_the_notice_enters_the_held_defeat_in_one_change_with_no_running_frame() -> void:
	_build()
	_flow.request(&"notice", _notice_owner)
	_flow.request(&"defeat", _defeat_owner)
	var world_before: float = _view.world_time()
	_loop.run_frames(1, FRAME_TIME)
	var running_frames: int = 0
	_loop.run_frames(2, FRAME_TIME)
	_listener.changes.clear()

	var leave: RequestAnswer = _flow.leave(&"notice", _notice_owner)
	for i: int in 2:
		_loop.run_frames(1, FRAME_TIME)
		if _flow.level_in_force() == ClockView.Level.RUNNING:
			running_frames += 1
		if i == 0:
			assert_eq(_flow.top().mode_id, &"defeat")

	assert_true(_yes(leave))
	assert_eq(running_frames, 0, "the level was never Running")
	assert_eq(_view.world_time(), world_before, "the world clock did not move")
	assert_eq(_flow.top().phase, &"watching")
	if assert_eq(_listener.changes.size(), 1, "one change"):
		assert_eq(_listener.changes[0].kind, ModeChange.Kind.REPLACED)
		assert_eq(_listener.changes[0].mode_left, &"notice")
		assert_eq(_listener.changes[0].mode_entered, &"defeat")


func test_a_base_change_from_the_notice_drops_the_held_defeat() -> void:
	_build()
	_flow.request(&"notice", _notice_owner)
	_flow.request(&"defeat", _defeat_owner)
	_loop.run_frames(2, FRAME_TIME)

	var answer: RequestAnswer = _flow.request(&"arena", _base_owner)
	_loop.run_frames(1, FRAME_TIME)

	assert_true(_yes(answer))
	assert_eq(_flow.top().mode_id, &"arena")
	assert_true(_yes(_flow.request(&"notice", _notice_owner)))
	_loop.run_frames(2, FRAME_TIME)
	assert_true(_yes(_flow.leave(&"notice", _notice_owner)))
	_loop.run_frames(3, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"arena", "Defeat is not on top later")


func test_defeat_displaced_by_a_notice_asked_later_is_held_not_lost() -> void:
	_build()
	var defeat: RequestAnswer = _flow.request(&"defeat", _defeat_owner)
	var notice: RequestAnswer = _flow.request(&"notice", _notice_owner)
	_loop.run_frames(2, FRAME_TIME)

	assert_true(_yes(defeat))
	assert_true(_yes(notice))
	assert_eq(_flow.top().mode_id, &"notice")
	assert_eq(_told_events(), ["defeat:held"] as Array[String])
	_flow.leave(&"notice", _notice_owner)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"defeat")
