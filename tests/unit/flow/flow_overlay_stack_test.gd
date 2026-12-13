## Frame-loop story 020: leaving an overlay puts the mode beneath back on top, with the reason
## "returned to", and in every frame exactly one mode is on top (GDD rules 1 and 3, AC-01;
## ADR-0004 Decision 9).
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _conversation_owner: ModeAsker = ModeAsker.new(&"conversation_owner")
var _service_owner: ModeAsker = ModeAsker.new(&"service_owner")
var _changes: Array[ModeChange] = []
var _tops: Array[TopState] = []
var _frames_without_one_top: int = 0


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
	modes.append_array(FlowFactory.rows([&"conversation", &"service"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_flow.mode_changed.connect(_on_mode_changed)
	_flow.top_changed.connect(_on_top_changed)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	_loop.add_step(&"f2_input", _check_one_top)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)
	_ask(&"conversation", _conversation_owner)
	_ask(&"service", _service_owner)
	_changes.clear()
	_tops.clear()


func _on_mode_changed(change: ModeChange) -> void:
	_changes.append(change)


func _on_top_changed(top: TopState) -> void:
	_tops.append(top)


# Every frame, once the stack is applied, one top is named and it is a mode of the stack.
func _check_one_top(_clocks: ClockView) -> void:
	var top: TopState = _flow.top()
	if top.mode_id == &"" or top.base_mode_id == &"":
		_frames_without_one_top += 1


func _ask(mode_id: StringName, asker: ModeAsker) -> void:
	assert_eq(_flow.request(mode_id, asker).answer, RequestAnswer.Answer.YES, str(mode_id))
	_loop.run_frames(1, FRAME_TIME)


func _leave(mode_id: StringName, asker: ModeAsker) -> void:
	assert_eq(_flow.leave(mode_id, asker).answer, RequestAnswer.Answer.YES, str(mode_id))
	_loop.run_frames(1, FRAME_TIME)


func test_leaving_the_service_puts_the_conversation_back_on_top_returned_to() -> void:
	_build()

	_leave(&"service", _service_owner)

	assert_eq(_flow.top().mode_id, &"conversation")
	assert_eq(_flow.top().reasons, [&"returned to"] as Array[StringName])
	assert_eq(_flow.top().base_mode_id, &"exploring")


func test_leaving_the_conversation_puts_exploring_back_on_top() -> void:
	_build()
	_leave(&"service", _service_owner)

	_leave(&"conversation", _conversation_owner)

	assert_eq(_flow.top().mode_id, &"exploring")
	assert_eq(_flow.top().reasons, [&"returned to"] as Array[StringName])
	assert_eq(_flow.top().context, &"exploring")


func test_a_leave_is_announced_as_left_naming_the_mode_that_went() -> void:
	_build()

	_leave(&"service", _service_owner)

	assert_eq(_changes.size(), 1)
	assert_eq(_changes[0].kind, ModeChange.Kind.LEFT)
	assert_eq(_changes[0].mode_left, &"service")
	assert_eq(_changes[0].mode_entered, &"")
	assert_eq(_tops.size(), 1)


func test_the_leave_is_applied_in_the_next_frame_not_this_one() -> void:
	_build()

	assert_eq(_flow.leave(&"service", _service_owner).answer, RequestAnswer.Answer.YES)

	assert_eq(_flow.top().mode_id, &"service", "still on top in the asking frame")
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"conversation")


func test_exactly_one_mode_is_on_top_in_every_frame_of_the_sequence() -> void:
	_build()

	_leave(&"service", _service_owner)
	_loop.run_frames(2, FRAME_TIME)
	_leave(&"conversation", _conversation_owner)
	_loop.run_frames(2, FRAME_TIME)

	assert_eq(_frames_without_one_top, 0)
	assert_eq(_changes.size(), 2, "one change a leave, none in the quiet frames")
