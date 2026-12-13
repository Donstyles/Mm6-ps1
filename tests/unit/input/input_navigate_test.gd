## Input story 016 (TR-input-009; AC-15, AC-47, AC-48; rule 12, formula 8; ADR-0009 Decision 5):
## `navigate` fires in four directions and repeats on the interface clock, at most once a frame.
## Stick values are chosen with `dz_outer` 1.0 and no inner dead zone, so "reads" is the raw value.
extends "res://tests/support/test_case.gd"

const FRAME: float = 1.0 / 60.0


func _rig(overrides: Dictionary = {}, step: float = FRAME) -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append(InputDefs.navigate())
	defs.append_array(InputDefs.move_and_look())
	var tuning: Dictionary = {"dz_outer": 1.0}
	tuning.merge(overrides, true)
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(tuning), InputOptions.new())
	rig.interface_step = step
	rig.top(&"menu")
	rig.frame()
	return rig


func _times(fires: Array) -> Array[float]:
	var out: Array[float] = []
	for fire: String in fires:
		out.append(float(fire.split("@")[1]))
	return out


func test_down_held_1_05_s_fires_eight_times_at_the_formula_8_moments() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_DOWN, true)
	var start: float = rig.now() + FRAME
	var fires: Array = rig.navigate_fires(64)

	assert_eq(fires.size(), 8)
	var due: Array[float] = [0.0, 0.40, 0.50, 0.60, 0.70, 0.80, 0.90, 1.00]
	var times: Array[float] = _times(fires)
	for index: int in mini(times.size(), due.size()):
		var late: float = times[index] - start - due[index]
		assert_true(late > -0.0001 and late <= FRAME + 0.0001, "fire %d is within a frame of %.2f" % [index, due[index]])
	assert_true(String(fires[0]).begins_with("%d:false" % ActionEvent.Dir.DOWN), "the first has repeat false")
	assert_true(String(fires[1]).begins_with("%d:true" % ActionEvent.Dir.DOWN), "the one at 0.40 s has repeat true")


func test_held_0_39_s_fires_once() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_DOWN, true)

	assert_eq(rig.navigate_fires(24).size(), 1)


func test_a_short_interval_at_twenty_frames_a_second_fires_at_most_once_a_frame() -> void:
	var rig: InputRig = _rig({"nav_repeat_interval": 0.03}, 0.05)
	rig.key(KEY_S, true)
	var per_frame: Array[int] = []
	for _step: int in 20:
		per_frame.append(rig.frame_detail().size())

	assert_eq(per_frame.max(), 1)
	assert_ge(per_frame.count(1), 12, "the first fire and a repeat every frame once past the 0.4 s delay")


func test_a_long_frame_fires_once_and_dropped_repeats_are_not_saved_up() -> void:
	var rig: InputRig = _rig({}, 1.0)
	rig.key(KEY_DOWN, true)
	assert_eq(rig.frame_detail().size(), 1, "the hold across one 1 s frame")
	assert_eq(rig.frame_detail().size(), 1, "the next 1 s frame owes eight and delivers one")
	assert_eq(rig.frame_detail().size(), 1)


func test_nothing_fires_when_nothing_is_held_or_when_released() -> void:
	var rig: InputRig = _rig()
	assert_eq(rig.frame_detail(), [])
	rig.key(KEY_DOWN, true)
	rig.frame()
	rig.key(KEY_DOWN, false)
	assert_eq(rig.navigate_fires(30).size(), 0)


func test_a_tap_pressed_and_released_inside_one_frame_still_fires_once() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_LEFT, true)
	rig.key(KEY_LEFT, false)

	assert_eq(rig.frame_detail(), ["navigate:0:%d:false" % ActionEvent.Dir.LEFT])


func _push(rig: InputRig, x: float, y: float) -> Array:
	rig.axis(JOY_AXIS_LEFT_X, x)
	rig.axis(JOY_AXIS_LEFT_Y, y)
	return rig.frame_detail()


func test_a_diagonal_stick_gives_the_larger_axis_and_vertical_on_a_tie() -> void:
	assert_eq(_push(_rig(), 0.60, 0.70), ["navigate:0:%d:false" % ActionEvent.Dir.DOWN])
	assert_eq(_push(_rig(), 0.70, 0.60), ["navigate:0:%d:false" % ActionEvent.Dir.RIGHT])
	assert_eq(_push(_rig(), 0.60, 0.60), ["navigate:0:%d:false" % ActionEvent.Dir.DOWN])
	assert_eq(_push(_rig(), -0.60, -0.60), ["navigate:0:%d:false" % ActionEvent.Dir.UP])


func test_dpad_up_and_right_together_give_up() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_DPAD_UP, true)
	rig.button(JOY_BUTTON_DPAD_RIGHT, true)

	assert_eq(rig.frame_detail(), ["navigate:0:%d:false" % ActionEvent.Dir.UP])


func test_keys_up_and_right_together_give_up() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.key(KEY_D, true)

	assert_eq(rig.frame_detail(), ["navigate:0:%d:false" % ActionEvent.Dir.UP])


func test_a_held_push_sliding_to_down_larger_fires_down_at_once_with_repeat_false() -> void:
	var rig: InputRig = _rig()
	assert_eq(_push(rig, 0.80, 0.60), ["navigate:0:%d:false" % ActionEvent.Dir.RIGHT])
	rig.frame()
	assert_eq(_push(rig, 0.60, 0.80), ["navigate:0:%d:false" % ActionEvent.Dir.DOWN])


func test_a_stick_inside_the_press_point_fires_nothing() -> void:
	assert_eq(_push(_rig(), 0.30, 0.30), [])


func test_a_stick_pushed_before_the_context_changed_waits_until_it_comes_back() -> void:
	var rig: InputRig = _rig()
	rig.top(&"exploring")
	rig.axis(JOY_AXIS_LEFT_Y, 0.9)
	rig.frame()
	rig.top(&"menu")
	assert_eq(rig.frame_detail(), [], "held into Menu: Waiting")
	rig.axis(JOY_AXIS_LEFT_Y, 0.0)
	rig.frame()
	assert_eq(_push(rig, 0.0, 0.9), ["navigate:0:%d:false" % ActionEvent.Dir.DOWN], "a fresh push fires")


func test_navigate_runs_on_the_interface_clock_while_the_world_is_stopped() -> void:
	# The rig writes world step 0 and the interface step each frame, as in AC-47.
	var rig: InputRig = _rig()
	rig.key(KEY_DOWN, true)

	assert_eq(rig.navigate_fires(64).size(), 8)
