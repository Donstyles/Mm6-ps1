# Story 002: The `MoverRegistry` holds every body as an upright cylinder in a 4 m grid, and finds the bodies near a point or in a box

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

The party and every creature are cylinders in the `MoverRegistry`, never engine bodies (ADR-0010 Decision 8): bodies never block rays, and the same arithmetic answers at every step rate. This story makes the registry's first running shape: the constructor Hits, Creature behaviour and Movement take, the body table in a uniform grid, and the three plain lookups (`bodies_near`, `bodies_in_box`, `nearest_point`). **This is the story that delivers `MoverRegistry`**: Hits story 007's `Hits._init(..., registry: MoverRegistry, ...)` (ADR-0018 Key Interfaces) can be built once it is done.

**GDD**: `docs/architecture/architecture.md` (§ 6.6, § 13.3). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-hits-001` (a body per receiver), `TR-hits-003`, `TR-hits-005` (`bodies_near`, `nearest_point`), `TR-behaviour-001`, `TR-behaviour-004`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0005: State and dependency injection
**ADR Decision Summary**: ADR-0010 Decision 8: `set_body(id, feet, radius, height)` written only by the body's owner; held in a uniform grid of `registry_grid` (4 m); `bodies_near(centre, reach, out)`; `nearest_point(id, to)` is Hits rule 26's place of a hit; `bodies_in_box(box, out)` lists bodies whose cylinder meets a box, in bearer order (Decision 6 step 3). Key Interfaces: `MoverRegistry extends RefCounted`, `_init(clocks: ClockView, grid_size: float)`, held as its concrete class and real in tests. ADR-0005: no autoload; built once by App.
**ADR Version**: ADR-0010 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); this story calls no engine API.
**Engine Notes**: Plain arithmetic over `Vector3` and typed arrays. Every `out` is caller-owned: cleared, then filled; no allocation per call.

**Control Manifest Rules (Core, World queries)**:
- Required: the party and creatures live in `MoverRegistry` as cylinders and never block rays. (ADR-0010 D8)
- Guardrail: query results are written into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Validation 9 (`bodies_near`, grid borders):*

- [x] **GIVEN** bodies set at (1, 0, 1), (3.9, 0, 0), (4.1, 0, 0) and (-0.1, 0, -0.1) (either side of grid lines), **WHEN** `bodies_near((4, 0, 0), 0.5, out)` and `bodies_near((0, 0, 0), 1.5, out)` are asked, **THEN** each answers exactly the bodies whose cylinder lies within reach of the centre, whichever grid square holds them, in bearer order; a body moved by `set_body` across a grid line is found in its new square only, and a body after `remove_body` is found nowhere.
- [x] **GIVEN** a body of radius 0.35 at (0, 0, 0), **WHEN** `nearest_point(id, (2, 1, 0))` is asked, **THEN** it answers the point on its cylinder's surface nearest (2, 1, 0) (within 0.001 m); **AND** `bodies_in_box` with a box that touches only the cylinder's rim answers that body.

---

## Implementation Notes

- `src/core/world_query/mover_registry.gd` holds the body table keyed by bearer, plus a `Dictionary[Vector2i, Array]` of grid squares; a body sits in every square its circle overlaps.
- `BearerId` (architecture § 13.5, kept by ADR-0018: `kind`, `slot`, `creature`, compared with `equals()`) may not exist yet. If neither Heroes and party nor Hits story 002 has made it, this story makes it as Hits story 002 describes and says so in its completion notes. "Bearer order" is the order § 13.5 defines for `BearerId`; write it once as a static comparer beside `BearerId`.
- The constructor keeps `clocks` for story 005's frame index; this story only stores it.
- Validation 9's other parts are stories 003 to 006.

---

## Out of Scope

- Story 003: `clip_move`. Story 004: `bodies_along`. Story 005: parts. Story 006: views. Story 007: App builds it.

---

## Files

- `src/core/world_query/mover_registry.gd`
- `tests/unit/world_query/world_query_registry_bodies_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_registry_bodies_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/world_query/world_query_registry_bodies_test.gd`, 11 of 11 (`bash tests/run.sh tests/unit/world_query`: 32 of 32)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-001-collision-knobs-checked-at-load.md` (the grid size's source; the test may pass 4.0 directly)
- Other epics: `BearerId` (see Implementation Notes).
- Unlocks: stories 003 to 007 of this epic; `production/epics/hits/story-007-every-hit-worked-out-then-applied.md` (and through it Hits 008 to 012)

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `src/core/world_query/mover_registry.gd` (`MoverRegistry extends RefCounted`, `_init(clocks: ClockView, grid_size: float)`, `set_body`, `remove_body`, `bodies_near`, `bodies_in_box`, `nearest_point`, with the signatures in ADR-0010 Key Interfaces). Bodies are kept in a `Dictionary[Vector3i, _Body]` keyed by the bearer's (kind, slot, creature), so any instance that `equals()` another names the same body. The grid is a `Dictionary[Vector2i, Array]` of squares; a body sits in every square its circle meets, tested with the circle against the square. A query looks only into the squares its own area meets, skips a body it has already seen in this query (a per-query stamp, so no allocation), tests each body exactly, and inserts it into the caller's `out` in bearer order. When a query covers more squares than there are bodies, it walks the body list instead. `clocks` is only stored (story 005).
- `bodies_near` uses Hits formula 9's distance (flat distance less the radius, combined with the height above the top or below the feet); `bodies_in_box` counts touching. `nearest_point` clamps to the solid cylinder.
- `BearerId` already existed (Hits story 002). Bearer order was missing, so it was added beside it as `static func before(a, b) -> bool` in `src/core/ids/bearer_id.gd`: `kind`, then `slot`, then `creature`, each smaller first (the party, then heroes by slot, then creatures by number).
- Seen failing first (the test was written before any code): `SCRIPT ERROR: Parse Error: Could not find type "MoverRegistry" in the current scope.`, `Identifier "MoverRegistry" not declared in the current scope.`, `Static function "before()" not found in base "BearerId".` Once built, all 11 passed at once, so the code was broken on purpose and restored each time: `int()` in place of `floori` gave `line 178: a body in square (-1, -1) only: expected [creature 4], got []`; no seen-stamp gave `gone from its old square: expected [hero 2], got [hero 2, hero 2, hero 2, hero 2]`; a square body in `_meets_box` gave `a box off the rim at its corner: the body is round, not square: expected [], got [creature 1]`; distance to the body's middle gave `the rim at 1.45 m is within 1.46 m: expected [creature 1], got []`; no ordering gave `every body once, whatever the reach: expected [party, hero 2, creature 3, creature 7], got [creature 7, creature 3, hero 2, party]`. Forty far-off bodies are set in `before_each` so that small queries go through the grid and not through the body-list walk.
- Readings, not deviations (for the lead):
  1. Architecture section 13.5 does not actually define a bearer order. The order above is the natural reading of the enum; please confirm it.
  2. `nearest_point` for a point inside the cylinder answers the point itself (distance 0, as formula 9 and the GDD's "nearest the burst's centre" read it), not the nearest point on the surface. It also answers `to` for an id with no body. A negative radius or height in `set_body` is taken as 0. `grid_size` is not checked again here (the knob schema checks it: 1 to 16 m).
  3. "Found in its new square only" is proven through behaviour (no duplicates; not found near the old place). No method was added beyond the Key Interfaces to read a square's contents.

## Lead rulings (2026-12-13)

1. Bearer order is `kind` (party, heroes, creatures, as `BearerId.Kind` numbers them), then `slot`, then `creature`. `BearerId.before(a, b)` is the one comparer; § 13.5 gains this line when it is next edited.
2. `nearest_point` for a point inside the cylinder answers the point itself (distance 0, as formula 9 measures). The AC's "on its surface" holds for every point outside, which is all it tests. An id with no body answers `to`.
3. Negative radius or height read as 0; `grid_size` trusted to the knob schema (1 to 16 m); "new square only" proven by behaviour. Accepted.
