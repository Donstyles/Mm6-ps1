## One button press or release of the free pointer in this frame; reused next frame, so copy it
## (ADR-0009 Key Interfaces, Guideline 5; input story 035). Listed by `InputActions.pointer_buttons`.
class_name PointerButton
extends RefCounted

## What happened.
enum Kind { PRESSED = 0, RELEASED = 1 }

## The mouse button (the wheel is never listed).
var button: MouseButton = MOUSE_BUTTON_NONE
## Press or release.
var kind: PointerButton.Kind = PointerButton.Kind.PRESSED
## Window pixels, as `PointerState.position`.
var position: Vector2 = Vector2.ZERO
## The frame's `interface_time()`; every event of a frame shares it.
var stamp: float = 0.0
## Arrival order in the frame, from 0, counted with the frame's `ActionEvent`s so a reader can
## tell a click from an action within one frame; readers use it, not `stamp`, within a frame.
var order: int = 0
