## Frame-loop story 034: Input's `system_menu_pressed` reaches Game flow through `Wiring`, which
## defers a named ask; Pause is on top next frame where the mode allows it (GDD rule 16, AC-16).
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


func test_system_menu_puts_pause_on_top_next_frame_stopped_for_the_player() -> void:
	_build()
	_rig.emit(&"system_menu_pressed")
	var announced_before: int = _rig.announced.size()

	_rig.run(1)
	# The handler only deferred; the ask was answered in this frame's drain, and applies next frame.
	assert_eq(_rig.flow.top().mode_id, &"exploring")
	assert_eq(_rig.announced.size(), announced_before)
	_rig.run(1)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow.top().context, &"menu")
	assert_eq(_rig.flow.level_in_force(), ClockView.Level.STOPPED)
	assert_eq(_rig.flow.top().reasons, [&"asked by the player"] as Array[StringName])


func test_system_menu_over_an_overlay_that_forbids_the_pause_menu_enters_nothing() -> void:
	_build(true)
	_rig.flow.request(&"test_menu", _rig.asker)
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"test_menu")

	_rig.emit(&"system_menu_pressed")
	_rig.run(3)

	assert_eq(_rig.flow.top().mode_id, &"test_menu")
