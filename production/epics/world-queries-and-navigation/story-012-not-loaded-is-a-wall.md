# Story 012: A cell that is not queryable is a wall to every body and a blocking hit to every ray, and touching it logs a fault

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** two 64 m cells side by side, the first `QUERYABLE` and the second `LOADING`, with floor in both, **WHEN** a ray and a sweep cross the border with nothing nearer, **THEN** each answers kind `NOT_LOADED` at the border; `ground_at` over the second cell answers not found and never a fall (`NOT_LOADED` is a wall); `cell_state` answers each cell's state with no engine query; and the logger holds one fault for the first touch of that cell, not one per call.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-011-physics-ground-and-the-gap-rule.md`
- Other epics: `CellStates` (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet). Cannot be built until it exists.
- Unlocks: `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md`
