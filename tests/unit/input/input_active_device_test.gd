## Input story 015 (TR-input-006; AC-13, AC-33; rule 9, formula 7; ADR-0009 Decisions 5 and 9): the
## active device switches on a key or button going down, a stick pushed past its threshold or a
## mouse moved far enough inside the window, and never while Capture is live. Also the two rulings
## story 014 left for here: raw pad axes are kept per pad, and a formula 6 tie goes to the active
## device.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0

var _changes: Array[int] = []


func _rig(options: InputOptions = null, overrides: Dictionary = {}) -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(overrides), options if options != null else InputOptions.new())
	rig.interface_step = FRAME
	rig.system.device_changed.connect(_on_device_changed)
	return rig


func _on_device_changed(device: InputCode.DeviceKind) -> void:
	_changes.append(device)


# A rig with the controller already active, the change signal forgotten.
func _pad_rig() -> InputRig:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.button(JOY_BUTTON_A, false)
	rig.frame()
	_changes.clear()
	return rig


func test_keyboard_and_mouse_is_active_at_launch_and_no_pad_is_active() -> void:
	var rig: InputRig = _rig()
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(rig.system.active_pad(), -1)
	assert_eq(_changes, [] as Array[int], "nothing changed, nothing announced")


func test_a_mouse_knock_of_six_units_does_not_switch() -> void:
	var rig: InputRig = _pad_rig()
	rig.mouse_move(Vector2(6.0, 0.0))
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)


func test_ninety_units_in_three_frames_switch_to_the_mouse_in_the_third() -> void:
	var rig: InputRig = _pad_rig()
	for _step: int in 2:
		rig.mouse_move(Vector2(30.0, 0.0))
		rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD, "60 is not enough")
	rig.mouse_move(Vector2(0.0, 30.0))
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(_changes, [InputCode.DeviceKind.KEYS_MOUSE] as Array[int])


func test_ninety_units_spread_evenly_over_a_second_do_not_switch() -> void:
	var rig: InputRig = _pad_rig()
	for _step: int in 60:
		rig.mouse_move(Vector2(1.5, 0.0))
		rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)
	assert_eq(_changes, [] as Array[int])


func test_any_key_going_down_switches_to_keyboard_and_mouse_in_that_frame() -> void:
	var rig: InputRig = _pad_rig()
	rig.key(KEY_Z, true)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(rig.system.active_pad(), -1)
	assert_eq(_changes, [InputCode.DeviceKind.KEYS_MOUSE] as Array[int])


func test_a_key_going_up_or_repeating_does_not_switch() -> void:
	var rig: InputRig = _pad_rig()
	rig.key(KEY_Z, false)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)


func test_a_mouse_button_and_a_wheel_notch_each_switch_to_keyboard_and_mouse() -> void:
	var rig: InputRig = _pad_rig()
	rig.wheel(true)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE, "a wheel notch")

	rig = _pad_rig()
	rig.mouse_button(MOUSE_BUTTON_MIDDLE, true)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE, "a mouse button")


func test_a_controller_button_switches_in_that_frame_and_names_the_pad() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_X, true, 2)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)
	assert_eq(rig.system.active_pad(), 2)
	assert_eq(_changes, [InputCode.DeviceKind.PAD] as Array[int])


func test_a_trigger_going_down_switches_to_the_controller() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.10)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE, "below the press point")
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.30, 1)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)
	assert_eq(rig.system.active_pad(), 1)


func test_the_pad_that_last_produced_input_is_the_active_one() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true, 0)
	rig.frame()
	rig.button(JOY_BUTTON_B, true, 3)
	rig.frame()

	assert_eq(rig.system.active_pad(), 3)
	assert_eq(_changes, [InputCode.DeviceKind.PAD] as Array[int], "one announcement: the kind did not change again")


func test_a_stick_inside_the_dead_zone_margin_does_not_switch_and_at_it_does() -> void:
	var options: InputOptions = InputOptions.new()
	options.dz_inner_left = 0.40
	var rig: InputRig = _rig(options, {"switch_stick_min": 0.30})
	rig.axis(JOY_AXIS_LEFT_X, 0.45)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE, "0.45 is below max(0.30, 0.40 + 0.10)")
	rig.axis(JOY_AXIS_LEFT_X, 0.50)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)


func test_a_worn_stick_at_rest_does_not_switch_and_a_push_does() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_RIGHT_X, 0.18)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	rig.axis(JOY_AXIS_RIGHT_X, 0.60)
	rig.frame()

	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD)


func test_nothing_switches_while_capture_is_live() -> void:
	var rig: InputRig = _pad_rig()
	rig.system.set_capture_live(true)
	rig.key(KEY_Z, true)
	rig.mouse_move(Vector2(200.0, 0.0))
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD, "keys and mouse during Capture")

	rig = _rig()
	rig.system.set_capture_live(true)
	rig.button(JOY_BUTTON_A, true)
	rig.axis(JOY_AXIS_LEFT_X, 0.9)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE, "a pad during Capture")
	assert_eq(_changes, [] as Array[int])


func test_raw_axes_are_kept_per_pad_and_the_longest_stick_gives_move() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_LEFT_X, 1.0, 1)
	rig.axis(JOY_AXIS_LEFT_Y, 0.0, 0)
	rig.axis(JOY_AXIS_LEFT_X, 0.0, 0)
	rig.frame()

	assert_eq(rig.system.move(), Vector2(1.0, 0.0), "pad 0 reading zero must not wipe pad 1")


func test_a_formula_six_tie_goes_to_the_active_device() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.axis(JOY_AXIS_LEFT_X, 1.0)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.PAD, "the stick push came last")
	assert_eq(rig.system.move(), Vector2(1.0, 0.0), "the tie goes to the stick")

	rig.key(KEY_Z, true)
	rig.frame()
	assert_eq(rig.system.active_device(), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(rig.system.move(), Vector2(0.0, -1.0), "and back to the keys")
