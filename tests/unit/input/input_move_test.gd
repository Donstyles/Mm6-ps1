## Input story 013 (TR-input-012; AC-18, AC-32, AC-37; formula 6, rule 15): `move` is never longer
## than 1, keys and stick are compared and not added, and the last key pressed wins.
extends "res://tests/support/test_case.gd"


func _rig() -> InputRig:
	return InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning({"dz_outer": 1.0}), InputOptions.new())


func _assert_move(rig: InputRig, expected: Vector2) -> void:
	rig.frame()
	var got: Vector2 = rig.system.move()
	assert_true(got.is_equal_approx(expected), "expected %s, got %s" % [expected, got])


func test_a_held_key_beats_a_lighter_stick_and_the_stick_shows_when_it_is_let_go() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.axis(JOY_AXIS_LEFT_X, -0.44)
	_assert_move(rig, Vector2(0.0, -1.0))
	rig.key(KEY_W, false)
	_assert_move(rig, Vector2(-0.44, 0.0))


func test_two_keys_at_right_angles_give_length_one_not_one_point_four() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.key(KEY_D, true)
	_assert_move(rig, Vector2(0.7071, -0.7071))
	assert_almost_eq(rig.system.move().length(), 1.0, 0.001)


func test_a_key_and_a_full_stick_forward_give_one_not_two() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.axis(JOY_AXIS_LEFT_Y, -1.0)
	rig.frame()

	assert_almost_eq(rig.system.move().length(), 1.0, 0.001)


func test_nothing_held_gives_zero() -> void:
	var rig: InputRig = _rig()
	_assert_move(rig, Vector2.ZERO)


func test_the_last_of_two_opposite_keys_wins_and_the_first_returns_when_it_lets_go() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_A, true)
	_assert_move(rig, Vector2(-1.0, 0.0))
	rig.key(KEY_D, true)
	_assert_move(rig, Vector2(1.0, 0.0))
	rig.key(KEY_D, false)
	_assert_move(rig, Vector2(-1.0, 0.0))


func test_the_last_pressed_wins_when_both_go_down_in_one_batch() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_D, true)
	rig.key(KEY_A, true)

	_assert_move(rig, Vector2(-1.0, 0.0))


func test_the_arrow_keys_of_the_second_slot_move_too() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_UP, true)
	_assert_move(rig, Vector2(0.0, -1.0))


func test_the_stick_alone_is_shaped_by_the_move_exponent() -> void:
	var rig: InputRig = InputRig.new(scene_root, InputDefs.move_and_look(), InputDefs.tuning({"dz_outer": 1.0, "curve_exp_move": 2.0}), InputOptions.new())
	rig.axis(JOY_AXIS_LEFT_X, 0.5)

	_assert_move(rig, Vector2(0.25, 0.0))


func test_move_is_zero_outside_exploring_and_comes_back_with_the_key_still_held() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.frame()
	rig.top(&"menu")
	_assert_move(rig, Vector2.ZERO)
	rig.top(&"exploring")
	_assert_move(rig, Vector2(0.0, -1.0))
