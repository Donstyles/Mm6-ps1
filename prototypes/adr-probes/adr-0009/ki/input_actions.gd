# PROTOTYPE - NOT FOR PRODUCTION
## What every other system asks of Input (rule 2). Read from F2 on; the view of the frame.
## Faked in tests by ScriptedInputActions. Signals are emitted in F2 only.
@abstract class_name InputActions extends RefCounted
## open_system_menu went down in Exploring or Watching (Game flow rule 16).
signal system_menu_pressed()
## Rule 18. Every held action was cancelled in this frame's events.
signal focus_lost()
signal focus_regained()
## Rule 18: the active controller left. Every held action was cancelled.
signal controller_lost()
## A pad connected while a loss was outstanding.
signal controller_returned()
## The first meaningful input from any device after controller_lost (Game flow rule 17).
signal input_arrived_after_loss()
signal device_changed(device: InputCode.DeviceKind)
signal context_changed(context: StringName)
signal capture_ended(state: CaptureState)
signal bindings_changed()
## This frame's button events in delivery order; out is cleared first.
@abstract func events(out: Array[ActionEvent]) -> void
@abstract func is_down(action: StringName) -> bool
## The stamp of the press that made the action Down; -1.0 when it is not Down.
@abstract func pressed_at(action: StringName) -> float
## Rule 15: a direction of length 0 to 1, shaped, keys and sticks compared, never added.
@abstract func move() -> Vector2
@abstract func look(out: LookValue) -> void
## scroll this frame: notches and pushes, up negative.
@abstract func scroll() -> float
@abstract func active_device() -> InputCode.DeviceKind
## The pad that last produced meaningful input, -1 when none has.
@abstract func active_pad() -> int
@abstract func live_context() -> StringName
@abstract func pointer(out: PointerState) -> void
## Inputs bound to the action on that device: slot 1 then slot 2, reserved last. Empty: not bound.
@abstract func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void
## For a key: the key the player's layout prints there (rule 14); the code's own key otherwise.
@abstract func printed_key(code: int) -> Key
@abstract func capture_state(out: CaptureState) -> void
## Meaningful input (rule 9) arrived from any device in this frame.
@abstract func any_meaningful_input() -> bool
