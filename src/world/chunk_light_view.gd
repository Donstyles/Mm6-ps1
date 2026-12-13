## Read-only view of the ledger for ADR-0014's `GroundLightSource` adapter (ADR-0008 Key
## Interfaces `ChunkLightView`): a chunk body's `ChunkLight`. Made once with the ledger
## (`LoadedPlace.chunk_light_view()`), it follows whichever place is held; what it answers changes
## only inside the two place tasks. Allocates nothing per call. Main thread only.
##
## Usage:
## [codeblock]
## var lights: ChunkLightView = ledger.chunk_light_view()   # Boot stage 7, kept
## var light: ChunkLight = lights.chunk_light(hit.body)     # null: not a chunk of the held place
## [/codeblock]
class_name ChunkLightView
extends RefCounted

var _held: HeldPlace


## `held` is the ledger's shared state (`LoadedPlace` makes this view; nothing else does).
func _init(held: HeldPlace) -> void:
	_held = held


## The light of chunk body `body`; null when `body` is not a chunk of the held place.
func chunk_light(body: RID) -> ChunkLight:
	return _held.light_of.get(body, null)
