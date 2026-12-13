## Test double for `InputActions` (ADR-0009 Guideline 9: readers' tests use a scripted one).
## Scripted events and signals appear only at the next `read_input`, which, as an `f2_input` step,
## clears the last frame's events, publishes the queued ones in queue order (order 0, 1, ...),
## updates `is_down` and `pressed_at` from them, then emits the queued signals in queue order, as
## the real Input does from its step. `set_` values hold until changed. No signal is emitted by
## name string: each `queue_` method holds a typed emit.
class_name ScriptedInputActions
extends InputActions

var _queued_events: Array[ActionEvent] = []
var _queued_signals: Array[Callable] = []
var _frame_events: Array[ActionEvent] = []
var _queued_buttons: Array[PointerButton] = []
var _frame_buttons: Array[PointerButton] = []
var _queue_order: int = 0  # the next `order`, shared by queued ActionEvents and PointerButtons
var _down: Dictionary = {}  # action -> stamp
var _move: Vector2 = Vector2.ZERO
var _look_rate: Vector2 = Vector2.ZERO
var _look_distance: Vector2 = Vector2.ZERO
var _scroll: float = 0.0
var _device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
var _pad: int = -1
var _context: StringName = &"exploring"
var _pointer_mode: PointerState.Mode = PointerState.Mode.LOOKING
var _pointer_position: Vector2 = Vector2.ZERO
var _bound: Dictionary = {}  # "action|device" -> Array[int]
var _printed: Dictionary = {}  # code -> Key
var _capture: CaptureState = CaptureState.new()
var _meaningful: bool = false
var _nav_interval: float = 0.1  # the shipped nav_repeat_interval


## Queues a press of `action` at `stamp` (the test's value, which need not lie on a frame
## boundary) for the next `read_input`.
func press(action: StringName, stamp: float, device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE, pad: int = -1) -> void:
	_queue_event(action, ActionEvent.Kind.PRESSED, stamp, device, pad)


## Queues a release of `action` at `stamp`.
func release(action: StringName, stamp: float) -> void:
	_queue_event(action, ActionEvent.Kind.RELEASED, stamp, InputCode.DeviceKind.KEYS_MOUSE, -1)


## Queues a cancel of `action` at `stamp` (a cancelled press is no release).
func cancel(action: StringName, stamp: float) -> void:
	_queue_event(action, ActionEvent.Kind.CANCELLED, stamp, InputCode.DeviceKind.KEYS_MOUSE, -1)


## Queues one `navigate` fire for the next `read_input` (ADR-0009 Key Interfaces).
func fire_navigate(dir: ActionEvent.Dir, repeat: bool, stamp: float) -> void:
	var event: ActionEvent = _queue_event(&"navigate", ActionEvent.Kind.PRESSED, stamp, InputCode.DeviceKind.KEYS_MOUSE, -1)
	event.dir = dir
	event.repeat = repeat


## Sets what `move()` answers.
func set_move(value: Vector2) -> void:
	_move = value


## Sets what `look()` fills.
func set_look(rate: Vector2, distance: Vector2) -> void:
	_look_rate = rate
	_look_distance = distance


## Sets what `scroll()` answers.
func set_scroll(value: float) -> void:
	_scroll = value


## Sets the active device and pad.
func set_device(device: InputCode.DeviceKind, pad: int = -1) -> void:
	_device = device
	_pad = pad


## Sets the live context.
func set_context(context: StringName) -> void:
	_context = context


## Sets what `pointer()` fills.
func set_pointer(mode: PointerState.Mode, position: Vector2) -> void:
	_pointer_mode = mode
	_pointer_position = position


## Queues a press of the pointer's `button` at `position` (window pixels) and `stamp` (the test's
## value) for the next `read_input`. Its `order` is counted with the queued action events. The
## fake lists it whatever the pointer's mode: the test decides what it scripts.
func pointer_press(button: MouseButton, position: Vector2, stamp: float) -> void:
	_queue_button(button, PointerButton.Kind.PRESSED, position, stamp)


## Queues a release of the pointer's `button` at `position` and `stamp`.
func pointer_release(button: MouseButton, position: Vector2, stamp: float) -> void:
	_queue_button(button, PointerButton.Kind.RELEASED, position, stamp)


## Sets what `bound_inputs(action, device)` fills.
func set_bound(action: StringName, device: InputCode.DeviceKind, codes: Array[int]) -> void:
	_bound["%s|%d" % [action, device]] = codes.duplicate()


## Sets what `printed_key(code)` answers.
func set_printed_key(code: int, printed: Key) -> void:
	_printed[code] = printed


## Sets what `capture_state()` fills.
func set_capture_state(state: CaptureState) -> void:
	_capture = state


## Sets what `nav_repeat_interval()` answers (default: the shipped 0.1 s).
func set_nav_repeat_interval(seconds: float) -> void:
	_nav_interval = seconds


## Sets what `any_meaningful_input()` answers.
func set_any_meaningful_input(value: bool) -> void:
	_meaningful = value


## Queues `system_menu_pressed` for the next `read_input`.
func queue_system_menu_pressed() -> void:
	_queued_signals.append(func() -> void: system_menu_pressed.emit())


