## Input story 026 (TR-input-020; GDD rules 5 and 7, States and Transitions 1, AC-26, AC-57, AC-58;
## ADR-0009 Decisions 2, 6 and 9, Validation 11): in Text entry the reader leaves every key unhandled
## for the field except the keys bound to `confirm` and `back` that type nothing and the focus-walk
## keys; only those fire; pad `confirm` and `delete` fire; the taken set follows a binding change;
## a letter board makes the live context Menu.
extends "res://tests/support/test_case.gd"

const KEYS: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
const PAD: InputCode.DeviceKind = InputCode.DeviceKind.PAD
const TYPING: Array[int] = [KEY_W, KEY_SPACE, KEY_X, KEY_A, KEY_S, KEY_D]

var _rig: InputRig
var _asks: InputRequests


func before_each() -> void:
	_rig = InputRig.new(scene_root, InputDefs.shipped(), InputDefs.tuning(), InputOptions.new())
	_rig.host.typing_keys.assign(TYPING)
	_asks = _rig.system.requests()


func _key_event(code: Key, pressed: bool = true, shift: bool = false) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	event.shift_pressed = shift
	return event


# Text entry asked for over `base` and made live by one step.
func _begin(base: StringName) -> void:
	_rig.top(base)
	_rig.frame()
	assert_true(_asks.begin_text_entry(), "granted over %s" % base)
	_rig.frame()


# The PRESSED events of one frame in which each of `keys` is pressed and let go.
func _press_all(keys: Array[Key]) -> Array:
	for code: Key in keys:
		_rig.key(code, true)
		_rig.key(code, false)
	var pressed: Array = []
	for name: String in _rig.frame():
		if name.ends_with(":0"):
			pressed.append(name)
	return pressed


func test_ac26_typing_keys_pass_to_the_field_and_fire_nothing() -> void:
	_begin(&"menu")
	assert_eq(_rig.system.live_context(), &"text_entry")
	for code: Key in [KEY_W, KEY_SPACE, KEY_BACKSPACE, KEY_LEFT]:
		assert_false(_rig.reader.takes(_key_event(code)), "%s is left unhandled for the field" % OS.get_keycode_string(code))
	assert_eq(_press_all([KEY_W, KEY_SPACE, KEY_BACKSPACE, KEY_LEFT] as Array[Key]), [], "no navigate, no confirm, no delete")


