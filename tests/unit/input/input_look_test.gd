## Input story 014 (TR-input-012; AC-29, AC-30, AC-55; formulas 3 and 4): `look` gives a stick rate
## and a raw mouse distance, kept apart, inverted per device and never smoothed.
extends "res://tests/support/test_case.gd"


func _rig(options: InputOptions = null) -> InputRig:
	return InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning(), options if options != null else InputOptions.new())


func _look(rig: InputRig) -> LookValue:
	rig.frame()
	var out: LookValue = LookValue.new()
	rig.system.look(out)
	return out


func _stick_options() -> InputOptions:
	var options: InputOptions = InputOptions.new()
	options.dz_inner_right = 0.15
	return options


func test_stick_rate_follows_the_direction_and_the_shaped_length() -> void:
	var rig: InputRig = _rig(_stick_options())
	rig.axis(JOY_AXIS_RIGHT_X, 0.4)  # direction (0.8, -0.6), length 0.5, scaled 0.4375, shaped 0.289
	rig.axis(JOY_AXIS_RIGHT_Y, -0.3)

	var out: LookValue = _look(rig)

	assert_almost_eq(out.rate.x, 0.231, 0.001)
	assert_almost_eq(out.rate.y, -0.173, 0.001)
	assert_eq(out.distance, Vector2.ZERO)


func test_inverting_up_and_down_flips_only_the_second_value() -> void:
	var options: InputOptions = _stick_options()
	options.invert_y_stick = true
	var rig: InputRig = _rig(options)
	rig.axis(JOY_AXIS_RIGHT_X, 0.4)
	rig.axis(JOY_AXIS_RIGHT_Y, -0.3)

	var out: LookValue = _look(rig)

	assert_almost_eq(out.rate.x, 0.231, 0.001)
	assert_almost_eq(out.rate.y, 0.173, 0.001)


func test_a_full_push_right_at_sensitivity_three_gives_three() -> void:
	var options: InputOptions = _stick_options()
	options.look_sens_stick = 3.0
	var rig: InputRig = _rig(options)
	rig.axis(JOY_AXIS_RIGHT_X, 1.0)

	assert_true(_look(rig).rate.is_equal_approx(Vector2(3.0, 0.0)))


func test_a_centred_stick_gives_zero() -> void:
	var rig: InputRig = _rig(_stick_options())
	rig.axis(JOY_AXIS_RIGHT_X, 0.05)

	assert_eq(_look(rig).rate, Vector2.ZERO)


func test_the_stick_exponent_for_look_is_the_look_one_not_the_move_one() -> void:
	var rig: InputRig = InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning({"curve_exp_look": 2.0, "curve_exp_move": 1.0, "dz_outer": 1.0}), InputOptions.new())
	rig.axis(JOY_AXIS_RIGHT_X, 0.5)

	assert_almost_eq(_look(rig).rate.x, 0.25, 0.0001)


func _mouse_options() -> InputOptions:
	var options: InputOptions = InputOptions.new()
	options.look_sens_mouse = 1.5
	options.invert_y_mouse = true
	return options


func test_mouse_distance_is_scaled_by_sensitivity_and_inverted_per_axis() -> void:
	var rig: InputRig = _rig(_mouse_options())
	rig.mouse_move(Vector2(24.0, -3.0))

	var out: LookValue = _look(rig)

	assert_almost_eq(out.distance.x, 36.0, 0.001)
	assert_almost_eq(out.distance.y, 4.5, 0.001)
	assert_eq(out.rate, Vector2.ZERO)


func test_a_flick_of_five_thousand_in_one_frame_is_passed_on_whole() -> void:
	var rig: InputRig = _rig(_mouse_options())
	rig.mouse_move(Vector2(5000.0, 0.0))

	assert_almost_eq(_look(rig).distance.x, 7500.0, 0.001)


func test_a_thousand_units_sum_the_same_over_ten_or_a_hundred_frames() -> void:
	var totals: Array[float] = []
	for frames: int in [10, 100]:
		var rig: InputRig = _rig(_mouse_options())
		var sum: float = 0.0
		for _frame: int in frames:
			rig.mouse_move(Vector2(1000.0 / frames, 0.0))
			sum += _look(rig).distance.x
		totals.append(sum)

	assert_almost_eq(totals[0], 1500.0, 0.01)
	assert_almost_eq(totals[1], 1500.0, 0.01)


func test_mouse_moves_come_out_frame_by_frame_with_no_smoothing() -> void:
	var rig: InputRig = _rig()
	var got: Array[float] = []
	for moved: float in [10.0, 0.0, 40.0, 0.0]:
		rig.mouse_move(Vector2(moved, 0.0))
		got.append(_look(rig).distance.x)

	assert_eq(got, [10.0, 0.0, 40.0, 0.0] as Array[float])


func test_several_moves_in_one_frame_add_up() -> void:
	var rig: InputRig = _rig()
	rig.mouse_move(Vector2(3.0, 1.0))
	rig.mouse_move(Vector2(4.0, -2.0))

	assert_eq(_look(rig).distance, Vector2(7.0, -1.0))


func test_the_mouse_gives_no_look_in_a_menu() -> void:
	var rig: InputRig = _rig()
	rig.top(&"menu")
	rig.frame()
	rig.mouse_move(Vector2(9.0, 9.0))

	assert_eq(_look(rig).distance, Vector2.ZERO)
