## One ray's answer (ADR-0010 Key Interfaces): caller-owned and reused, every field typed. Sound
## story 005 made the first five fields; world queries story 008 added the rest.
class_name RayHit
extends RefCounted

## True when the ray hit.
var hit: bool = false
## What it hit; NOT_LOADED counts as a wall.
var kind: WorldQuery.HitKind = WorldQuery.HitKind.STATIC
## Where it hit.
var point: Vector3 = Vector3.ZERO
## The surface normal there.
var normal: Vector3 = Vector3.ZERO
## How far along the line, 0 to 1.
var fraction: float = 0.0
## The part hit; &"" unless `kind` is PART.
var part_id: StringName = &""
## The engine body hit; an empty RID when none.
var body: RID = RID()
## The face hit; set when `kind` is STATIC or PART, else -1.
var face_index: int = -1
## The ground kind of the face hit, for STATIC and PART hits (through `GroundKinds`).
var ground_kind: StringName = &""
## True when the start rule kept a hit at fraction 0 (Decision 2).
var started_inside: bool = false
