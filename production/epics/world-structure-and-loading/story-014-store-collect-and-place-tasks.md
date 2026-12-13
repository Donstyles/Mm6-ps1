# Story 014: World structure tells the store: it collects before `area_left`, tells `WorldState` of each cell at `DONE` and at the free, writes `game/world.place` through its `FieldWriter`, resolves `load_place_task(&"")` from the store, and hands its tasks to Save and load through `PlaceTasks`

> **Epic**: World structure and area loading
> **Status**: Blocked (world-state stories, boot bases CollectStep and PlaceTasks, save-and-load collect slice; see Lead rulings)
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

Unblocked 2026-12-14: ADR-0003 was accepted under the owner's standing approval (control manifest 2026-12-14.2).

## Context

Everything of ADR-0008 that rests on the store, kept out of stories 007 to 013: `setup` gains `store: WorldState` and `collect_step: CollectStep`; `register_fields(store)` registers kind `world` (field `place: StringName`, kept) and keeps the `FieldWriter`; `LeavePlaceTask` slice 2 calls `CollectStep.collect()` first, before `area_left`, and `free_held(told)` then calls `WorldState.cell_unloaded` per cell (the last unloads the place, ADR-0003 Decision 3); `LoadPlaceTask` `DONE` calls `WorldState.cell_loaded` per cell and writes `game/world.place` through `set_field` before `place_loaded`; `load_place_task(&"")` reads the place from `game/world.place` at `begin()`; `WorldPlaceTasks` over ADR-0005's `PlaceTasks` base, handed to `save_and_load.bind_places` at stage 10 (e). Owners of travellers move their records' `place` with `set_place` in answer to `place_change_began` (their stories, not this one).

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-flow-012 (the load-a-save and new-game rows of Decision 4).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0003: What a save can identify; ADR-0008: Scene management and area loading (Decisions 4, 6, 8, 9; Guidelines 9, 10, 11; Validation 7 to 9); ADR-0005: State and dependency injection (`CollectStep`, `PlaceTasks`, `bind_places`)
**ADR Decision Summary**: ADR-0008: the store hears of a cell only at `DONE`, so a failed or retried load never makes it unload a place; an unplayed place is freed with no collect and no store call; collect, `area_left`, free in one call; `game/world.place` is World structure's, every other record's `place` its owner's. ADR-0003: not summarised here until Accepted.
**ADR Version**: ADR-0003 2026-12-14 (Accepted); ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0005 2026-12-12
**ADR status check**: Accepted, all (ADR-0003 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond stories 007 and 008.

**Control Manifest Rules (Core, Places and loading)**:
- Required: leaving a place is collect, `area_left`, free, in one call. (ADR-0008 D8)
- Required: store calls, `set_place` and moving a record's place go through the `FieldWriter` that `register` returned. (ADR-0008 D4, D9; ADR-0003 Key Interfaces)

---

## Acceptance Criteria

- [ ] **GIVEN** a played place left through the harness with a `RecordingCollectStep` and a real `WorldState`, **THEN** exactly one collect comes before `area_left` in the same call, and afterwards the store has cleared the place's lost-on-unload fields (Validation 7, the store's part).
- [ ] **GIVEN** a later task `FAILED` and "try again", **THEN** one collect in all, no `cell_unloaded` reached the store, and the store counts the cells once with `game/world.place` naming the place; the same after the load `DONE` and `place_at` `FAILED` on an unknown arrival, then "try again" (Validation 8).
- [ ] **GIVEN** an owner that sets `place` in answer to `place_change_began` and one that does not, **THEN** the first keeps its lost-on-unload field across a crossing and across a crossing whose load fails once and is retried; the second loses it (Validation 9).
- [ ] **GIVEN** `load_place_task(&"")` after the store names `gate_court`, **THEN** it loads `gate_court`; **AND** App hands `world.place_tasks()` to `save_and_load.bind_places` at stage 10 (e), and `WorldPlaceTasks` holds only Callables.

---

## Implementation Notes

- Revisit these criteria against ADR-0003's accepted text before `/story-readiness`; `/create-stories` never rewrites a story, so a change of ADR-0003 is an edit here by the producer.

---

## Out of Scope

- Save and load's own epic (`production/epics/save-and-load/`); travellers' `set_place` (their owners' stories); crossings in play.

---

## Files

- `src/world/world_structure.gd`, `src/world/leave_place_task.gd`, `src/world/load_place_task.gd`, `src/world/world_place_tasks.gd`
- `tests/integration/world/place_store_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: ADR-0003, the record the criteria rest on, is Proposed. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/place_store_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0003 Accepted (2026-12-14); `story-008-leave-place-task-and-free-held.md`, `story-009-failures-abandon-retry-and-strays.md`, `story-013-app-builds-world-structure-and-loads-gate-court.md`
- Depends on (world-state epic, `production/epics/world-state/`): `story-001-state-class-and-field-registration.md`, `story-002-persistence-barred-call-check.md`, `story-003-set-field-checks-every-value.md`, `story-004-ids-records-and-reads.md`, `story-005-a-writer-writes-only-its-own-kinds.md`, `story-008-cells-and-unload-place.md`, `story-011-app-builds-the-store-at-stage-7.md`
- Depends on (boot epic, `production/epics/boot-and-composition-root/`): `story-006b-store-and-place-bases-and-fakes.md`
- Depends on (save-and-load epic, `production/epics/save-and-load/`): `story-001-collect-step-and-bind-places.md`
- Unlocks: Save and load's `bind_places`; the new-game and load-a-save rows of Decision 4

## Lead rulings (2026-12-14, after a builder found the store missing)

1. The store does not exist yet. This story is Blocked until: the world-state epic's stories (`WorldState`, `FieldWriter`, `StateClass`, module `src/persistence/world_state/`) are written and built; boot story 006b adds the `@abstract` bases `CollectStep` and `PlaceTasks` with the fakes `RecordingCollectStep` and `RecordingPlaceTasks` (ADR-0005); and a save-and-load slice (`CollectStep`'s side and `bind_places`) is written ahead of system 27's GDD.
2. No stand-in store is built in `src/world/`: tests use the real `WorldState`.
