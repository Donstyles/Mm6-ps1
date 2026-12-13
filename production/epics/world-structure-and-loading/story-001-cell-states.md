# Story 001: `CellStates` holds each cell's query state and its navigation readiness per size class, answers `NOT_LOADED` outside every cell, and is refilled, never replaced

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 5: only World structure writes `CellStates`; `PhysicsWorldQuery` and `ServerNavQuery` read it. A cell is `QUERYABLE` from the call in which every chunk body is in the space and its probe hit, and stops in the call its bodies leave. World queries story 012 already reads ADR-0008's query half through `StandInCellStates` and asked for a `cell_size` read; this story builds the real class so that stand-in can be retired.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md: no TR-ID belongs to this module alone). Serves TR-movement-013 and TR-behaviour-014 through world queries.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 5, Key Interfaces `CellStates`); ADR-0010: Collision, bodies and navigation (Decision 2, the closed cell)
**ADR Decision Summary**: ADR-0008 Decision 5: per cell of the held place a `WorldQuery.CellState` (`NOT_LOADED`, `LOADING`, `QUERYABLE`) and one navigation-ready flag per size class; written by World structure only; `state_at(point)` is `NOT_LOADED` outside every cell; `clear_all()` keeps the object. ADR-0010 Decision 2: a cell not `QUERYABLE` is a wall to bodies and a blocking hit to rays; `cell_state` makes no engine query.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this story calls no engine server
**Engine Notes**: pure GDScript over `Rect2` and packed arrays; `WorldQuery.CellState` is the enum in `src/core/world_query/world_query.gd`.

**Control Manifest Rules (Core, Places and loading)**:
- Required: a whole place loads behind Loading. (ADR-0008 D2)
- Required: server calls on the main thread only. (ADR-0008 Guidelines)
- Forbidden: none specific to this class.

---

## Acceptance Criteria

- [ ] **GIVEN** a `CellStates` made with `cell_size` 64 and 4 classes and two cells set (`0_0` `QUERYABLE`, `1_0` `LOADING`), **THEN** `state_at` gives `QUERYABLE` inside `0_0`, `LOADING` inside `1_0`, and `NOT_LOADED` at a point outside both and with no cell set; `cell_size()` gives 64.
- [ ] **GIVEN** cell `1_0` `LOADING` and class 2 marked ready on cell `0_0` only, **THEN** `nav_ready_at` is false everywhere in `1_0`, false for any unmarked class in `0_0`, true for class 2 in `0_0`, and false outside every cell.
- [ ] **GIVEN** a filled `CellStates` held by a reader, **WHEN** `clear_all()` runs, **THEN** the reader's reference is the same object, every point reads `NOT_LOADED` and no class is ready; 1,000 calls of `state_at` and `nav_ready_at` after the first allocate nothing.

---

## Implementation Notes

- `cell_size()` is the read world queries story 012 asked for (its ruling 1); ADR-0008 takes `cell_size` in `_init` and names no read. Added here.
- A point on a shared square edge belongs to the cell whose square holds it by `Rect2.has_point` (left and top edges in); the walk in `PhysicsWorldQuery` already assumes this.
- Retyping `PhysicsWorldQuery.cells` from `RefCounted` to `CellStates` and deleting `StandInCellStates` is world queries' follow-up (its story 012 ruling), not this story's.

---

## Out of Scope

- Who writes it during a load (story 006, 007); navigation maps (story 002).

---

## Files

- `src/world/cell_states.gd`
- `tests/unit/world/cell_states_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens to these criteria (each has a fixture and a single observable result); the qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world/cell_states_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: none (the `WorldQuery.CellState` enum exists)
- Unlocks: `story-006-cell-and-part-jobs.md`, `story-007-place-root-and-load-place-task.md`; world queries `story-012-not-loaded-is-a-wall.md` (stand-in retired), `story-014-app-hands-the-physics-world-query.md`
