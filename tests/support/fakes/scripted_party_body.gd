## Test double for Party movement and camera's two announcements Hits hears (ADR-0006 catalogue,
## `PartyBodyView` rows `landed(height, speed)` and `returned(cause)`, both in `w4_bodies`), until
## the party-movement-and-view epic builds the real body. A test connects these to Hits'
## `_on_landed` and `_on_returned` as App's `wire_hits` does, and says what the body did.
class_name ScriptedPartyBody
extends RefCounted

## The party landed after falling `height` metres, at `speed` m/s (ADR-0010 Decision 4).
signal landed(height: float, speed: float)
## The party was returned to safe ground for `cause` (`fell_out`, `cannot_stand` or `stuck`).
signal returned(cause: StringName)

## The speed every scripted landing reports, m/s; Hits does not read it.
const LANDING_SPEED: float = 12.0


## Announces one landing for the whole `height` fallen.
func land(height: float) -> void:
	landed.emit(height, LANDING_SPEED)


## Announces one return to safe ground for `cause`.
func return_to_safe(cause: StringName) -> void:
	returned.emit(cause)


## Hands both announcements to `hits`, as App's `wire_hits` does.
func wire(hits: Hits) -> void:
	landed.connect(hits._on_landed)
	returned.connect(hits._on_returned)
