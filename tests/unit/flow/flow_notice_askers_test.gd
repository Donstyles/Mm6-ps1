## Frame-loop story 032 (Game flow's half): a Game flow notice displaces a kit notice, a kit notice
## asked while Game flow's is up is refused, and a notice over Loading takes Menu input (ADR-0004
## Decision 9 "Two askers of Notice"; GDD AC-33).
extends "res://tests/support/test_case.gd"

var _rig: FlowRig
var _kit: ModeAsker = ModeAsker.new(&"kit")
var _told: Array[String] = []


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _on_told(asker: ModeAsker, mode_id: StringName, event: StringName) -> void:
	_told.append("%s:%s:%s" % [asker.label(), mode_id, event])


# Loading with one task that never finishes, so the stall notice comes.
func _stalled_loading() -> void:
	_rig = FlowRig.new()
	_rig.build(false)
	_rig.flow.asker_told.connect(_on_told)
	var working: Array[LoadingTask.Status] = [LoadingTask.Status.WORKING]
	var none: Array[LoadingTask] = []
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t1", _rig.log, working)]
	_rig.ask_loading(none, tasks, &"exploring")
	_rig.run(2)


func test_a_kit_notice_on_top_has_no_kind_and_no_choices() -> void:
	_stalled_loading()

	assert_true(_rig.flow.request(&"notice", _kit).answer == RequestAnswer.Answer.YES)
	_rig.run(1)

	assert_eq(_rig.flow.top().mode_id, &"notice")
	assert_eq(_rig.flow.top().notice_kind, &"")
	assert_true(_rig.flow.top().choices.is_empty())


func test_the_stall_notice_displaces_a_kit_notice_in_one_replaced_change() -> void:
	_stalled_loading()
	_rig.flow.request(&"notice", _kit)
	_rig.run(1)
	_rig.kinds.clear()

	assert_true(_rig.run_until_kind(&"stall", 200))

	assert_eq(_rig.flow.top().choices, [&"keep_waiting", &"give_up"] as Array[StringName])
	assert_eq(_rig.kinds, [ModeChange.Kind.REPLACED] as Array[ModeChange.Kind])
	assert_eq(_told, ["kit:notice:displaced"] as Array[String])
	_rig.choose(&"notice", &"keep_waiting")
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"loading")


func test_a_kit_notice_asked_over_game_flows_notice_is_refused_and_nobody_is_told() -> void:
	_stalled_loading()
	assert_true(_rig.run_until_kind(&"stall", 200))
	var before: TopState = _rig.flow.top()
	var changes: int = _rig.announced.size()

	var answer: RequestAnswer = _rig.flow.request(&"notice", _kit)

	assert_eq(answer.answer, RequestAnswer.Answer.NO)
	_rig.run(2)
	assert_true(_rig.flow.top() == before)
	assert_eq(_rig.announced.size(), changes)
	assert_true(_told.is_empty())


func test_a_notice_over_loading_is_menu_and_stopped_and_leaving_it_is_blocked_again() -> void:
	_stalled_loading()
	assert_eq(_rig.flow.top().context, &"blocked")

	_rig.flow.request(&"notice", _kit)
	_rig.run(1)

	assert_eq(_rig.flow.top().context, &"menu")
	assert_eq(_rig.flow.level_in_force(), ClockView.Level.STOPPED)
	_rig.flow.leave(&"notice", _kit)
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_eq(_rig.flow.top().context, &"blocked")
