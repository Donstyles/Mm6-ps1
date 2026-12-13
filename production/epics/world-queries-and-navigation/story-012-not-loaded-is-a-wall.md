# Story 012: A cell that is not queryable is a wall to every body and a blocking hit to every ray, and touching it logs a fault

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

A whole place loads behind Loading, so in play every cell is `QUERYABLE` and `NOT_LOADED` is a fault path only (ADR-0010 Decision 2; ADR-0008 Decision 5). Still, every call walks the place's cell grid along its segment or swept box and cuts at the first cell that is not queryable, so nothing ever falls or sees through a hole.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-sound-008` (NOT_LOADED a wall).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0010 Decision 2: a cell not `QUERYABLE` is closed; each call walks the `cell_size` grid (64 m to start) and cuts at the first such cell, answering `NOT_LOADED` there if nothing nearer hit; `NOT_LOADED` is a wall to every body and a blocking hit to every ray; touching it logs one fault; `cell_state` makes no engine query (`CellStates.state_at`). ADR-0008 Key Interfaces: `CellStates.state_at(point)` answers `NOT_LOADED` outside every cell; `set_state(cell_id, square, state)`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, both. `CellStates` is ADR-0008's (Accepted); its filling from a baked manifest rests on ADR-0001, but this test fills it by hand. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond story 009's.

**Control Manifest Rules (Core, World queries)**:
- Required: `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)

---

## Acceptance Criteria

*From ADR-0010 Validation 1 (`NOT_LOADED` at a border, and its fault logged):*

- [x] **GIVEN** two 64 m cells side by side, the first `QUERYABLE` and the second `LOADING`, with floor in both, **WHEN** a ray and a sweep cross the border with nothing nearer, **THEN** each answers kind `NOT_LOADED` at the border; `ground_at` over the second cell answers not found and never a fall (`NOT_LOADED` is a wall); `cell_state` answers each cell's state with no engine query; and the logger holds one fault for the first touch of that cell, not one per call.

---

## Implementation Notes

- The walk is a 2D grid walk in plan (cells are columns, ADR-0010 Decision 2), with `cell_size` from `CellStates` (or its data); a call that stays inside one queryable cell walks nothing extra.
- Fault key once per cell: see the contradiction noted in `EPIC.md` (Decision 2 says "one fault per body per cell", but no query names its body). This story logs once per cell per place visit and records the reading in its completion notes.
- `CellStates` is World structure's class in `src/world/`. If that epic has not built it, this story waits (it is a dependency, not a part this module makes).

---

## Out of Scope

- Story 013: ground kinds and the fall-out height.

---

## Files

- `src/core/world_query/physics_world_query.gd`
- `tests/integration/world_query/world_query_not_loaded_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_not_loaded_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md`
- Other epics: `CellStates` (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet). Cannot be built until it exists.
- Unlocks: `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md`

---

## Completion Notes

**Completed**: 2026-12-13

- Built in `src/core/world_query/physics_world_query.gd`: the not-loaded walk. `setup` reads `cells.cell_size` once (a `cells` with size not above 0 logs one fault and walks no grid; `cells` null keeps every cell `QUERYABLE`, as stories 009 to 011's tests run). `ray` walks the line cell by cell in plan (a grid walk; squares half-open from the origin, ADR-0001 Decision 6) and casts only up to the first closed cell; with nothing nearer it answers kind `NOT_LOADED` at the border, fraction there, normal facing back across it; a ray starting in a closed cell is blocked at fraction 0 (`started_inside`, normal `-dir`) with no engine query. `sweep` sweeps the square bounding the cylinder over every cell its swept bounds cover (slab times per axis), casts only up to where it first reaches into a closed cell, and answers `NOT_LOADED` there with nothing nearer (point on the border at the feet's height); a square already over a closed cell is a wall at 0 with no engine query. `overlap` is also true when the square is over a closed cell (the engine is still asked, for parts). `ground_at` over a closed middle line answers not found with kind `NOT_LOADED` and casts nothing; a gap ray in a closed cell is not cast and its pair is no ground. `cell_state` reads `cells.state_at` with no engine query. One fault per closed cell on its first touch (key: cell index in plan), until `forget_faults()`. Nothing is allocated per call (the fault's text only on a first touch).
- Test: `tests/integration/world_query/world_query_not_loaded_test.gd`, 25 tests. Cells filled by hand through `tests/support/fakes/stand_in_cell_states.gd` (`StandInCellStates`: ADR-0008's `CellStates` query half, plus `cell_size` and a `state_reads` count), since `CellStates` is not built.
- Seen failing first (test before code): `SCRIPT ERROR: Invalid call. Nonexistent function 'forget_faults'`, 14 of 25 failing, among them `line 123: the border, not the floor beyond it expected 2, got 0`, `line 193: the cylinder's box reaches the border expected 0.45 within 0.001, got 1.0`, `line 245: a wall, never a fall expected 2, got 0`, `line 275: ... none into B expected 2, got 3`, `line 293: B expected 1, got 2`, `line 318: one fault for cell B expected 1, got 0`. With the code, 25 of 25.
- Broken on purpose and restored (each caught): casting the whole line gave `line 124: at the border expected 64.0 ..., got 96.0`; a fault every touch gave `line 318: ... expected 1, got 5`; gap rays cast into the closed cell gave `line 275: ... expected 2, got 3`; `cell_state` always queryable gave `line 293`; the sweep normal's sign flipped gave `line 196`; checking a zero-length start portion gave `line 171: the line lies wholly in A`; a square touching the border counted as over it first survived (63.6 + 0.4 is not exact in binary), so the touch tests now use radius 0.5 at x 63.5, and it gives `line 232` and `line 351`.
- Query counts asserted: a ray inside one queryable cell reads 1 cell state and 1 engine ray; across the border at most 1 engine ray; a sweep across the border 1 cast, 0 rest infos; starts in a closed cell, `ground_at` over one (with or without the gap rule) and `cell_state` 0 engine queries.
- Readings (Lead ruling needed):
  1. `CellStates` does not exist (World structure's; `src/world/` holds only another builder's `PlaceRenderView`). Built against the record's interface by name (`cells` stays `RefCounted`, ADR-0010's third amendment) and tested with `StandInCellStates`. When `CellStates` lands: retype `cells`, and give it a `cell_size` read (ADR-0008 Key Interfaces takes it in `_init` but names no read).
  2. Fault key: once per cell per place visit (EPIC lead ruling 1). The query cannot see a visit end, so `forget_faults()` is added; nothing calls it yet. World structure (or App at `area_left`) should call it; a ruling names the caller.
  3. A sweep and an overlap test the square bounding the cylinder (Decision 2's "swept box"), so a corner can meet a diagonal closed cell the circle would miss: a wall a few cm early, on a fault path only.
  4. A gap ray over a closed cell counts as a miss (its pair is no ground), not as `NOT_LOADED`: the middle line is in a queryable column, and a miss there is that column's truth.
  5. A line touching a closed cell only at a corner, or starting on a border and leaving it, does not enter it; a square touching a border without crossing it is not over it. A sweep's `NOT_LOADED` fraction leaves the square on the border, not short of it.
  6. The grid is counted from the world origin (the place's origin, ADR-0001 Decision 6, with the place at the origin).
- Deviations: none from the AC.

## Lead rulings (2026-12-13)

Every "Lead ruling needed" above is accepted as built. Owed: `CellStates` gains a `cell_size` read and `cells` is retyped when World structure builds it; World structure calls `forget_faults()` when a place visit ends (its own story names it). The square test around the cylinder is the safe side and stays.
