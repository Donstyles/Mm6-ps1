## Input story 008 (TR-input-004; AC-06, ADR-0009 Validation 3): an action with two inputs held
## reports one press at the first and one release at the last.
extends "res://tests/support/test_case.gd"

var _reader: InputReader
var _system: InputSystem
var _view: ClockView
var _writer: ClockWriter


func before_each() -> void:
	_reader = InputReader.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_reader.setup(logger)
	scene_root.add_child(_reader)
	var saved: Array[Dictionary] = [{"action": "use", "device": "keys", "slot": 2, "inputs": ["key:R"]}]
	_system = InputSystem.new(InputDefs.defaults(), null, InputOptions.new(), saved, _reader, FakeInputHost.new(), logger)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


# One frame; answers its events' names at once, because the system reuses the event records.
func _frame() -> Array:
	_writer.write(0.0, 0.0, 0.25, 1.0, ClockView.Level.RUNNING, true)
	_system.read_input(_view)
	var out: Array[ActionEvent] = []
	_system.events(out)
	return _names(out)


func _key(code: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	return event


func _pad(button: JoyButton, pressed: bool) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	return event


func _names(events: Array[ActionEvent]) -> Array:
	var names: Array = []
	for event: ActionEvent in events:
		names.append("%s:%d" % [event.action, event.kind])
	return names


func test_a_key_and_a_pad_button_each_in_its_own_frame_give_one_press_and_one_release() -> void:
	_reader.push_event(_key(KEY_E, true))
	var first: Array = _frame()
	_reader.push_event(_pad(JOY_BUTTON_A, true))
	var second: Array = _frame()
	_reader.push_event(_key(KEY_E, false))
	var third: Array = _frame()
	var down_between: bool = _system.is_down(&"use")
	_reader.push_event(_pad(JOY_BUTTON_A, false))
	var fourth: Array = _frame()

	assert_eq(first, ["use:0"])
	assert_eq(second, [])
	assert_eq(third, [])
	assert_true(down_between, "the action is down while any input is down")
	assert_eq(fourth, ["use:1"])
	assert_false(_system.is_down(&"use"))
	assert_eq(_system.pressed_at(&"use"), -1.0)


func test_the_second_input_joining_keeps_the_first_press_stamp() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_reader.push_event(_pad(JOY_BUTTON_A, true))
	_frame()

	assert_eq(_system.pressed_at(&"use"), 0.25)


func test_two_key_slots_released_in_the_other_order_give_one_release_at_the_last() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_reader.push_event(_key(KEY_R, true))
	var joined: Array = _frame()
	_reader.push_event(_key(KEY_R, false))
	var first_up: Array = _frame()
	_reader.push_event(_key(KEY_E, false))
	var last_up: Array = _frame()

	assert_eq(joined, [])
	assert_eq(first_up, [])
	assert_eq(last_up, ["use:1"])
