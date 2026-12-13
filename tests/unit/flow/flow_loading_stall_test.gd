## Frame-loop story 028: a Loading with no progress for `loading_stall_time` raises the stall
## notice while its tasks go on (GDD rule 18, formula 5, AC-20; ADR-0004 Decisions 4 and 9).
extends "res://tests/support/test_case.gd"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _start(statuses: Array[LoadingTask.Status]) -> void:
	_rig = FlowRig.new()
	_rig.build(false)
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t", _rig.log, statuses)]
	var none: Array[LoadingTask] = []
	_rig.ask_loading(none, tasks, &"exploring")
	_rig.run(2)


func _working() -> Array[LoadingTask.Status]:
	return [LoadingTask.Status.WORKING] as Array[LoadingTask.Status]


func test_the_stall_notice_comes_after_the_stall_time_with_two_choices_and_slices_go_on() -> void:
	_start(_working())

	assert_true(_rig.run_until_kind(&"stall", 200))

	var top: TopState = _rig.flow.top()
	var since: float = _rig.times.back() - _rig.loading_began_at
	assert_ge(since, 30.0)
	assert_le(since, 32.0)
	for i: int in _rig.tops.size() - 1:
		if _rig.times[i] - _rig.loading_began_at <= 29.0:
			assert_ne(_rig.tops[i].mode_id, &"notice")
	assert_eq(top.mode_id, &"notice")
	assert_eq(top.base_mode_id, &"loading")
	assert_eq(top.choices, [&"keep_waiting", &"give_up"] as Array[StringName])
	var slices: int = _rig.count("t:run_slice")
	_rig.run(3)
	assert_eq(_rig.count("t:run_slice"), slices + 3)


func test_keep_waiting_leaves_the_notice_and_it_comes_again_thirty_seconds_later() -> void:
	_start(_working())
	assert_true(_rig.run_until_kind(&"stall", 200))
	var first: float = _rig.times.back()

	var answer: RequestAnswer = _rig.choose(&"notice", &"keep_waiting")
	_rig.run(2)

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_true(_rig.run_until_kind(&"stall", 200))
	var again: float = _rig.times.back() - first
	assert_ge(again, 30.0)
	assert_le(again, 33.0)


func test_a_last_task_done_under_the_notice_ends_loading_only_after_the_notice_is_left() -> void:
	var script: Array[LoadingTask.Status] = []
	for i: int in 70:
		script.append(LoadingTask.Status.WORKING)
	script.append(LoadingTask.Status.DONE)
	_start(script)
	assert_true(_rig.run_until_kind(&"stall", 200))

	_rig.run(20)

	assert_eq(_rig.count("t:run_slice"), 71)
	assert_eq(_rig.flow.top().mode_id, &"notice")
	assert_eq(_rig.flow.top().base_mode_id, &"loading")
	_rig.choose(&"notice", &"keep_waiting")
	_rig.run(4)
	var path: Array[StringName] = _rig.top_path()
	assert_eq(path.slice(path.size() - 3), [&"notice", &"loading", &"exploring"] as Array[StringName])
