## Test double for `ListenerView` (ADR-0012 Decision 14): a settable listener.
class_name FakeListenerView
extends ListenerView

## What `listener_transform` returns.
var transform: Transform3D = Transform3D.IDENTITY
## What `room_sound_id` returns.
var room: StringName = &""


## Returns `transform`.
func listener_transform() -> Transform3D:
	return transform


## Returns `room`.
func room_sound_id() -> StringName:
	return room
