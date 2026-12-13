## One `ground_at` answer (ADR-0010 Key Interfaces): caller-owned and reused, every field typed.
class_name GroundHit
extends RefCounted

## True when ground was found.
var found: bool = false
## STATIC means a baked chunk (`body` says which); any other kind is not a chunk.
var kind: WorldQuery.HitKind = WorldQuery.HitKind.STATIC
## Where the hit was (off the middle line when `by_gap`).
var point: Vector3 = Vector3.ZERO
## The ground's height.
var height: float = 0.0
## The surface normal there.
var normal: Vector3 = Vector3.ZERO
## The ground kind of the face hit.
var ground_kind: StringName = &""
## The part stood on; &"" unless `kind` is PART.
var part_id: StringName = &""
## The engine body hit; an empty RID when none.
var body: RID = RID()
## The face hit; set when `kind` is STATIC or PART, else -1.
var face_index: int = -1
## True when the ground was found by the gap rule (Decision 5).
var by_gap: bool = false


## Copies every field of `other` into this record; allocates nothing (BodyGroundView's `out`).
func copy_from(other: GroundHit) -> void:
	found = other.found
	kind = other.kind
	point = other.point
	height = other.height
	normal = other.normal
	ground_kind = other.ground_kind
	part_id = other.part_id
	body = other.body
	face_index = other.face_index
	by_gap = other.by_gap
