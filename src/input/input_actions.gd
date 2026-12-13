## What every system asks of Input (GDD rule 2), from F2 on. Signals are emitted only from the
## step (`read_input`), never from a request (ADR-0009 Key Interfaces).
@abstract
class_name InputActions
extends RefCounted

## Open the system menu (Exploring or Watching).
signal system_menu_pressed()
## The window lost focus.
signal focus_lost()
## The window regained focus.
signal focus_regained()
## The active controller went away.
signal controller_lost()
## A lost controller came back.
signal controller_returned()
## Input arrived after a loss.
signal input_arrived_after_loss()
## The active device changed.
signal device_changed(device: InputCode.DeviceKind)
## The live context changed.
signal context_changed(context: StringName)
## A Capture ended.
signal capture_ended(state: CaptureState)
## A binding changed.
signal bindings_changed()


## Fills `out` with this frame's events in delivery order; `out` is cleared first.
@abstract func events(out: Array[ActionEvent]) -> void
## End-of-frame state: false after a tap inside one frame. Read presses from `events`.
@abstract func is_down(action: StringName) -> bool
## The interface time of the press, or -1.0 when not Down.
@abstract func pressed_at(action: StringName) -> float
## The `move` value.
@abstract func move() -> Vector2
## Fills `out` with the `look` value.
@abstract func look(out: LookValue) -> void
## The `scroll` value, up negative.
@abstract func scroll() -> float
## The active device kind.
@abstract func active_device() -> InputCode.DeviceKind
## The active pad, or -1 when none.
@abstract func active_pad() -> int
## The live context.
@abstract func live_context() -> StringName
## Fills `out` with the pointer.
@abstract func pointer(out: PointerState) -> void
## Fills `out` with this frame's pointer button presses and releases in arrival order; `out` is
## cleared first. Listed only while the pointer is Free; while Looking the buttons are actions.
@abstract func pointer_buttons(out: Array[PointerButton]) -> void
## Slot 1, slot 2, reserved last; empty when not bound.
@abstract func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void
## The key a physical key prints; `KEY_NONE` when `code` is not a key.
@abstract func printed_key(code: int) -> Key
## Fills `out` with the Capture state.
@abstract func capture_state(out: CaptureState) -> void
## True when meaningful input arrived this frame.
@abstract func any_meaningful_input() -> bool
## Seconds between `navigate` repeats (the shipped `nav_repeat_interval`); read-only.
@abstract func nav_repeat_interval() -> float
