## Frame-loop story 029: a failed task goes to Title with a message, or offers try again from the
## first task, never the leave (GDD rule 18, AC-20 failure, AC-36; ADR-0004 Decision 4, amendment B).
extends "res://tests/support/test_case.gd"

const KEY: StringName = &"sys.test.task_failed"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _start(with_title: bool, second_key: StringName) -> void:
	_rig = FlowRig.new()
	_rig.build(with_title)
	var leave: Array[LoadingTask] = [RecordingLoadingTask.new(&"leave", _rig.log)]
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t1", _rig.log),
			FailingOnceLoadingTask.new(&"t2", _rig.log, second_key)]
	_rig.ask_loading(leave, tasks, &"exploring")


func test_without_a_title_the_failure_notice_follows_each_begun_task_abandoned_newest_first() -> void:
	_start(false, KEY)

	assert_true(_rig.run_until_kind(&"failure", 20))

	var abandons: Array[String] = _rig.log.filter(func(line: String) -> bool: return line.ends_with(":abandon"))
	assert_eq(abandons, ["t2:abandon", "t1:abandon", "leave:abandon"])
	var top: TopState = _rig.flow.top()
	assert_eq(top.mode_id, &"notice")
	assert_eq(top.base_mode_id, &"loading")
	assert_eq(top.choices, [&"try_again", &"quit"] as Array[StringName])
	assert_eq(top.message_key, KEY)
	assert_eq(_rig.announced.back().message_key, KEY)


func test_try_again_restarts_at_the_first_task_never_the_leave_and_abandons_nothing_more() -> void:
	_start(false, KEY)
	assert_true(_rig.run_until_kind(&"failure", 20))

	var answer: RequestAnswer = _rig.choose(&"notice", &"try_again")
	_rig.run(1)

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_eq(_rig.flow.top().message_key, &"")
	assert_true(_rig.run_until_top(&"exploring", 20))
	assert_eq(_rig.count("leave:begin"), 1)
	assert_eq(_rig.count("t1:begin"), 2)
	assert_eq(_rig.count("t2:begin"), 2)
	assert_eq(_rig.log.count("t2:abandon") + _rig.log.count("t1:abandon") + _rig.log.count("leave:abandon"), 3)
	assert_eq(_rig.top_path(), [&"exploring", &"loading", &"notice", &"loading", &"exploring"] as Array[StringName])
	assert_eq(_rig.sink.fault_count(), 0)


func test_with_a_title_a_failure_puts_title_on_top_with_the_task_key_until_the_next_change() -> void:
	_start(true, KEY)

	assert_true(_rig.run_until_top(&"title", 20))

	assert_eq(_rig.flow.top().base_mode_id, &"title")
	assert_eq(_rig.flow.top().message_key, KEY)
	assert_eq(_rig.announced.back().message_key, KEY)
	var none: Array[LoadingTask] = []
	_rig.ask_loading(none, none, &"exploring")
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_eq(_rig.flow.top().message_key, &"")


func test_a_task_with_no_key_gives_the_load_failed_fallback() -> void:
	_start(false, &"")

	assert_true(_rig.run_until_kind(&"failure", 20))

	assert_eq(_rig.flow.top().message_key, &"sys.flow.load_failed")


func test_give_up_on_the_stall_notice_with_a_title_gives_the_given_up_key() -> void:
	_rig = FlowRig.new()
	_rig.build(true)
	var working: Array[LoadingTask.Status] = [LoadingTask.Status.WORKING]
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _rig.log, working, KEY)]
	var none: Array[LoadingTask] = []
	_rig.ask_loading(none, tasks, &"exploring")
	assert_true(_rig.run_until_kind(&"stall", 200))

	_rig.choose(&"notice", &"give_up")

	assert_true(_rig.run_until_top(&"title", 5))
	assert_eq(_rig.flow.top().message_key, &"sys.flow.load_given_up")
	assert_eq(_rig.count("t:abandon"), 1)


func test_give_up_with_no_title_offers_the_failure_notice_with_the_given_up_key() -> void:
	_rig = FlowRig.new()
	_rig.build(false)
	var working: Array[LoadingTask.Status] = [LoadingTask.Status.WORKING]
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _rig.log, working)]
	var none: Array[LoadingTask] = []
	_rig.ask_loading(none, tasks, &"exploring")
	assert_true(_rig.run_until_kind(&"stall", 200))

	_rig.choose(&"notice", &"give_up")

	assert_true(_rig.run_until_kind(&"failure", 5))
	assert_eq(_rig.flow.top().message_key, &"sys.flow.load_given_up")
	assert_eq(_rig.flow.top().choices, [&"try_again", &"quit"] as Array[StringName])


func test_a_choice_not_offered_is_refused_with_one_fault() -> void:
	_start(false, KEY)
	assert_true(_rig.run_until_kind(&"failure", 20))

	var answer: RequestAnswer = _rig.choose(&"notice", &"give_up")

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	assert_eq(_rig.sink.fault_count(), 1)
