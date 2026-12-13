## Frame-loop story 031: each row of ADR-0004 Decision 9's choice table does what it says on the
## mode on top, and a choice on a mode not on top, not Game flow's, or not offered is refused with
## one fault and applies nothing.
extends "res://tests/support/test_case.gd"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _build(extra: Array[StringName], launch: Array[LoadingTask] = []) -> void:
	_rig = FlowRig.new()
	_rig.launch_tasks = launch
	_rig.launch_then = &"exploring"
	_rig.build(false, extra)


func _enter(mode_id: StringName) -> void:
	_rig.flow.request(mode_id, _rig.asker)
	_rig.run(1)


func _defeat_in_menu() -> void:
	_enter(&"defeat")
	_rig.flow.next_phase(&"defeat", _rig.asker)
	_rig.run(1)


func test_pause_resume_puts_the_mode_beneath_on_top_next_frame() -> void:
	_build([&"pause"])
	_enter(&"pause")
	assert_eq(_rig.flow.top().mode_id, &"pause")

	var answer: RequestAnswer = _rig.choose(&"pause", &"resume")

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(_rig.flow.top().mode_id, &"pause")
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"exploring")
	assert_false(_rig.flow.is_closing())


func test_pause_quit_begins_closing() -> void:
	_build([&"pause"])
	_enter(&"pause")

	var answer: RequestAnswer = _rig.choose(&"pause", &"quit")

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_true(_rig.flow.is_closing())


func test_defeat_try_again_puts_loading_alone_with_the_launch_tasks() -> void:
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"launch", [])]
	_build([&"defeat"], tasks)
	_defeat_in_menu()
	assert_eq(_rig.flow.top().phase, &"menu")

	var answer: RequestAnswer = _rig.choose(&"defeat", &"try_again")

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_eq(_rig.flow.top().base_mode_id, &"loading")
	assert_true(_rig.run_until_top(&"exploring", 10))
	assert_eq(_rig.flow.top().base_mode_id, &"exploring")


func test_defeat_try_again_runs_the_launch_tasks_given_to_start() -> void:
	_rig = FlowRig.new()
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"launch", _rig.log)]
	_rig.launch_tasks = tasks
	_rig.launch_then = &"exploring"
	_rig.build(false, [&"defeat"] as Array[StringName])
	_defeat_in_menu()

	_rig.choose(&"defeat", &"try_again")
	assert_true(_rig.run_until_top(&"exploring", 12))

	assert_eq(_rig.count("launch:begin"), 1)


func test_defeat_quit_begins_closing() -> void:
	_build([&"defeat"])
	_defeat_in_menu()

	_rig.choose(&"defeat", &"quit")

	assert_true(_rig.flow.is_closing())


func test_defeat_offers_nothing_while_watching() -> void:
	_build([&"defeat"])
	_enter(&"defeat")
	assert_eq(_rig.flow.top().phase, &"watching")

	var answer: RequestAnswer = _rig.choose(&"defeat", &"try_again")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(_rig.sink.fault_count(), 1)
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"defeat")


func test_a_mode_not_on_top_is_refused_with_one_fault_and_nothing_applied() -> void:
	_build([&"pause"])

	var answer: RequestAnswer = _rig.choose(&"pause", &"resume")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, GameFlow.WHY_NOT_ON_TOP)
	assert_eq(_rig.sink.fault_count(), 1)
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"exploring")
	assert_false(_rig.flow.is_closing())


func test_a_choice_the_mode_does_not_offer_is_refused_with_one_fault() -> void:
	_build([&"pause"])
	_enter(&"pause")

	var answer: RequestAnswer = _rig.choose(&"pause", &"try_again")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(answer.why, GameFlow.WHY_NOT_OFFERED)
	assert_eq(_rig.sink.fault_count(), 1)
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"pause")


func test_a_kit_notice_is_not_answered_through_choose() -> void:
	_build([])
	_enter(&"notice")
	assert_eq(_rig.flow.top().notice_kind, &"")

	var answer: RequestAnswer = _rig.choose(&"notice", &"quit")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(_rig.sink.fault_count(), 1)
	assert_false(_rig.flow.is_closing())
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"notice")


func test_a_mode_with_no_choices_is_refused() -> void:
	_build([])

	var answer: RequestAnswer = _rig.choose(&"exploring", &"quit")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(_rig.sink.fault_count(), 1)
