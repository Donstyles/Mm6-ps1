## A request's placement needs and optional values (GDD rule 1a; ADR-0012 Decision 5). Reused by
## its asker with `reset()`; Sound copies what it needs at the call.
class_name SoundRequest
extends RefCounted

## The source's place, for a Placed sound.
var position: Vector3 = Vector3.ZERO
## True when `position` is set.
var has_position: bool = false
## The hero's slot, 1 to the party size, for a Slot sound.
var slot: int = 0
## Whose sound it is (rules 16, 17; one loop per source); `&""` when no one's.
var source_key: StringName = &""
## Playback speed, 0.5 to 2.0; taken only where the definition takes it.
var pitch: float = 1.0
## Seconds into the take; taken only where the definition takes it, and never by a loop.
var from: float = 0.0
## True for a staged performer (rule 6; system 39).
var performer: bool = false


## Puts every value back to its default.
func reset() -> void:
	position = Vector3.ZERO
	has_position = false
	slot = 0
	source_key = &""
	pitch = 1.0
	from = 0.0
	performer = false
