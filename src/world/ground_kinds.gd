## Read-only view of the ledger for `PhysicsWorldQuery` (ADR-0008 Key Interfaces `GroundKinds`;
## ADR-0010 Decisions 7 and 9): a hit's ground kind from its body's chunk or part face table
## (ADR-0001), and the held place's fall-out height. Made once with the ledger
## (`LoadedPlace.ground_view()`), it follows whichever place is held; what it answers changes only
## inside the two place tasks. Allocates nothing per call. Main thread only.
##
## Usage:
## [codeblock]
## var kinds: GroundKinds = ledger.ground_view()                      # Boot stage 7, kept
## query.setup(world, registry, cells, kinds, knobs, logger)          # Boot stage 9
## var kind: StringName = kinds.ground_kind(hit_body, hit_face)       # &"": not of the place
## if feet.y < kinds.fall_out_height(): ...                           # -INF: no place held
## [/codeblock]
class_name GroundKinds
extends RefCounted

var _held: HeldPlace


## `held` is the ledger's shared state (`LoadedPlace` makes this view; nothing else does).
func _init(held: HeldPlace) -> void:
	_held = held


## The ground kind of face `face_index` of `body`, from its chunk's runs or, for a part, the
## part's own runs; `&""` when `body` is neither a chunk nor a part of the held place, or the face
## is in no run.
func ground_kind(body: RID, face_index: int) -> StringName:
	var chunk: CellChunk = _held.chunk_of.get(body, null)
	if chunk != null:
		return chunk.kind_of_face(face_index)
	var part: PlacePart = _held.part_of_body.get(body, null)
	if part == null or face_index < 0:
		return &""
	for k: int in mini(part.ground_kinds.size(), part.ground_face_ends.size()):
		if face_index < part.ground_face_ends[k]:
			return part.ground_kinds[k]
	return &""


## The held place's `PlaceManifest.fall_out_height`; -INF when no place is held.
func fall_out_height() -> float:
	if _held.manifest == null:
		return -INF
	return _held.manifest.fall_out_height
