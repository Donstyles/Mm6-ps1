# PROTOTYPE - NOT FOR PRODUCTION
## Input and bindings (system 1). One step, read_input, in f2_input.
class_name InputSystem extends InputActions
func _init(defs: Array[ActionDef], tuning: InputTuning, options: InputOptions, saved: Array[Dictionary], reader: InputReader, host: InputHost, logger: Log) -> void: pass
## The step (f2_input, first): context, buffer, pads, state machines, stamps, signals.
func read_input(clocks: ClockView) -> void: pass
## Listener of ModeRequests.top_changed: records the base context; applied at the next read_input.
func on_top_changed(top: TopState) -> void: pass
## Interface foundation's requests (States and Transitions 1). Each takes effect at the next read_input.
func begin_text_entry() -> bool: return true
func end_text_entry() -> void: pass
func letter_board_opened() -> void: pass
func letter_board_closed() -> void: pass
func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool: return true
func cancel_capture() -> void: pass
func reset_action_bindings(action: StringName) -> void: pass
func reset_device_bindings(device: InputCode.DeviceKind) -> void: pass
func reset_all_bindings() -> void: pass
## Settings hands every option change here; it applies at the next read_input.
func set_options(options: InputOptions) -> void: pass
func saved_bindings(out: Array[Dictionary]) -> void: pass
func vibration() -> VibrationRequests: return null
func teardown() -> void: pass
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
