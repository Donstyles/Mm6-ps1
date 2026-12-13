## Frame-loop story 037: a controller lost during Loading is remembered and pauses play when
## Exploring begins, unless a device has answered since (GDD rule 17, AC-19).
extends "res://tests/support/test_case.gd"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


# Loading over Exploring with one task that works for `slices` slices, then is done.
func _loading(slices: int) -> void:
	_rig = FlowRig.new()
	_rig.build(false, [&"pause"] as Array[StringName], true)
	var statuses: Array[LoadingTask.Status] = []
	for i: int in slices:
		statuses.append(LoadingTask.Status.WORKING)
	statuses.append(LoadingTask.Status.DONE)
	var none: Array[LoadingTask] = []
	var tasks: Array[LoadingTask] = [RecordingLoadingTask.new(&"t1", _rig.log, statuses)]
	_rig.ask_loading(none, tasks, &"exploring")
	_rig.run(2)


func test_a_controller_lost_in_loading_pauses_when_exploring_begins() -> void:
	_loading(4)
	assert_eq(_rig.flow.top().mode_id, &"loading")

	_rig.emit(&"controller_lost")
	_rig.run(1)
	assert_eq(_rig.flow.top().mode_id, &"loading")
	assert_true(_rig.run_until_top(&"exploring", 20))
	_rig.run(1)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow.top().reasons, [&"controller lost"] as Array[StringName])


func test_input_arriving_before_loading_ends_clears_the_reason() -> void:
	_loading(4)
	_rig.emit(&"controller_lost")
	_rig.run(1)

	_rig.emit(&"input_arrived_after_loss")
	_rig.run(1)
	assert_true(_rig.run_until_top(&"exploring", 20))
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"exploring")