## Queues `focus_lost`.
func queue_focus_lost() -> void:
	_queued_signals.append(func() -> void: focus_lost.emit())


## Queues `focus_regained`.
func queue_focus_regained() -> void:
	_queued_signals.append(func() -> void: focus_regained.emit())


## Queues `controller_lost`.
func queue_controller_lost() -> void:
	_queued_signals.append(func() -> void: controller_lost.emit())


## Queues `controller_returned`.
func queue_controller_returned() -> void:
	_queued_signals.append(func() -> void: controller_returned.emit())


## Queues `input_arrived_after_loss`.
func queue_input_arrived_after_loss() -> void:
	_queued_signals.append(func() -> void: input_arrived_after_loss.emit())


## Queues `device_changed(device)`.
func queue_device_changed(device: InputCode.DeviceKind) -> void:
	_queued_signals.append(func() -> void: device_changed.emit(device))


## Queues `context_changed(context)`.
func queue_context_changed(context: StringName) -> void:
	_queued_signals.append(func() -> void: context_changed.emit(context))


## Queues `capture_ended(state)`.
func queue_capture_ended(state: CaptureState) -> void:
	_queued_signals.append(func() -> void: capture_ended.emit(state))


## Queues `bindings_changed`.
func queue_bindings_changed() -> void:
	_queued_signals.append(func() -> void: bindings_changed.emit())


## Queues the announcement named `announcement` by calling its typed `queue_` method. Kept for
## callers (`FlowRig`) that hold the name; new tests call the typed method.
func queue(announcement: StringName) -> void:
	match announcement:
		&"system_menu_pressed":
			queue_system_menu_pressed()
		&"focus_lost":
			queue_focus_lost()
		&"focus_regained":
			queue_focus_regained()
		&"controller_lost":
			queue_controller_lost()
		&"controller_returned":
			queue_controller_returned()
		&"input_arrived_after_loss":
			queue_input_arrived_after_loss()
		_:
			_fail_unknown_announcement(announcement)


## The `f2_input` step: clears the last frame, publishes the queued events and pointer buttons as
## this frame's (their `order` 0, 1, ... in queue order across both), then emits what was queued,
## in order, then forgets it all.
func read_input(_clocks: ClockView) -> void:
	_frame_events = _queued_events.duplicate()
	_queued_events.clear()
	_frame_buttons = _queued_buttons.duplicate()
	_queued_buttons.clear()
	_queue_order = 0
	for index: int in _frame_events.size():
		var event: ActionEvent = _frame_events[index]
		if event.action == &"navigate":
			continue  # a navigate fire is a pulse, not a hold
		if event.kind == ActionEvent.Kind.PRESSED:
			_down[event.action] = event.stamp
		else:
			_down.erase(event.action)
	var now: Array[Callable] = _queued_signals.duplicate()
	_queued_signals.clear()
	for emit: Callable in now:
		emit.call()


func events(out: Array[ActionEvent]) -> void:
	out.clear()
	out.append_array(_frame_events)


func is_down(action: StringName) -> bool:
	return _down.has(action)


func pressed_at(action: StringName) -> float:
	return _down.get(action, -1.0)


func move() -> Vector2:
	return _move


func look(out: LookValue) -> void:
	out.rate = _look_rate
	out.distance = _look_distance


func scroll() -> float:
	return _scroll


func active_device() -> InputCode.DeviceKind:
	return _device


func active_pad() -> int:
	return _pad


func live_context() -> StringName:
	return _context


func pointer(out: PointerState) -> void:
	out.mode = _pointer_mode
	out.position = _pointer_position


func pointer_buttons(out: Array[PointerButton]) -> void:
	out.clear()
	out.append_array(_frame_buttons)


func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void:
	out.clear()
	out.append_array(_bound.get("%s|%d" % [action, device], [] as Array[int]))


func printed_key(code: int) -> Key:
	return _printed.get(code, KEY_NONE)


func capture_state(out: CaptureState) -> void:
	out.phase = _capture.phase
	out.action = _capture.action
	out.device = _capture.device
	out.slot = _capture.slot
	out.direction = _capture.direction
	out.seconds_left = _capture.seconds_left
	out.wrong_device = _capture.wrong_device
	out.refusal = _capture.refusal
	out.result = _capture.result


func nav_repeat_interval() -> float:
	return _nav_interval


func any_meaningful_input() -> bool:
	return _meaningful


func _fail_unknown_announcement(announcement: StringName) -> void:
	push_error("ScriptedInputActions.queue: no announcement named '%s'" % announcement)


func _queue_event(action: StringName, kind: ActionEvent.Kind, stamp: float, device: InputCode.DeviceKind, pad: int) -> ActionEvent:
	var event: ActionEvent = ActionEvent.new()
	event.action = action
	event.kind = kind
	event.stamp = stamp
	event.device = device
	event.pad = pad
	event.order = _queue_order
	_queue_order += 1
	_queued_events.append(event)
	return event


func _queue_button(button: MouseButton, kind: PointerButton.Kind, position: Vector2, stamp: float) -> void:
	var record: PointerButton = PointerButton.new()
	record.button = button
	record.kind = kind
	record.position = position
	record.stamp = stamp
	record.order = _queue_order
	_queue_order += 1
	_queued_buttons.append(record)
