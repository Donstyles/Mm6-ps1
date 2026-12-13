## Frame-loop story 022: only the mode on top can be left, and only by the asker that entered it
## (GDD rule 10, AC-11; ADR-0004 Decision 9). Tokens are compared, never labels.
extends "res://tests/support/test_case.gd"

const FRAME_TIME: float = 1.0 / 60.0

var _flow: GameFlow
var _loop: FrameLoop
var _conversation_owner: ModeAsker = ModeAsker.new(&"conversation_owner")
var _service_owner: ModeAsker = ModeAsker.new(&"service_owner")


func after_each() -> void:
	super()
	if _loop != null:
		_loop.free()


# Exploring, then Conversation (its owner), then Service (its owner), each applied in its own frame.
func _build() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]})]
	modes.append_array(FlowFactory.rows([&"conversation", &"service"] as Array[StringName]))
	_flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	_loop = FrameLoop.new()
	_loop.setup(deferrer, _flow.clock_source(), view, logger, false)
	_loop.add_step(&"f0_modes", _flow.apply_pending)
	var no_tasks: Array[LoadingTask] = []
	_flow.start(&"exploring", no_tasks, &"")
	_loop.run_frames(2, FRAME_TIME)
	assert_eq(_flow.request(&"conversation", _conversation_owner).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.request(&"service", _service_owner).answer, RequestAnswer.Answer.YES)
	_loop.run_frames(1, FRAME_TIME)


func test_the_owner_of_a_mode_not_on_top_is_refused_not_on_top() -> void:
	_build()

	var answer: RequestAnswer = _flow.leave(&"conversation", _conversation_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not on top")


func test_another_asker_leaving_the_top_is_refused_not_its_owner() -> void:
	_build()

	var answer: RequestAnswer = _flow.leave(&"service", _conversation_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not its owner")


func test_a_new_token_with_the_owners_label_is_refused_not_its_owner() -> void:
	_build()

	var posing: ModeAsker = ModeAsker.new(&"service_owner")
	var answer: RequestAnswer = _flow.leave(&"service", posing)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not its owner")


func test_refused_leaves_change_nothing_next_frame() -> void:
	_build()
	_flow.leave(&"conversation", _conversation_owner)
	_flow.leave(&"service", _conversation_owner)
	_flow.leave(&"service", ModeAsker.new(&"service_owner"))

	_loop.run_frames(1, FRAME_TIME)

	assert_eq(_flow.top().mode_id, &"service")
	assert_eq(_flow.level_in_force(), ClockView.Level.STOPPED)
	assert_eq(_flow.leave(&"service", _service_owner).answer, RequestAnswer.Answer.YES,
			"a refused leave kept nothing pending")


func test_a_mode_that_is_not_on_the_stack_is_refused_not_on_top() -> void:
	_build()

	var answer: RequestAnswer = _flow.leave(&"pause", _service_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, &"not on top")


func test_the_base_mode_cannot_be_left() -> void:
	_build()
	_flow.leave(&"service", _service_owner)
	_loop.run_frames(1, FRAME_TIME)
	_flow.leave(&"conversation", _conversation_owner)
	_loop.run_frames(1, FRAME_TIME)
	assert_eq(_flow.top().mode_id, &"exploring")

	var answer: RequestAnswer = _flow.leave(&"exploring", ModeAsker.new(&"anyone"))

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(_flow.top().mode_id, &"exploring")


func test_the_owner_leaving_the_top_is_answered_yes() -> void:
	_build()

	var answer: RequestAnswer = _flow.leave(&"service", _service_owner)

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(answer.why, &"")
