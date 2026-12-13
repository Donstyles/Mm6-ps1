## One button event of this frame; reused next frame, so readers copy what they need
## (ADR-0009 Key Interfaces, Guideline 5).
class_name ActionEvent
extends RefCounted

## What happened.
enum Kind { PRESSED = 0, RELEASED = 1, CANCELLED = 2 }
## `navigate`'s direction.
enum Dir { NONE = 0, UP = 1, DOWN = 2, LEFT = 3, RIGHT = 4 }

## The action.
var action: StringName
## Press, release or cancel.
var kind: ActionEvent.Kind
## The frame's `interface_time()`; every event of a frame shares it.
var stamp: float
## Arrival order in the frame, from 0, counted with the frame's `PointerButton`s (input story 035);
## readers use it, not `stamp`, within a frame.
var order: int
## The device kind the event came from.
var device: InputCode.DeviceKind
## The pad's index, or -1 when not a pad.
var pad: int = -1
## `navigate` only.
var dir: ActionEvent.Dir = ActionEvent.Dir.NONE
## `navigate` only: false on a hold's first fire.
var repeat: bool = false
