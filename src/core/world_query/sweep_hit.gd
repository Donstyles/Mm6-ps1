## One sweep's answer (ADR-0010 Key Interfaces): caller-owned and reused, every field typed. No
## `started_inside`: a cast that starts inside passes, so overlap is asked with `overlap()`.
class_name SweepHit
extends RefCounted

## True when the swept cylinder met something.
var hit: bool = false
## What it met; NOT_LOADED counts as a wall.
var kind: WorldQuery.HitKind = WorldQuery.HitKind.STATIC
## Safe fraction of the motion, 0 to 1: the cylinder stops short of the contact.
var fraction: float = 1.0
## Where the contact was.
var point: Vector3 = Vector3.ZERO
## The surface normal there.
var normal: Vector3 = Vector3.ZERO
## The part met; &"" unless `kind` is PART.
var part_id: StringName = &""
