## Test double for `InputActions` (ADR-0009: readers' tests use a scripted one). A test calls
## `queue` with an announcement's name, or `fire_navigate` for a `navigate` fire; `read_input`,
## added as an `f2_input` step, clears the last frame's events, publishes the queued ones in queue
## order (order 0, 1, ...), then emits the queued announcements in order, as the real Input does
## from its step.
class_name ScriptedInputActions
extends InputActions

var _queued: Array[StringName] = []
var _queued_events: Array[ActionEvent] = []
var _frame_events: Array[ActionEvent] = []


## Queues the announcement named `announcement` (`system_menu_pressed`, `focus_lost`,
## `focus_regained`, `controller_lost`, `controller_returned`, `input_arrived_after_loss`).
func queue(announcement: StringName) -> void:
	_queued.append(announcement)


## Queues one `navigate` fire for the next `read_input` (ADR-0009 Key Interfaces).
func fire_navigate(dir: ActionEvent.Dir, repeat: bool, stamp: float) -> void:
	var event: ActionEvent = ActionEvent.new()
	event.action = &"navigate"
	event.kind = ActionEvent.Kind.PRESSED
	event.stamp = stamp
	event.device = InputCode.DeviceKind.KEYS_MOUSE
	event.dir = dir
	event.repeat = repeat
	_queued_events.append(event)


## The `f2_input` step: publishes the queued events as this frame's, then emits what was queued,
## in order, then forgets both.
func read_input(_clocks: ClockView) -> void:
	_frame_events = _queued_events.duplicate()
	_queued_events.clear()
	for index: int in _frame_events.size():
		_frame_events[index].order = index
	var now: Array[StringName] = _queued.duplicate()
	_queued.clear()
	for announcement: StringName in now:
		emit_signal(announcement)


func events(out: Array[ActionEvent]) -> void:
	out.clear()
	out.append_array(_frame_events)


func is_down(_action: StringName) -> bool:
	return false


func pressed_at(_action: StringName) -> float:
	return -1.0


func move() -> Vector2:
	return Vector2.ZERO


func look(_out: LookValue) -> void:
	pass


func scroll() -> float:
	return 0.0


func active_device() -> InputCode.DeviceKind:
	return InputCode.DeviceKind.KEYS_MOUSE


func active_pad() -> int:
	return -1


func live_context() -> StringName:
	return &"exploring"


func pointer(_out: PointerState) -> void:
	pass


func bound_inputs(_action: StringName, _device: InputCode.DeviceKind, out: Array[int]) -> void:
	out.clear()


func printed_key(_code: int) -> Key:
	return KEY_NONE


func capture_state(_out: CaptureState) -> void:
	pass


func any_meaningful_input() -> bool:
	return false
