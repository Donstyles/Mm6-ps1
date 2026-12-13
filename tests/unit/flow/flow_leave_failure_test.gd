## Frame-loop story 030: a failed leave task, giving up on one, or a Deferrer overflow ends play:
## Title, or quit only (GDD rules 17, 18; ADR-0004 Decision 4, amendment B; ADR-0006 Decision 8).
extends "res://tests/support/test_case.gd"

const KEY: StringName = &"sys.test.leave_failed"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _start_failing_leave(with_title: bool) -> void:
	_rig = FlowRig.new()
	_rig.build(with_title)
	var leave: Array[LoadingTask] = [FailingOnceLoadingTask.new(&"leave", _rig.log, KEY)]
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t1", _rig.log)]
	_rig.ask_loading(leave, tasks, &"exploring")


func _start_working_leave(with_title: bool) -> void:
	_rig = FlowRig.new()
	_rig.build(with_title)
	var working: Array[LoadingTask.Status] = [LoadingTask.Status.WORKING]
	var leave: Array[LoadingTask] = [RecordingLoadingTask.new(&"leave", _rig.log, working, KEY)]
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t1", _rig.log)]
	_rig.ask_loading(leave, tasks, &"exploring")


func test_a_failed_leave_task_with_no_title_offers_quit_only_and_never_begins_again() -> void:
	_start_failing_leave(false)

	assert_true(_rig.run_until_kind(&"quit_only", 20))
	_rig.run(10)

	var top: TopState = _rig.flow.top()
	assert_eq(top.mode_id, &"notice")
	assert_eq(top.choices, [&"quit"] as Array[StringName])
	assert_eq(top.message_key, KEY)
	assert_eq(_rig.count("leave:begin"), 1)
	assert_eq(_rig.count("leave:abandon"), 1)
	assert_eq(_rig.count("t1:begin"), 0)


func test_a_failed_leave_task_with_a_title_puts_title_on_top_with_the_key() -> void:
	_start_failing_leave(true)

	assert_true(_rig.run_until_top(&"title", 20))

	assert_eq(_rig.flow.top().message_key, KEY)
	assert_eq(_rig.count("leave:begin"), 1)


func test_quit_on_the_quit_only_notice_begins_closing() -> void:
	_start_failing_leave(false)
	assert_true(_rig.run_until_kind(&"quit_only", 20))

	var answer: RequestAnswer = _rig.choose(&"notice", &"quit")

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_true(_rig.flow.is_closing())


func test_give_up_while_a_leave_task_is_current_with_no_title_offers_quit_only() -> void:
	_start_working_leave(false)
	assert_true(_rig.run_until_kind(&"stall", 200))

	_rig.choose(&"notice", &"give_up")

	assert_true(_rig.run_until_kind(&"quit_only", 5))
	assert_eq(_rig.flow.top().message_key, &"sys.flow.load_given_up")
	assert_eq(_rig.count("leave:begin"), 1)
	assert_eq(_rig.count("leave:abandon"), 1)
	assert_eq(_rig.count("t1:begin"), 0)


func test_give_up_while_a_leave_task_is_current_with_a_title_puts_title_on_top() -> void:
	_start_working_leave(true)
	assert_true(_rig.run_until_kind(&"stall", 200))

	_rig.choose(&"notice", &"give_up")

	assert_true(_rig.run_until_top(&"title", 5))
	assert_eq(_rig.flow.top().message_key, &"sys.flow.load_given_up")


func test_an_overflow_changes_nothing_in_its_frame_and_ends_play_at_the_next_f0_with_no_title() -> void:
	_start_working_leave(false)
	_rig.run(3)
	var before: TopState = _rig.flow.top()

	_rig.flow._on_overflowed(&"x", 3)

	assert_true(_rig.flow.top() == before)
	assert_eq(_rig.announced.size(), 2)
	_rig.run(1)
	assert_true(_rig.flow.top() == before)
	_rig.run(1)
	var top: TopState = _rig.flow.top()
	assert_eq(top.notice_kind, &"quit_only")
	assert_eq(top.choices, [&"quit"] as Array[StringName])
	assert_eq(top.message_key, &"sys.flow.play_unsound")
	assert_eq(_rig.count("leave:abandon"), 1)
	assert_eq(_rig.count("t1:begin"), 0)


func test_an_overflow_with_a_title_puts_title_on_top_from_exploring() -> void:
	_rig = FlowRig.new()
	_rig.build(true)
	_rig.run(2)

	_rig.flow._on_overflowed(&"x", 3)

	assert_true(_rig.run_until_top(&"title", 5))
	assert_eq(_rig.flow.top().message_key, &"sys.flow.play_unsound")
	assert_eq(_rig.flow.top().base_mode_id, &"title")


func test_an_overflow_with_no_title_over_exploring_offers_quit_only() -> void:
	_rig = FlowRig.new()
	_rig.build(false)
	_rig.run(2)

	_rig.flow._on_overflowed(&"x", 3)

	assert_true(_rig.run_until_kind(&"quit_only", 5))
	assert_eq(_rig.flow.top().base_mode_id, &"exploring")


# Lead fix, 2026-12-13: a failure that forces Title or Game flow's notice over a change already
# accepted tells that change's asker `displaced` once (ADR-0004 Decision 9), never drops it silently.
var _told: Array[String] = []


func test_title_forced_over_an_accepted_change_tells_its_asker_displaced_once() -> void:
	_rig = FlowRig.new()
	_rig.build(true)
	_rig.flow.asker_told.connect(_note_told)
	assert_eq(_rig.flow.request(&"notice", _rig.asker).answer, RequestAnswer.Answer.YES)

	_rig.flow._raise_title(KEY)
	_rig.run(2)

	assert_eq(_told, ["rig:notice:displaced"] as Array[String])
	assert_eq(_rig.flow.top().mode_id, &"title")


func test_the_failure_notice_forced_over_an_accepted_change_tells_its_asker_displaced_once() -> void:
	_rig = FlowRig.new()
	_rig.build(false)
	_rig.flow.asker_told.connect(_note_told)
	assert_eq(_rig.flow.request(&"notice", _rig.asker).answer, RequestAnswer.Answer.YES)

	_rig.flow._raise_notice(&"quit_only", [&"quit"] as Array[StringName], KEY)
	_rig.run(2)

	assert_eq(_told, ["rig:notice:displaced"] as Array[String])
	assert_eq(_rig.flow.top().notice_kind, &"quit_only")


func _note_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
	_told.append("%s:%s:%s" % [asker.label(), mode_id, event])
