## Input story 035 (ADR-0009 Decisions 3 and 12; interface-kit story 018's click half): each frame
## `InputActions.pointer_buttons(out)` lists the free pointer's button presses and releases in
## arrival order, each with the frame's stamp, its window-pixel position and an `order` counted
## with the frame's `ActionEvent`s. Looking lists nothing (the buttons are actions there).
extends "res://tests/support/test_case.gd"

const PRESS_AT: Vector2 = Vector2(400.0, 300.0)
const RELEASE_AT: Vector2 = Vector2(402.0, 301.0)
## Quiet steps the allocation check samples.
const QUIET_STEPS: int = 300


func _rig() -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.free_pointer())
	defs.append(InputDefs.navigate())
	var rig: InputRig = InputRig.new(scene_root, defs, InputDefs.tuning(), InputOptions.new())
	rig.frame()
	return rig


func _menu_rig() -> InputRig:
	var rig: InputRig = _rig()
	rig.top(&"menu")
	rig.frame()
	return rig


func _buttons(rig: InputRig) -> Array[PointerButton]:
	var out: Array[PointerButton] = []
	rig.system.pointer_buttons(out)
	return out


func _text(button: PointerButton) -> String:
	return "%d:%d:%s:%d" % [button.button, button.kind, button.position, button.order]


func test_ac1_a_press_and_release_in_one_frame_are_listed_in_order_with_stamp_and_place() -> void:
	var rig: InputRig = _menu_rig()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.frame()

	var listed: Array[PointerButton] = _buttons(rig)
	assert_eq(listed.size(), 2)
	if listed.size() != 2:
		return
	assert_eq(listed[0].button, MOUSE_BUTTON_LEFT)
	assert_eq(listed[0].kind, PointerButton.Kind.PRESSED)
	assert_eq(listed[0].position, PRESS_AT)
	assert_eq(listed[1].button, MOUSE_BUTTON_LEFT)
	assert_eq(listed[1].kind, PointerButton.Kind.RELEASED)
	assert_eq(listed[1].position, RELEASE_AT)
	assert_eq(listed[0].stamp, rig.now(), "the frame's stamp")
	assert_eq(listed[1].stamp, rig.now(), "the frame's stamp")
	assert_true(listed[0].order < listed[1].order, "order rises within the frame")


func test_ac2_a_press_and_its_release_in_two_frames_each_list_their_own_and_nothing_repeats() -> void:
	var rig: InputRig = _menu_rig()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.frame()
	var first: Array = _buttons(rig).map(_text)
	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.frame()
	var second: Array = _buttons(rig).map(_text)
	rig.frame()

	assert_eq(first, ["%d:%d:%s:0" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.PRESSED, PRESS_AT]])
	assert_eq(second, ["%d:%d:%s:0" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.RELEASED, RELEASE_AT]])
	assert_eq(_buttons(rig).size(), 0, "a quiet frame lists nothing")


func test_ac3_while_looking_no_button_is_listed() -> void:
	var rig: InputRig = _rig()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.mouse_button(MOUSE_BUTTON_RIGHT, true, PRESS_AT)
	rig.frame()

	var pointer: PointerState = PointerState.new()
	rig.system.pointer(pointer)
	assert_eq(pointer.mode, PointerState.Mode.LOOKING)
	assert_eq(_buttons(rig).size(), 0)


func test_exploring_with_the_pointer_freed_lists_the_click_and_fires_no_attack() -> void:
	var rig: InputRig = _rig()
	rig.key(KEY_ALT, true, KEY_LOCATION_LEFT)
	rig.frame()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	var names: Array = rig.frame()

	assert_eq(names, [], "no attack")
	assert_eq(_buttons(rig).map(_text), ["%d:%d:%s:0" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.PRESSED, PRESS_AT]])


