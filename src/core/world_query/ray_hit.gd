## One ray's answer (ADR-0010 Key Interfaces): caller-owned and reused, every field typed. Only the
## fields Sound reads so far; the world-queries epic adds the rest.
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
