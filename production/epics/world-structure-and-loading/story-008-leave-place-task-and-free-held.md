# Story 008: `LeavePlaceTask` frees an unplayed place silently in one slice, and for a played place announces `place_change_began`, then in one call `area_left`, the free of every RID and `cell_unloaded` per cell, leaving the ledger empty

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 4, the played flag: World structure marks the held place played when the level in force first becomes Running with it held and its load `DONE` (heard from ADR-0004's `level_changed`; the handler only records). `LeavePlaceTask` (`&"leave_place"`): `begin()` notes the place and the destination and touches nothing; slice 1: no place held, `DONE`; held but not played, `free_held(silent)` (no announcement), `DONE`; played, announce `place_change_began(from, to)`, `PROGRESSED` (owners answer at the drain after `step_loading`). Slice 2, in one call with no query between: announce `area_left(from)`; `free_held(told)`: every cell `NOT_LOADED`, every body and region freed in Decision 6's order, parts out through `PartRegistrar.remove_part`, `Place` removed and `free()`d, `NavMaps.clear_regions()`, then `cell_unloaded` per cell; `DONE`. It never fails; `abandon()` does nothing (the place stays held; teardown frees it).

The collect before `area_left` and the store's `cell_unloaded` are ADR-0003's: story 014 adds them in front of and after this slice's free.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-hits-018 and TR-conditions-016 (their `area_left` answers, in their own epics).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 4, 6, 8, 9; Guidelines 2, 3, 9, 10, 15); ADR-0004: Frame order, modes and clocks (`level_changed`, the drain after `step_loading`); ADR-0006: Event architecture (R and D listeners, the defer graph)
**ADR Decision Summary**: ADR-0008 Decision 8: collect, then `area_left`, then the free, in one call; `area_left` answers announce nothing and do not query the world (the old place is `NOT_LOADED`). Decision 6: free server RIDs by hand, shape after body, `free()` never `queue_free()`. Decision 9: a place unloads only inside a Loading or at teardown, all its cells in one call. Guideline 10: an unplayed place is freed with no collect, no announcement and no store call.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: Accepted, all; the collect and the store calls rest on ADR-0003 (Proposed) and are left to story 014. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P1 measured that after `free_rid` a ray in the same call already misses, so no layer-0 step first. P2: a queue-freed node body still answers in the same call; use `free()`.

**Control Manifest Rules (Core, Places and loading)**:
- Required: leaving a place is collect, `area_left`, free, in one call. (ADR-0008 D8) (collect from story 014)
- Required: `area_left` answers announce nothing and do not query the world. (ADR-0008 D8)
- Forbidden: `queue_free` anything under PlaceRoot; work in tree callbacks under a Place. (ADR-0008 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** no place held, **THEN** `leave_place_task(&"b")` is `DONE` in slice 1 with no signal; **GIVEN** the test place loaded and never Running, **THEN** it is `DONE` in slice 1, no signal is heard, every cell is `NOT_LOADED`, `held_place_name()` is `&""` and `live_rid_count()` is 0 (Validation 3).
- [ ] **GIVEN** the test place loaded and the level then Running, **WHEN** `leave_place_task(&"b")` runs, **THEN** slice 1 announces `place_change_began(&"test_place", &"b")` and is `PROGRESSED`; slice 2 announces `area_left(&"test_place")` and then `cell_unloaded` once per cell and is `DONE`, all in one call.
- [ ] **GIVEN** a listener on `area_left` that casts a ray into each cell and reads `CellStates` in its handler, and the same after the slice, **THEN** in that call every cell is `NOT_LOADED` and every ray into the old place misses; `live_rid_count()` is 0, the class maps hold no region of the place, the part was removed from the registrar, and `Place` is freed (`is_instance_valid` false) (Validation 7, the parts not resting on the store).
- [ ] **GIVEN** a grep of `src/world/`, **THEN** it finds no `queue_free` and no `change_scene_to`; and no script used by a cell or part scene defines `_ready`, `_enter_tree`, `_exit_tree` or a predelete notification (Validation 15).

---

## Implementation Notes

- `level_changed` is heard with an R handler (it only records `played`); App connects it in story 013, the test connects it directly.
- `free_held(silent | told)` is one method used by this task, by `LoadPlaceTask.begin()` (a retry, story 009) and by `teardown()` (story 010).
- Lead ruling needed: world queries story 012 added `forget_faults()` for the end of a place visit and asked this epic to name its caller. Default: App connects `area_left` to it in `wire_world_query` as a new R row of the catalogue, set by the technical director; World structure does not hold the query.

---

## Out of Scope

- `CollectStep.collect()` and the store's `cell_unloaded` (story 014, Blocked); crossings in play (`cross_to`, Decision 10: not in this set, see EPIC producer decisions).

---

## Files

- `src/world/leave_place_task.gd`, `src/world/world_structure.gd` (`free_held`, the played flag, `_on_level_changed`)
- `tests/integration/world/leave_place_task_test.gd`
- `tests/unit/world/world_bans_test.gd` (the greps of criterion 4, or the project's existing ban check if it takes rules)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 3 tests inside the emitting call through a listener, which is the only way to show "no query between". The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/leave_place_task_test.gd` and the ban test, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-005-loaded-place-ledger-and-views.md`, `story-007-place-root-and-load-place-task.md`
- Unlocks: `story-009-failures-abandon-retry-and-strays.md`, `story-010-teardown-frees-everything.md`, `story-013-app-builds-world-structure-and-loads-gate-court.md`; hits `story-033-nothing-saved-leaving-spends-shots.md` (its `area_left`)
