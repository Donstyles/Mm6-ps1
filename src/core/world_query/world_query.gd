## The one way to ask the world (ADR-0010 Decision 2, Key Interfaces; architecture § 13.3). No
## state, no `_init` parameters (ADR-0005). Made by Sound story 005 with only the surface Sound
## needs: one ray for rule 12's walls (ADR-0012 Decision 10). Made whole by world queries story
## 008: `sweep`, `overlap`, `ground_at`, `cell_state`, `fall_out_height`, the three masks and the
## records `RayHit`, `SweepHit` and `GroundHit` (caller-owned, reused); story 026b adds
## `up_cast_fraction`. `PhysicsWorldQuery`
## implements it from story 009; `FakeWorldQuery` (tests/support/fakes/) is its test double.
@abstract
class_name WorldQuery
extends RefCounted

## What a query hit. NOT_LOADED is a wall to every body and a blocking hit to every ray.
enum HitKind { STATIC, PART, NOT_LOADED }
## The state of a cell (ADR-0008's `CellStates` names this enum, so it stays on this base).
enum CellState { NOT_LOADED, LOADING, QUERYABLE }

## Parts only (layer 2): a creature's path walk (Decision 1, Decision 9).
const MASK_PARTS: int = 2
## Cells and parts (layers 1 and 2): every ray, and a body on a part (Decision 1, Decision 7).
const MASK_WORLD: int = 3
## Cells, parts and body-only walls (layers 1 to 3): every body move (Decision 1).
const MASK_BODY: int = 7


## Nearest hit on the line from `from` to `to` in `mask`, with the start rule (Decision 2),
## written to `out`; true on a hit. NOT_LOADED is a wall.
@abstract func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool


## An upright cylinder standing at `feet` swept by `motion` in `mask`; `exclude_part` (&"" none)
## is left out. `out.fraction` is safe: the cylinder stops short of the contact. A cast that
## starts inside something passes it; only `overlap` tells overlap (Guideline 3).
@abstract func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
		exclude_part: StringName, out: SweepHit) -> bool


## True when anything in `mask` overlaps the cylinder at `feet`; `out_parts` is cleared, then
## gets the overlapping part ids, sorted by part_id.
@abstract func overlap(feet: Vector3, radius: float, height: float, mask: int,
		out_parts: Array[StringName]) -> bool


## Decision 3 step 2a's up cast: the safe fraction (1.0 when clear) of the upright cylinder at
## `feet` swept straight up by `rise` in `mask`. One engine motion cast with no rest info, so it
## costs the 1 query Decision 3 counts (world queries story 026b; ADR-0010 Key Interfaces).
##
## Example:
## [codeblock]
## var lift: float = world.up_cast_fraction(feet, step_height, radius, height, mask) * step_height
## [/codeblock]
@abstract func up_cast_fraction(feet: Vector3, rise: float, radius: float, height: float,
		mask: int) -> float


## Ground on the vertical through `at` from `top` down to `bottom` (layers 1 and 2 only); the gap
## rule when `gap_radius` > 0, along and across `along` (Decision 5). NOT_LOADED is a wall, never
## a fall.
@abstract func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
		along: Vector3, out: GroundHit) -> bool


## The state of the cell holding `at`.
@abstract func cell_state(at: Vector3) -> CellState


## The height below which a body has fallen out of the place (ADR-0001's manifest less its
## margin); -INF when no place is loaded.
@abstract func fall_out_height() -> float
