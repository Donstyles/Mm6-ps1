## Input story 020 (TR-input-014; AC-21 focus half, AC-50 first two clauses, AC-53; rule 18;
## ADR-0009 Decision 7): focus out cancels every Down action and lets the pointer go; while out
## key and mouse events are discarded; on focus in held keys and buttons wait and sticks count.
extends "res://tests/support/test_case.gd"

var _lost: int = 0
var _regained: int = 0


func _on_lost() -> void:
	_lost += 1


func _on_regained() -> void:
	_regained += 1


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.free_pointer())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.system.focus_lost.connect(_on_lost)
	rig.system.focus_regained.connect(_on_regained)
	rig.frame()
	rig.host.modes.clear()
	return rig


func _pointer(rig: InputRig) -> PointerState:
	var out: PointerState = PointerState.new()
	rig.system.pointer(out)
	return out


func _distance(rig: InputRig) -> Vector2:
	var out: LookValue = LookValue.new()
	rig.system.look(out)
	return out.distance


func test_focus_out_cancels_down_actions_zeroes_move_and_lets_the_pointer_go() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.frame()
	assert_eq(rig.system.move(), Vector2(0.0, -1.0), "forward before the loss")
	rig.reader.push_focus(false)
	var names: Array = rig.frame()

	assert_eq(names, ["walk_slowly:2"])
	assert_eq(rig.system.move(), Vector2.ZERO)
	assert_eq(_lost, 1)
	assert_eq(_pointer(rig).mode, PointerState.Mode.LET_GO)
	assert_eq(rig.host.modes, [Input.MOUSE_MODE_VISIBLE] as Array[int])
	assert_false(rig.system.is_down(&"walk_slowly"))
	rig.frame()
	assert_eq(_lost, 1, "once")


func test_mouse_motion_while_out_changes_no_look() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.mouse_move(Vector2(30.0, 4.0))
	rig.frame()

	assert_eq(_distance(rig), Vector2.ZERO)


func test_keys_and_clicks_while_out_are_discarded() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.key(KEY_E, true)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)

	assert_eq(rig.frame(), [])


func test_a_press_before_the_note_is_delivered_then_cancelled_and_one_after_it_is_dropped() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_E, true)
	rig.reader.push_focus(false)
	rig.key(KEY_M, true)

	assert_eq(rig.frame_ordered(), ["use:0:0", "use:2:1"])


func test_w_held_through_the_return_waits_until_let_go_and_pressed_again() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_W, true)
	rig.frame()
	rig.reader.push_focus(false)
	rig.frame()
	rig.host.modes.clear()
	rig.reader.push_focus(true)
	rig.key(KEY_W, true, KEY_LOCATION_UNSPECIFIED, true)  # the platform's echo of a key still held
	rig.frame()
	assert_eq(rig.system.move(), Vector2.ZERO)
	assert_eq(_regained, 1)
	rig.frame()
	assert_eq(rig.system.move(), Vector2.ZERO, "still waiting")
	rig.key(KEY_W, false)
	rig.frame()
	rig.key(KEY_W, true)
	rig.frame()
	assert_eq(rig.system.move(), Vector2(0.0, -1.0))


func test_the_click_that_brings_the_window_back_fires_no_attack_and_the_pointer_looks_again() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.host.modes.clear()
	rig.reader.push_focus(true)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	var names: Array = rig.frame()

	assert_eq(names, [])
	assert_eq(_pointer(rig).mode, PointerState.Mode.LOOKING)
	assert_eq(rig.host.modes, [Input.MOUSE_MODE_CAPTURED] as Array[int])
	rig.mouse_button(MOUSE_BUTTON_LEFT, false)
	assert_eq(rig.frame(), [], "its release is no release")
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_eq(rig.frame(), ["attack:0"], "the next click fires")


func test_a_click_in_the_frame_after_the_return_is_also_held_back_but_a_later_one_is_not() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.reader.push_focus(true)
	rig.frame()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_eq(rig.frame(), [], "the next frame")
	rig.mouse_button(MOUSE_BUTTON_LEFT, false)
	rig.frame()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_eq(rig.frame(), ["attack:0"])

	rig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.reader.push_focus(true)
	rig.frame()
	rig.frame()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_eq(rig.frame(), ["attack:0"], "two frames on")


func test_a_left_stick_held_forward_across_the_loss_moves_in_the_frame_focus_returns() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_LEFT_Y, -1.0)
	rig.frame()
	assert_true(rig.system.move().y < -0.9)
	rig.reader.push_focus(false)
	rig.frame()
	assert_eq(rig.system.move(), Vector2.ZERO, "none while out")
	rig.reader.push_focus(true)
	rig.frame()

	assert_true(rig.system.move().y < -0.9, "forward at once")


func test_a_stick_moved_while_out_is_right_on_return() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.axis(JOY_AXIS_LEFT_X, 1.0)
	rig.frame()
	assert_eq(rig.system.move(), Vector2.ZERO)
	rig.reader.push_focus(true)
	rig.frame()

	assert_true(rig.system.move().x > 0.9)


func test_a_pad_button_held_through_the_loss_waits_on_return() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"])
	rig.reader.push_focus(false)
	assert_eq(rig.frame(), ["use:2"])
	rig.reader.push_focus(true)
	assert_eq(rig.frame(), [], "held and waiting")
	rig.button(JOY_BUTTON_A, false)
	assert_eq(rig.frame(), [], "its release is no release")
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"])


func test_a_pad_button_pressed_while_out_and_still_down_on_return_waits() -> void:
	var rig: InputRig = _rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), [], "fires nothing while out")
	rig.reader.push_focus(true)
	assert_eq(rig.frame(), [])
	rig.button(JOY_BUTTON_A, false)
	rig.button(JOY_BUTTON_A, true)
	assert_eq(rig.frame(), ["use:0"], "let go and pressed again")


func test_a_toggled_action_is_cancelled_by_the_loss() -> void:
	var options: InputOptions = InputOptions.new()
	options.toggles = [&"walk_slowly"] as Array[StringName]
	var rig: InputRig = InputRig.new(scene_root, InputDefs.defaults(), InputDefs.tuning(), options)
	rig.key(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	rig.key(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	rig.frame()
	rig.reader.push_focus(false)

	assert_eq(rig.frame(), ["walk_slowly:2"])
	assert_false(rig.system.is_down(&"walk_slowly"))