func test_ac4_a_quiet_frame_clears_out_and_allocation_stays_flat() -> void:
	var rig: InputRig = _menu_rig()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.frame()
	var out: Array[PointerButton] = []
	rig.system.pointer_buttons(out)
	rig.step()
	rig.system.pointer_buttons(out)
	assert_eq(out.size(), 0, "the last frame's records are cleared from out")

	var objects: PackedFloat64Array = PackedFloat64Array()
	objects.resize(QUIET_STEPS)
	var listed: int = 0
	for index: int in QUIET_STEPS:
		rig.step()
		rig.system.pointer_buttons(out)
		listed += out.size()
		objects[index] = Performance.get_monitor(Performance.OBJECT_COUNT)
	var moved: int = 0
	for index: int in QUIET_STEPS:
		if objects[index] != objects[0]:
			moved += 1
	assert_eq(listed, 0)
	assert_eq(moved, 0, "steps whose object count differs from the first")


func test_the_records_are_reused_from_frame_to_frame() -> void:
	var rig: InputRig = _menu_rig()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.frame()
	var first: Array[PointerButton] = _buttons(rig)
	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.frame()
	var second: Array[PointerButton] = _buttons(rig)

	assert_eq([first.size(), second.size()], [1, 1])
	if first.size() != 1 or second.size() != 1:
		return
	assert_true(is_same(first[0], second[0]), "one record, refilled")
	assert_eq(first[0].kind, PointerButton.Kind.RELEASED, "so readers copy what they keep")


func test_order_is_counted_with_the_frames_action_events() -> void:
	var rig: InputRig = _menu_rig()
	rig.key(KEY_ENTER, true)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.key(KEY_ENTER, false)
	var names: Array = rig.frame_ordered()

	assert_eq(names, ["confirm:%d:0" % ActionEvent.Kind.PRESSED, "confirm:%d:2" % ActionEvent.Kind.RELEASED])
	assert_eq(_buttons(rig).map(_text), ["%d:%d:%s:1" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.PRESSED, PRESS_AT]])


func test_a_click_in_menu_while_the_pad_was_active_is_listed() -> void:
	var rig: InputRig = _menu_rig()
	rig.button(JOY_BUTTON_X, true)
	rig.frame()
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.frame()

	assert_eq(_buttons(rig).size(), 1, "the click makes the mouse active and frees the pointer")


func test_the_click_that_brings_focus_back_lists_no_press() -> void:
	var rig: InputRig = _menu_rig()
	rig.reader.push_focus(false)
	rig.frame()
	rig.reader.push_focus(true)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.frame()
	assert_eq(_buttons(rig).size(), 0, "held back")

	rig.mouse_button(MOUSE_BUTTON_LEFT, false, RELEASE_AT)
	rig.mouse_button(MOUSE_BUTTON_LEFT, true, PRESS_AT)
	rig.frame()
	assert_eq(_buttons(rig).map(_text), [
		"%d:%d:%s:0" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.RELEASED, RELEASE_AT],
		"%d:%d:%s:1" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.PRESSED, PRESS_AT],
	], "the next click is listed")


func test_ac5_scripted_pointer_buttons_appear_at_read_input_in_queue_order_with_events() -> void:
	var input: ScriptedInputActions = ScriptedInputActions.new()
	var view: ClockView = InputDefs.clocks()[0]
	input.pointer_press(MOUSE_BUTTON_LEFT, PRESS_AT, 9.990)
	input.pointer_release(MOUSE_BUTTON_LEFT, RELEASE_AT, 9.998)
	input.press(&"confirm", 10.0)
	var out: Array[PointerButton] = []
	input.pointer_buttons(out)
	assert_eq(out.size(), 0, "nothing before read_input")

	input.read_input(view)
	input.pointer_buttons(out)
	var events: Array[ActionEvent] = []
	input.events(events)

	assert_eq(out.map(_text), [
		"%d:%d:%s:0" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.PRESSED, PRESS_AT],
		"%d:%d:%s:1" % [MOUSE_BUTTON_LEFT, PointerButton.Kind.RELEASED, RELEASE_AT],
	])
	if out.size() == 2:
		assert_eq([out[0].stamp, out[1].stamp], [9.990, 9.998], "the test's stamps")
	assert_eq(events.size(), 1)
	if events.size() == 1:
		assert_eq(events[0].order, 2, "one order across both lists")

	input.read_input(view)
	input.pointer_buttons(out)
	input.events(events)
	assert_eq(out.size(), 0, "the next read_input clears them")
	assert_eq(events.size(), 0)
