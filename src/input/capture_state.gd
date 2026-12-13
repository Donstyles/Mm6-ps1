## Where a Capture stands (ADR-0009 Decision 9). Filled by a later story.
class_name CaptureState
extends RefCounted

## How far Capture has got.
enum Phase { NONE = 0, WAITING = 1, DONE = 2, CANCELLED = 3, TIMED_OUT = 4 }

## The phase.
var phase: CaptureState.Phase = CaptureState.Phase.NONE
## The action being bound.
var action: StringName = &""
## The device kind expected.
var device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
## The slot, 1 or 2.
var slot: int = 1
## 0 single; 1 to 4 up, down, left, right.
var direction: int = 0
## Seconds before the timeout.
var seconds_left: float = 0.0
## True when input from the other device kind was ignored.
var wrong_device: bool = false
## The last refusal, or null.
var refusal: RebindResult
## The outcome once done, or null.
var result: RebindResult
