## Test double for `PushSink` (ADR-0010 Decision 11): records every push, in order, as
## `[bearer: BearerId, direction: Vector3, speed: float]`. Records only, as the real sinks do.
class_name RecordingPushSink
extends PushSink

## Every push, in order.
var pushes: Array[Array] = []


## Keeps the push.
func push(bearer: BearerId, direction: Vector3, speed: float) -> void:
	pushes.append([bearer, direction, speed])
	return
