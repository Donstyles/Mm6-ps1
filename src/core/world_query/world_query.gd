## The one way to ask the world (ADR-0010 Decision 2; architecture § 13.3). No state, no `_init`
## parameters (ADR-0005). Made by Sound story 005 with only the surface Sound needs: one ray for
## rule 12's walls (ADR-0012 Decision 10). The world-queries-and-navigation epic adds `sweep`,
## `overlap`, `ground_at`, `cell_state`, `fall_out_height` and `PhysicsWorldQuery`.
@abstract
class_name WorldQuery
extends RefCounted

## What a ray hit.
enum HitKind { STATIC, PART, NOT_LOADED }

## Solid, fixed parts of the world: cells and parts (ADR-0010 masks). Every ray uses it.
const MASK_WORLD: int = 3


## Nearest hit on the line from `from` to `to` in `mask`, written to `out`; true on a hit.
## NOT_LOADED is a wall.
@abstract func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool
