## Input story 011 (TR-input-008; AC-27, AC-28; ADR-0009 Decision 5): the stick dead zone and the
## response curve give the GDD's worked values, called directly and through a pad event.
extends "res://tests/support/test_case.gd"


func test_dead_zone_gives_the_worked_values_at_the_five_readings() -> void:
	var raws: Array[float] = [0.0, 0.15, 0.50, 0.95, 1.42]
	var expected: Array[float] = [0.0, 0.0, 0.4375, 1.0, 1.0]

	for index: int in raws.size():
		assert_almost_eq(InputFormulas.stick_scaled(raws[index], 0.15, 0.95), expected[index], 0.0001, "raw %f" % raws[index])


func test_curve_with_exponent_one_and_a_half_gives_the_worked_values() -> void:
	var inputs: Array[float] = [0.0, 0.4375, 0.5, 1.0]
	var expected: Array[float] = [0.0, 0.289, 0.354, 1.0]

	for index: int in inputs.size():
		assert_almost_eq(InputFormulas.stick_shaped(inputs[index], 1.5), expected[index], 0.001, "in %f" % inputs[index])


func test_curve_with_exponent_one_returns_each_input() -> void:
	for value: float in [0.0, 0.1, 0.4375, 0.5, 1.0]:
		assert_almost_eq(InputFormulas.stick_shaped(value, 1.0), value, 0.0001)


func test_a_pad_event_goes_through_the_dead_zone_from_the_options_and_the_outer_from_the_data() -> void:
	var options: InputOptions = InputOptions.new()
	options.dz_inner_left = 0.15
	var rig: InputRig = InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning(), options)

	rig.axis(JOY_AXIS_LEFT_X, 0.5)
	rig.frame()
	assert_almost_eq(rig.system.move().x, 0.4375, 0.0001)
	rig.axis(JOY_AXIS_LEFT_X, 0.15)
	rig.frame()
	# The pad is active now (story 015), so formula 6's tie with the idle keys goes to the stick,
	# whose float32 rounding leaves a few 1e-9.
	assert_true(rig.system.move().length() < 0.0001, "at the inner edge the stick is centred")
	rig.axis(JOY_AXIS_LEFT_X, 1.0)
	rig.frame()
	assert_almost_eq(rig.system.move().x, 1.0, 0.0001)


func test_the_dead_zone_is_measured_on_the_length_not_on_each_axis() -> void:
	var options: InputOptions = InputOptions.new()
	options.dz_inner_left = 0.15
	var rig: InputRig = InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning(), options)

	rig.axis(JOY_AXIS_LEFT_X, 0.14)
	rig.axis(JOY_AXIS_LEFT_Y, 0.14)
	rig.frame()

	assert_true(rig.system.move().length() > 0.0, "length 0.198 is outside a circle of 0.15")
