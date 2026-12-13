## Stands in for ADR-0008's `GroundKinds` (Key Interfaces, `src/world/ground_kinds.gd`) until World
## structure builds it: the read-only view of the held place's ground kinds and fall-out height
## that `PhysicsWorldQuery` reads (ADR-0010 Decisions 7 and 9; world queries story 013). Filled
## by hand in the world-query tests from ADR-0001's real records: a body's `CellChunk` or
## `PlacePart`, whose face runs give the kind, and the held `PlaceManifest`.
##
## Usage:
## [codeblock]
## var kinds: StandInGroundKinds = StandInGroundKinds.new()
## kinds.add_chunk(floor_body, chunk)
## kinds.add_part(crate_body, part)
## kinds.hold(manifest)
## query.setup(space.world, registry, null, kinds, knobs, logger)
## [/codeblock]
class_name StandInGroundKinds
extends RefCounted

## How many times `ground_kind` has been asked. For tests.
var kind_reads: int = 0

var _chunks: Dictionary[RID, CellChunk] = {}
var _parts: Dictionary[RID, PlacePart] = {}
var _manifest: PlaceManifest = null


## Enters `body` as a chunk of the held place, its faces' kinds read from `chunk`.
func add_chunk(body: RID, chunk: CellChunk) -> void:
	_chunks[body] = chunk


## Enters `body` as a part of the held place, its faces' kinds read from `part`'s own table.
func add_part(body: RID, part: PlacePart) -> void:
	_parts[body] = part


## Holds `manifest` as the place's (null: no place held).
func hold(manifest: PlaceManifest) -> void:
	_manifest = manifest


## Lets the place go: no body has a kind and the fall-out height is -INF.
func release() -> void:
	_chunks.clear()
	_parts.clear()
	_manifest = null


## The ground kind of face `face_index` of `body`; &"" when the body is neither a chunk nor a part
## of the held place, or the face is in no run (ADR-0008 Key Interfaces).
func ground_kind(body: RID, face_index: int) -> StringName:
	kind_reads += 1
	if _chunks.has(body):
		return _chunks[body].kind_of_face(face_index)
	if _parts.has(body):
		var part: PlacePart = _parts[body]
		return _run_kind(part.ground_kinds, part.ground_face_ends, face_index)
	return &""


## The held place's `PlaceManifest.fall_out_height`; -INF when none is held.
func fall_out_height() -> float:
	if _manifest == null:
		return -INF
	return _manifest.fall_out_height


# A part's runs, read as `CellChunk.kind_of_face` reads a chunk's.
func _run_kind(kinds: Array[StringName], ends: PackedInt32Array, face: int) -> StringName:
	if face < 0:
		return &""
	for k: int in mini(kinds.size(), ends.size()):
		if face < ends[k]:
			return kinds[k]
	return &""
