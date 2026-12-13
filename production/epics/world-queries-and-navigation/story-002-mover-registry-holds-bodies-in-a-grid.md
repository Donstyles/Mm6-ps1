# Story 002: The `MoverRegistry` holds every body as an upright cylinder in a 4 m grid, and finds the bodies near a point or in a box

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** bodies set at (1, 0, 1), (3.9, 0, 0), (4.1, 0, 0) and (-0.1, 0, -0.1) (either side of grid lines), **WHEN** `bodies_near((4, 0, 0), 0.5, out)` and `bodies_near((0, 0, 0), 1.5, out)` are asked, **THEN** each answers exactly the bodies whose cylinder lies within reach of the centre, whichever grid square holds them, in bearer order; a body moved by `set_body` across a grid line is found in its new square only, and a body after `remove_body` is found nowhere.
- [ ] **GIVEN** a body of radius 0.35 at (0, 0, 0), **WHEN** `nearest_point(id, (2, 1, 0))` is asked, **THEN** it answers the point on its cylinder's surface nearest (2, 1, 0) (within 0.001 m); **AND** `bodies_in_box` with a box that touches only the cylinder's rim answers that body.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-001-collision-knobs-checked-at-load.md` (the grid size's source; the test may pass 4.0 directly)
- Other epics: `BearerId` (see Implementation Notes).
- Unlocks: stories 003 to 007 of this epic; `production/epics/hits/story-007-every-hit-worked-out-then-applied.md` (and through it Hits 008 to 012)
