## Where sounds are heard from (GDD rule 10; ADR-0012 Decision 14). App builds the adapter; tests use
## `FakeListenerView`. A narrow base: no state, no `_init` parameters.
@abstract
class_name ListenerView
extends RefCounted


## The listener's transform this frame.
@abstract func listener_transform() -> Transform3D


## The room sound id of the room the listener is in; `&""` when none.
@abstract func room_sound_id() -> StringName
