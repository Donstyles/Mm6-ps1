## Input story 007 (TR-input-018; ADR-0009 Validation 12): `ScriptedInputActions` shows scripted
## events and signals only at the next `read_input`, like the real system's frame.
extends "res://tests/support/test_case.gd"

var _input: ScriptedInputActions
var _view: ClockView
var _lost_count: int = 0
var _seen_at_signal: Array[int] = []


func before_each() -> void:
	_input = ScriptedInputActions.new()
	var made: Array = InputDefs.clocks()
	_view = made[0]


func _events() -> Array[ActionEvent]:
	var out: Array[ActionEvent] = []
	_input.events(out)
	return out


func _on_focus_lost() -> void:
	_lost_count += 1
	_seen_at_signal.append(_events().size())


func test_a_press_and_a_signal_show_only_after_read_input() -> void:
	_input.focus_lost.connect(_on_focus_lost)
	_input.press(&"attack", 0.0125)
	_input.queue_focus_lost()

	assert_eq(_events().size(), 0)
	assert_false(_input.is_down(&"attack"))
	assert_eq(_input.pressed_at(&"attack"), -1.0)
	assert_eq(_lost_count, 0)

	_input.read_input(_view)

	var events: Array[ActionEvent] = _events()
	assert_eq(events.size(), 1)
	assert_eq(events[0].action, &"attack")
	assert_eq(events[0].kind, ActionEvent.Kind.PRESSED)
	assert_eq(events[0].stamp, 0.0125)
	assert_eq(events[0].order, 0)
	assert_true(_input.is_down(&"attack"))
	assert_eq(_input.pressed_at(&"attack"), 0.0125)
	assert_eq(_lost_count, 1)
	assert_eq(_seen_at_signal, [1] as Array[int], "events are published before the signal")


func test_a_second_read_input_clears_the_events_and_emits_nothing() -> void:
	_input.focus_lost.connect(_on_focus_lost)
	_input.press(&"attack", 0.0125)
	_input.queue_focus_lost()
	_input.read_input(_view)

	_input.read_input(_view)

	assert_eq(_events().size(), 0)
	assert_eq(_lost_count, 1)
	assert_true(_input.is_down(&"attack"), "is_down holds until a release or cancel")


func test_events_keep_queue_order_and_release_and_cancel_end_the_hold() -> void:
	_input.press(&"use", 0.1)
	_input.press(&"attack", 0.1)
	_input.release(&"use", 0.1)
	_input.cancel(&"attack", 0.1)
	_input.read_input(_view)

	var events: Array[ActionEvent] = _events()
	assert_eq(events.size(), 4)
	for index: int in 4:
		assert_eq(events[index].order, index)
	assert_eq(events[2].kind, ActionEvent.Kind.RELEASED)
	assert_eq(events[3].kind, ActionEvent.Kind.CANCELLED)
	assert_false(_input.is_down(&"use"))
	assert_false(_input.is_down(&"attack"))
	assert_eq(_input.pressed_at(&"attack"), -1.0)


func test_a_press_names_its_device_and_a_navigate_fire_keeps_its_direction() -> void:
	_input.press(&"use", 0.2, InputCode.DeviceKind.PAD, 3)
	_input.fire_navigate(ActionEvent.Dir.LEFT, true, 0.2)
	_input.read_input(_view)

	var events: Array[ActionEvent] = _events()
	assert_eq(events[0].device, InputCode.DeviceKind.PAD)
	assert_eq(events[0].pad, 3)
	assert_eq(events[1].action, &"navigate")
	assert_eq(events[1].dir, ActionEvent.Dir.LEFT)
	assert_true(events[1].repeat)
	assert_eq(events[1].order, 1)


func test_signals_come_out_in_queue_order_and_typed_ones_carry_their_value() -> void:
	var order: Array[String] = []
	_input.focus_regained.connect(func() -> void: order.append("regained"))
	_input.device_changed.connect(func(device: InputCode.DeviceKind) -> void: order.append("device %d" % device))
	_input.context_changed.connect(func(context: StringName) -> void: order.append("context %s" % context))
	_input.queue_device_changed(InputCode.DeviceKind.PAD)
	_input.queue_focus_regained()
	_input.queue_context_changed(&"menu")
	assert_eq(order.size(), 0)

	_input.read_input(_view)

	assert_eq(order, ["device 1", "regained", "context menu"] as Array[String])


func test_the_set_values_hold_until_changed() -> void:
	_input.set_move(Vector2(1.0, 0.0))
	_input.set_scroll(-1.0)
	_input.set_look(Vector2(0.5, 0.0), Vector2(3.0, 4.0))
	_input.set_device(InputCode.DeviceKind.PAD, 2)
	_input.set_context(&"menu")
	_input.set_pointer(PointerState.Mode.FREE, Vector2(10.0, 20.0))
	var codes: Array[int] = [InputCode.key(KEY_Q)]
	_input.set_bound(&"tab_previous", InputCode.DeviceKind.KEYS_MOUSE, codes)
	_input.read_input(_view)
	_input.read_input(_view)

	var look: LookValue = LookValue.new()
	_input.look(look)
	var pointer: PointerState = PointerState.new()
	_input.pointer(pointer)
	var bound: Array[int] = []
	_input.bound_inputs(&"tab_previous", InputCode.DeviceKind.KEYS_MOUSE, bound)
	assert_eq(_input.move(), Vector2(1.0, 0.0))
	assert_eq(_input.scroll(), -1.0)
	assert_eq(look.rate, Vector2(0.5, 0.0))
	assert_eq(look.distance, Vector2(3.0, 4.0))
	assert_eq(_input.active_device(), InputCode.DeviceKind.PAD)
	assert_eq(_input.active_pad(), 2)
	assert_eq(_input.live_context(), &"menu")
	assert_eq(pointer.mode, PointerState.Mode.FREE)
	assert_eq(pointer.position, Vector2(10.0, 20.0))
	assert_eq(bound, codes)


func test_the_older_queue_by_name_still_reaches_the_typed_signal() -> void:
	_input.focus_lost.connect(_on_focus_lost)
	_input.queue(&"focus_lost")
	assert_eq(_lost_count, 0)

	_input.read_input(_view)

	assert_eq(_lost_count, 1)
