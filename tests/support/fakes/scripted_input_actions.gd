## Test double for `InputActions` (ADR-0009: readers' tests use a scripted one). A test calls
## `queue` with an announcement's name; `read_input`, added as an `f2_input` step, emits the
## queued announcements in order, as the real Input does from its step.
class_name ScriptedInputActions
extends InputActions

var _queued: Array[StringName] = []


## Queues the announcement named `announcement` (`system_menu_pressed`, `focus_lost`,
## `focus_regained`, `controller_lost`, `controller_returned`, `input_arrived_after_loss`).
func queue(announcement: StringName) -> void:
	_queued.append(announcement)


## The `f2_input` step: emits what was queued, in order, then forgets it.
func read_input(_clocks: ClockView) -> void:
	var now: Array[StringName] = _queued.duplicate()
	_queued.clear()
	for announcement: StringName in now:
		emit_signal(announcement)


func events(out: Array[ActionEvent]) -> void:
	out.clear()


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
