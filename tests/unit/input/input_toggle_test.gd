## Input story 019 (TR-input-010; AC-16, AC-54; rule 13; ADR-0009 Decision 5): a held action set
## to toggle in `input.toggles` flips Down and Up on each press, and a context change cancels it.
extends "res://tests/support/test_case.gd"


func _rig(toggles: Array[StringName]) -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.free_pointer())
	var options: InputOptions = InputOptions.new()
	options.toggles = toggles
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), options)
	rig.frame()
	return rig


func _pointer(rig: InputRig) -> PointerState:
	var out: PointerState = PointerState.new()
	rig.system.pointer(out)
	return out


func test_walk_slowly_stays_down_after_one_press_and_up_after_the_next() -> void:
	var rig: InputRig = _rig([&"walk_slowly"] as Array[StringName])
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	assert_eq(rig.frame(), ["walk_slowly:0"])
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	assert_eq(rig.frame(), [], "a release changes nothing")
	assert_true(rig.system.is_down(&"walk_slowly"))
	assert_true(rig.system.pressed_at(&"walk_slowly") >= 0.0)

	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	assert_eq(rig.frame(), ["walk_slowly:1"])
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.frame()
	assert_false(rig.system.is_down(&"walk_slowly"))
	assert_eq(rig.system.pressed_at(&"walk_slowly"), -1.0)


func test_a_tap_inside_one_frame_latches_it() -> void:
	var rig: InputRig = _rig([&"walk_slowly"] as Array[StringName])
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)

	assert_eq(rig.frame(), ["walk_slowly:0"])
	assert_true(rig.system.is_down(&"walk_slowly"))


func test_an_action_not_in_the_set_still_holds() -> void:
	var rig: InputRig = _rig([&"free_pointer"] as Array[StringName])
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.frame()
	assert_true(rig.system.is_down(&"walk_slowly"))
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	assert_eq(rig.frame(), ["walk_slowly:1"])


func test_free_pointer_toggled_keeps_the_pointer_free_until_pressed_again() -> void:
	var rig: InputRig = _rig([&"free_pointer"] as Array[StringName])
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.key(KEY_ALT, false, KEY_LOCATION_LEFT)
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.FREE)

	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.key(KEY_ALT, false, KEY_LOCATION_LEFT)
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.LOOKING, "the mouse looks again")


func test_a_second_slot_pressed_while_the_first_is_held_is_no_second_flip() -> void:
	var defs: Array[ActionDef] = [InputDefs.def("walk_slowly", "held", ["exploring"], [["key:Shift@left"], ["key:Z"]], [])]
	var options: InputOptions = InputOptions.new()
	options.toggles = [&"walk_slowly"] as Array[StringName]
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), options)
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.key(KEY_Z, true)
	rig.frame()
	assert_true(rig.system.is_down(&"walk_slowly"))
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.key(KEY_Z, false)
	rig.frame()
	assert_true(rig.system.is_down(&"walk_slowly"))


func test_a_context_change_cancels_a_toggled_action_and_it_is_up_on_return() -> void:
	var rig: InputRig = _rig([&"walk_slowly"] as Array[StringName])
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.frame()
	rig.top(&"menu")

	assert_eq(rig.frame(), ["walk_slowly:2"])
	assert_false(rig.system.is_down(&"walk_slowly"))
	rig.top(&"exploring")
	assert_eq(rig.frame(), [])
	assert_false(rig.system.is_down(&"walk_slowly"), "Up on return to Exploring")
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	assert_eq(rig.frame(), ["walk_slowly:0"], "the next press latches again")


func test_toggled_free_pointer_is_cancelled_by_a_context_change_and_the_mouse_looks_on_return() -> void:
	var rig: InputRig = _rig([&"free_pointer"] as Array[StringName])
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.key(KEY_ALT, false, KEY_LOCATION_LEFT)
	rig.frame()
	rig.top(&"menu")
	rig.frame()
	rig.top(&"exploring")
	rig.frame()

	assert_eq(_pointer(rig).mode, PointerState.Mode.LOOKING)


func test_a_held_press_in_hold_mode_is_not_cancelled_twice_or_latched() -> void:
	var rig: InputRig = _rig([] as Array[StringName])
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.frame()

	assert_false(rig.system.is_down(&"walk_slowly"))


func test_new_toggles_apply_at_the_next_step_not_at_set_options() -> void:
	var rig: InputRig = _rig([] as Array[StringName])
	var options: InputOptions = InputOptions.new()
	options.toggles = [&"walk_slowly"] as Array[StringName]
	rig.system.set_options(options)
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.frame()

	assert_true(rig.system.is_down(&"walk_slowly"))
