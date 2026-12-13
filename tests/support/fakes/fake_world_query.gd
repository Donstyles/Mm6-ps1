## Test double for `WorldQuery` (ADR-0005's table; ADR-0012 Decision 10): every ray answers the
## scripted `hit` and `kind`, and is counted.
class_name FakeWorldQuery
extends WorldQuery

## Whether every ray hits.
var hit: bool = false
## The kind a hit reports.
var kind: WorldQuery.HitKind = WorldQuery.HitKind.STATIC
## Rays asked so far.
var rays: int = 0


## Fills `out` with the scripted answer and returns it.
func ray(from: Vector3, to: Vector3, _mask: int, out: RayHit) -> bool:
	rays += 1
	out.hit = hit
	out.kind = kind
	out.point = to if hit else from
	out.fraction = 1.0 if hit else 0.0
	return hit
