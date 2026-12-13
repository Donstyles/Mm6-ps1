## Input story 022 (TR-input-011; AC-17's mechanism; rule 14; ADR-0009 Decision 4): default keys are
## bound by physical position; the prompt letter is what `InputHost` says the layout prints. The
## real layouts on real machines are Validation 22's manual record.
extends "res://tests/support/test_case.gd"


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	return InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())


func _printed(rig: InputRig, physical: Key) -> Key:
	return rig.system.printed_key(InputCode.key(physical))


func test_on_azerty_the_wasd_positions_move_forward_left_back_and_right_and_print_zqsd() -> void:
	var rig: InputRig = _rig()
	rig.host.use_azerty()
	var expected_move: Array[Vector2] = [Vector2(0.0, -1.0), Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 0.0)]
	var positions: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]
	var printed: Array[Key] = [KEY_Z, KEY_Q, KEY_S, KEY_D]
	for index: int in 4:
		rig.key(positions[index], true)
		rig.frame()
		assert_eq(rig.system.move(), expected_move[index], "position %d" % index)
		assert_eq(_printed(rig, positions[index]), printed[index], "prompt %d" % index)
		rig.key(positions[index], false)
		rig.frame()


func test_on_qwerty_the_same_positions_print_wasd() -> void:
	var rig: InputRig = _rig()
	var positions: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]
	for position: Key in positions:
		assert_eq(_printed(rig, position), position)


func test_on_qwertz_y_and_z_swap_and_wasd_is_unchanged() -> void:
	var rig: InputRig = _rig()
	rig.host.use_qwertz()

	assert_eq(_printed(rig, KEY_Z), KEY_Y)
	assert_eq(_printed(rig, KEY_W), KEY_W)


func test_the_default_binding_is_the_physical_key_whatever_the_layout_prints() -> void:
	var rig: InputRig = _rig()
	rig.host.use_azerty()
	var bound: Array[int] = []
	rig.system.bound_inputs(&"move", InputCode.DeviceKind.KEYS_MOUSE, bound)

	assert_eq(bound[0], InputCode.key(KEY_W), "stored as the physical position")
	assert_eq(_printed(rig, KEY_W), KEY_Z)


func test_a_code_that_is_not_a_key_prints_nothing() -> void:
	var rig: InputRig = _rig()

	assert_eq(rig.system.printed_key(InputCode.mouse_button(MOUSE_BUTTON_LEFT)), KEY_NONE)
	assert_eq(rig.system.printed_key(InputCode.pad_button(JOY_BUTTON_A)), KEY_NONE)


func test_a_modifier_key_with_a_side_prints_as_itself() -> void:
	var rig: InputRig = _rig()

	assert_eq(rig.system.printed_key(InputCode.key(KEY_SHIFT, KEY_LOCATION_LEFT)), KEY_SHIFT)
