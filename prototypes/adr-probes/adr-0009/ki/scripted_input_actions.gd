# PROTOTYPE - NOT FOR PRODUCTION
## tests/support/fakes/: the double of InputActions for readers' tests.
class_name ScriptedInputActions extends InputActions
func press(action: StringName, stamp: float, device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE, pad: int = -1) -> void: pass
func release(action: StringName, stamp: float) -> void: pass
func cancel(action: StringName, stamp: float) -> void: pass
func fire_navigate(dir: ActionEvent.Dir, repeat: bool, stamp: float) -> void: pass
func set_move(value: Vector2) -> void: pass
func set_look(rate: Vector2, distance: Vector2) -> void: pass
func set_scroll(value: float) -> void: pass
func set_device(device: InputCode.DeviceKind, pad: int = -1) -> void: pass
func set_context(context: StringName) -> void: pass
func set_pointer(mode: PointerState.Mode, position: Vector2) -> void: pass
func set_bound(action: StringName, device: InputCode.DeviceKind, codes: Array[int]) -> void: pass
func queue_focus_lost() -> void: pass
func queue_device_changed(device: InputCode.DeviceKind) -> void: pass
func queue_capture_ended(state: CaptureState) -> void: pass
func set_printed_key(code: int, printed: Key) -> void: pass
func set_capture_state(state: CaptureState) -> void: pass
func set_any_meaningful_input(value: bool) -> void: pass
func read_input(clocks: ClockView) -> void: pass
func events(out: Array[ActionEvent]) -> void: pass
func is_down(action: StringName) -> bool: return false
func pressed_at(action: StringName) -> float: return -1.0
func move() -> Vector2: return Vector2.ZERO
func look(out: LookValue) -> void: pass
func scroll() -> float: return 0.0
func active_device() -> InputCode.DeviceKind: return InputCode.DeviceKind.KEYS_MOUSE
func active_pad() -> int: return -1
func live_context() -> StringName: return &""
func pointer(out: PointerState) -> void: pass
func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void: pass
func printed_key(code: int) -> Key: return KEY_NONE
func capture_state(out: CaptureState) -> void: pass
func any_meaningful_input() -> bool: return false
