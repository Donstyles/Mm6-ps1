## Input story 005 (TR-input-013; AC-19, AC-34, AC-35): `read_input` delivers a press and a
## release in one frame, every wheel notch, and same-frame presses in arrival order.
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
	_system = InputSystem.new(InputDefs.defaults(), null, InputOptions.new(), [] as Array[Dictionary], _reader, FakeInputHost.new(), logger)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


func _frame(step: float = 0.25) -> Array[ActionEvent]:
	_writer.write(0.0, 0.0, step, 1.0, ClockView.Level.RUNNING, true)
	_system.read_input(_view)
	var out: Array[ActionEvent] = []
	_system.events(out)
	return out


func _key(code: Key, pressed: bool, echo: bool = false) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	return event


func _mouse(button: MouseButton, pressed: bool, factor: float = 1.0) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	event.factor = factor
	return event


func _names(events: Array[ActionEvent]) -> Array:
	var names: Array = []
	for event: ActionEvent in events:
		names.append("%s:%d" % [event.action, event.kind])
	return names


func test_a_press_and_release_in_one_frame_are_both_delivered_in_order() -> void:
	_reader.push_event(_key(KEY_E, true))
	_reader.push_event(_key(KEY_E, false))

	var events: Array[ActionEvent] = _frame()

	assert_eq(_names(events), ["use:0", "use:1"])
	assert_eq(events[0].stamp, events[1].stamp)
	assert_eq(events[0].stamp, 0.25)
	assert_eq([events[0].order, events[1].order], [0, 1])
	assert_false(_system.is_down(&"use"))
	assert_eq(_system.pressed_at(&"use"), -1.0)


func test_a_held_key_stays_down_and_a_later_release_comes_in_a_later_frame() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()

	assert_true(_system.is_down(&"use"))
	assert_eq(_system.pressed_at(&"use"), 0.25)
	_reader.push_event(_key(KEY_E, false))
	var events: Array[ActionEvent] = _frame()
	assert_eq(_names(events), ["use:1"])
	assert_false(_system.is_down(&"use"))


func test_five_wheel_notches_in_one_frame_press_and_release_five_times() -> void:
	_reader.push_event(_mouse(MOUSE_BUTTON_WHEEL_DOWN, true, 5.0))
	_reader.push_event(_mouse(MOUSE_BUTTON_WHEEL_DOWN, false))

	var events: Array[ActionEvent] = _frame()

	assert_eq(events.size(), 10)
	for index: int in 10:
		assert_eq(events[index].action, &"hero_next")
		assert_eq(events[index].kind, ActionEvent.Kind.PRESSED if index % 2 == 0 else ActionEvent.Kind.RELEASED)
		assert_eq(events[index].order, index)


func test_one_wheel_notch_up_is_hero_previous() -> void:
	_reader.push_event(_mouse(MOUSE_BUTTON_WHEEL_UP, true))

	assert_eq(_names(_frame()), ["hero_previous:0", "hero_previous:1"])


func test_a_key_echo_is_no_press() -> void:
	_reader.push_event(_key(KEY_E, true, true))

	assert_eq(_frame().size(), 0)
	assert_false(_system.is_down(&"use"))


func test_same_frame_presses_come_out_in_arrival_order() -> void:
	_reader.push_event(_mouse(MOUSE_BUTTON_RIGHT, true))
	_reader.push_event(_mouse(MOUSE_BUTTON_LEFT, true))
	var first: Array = _names(_frame())
	_reader.push_event(_mouse(MOUSE_BUTTON_LEFT, false))
	_reader.push_event(_mouse(MOUSE_BUTTON_RIGHT, false))
	_frame()
	_reader.push_event(_mouse(MOUSE_BUTTON_LEFT, true))
	_reader.push_event(_mouse(MOUSE_BUTTON_RIGHT, true))
	var second: Array = _names(_frame())

	assert_eq(first, ["quick_spell:0", "attack:0"])
	assert_eq(second, ["attack:0", "quick_spell:0"])


func test_a_second_slot_pressed_while_the_first_is_held_is_no_second_press() -> void:
	var logger: Log = Log.new(RecordingLogSink.new())
	var rows: Array[Dictionary] = [{"action": "use", "device": "keys", "slot": 2, "inputs": ["key:R"]}]
	_system = InputSystem.new(InputDefs.defaults(), null, InputOptions.new(), rows, _reader, FakeInputHost.new(), logger)
	_reader.push_event(_key(KEY_E, true))
	_reader.push_event(_key(KEY_R, true))
	_reader.push_event(_key(KEY_E, false))

	var events: Array[ActionEvent] = _frame()

	assert_eq(_names(events), ["use:0"])
	assert_true(_system.is_down(&"use"))


func test_a_pad_button_press_carries_its_device_and_pad() -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = 2
	event.button_index = JOY_BUTTON_A
	event.pressed = true
	_reader.push_event(event)

	var events: Array[ActionEvent] = _frame()

	assert_eq(_names(events), ["use:0"])
	assert_eq(events[0].device, InputCode.DeviceKind.PAD)
	assert_eq(events[0].pad, 2)


func test_an_unbound_key_and_a_touch_event_give_nothing() -> void:
	_reader.push_event(_key(KEY_Q, true))
	_reader.push_event(InputEventScreenTouch.new())

	assert_eq(_frame().size(), 0)


func test_the_frame_after_holds_no_events() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()

	assert_eq(_frame().size(), 0)
