## Input story 017 (TR-input-007; AC-14, AC-51; rule 10, States and Transitions 3; ADR-0009
## Decision 12): the pointer is Looking, Free, Hidden or Let go, and Input alone sets the mouse mode
## through `InputHost`. Let go (focus loss) is story 020's.
extends "res://tests/support/test_case.gd"

const CENTRE: Vector2 = Vector2(640.0, 360.0)


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.free_pointer())
	defs.append(InputDefs.navigate())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.frame()
	rig.host.modes.clear()
	rig.host.warps.clear()
	return rig


func _pointer(rig: InputRig) -> PointerState:
	var out: PointerState = PointerState.new()
	rig.system.pointer(out)
	return out


func _distance(rig: InputRig) -> Vector2:
	var out: LookValue = LookValue.new()
	rig.system.look(out)
	return out.distance


func test_the_first_step_gives_the_host_looking() -> void:
	var rig: InputRig = InputRig.new(scene_root, InputDefs.defaults(), InputDefs.tuning(), InputOptions.new())
	rig.frame()

	assert_eq(rig.host.modes, [Input.MOUSE_MODE_CAPTURED] as Array[int])
	assert_eq(_pointer(rig).mode, PointerState.Mode.LOOKING)


func test_a_quiet_frame_sets_no_mode_and_no_warp() -> void:
	var rig: InputRig = _rig()
	rig.frame()

	assert_eq(rig.host.modes, [] as Array[int])
	assert_eq(rig.host.warps, [] as Array[Vector2])


func test_left_alt_held_frees_the_pointer_at_the_centre_with_one_change_and_one_warp() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()

	var pointer: PointerState = _pointer(rig)
	assert_eq(pointer.mode, PointerState.Mode.FREE)
	assert_eq(pointer.position, CENTRE)
	assert_eq(rig.host.modes, [Input.MOUSE_MODE_HIDDEN] as Array[int])
	assert_eq(rig.host.warps, [CENTRE] as Array[Vector2])


func test_a_full_screen_window_confines_the_free_pointer() -> void:
	var rig: InputRig = _rig()
	rig.host.fills_screen = true
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()

	assert_eq(rig.host.modes, [Input.MOUSE_MODE_CONFINED_HIDDEN] as Array[int])


func test_mouse_motion_changes_no_look_while_free_and_a_click_fires_no_attack() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.mouse_move(Vector2(12.0, 5.0), Vector2(700.0, 400.0))
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	var names: Array = rig.frame()

	assert_eq(_distance(rig), Vector2.ZERO)
	assert_eq(names, [], "no attack")
	assert_eq(_pointer(rig).position, Vector2(700.0, 400.0), "the pointer follows the mouse")
	rig.mouse_button(MOUSE_BUTTON_LEFT, false)
	assert_eq(rig.frame(), [], "and its release is no event")


func test_a_wheel_notch_down_still_fires_hero_next_once_while_free() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.wheel(true)

	assert_eq(rig.frame(), ["hero_next:0", "hero_next:1"])


func test_letting_go_of_alt_looks_again_and_drops_the_entering_frames_motion() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.host.modes.clear()
	rig.host.warps.clear()
	rig.key(KEY_ALT, false, KEY_LOCATION_LEFT)
	rig.mouse_move(Vector2(300.0, 0.0))
	rig.frame()

	assert_eq(_pointer(rig).mode, PointerState.Mode.LOOKING)
	assert_eq(rig.host.modes, [Input.MOUSE_MODE_CAPTURED] as Array[int])
	assert_eq(rig.host.warps, [] as Array[Vector2])
	assert_eq(_distance(rig), Vector2.ZERO, "the jump of entering Looking turns nothing")
	rig.mouse_move(Vector2(4.0, 2.0))
	rig.frame()
	assert_eq(_distance(rig), Vector2(4.0, 2.0), "later motion looks")


func test_with_the_controller_active_the_pointer_is_hidden_and_the_mouse_does_not_look() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()

	assert_eq(_pointer(rig).mode, PointerState.Mode.HIDDEN)
	assert_eq(rig.host.modes, [Input.MOUSE_MODE_HIDDEN] as Array[int])
	assert_eq(rig.host.warps, [] as Array[Vector2], "Looking to Hidden is no warp")
	rig.mouse_move(Vector2(10.0, 0.0))
	rig.frame()
	assert_eq(_distance(rig), Vector2.ZERO, "motion counts only toward the active device")


func test_menu_frees_the_pointer_for_the_mouse_and_hides_it_for_the_pad() -> void:
	var rig: InputRig = _rig()
	rig.top(&"menu")
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.FREE)
	assert_eq(rig.host.warps, [CENTRE] as Array[Vector2])

	rig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.top(&"menu")
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.HIDDEN)


func test_watching_and_blocked_hide_the_pointer() -> void:
	var rig: InputRig = _rig()
	rig.top(&"watching")
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.HIDDEN)
	rig.top(&"blocked")
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.HIDDEN)


func test_the_hidden_pointer_comes_back_where_it_last_was() -> void:
	var rig: InputRig = _rig()
	rig.top(&"menu")
	rig.frame()
	rig.mouse_move(Vector2(1.0, 1.0), Vector2(100.0, 50.0))
	rig.frame()
	rig.button(JOY_BUTTON_A, true)
	rig.frame()
	rig.mouse_move(Vector2(1.0, 1.0), Vector2(900.0, 900.0))
	rig.frame()
	assert_eq(_pointer(rig).mode, PointerState.Mode.HIDDEN)
	rig.key(KEY_Z, true)
	rig.frame()

	assert_eq(_pointer(rig).mode, PointerState.Mode.FREE)
	assert_eq(_pointer(rig).position, Vector2(100.0, 50.0))
