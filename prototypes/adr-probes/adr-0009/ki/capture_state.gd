# PROTOTYPE - NOT FOR PRODUCTION
class_name CaptureState extends RefCounted
enum Phase { NONE = 0, WAITING = 1, DONE = 2, CANCELLED = 3, TIMED_OUT = 4 }
var phase: CaptureState.Phase
var action: StringName
var device: InputCode.DeviceKind
var slot: int
## 0 for a single input; 1 to 4 (up, down, left, right) while capturing buttons for an axis.
var direction: int
var seconds_left: float
## True in a frame in which input came from the other kind of device (Edge Cases, Rebinding).
var wrong_device: bool
## Set when a captured input was refused and capture goes on (rule 8).
var refusal: RebindResult
var result: RebindResult
