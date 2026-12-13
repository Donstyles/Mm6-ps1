## The one way to ask for a sound (GDD rule 1; ADR-0012 Decision 5). Called only from the kit step
## and from f6_present steps before Sound's. The game's is `SoundRequestQueue`; askers' tests use
## `RecordingSoundRequests`.
@abstract
class_name SoundRequests
extends RefCounted

## Rule 21: one burst in Sound's f6_present step, in request order. Listeners only record.
signal sound_requested(announced: SoundAnnouncement)


## Answered at once; a PLAYING answer joins this frame's pending starts. Never null.
@abstract func play(sound_name: StringName, request: SoundRequest) -> SoundHandle


## Fades over `steal_fade` (`unload_fade` when `source_gone`), then Ended. A pending start: Ended now.
@abstract func stop(handle: SoundHandle, source_gone: bool = false) -> void


## Moves a Placed sound's source for this frame on. Ignored for other placements.
@abstract func place(handle: SoundHandle, position: Vector3) -> void


## True only during Sound's burst. Tests and debug asserts only (ADR-0006).
@abstract func is_announcing() -> bool
