## Frame-loop story 036: a lost controller pauses with its reason and notice; two reasons in one
## frame pause once; where the pause menu is not allowed the reason is announced once (GDD rule 17,
## AC-17, AC-37).
extends "res://tests/support/test_case.gd"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _build(with_menu_overlay: bool = false) -> void:
	_rig = FlowRig.new()
	if with_menu_overlay:
		_rig.extra_rows = [FlowFactory.row(&"conversation", {"mode_id": &"test_menu", "context": &"menu"})]
	_rig.build(false, [&"pause"] as Array[StringName], true)


func test_controller_lost_pauses_with_its_reason_then_asks_for_the_notice() -> void:
	_build()

	_rig.emit(&"controller_lost")
	_rig.run(2)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow.top().reasons, [&"controller lost"] as Array[StringName])
	assert_eq(_rig.view.world_step(), 0.0)
	assert_true(_rig.run_until_kind(&"controller_lost", 3))
	assert_eq(_rig.flow.top().choices, [&"dismiss"] as Array[StringName])


func test_dismissing_the_notice_leaves_pause_on_top() -> void:
	_build()
	_rig.emit(&"controller_lost")
	assert_true(_rig.run_until_kind(&"controller_lost", 6))

	_rig.choose(&"notice", &"dismiss")
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"pause")


func test_controller_and_focus_lost_in_one_frame_pause_once_with_both_reasons() -> void:
	_build()
	_rig.flow.set_pause_on_focus_loss(true)

	_rig.emit(&"controller_lost")
	_rig.emit(&"focus_lost")
	_rig.run(2)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow.top().reasons,
			[&"controller lost", &"window in the background"] as Array[StringName])
	var pauses: int = 0
	for top: TopState in _rig.announced:
		if top.mode_id == &"pause":
			pauses += 1
	assert_eq(pauses, 1)


func test_focus_lost_over_an_overlay_that_forbids_pause_announces_once_and_pauses_on_leaving() -> void:
	_build(true)
	_rig.flow.set_pause_on_focus_loss(true)
	_rig.flow.request(&"test_menu", _rig.asker)
	_rig.run(2)
	_rig.announced.clear()
	_rig.kinds.clear()

	_rig.emit(&"focus_lost")
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"test_menu")
	assert_true(_rig.kinds.is_empty())
	assert_eq(_rig.announced.size(), 1)
	assert_true(_rig.announced[0].reasons.has(&"window in the background"))

	_rig.flow.leave(&"test_menu", _rig.asker)
	_rig.run(2)

	assert_eq(_rig.flow.top().mode_id, &"pause")


# Lead fix, 2026-12-13: rule 17 says the reason "holds until any device produces input", so a
# controller plugged back in does not end it by itself; the first input does.
func test_a_returned_controller_alone_keeps_the_reason_until_input_arrives() -> void:
	_build()
	_rig.emit(&"controller_lost")
	_rig.run(2)

	_rig.emit(&"controller_returned")
	_rig.run(1)
	var after_return: Array[StringName] = _rig.flow._held_reasons()
	_rig.emit(&"input_arrived_after_loss")
	_rig.run(1)

	assert_eq(after_return, [&"controller lost"] as Array[StringName])
	assert_eq(_rig.flow._held_reasons(), [] as Array[StringName])