func test_ac26_taken_keys_are_handled_and_only_enter_and_escape_fire() -> void:
	_begin(&"menu")
	for code: Key in [KEY_ENTER, KEY_ESCAPE, KEY_TAB, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
		assert_true(_rig.reader.takes(_key_event(code)), "%s is taken" % OS.get_keycode_string(code))
	assert_true(_rig.reader.takes(_key_event(KEY_TAB, true, true)), "Shift+Tab is taken")
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	assert_true(_rig.reader.takes(mouse), "mouse events stay handled")
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	assert_true(_rig.reader.takes(pad), "pad events stay handled")
	var fired: Array = _press_all([KEY_ENTER, KEY_ESCAPE, KEY_TAB, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN] as Array[Key])
	assert_eq(fired, ["confirm:0", "back:0"], "confirm once, back once, nothing else")


func test_pad_confirm_and_a_pad_button_given_to_delete_each_fire_once() -> void:
	var result: RebindResult = RebindResult.new()
	_rig.system.set_slot(&"delete", PAD, 1, [InputCode.pad_button(JOY_BUTTON_Y)] as Array[int], result)
	assert_eq(result.outcome, RebindResult.Outcome.APPLIED)
	_begin(&"conversation")
	_rig.button(JOY_BUTTON_A, true)
	_rig.button(JOY_BUTTON_A, false)
	_rig.button(JOY_BUTTON_Y, true)
	_rig.button(JOY_BUTTON_Y, false)
	assert_eq(_rig.frame(), ["confirm:0", "confirm:1", "delete:0", "delete:1"])


func test_a_key_in_the_first_frame_after_begin_passes_and_fires_nothing() -> void:
	_rig.top(&"menu")
	_rig.frame()
	assert_true(_asks.begin_text_entry())
	var w: InputEventKey = _key_event(KEY_W)
	assert_false(_rig.reader.takes(w), "the reader switched inside begin_text_entry")
	_rig.reader.push_event(w)
	assert_eq(_rig.frame(), [], "W is not navigate up: Text entry applied before the flush is mapped")


func test_down_after_the_enter_that_ends_text_entry_fires_navigate_once_under_menu() -> void:
	_begin(&"menu")
	_rig.key(KEY_ENTER, true)
	_rig.key(KEY_ENTER, false)
	assert_eq(_rig.frame(), ["confirm:0", "confirm:1"])
	_asks.end_text_entry()
	var down: InputEventKey = _key_event(KEY_DOWN)
	assert_true(_rig.reader.takes(down), "handled again at once")
	assert_true(_rig.reader.takes(_key_event(KEY_W)))
	_rig.reader.push_event(down)
	var names: Array = _rig.frame_detail()
	assert_eq(_rig.system.live_context(), &"menu")
	assert_eq(names, ["navigate:0:%d:false" % ActionEvent.Dir.DOWN])


func test_ac57_backspace_erases_in_the_field_and_a_keyboard_change_to_delete_is_fixed() -> void:
	_begin(&"menu")
	assert_eq(_press_all([KEY_BACKSPACE, KEY_DELETE] as Array[Key]), [], "no delete action")
	var result: RebindResult = RebindResult.new()
	_rig.system.set_slot(&"delete", KEYS, 1, [InputCode.key(KEY_F5)] as Array[int], result)
	assert_eq(result.outcome, RebindResult.Outcome.REFUSED)
	assert_eq(result.why, RebindResult.Why.FIXED)
	_rig.system.set_slot(&"delete", KEYS, 2, [InputCode.key(KEY_X)] as Array[int], result)
	assert_eq(result.why, RebindResult.Why.TYPING_KEY)


func test_ac58_delete_has_no_pad_default_and_one_given_then_cleared_is_not_refused() -> void:
	var codes: Array[int] = []
	_rig.system.bound_inputs(&"delete", PAD, codes)
	assert_eq(codes, [] as Array[int])
	var result: RebindResult = RebindResult.new()
	_rig.system.set_slot(&"delete", PAD, 1, [InputCode.pad_button(JOY_BUTTON_Y)] as Array[int], result)
	assert_eq(result.outcome, RebindResult.Outcome.APPLIED)
	_rig.system.set_slot(&"delete", PAD, 1, [] as Array[int], result)
	assert_ne(result.outcome, RebindResult.Outcome.REFUSED)
	_rig.system.bound_inputs(&"delete", PAD, codes)
	assert_eq(codes, [] as Array[int])


func test_ac58_a_letter_board_over_conversation_makes_the_live_context_menu() -> void:
	_rig.top(&"conversation")
	_rig.frame()
	_asks.letter_board_opened()
	_rig.frame()
	assert_eq(_rig.system.live_context(), &"menu")
	_rig.button(JOY_BUTTON_X, true)
	_rig.button(JOY_BUTTON_X, false)
	_rig.button(JOY_BUTTON_RIGHT_SHOULDER, true)
	_rig.button(JOY_BUTTON_RIGHT_SHOULDER, false)
	assert_eq(_rig.frame(), ["secondary:0", "secondary:1", "tab_next:0", "tab_next:1"])
	_asks.letter_board_closed()
	_rig.frame()
	assert_eq(_rig.system.live_context(), &"conversation")


func test_ac25_text_entry_asked_in_exploring_is_refused_with_a_log_line() -> void:
	_rig.top(&"exploring")
	_rig.frame()
	assert_false(_asks.begin_text_entry())
	assert_true(_rig.logged("text entry"))
	assert_true(_rig.reader.takes(_key_event(KEY_W)), "the reader still takes every key")
	_rig.frame()
	assert_eq(_rig.system.live_context(), &"exploring")


func test_ac52_a_base_change_ends_text_entry_before_the_base_changes() -> void:
	_begin(&"conversation")
	_rig.top(&"exploring")
	_rig.frame()
	assert_eq(_rig.system.live_context(), &"exploring")
	assert_true(_rig.reader.takes(_key_event(KEY_W)), "pass-through is off")


func test_the_taken_set_is_rebuilt_after_a_binding_change() -> void:
	_begin(&"menu")
	var result: RebindResult = RebindResult.new()
	_rig.system.set_slot(&"confirm", KEYS, 1, [InputCode.key(KEY_F5)] as Array[int], result)
	assert_eq(result.outcome, RebindResult.Outcome.APPLIED)
	_rig.frame()
	assert_true(_rig.reader.takes(_key_event(KEY_F5)), "the new confirm key is taken")
	assert_false(_rig.reader.takes(_key_event(KEY_ENTER)), "Enter, bound to nothing now, passes")
	assert_eq(_press_all([KEY_F5] as Array[Key]), ["confirm:0"])
