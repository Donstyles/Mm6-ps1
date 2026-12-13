## Frame-loop story 035: losing window focus puts Pause on top when `pause_on_focus_loss` is on
## (GDD rule 17, AC-18).
extends "res://tests/support/test_case.gd"

var _rig: FlowRig


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()


func _build() -> void:
	_rig = FlowRig.new()
	_rig.build(false, [&"pause"] as Array[StringName], true)


func test_focus_lost_with_the_option_on_pauses_for_the_window_in_the_background() -> void:
	_build()
	_rig.flow.set_pause_on_focus_loss(true)

	_rig.emit(&"focus_lost")
	_rig.run(2)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow.top().reasons, [&"window in the background"] as Array[StringName])
	assert_eq(_rig.view.world_step(), 0.0)


func test_focus_regained_leaves_pause_on_top() -> void:
	_build()
	_rig.flow.set_pause_on_focus_loss(true)
	_rig.emit(&"focus_lost")
	_rig.run(2)

	_rig.emit(&"focus_regained")
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"pause")


func test_focus_lost_with_the_option_off_changes_nothing_and_the_world_goes_on() -> void:
	_build()
	_rig.flow.set_pause_on_focus_loss(false)

	_rig.emit(&"focus_lost")
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"exploring")
	assert_true(_rig.view.world_step() > 0.0)


func test_focus_lost_while_pause_is_open_announces_nothing_more() -> void:
	_build()
	_rig.emit(&"system_menu_pressed")
	_rig.run(2)
	var announced: int = _rig.announced.size()

	_rig.emit(&"focus_lost")
	_rig.run(3)

	assert_eq(_rig.announced.size(), announced)
