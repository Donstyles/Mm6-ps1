# Story 008: `LeavePlaceTask` frees an unplayed place silently in one slice, and for a played place announces `place_change_began`, then in one call `area_left`, the free of every RID and `cell_unloaded` per cell, leaving the ledger empty

> **Epic**: World structure and area loading
> **Status**: Complete (2026-12-14)
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built)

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

- [x] **GIVEN** no place held, **THEN** `leave_place_task(&"b")` is `DONE` in slice 1 with no signal; **GIVEN** the test place loaded and never Running, **THEN** it is `DONE` in slice 1, no signal is heard, every cell is `NOT_LOADED`, `held_place_name()` is `&""` and `live_rid_count()` is 0 (Validation 3).
- [x] **GIVEN** the test place loaded and the level then Running, **WHEN** `leave_place_task(&"b")` runs, **THEN** slice 1 announces `place_change_began(&"test_place", &"b")` and is `PROGRESSED`; slice 2 announces `area_left(&"test_place")` and then `cell_unloaded` once per cell and is `DONE`, all in one call.
- [x] **GIVEN** a listener on `area_left` that casts a ray into each cell and reads `CellStates` in its handler, and the same after the slice, **THEN** in that call every cell is `NOT_LOADED` and every ray into the old place misses; `live_rid_count()` is 0, the class maps hold no region of the place, the part was removed from the registrar, and `Place` is freed (`is_instance_valid` false) (Validation 7, the parts not resting on the store).
- [x] **GIVEN** a grep of `src/world/`, **THEN** it finds no `queue_free` and no `change_scene_to`; and no script used by a cell or part scene defines `_ready`, `_enter_tree`, `_exit_tree` or a predelete notification (Validation 15).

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

**Status**: [x] Created and passing (2026-12-14)

- `tests/integration/world/leave_place_task_test.gd`: 5 tests, 5 pass, exit 0, no `WARNING` or `ERROR` line. Criterion 1: with no place held the task (`task_id` `&"leave_place"`) is `DONE` in slice 1 with no signal; the test place loaded a slice a frame with Game flow never started (never Running, `played` false) is `DONE` in slice 1, no signal, every cell `NOT_LOADED` and missed by its probe ray, `held_place_name()` `&""`, `live_rid_count()` 0. Criterion 2: loaded through Game flow into Exploring (`played` true from `level_changed`), slice 1 is `PROGRESSED` and its call hears only `place_change_began test_place b`; slice 2 is `DONE` and its one call hears `area_left test_place`, `cell_unloaded 0_0`, `cell_unloaded 1_0`, in that order. Criterion 3: through Game flow (`request_loading([leave], [], &"exploring")`), a D listener on `area_left` (its handler only defers, ADR-0006) reads in its answer at the drain after `step_loading`: every cell `NOT_LOADED`, every ray misses; after the slice the same, `live_rid_count()` 0, no class map region of either cell, `MoverRegistry.body_of_part` gives `RID()`, `Place` not `is_instance_valid`. Also: `abandon()` between slices leaves the place held and its RIDs unfreed.
- `tests/unit/world/world_bans_test.gd`: 2 tests, 2 pass. No `.gd` under `src/world/` holds the queued-free call or `change_scene_to`; no script on a node of the test place's two cell scenes and one part scene, or of any `.scn`/`.tscn` under `res://assets/baked/` (none yet), defines `_ready`, `_enter_tree`, `_exit_tree` or `_notification`.
- Seen failing: `bash tests/run.sh leave_place_task` exit 3, `SCRIPT ERROR: Invalid call. Nonexistent function 'leave_place_task' in base 'Node3D (WorldStructure)'` (every test). The ban test passed before the build (the ban already held); it was seen failing under break 4.
- Deliberate break 1: the played check skipped in slice 1. `test_an_unplayed_place_is_freed_silently_in_slice_one` FAILED (`DONE in slice 1 expected 2, got 1`; `place_change_began` heard; cells still `QUERYABLE`). Restored, 5 pass.
- Deliberate break 2: slice 2 frees with `SILENT`. `test_a_played_place_announces_change_began_then_area_left_and_cell_unloaded_in_one_call` FAILED (slice 2 heard only `area_left`). Restored.
- Deliberate break 3: `free_held` skips `NavMaps.clear_regions()`. `test_area_left_answers_find_every_cell_not_loaded_and_every_ray_missing` FAILED (`no region of 0_0 for class 0 expected RID(), got RID(...)`). Restored.
- Deliberate break 4: a comment naming the queued-free call appended to `leave_place_task.gd`. `test_src_world_has_no_queued_free_or_scene_change_found` FAILED. Restored, 2 pass.
- `bash tests/run.sh /world/`: 11 suites, 79 tests, 79 pass, exit 0. `spine_check.sh` and `render_check.sh`: exit 0.
- Found while building (test harness, not this module's code): a suite in one process with `cell_states_world_query_test` leaked 27 GDScript objects at exit (exit 3) when it held (a) a helper coroutine returning another coroutine's await (`return await harness.step_until_top(...)`), reproduced with the committed `world_structure.gd` and no story-008 file, or (b) an inner class extending the `@abstract` `LoadingTask`. Each suite alone was clean. The suite avoids both (commented at its top). The broader `bash tests/run.sh world` filter (39 suites, other modules' included) shows a 58-object leak with or without this story's two suites: not this story's.

---

## Build notes (2026-12-14)

- `src/world/leave_place_task.gd` (`LeavePlaceTask`): `begin()` notes `held_place_name()` and the destination; slice 1 and 2 as the Context; `abandon()` does nothing; `failure_text_key()` `&""`.
- `WorldStructure` gained `leave_place_task(to_place)`, `held_played()`, `announce_change_began(from, to)` and `leave_held()` (slice 2's one call: `area_left`, then `free_held(TOLD)`; story 014 puts the collect at its front). `free_held` and `_on_level_changed` unchanged from 007.
- Reading of criterion 3: Decision 8 orders `area_left` before the free, so an R handler runs while the place is still `QUERYABLE`; ADR-0008 says R records only and D answers at the drain after `step_loading`, when the old place is `NOT_LOADED`. The test's ray-casting listener is therefore a D listener (deferred through the harness's `Deferrer`), and the same reads are repeated after the slice.
- The slice-2 "no query between" is shown by the slice's one call hearing `area_left` and both `cell_unloaded` with nothing between (criterion 2 drives the slices by direct calls).
- Lead ruling needed: who calls `WorldQuery.forget_faults()` at the end of a visit (unchanged from the Implementation Notes). Default kept: App connects `area_left` to it in `wire_world_query` as a new R row; World structure does not hold the query. Nothing built for it here.
- Lead ruling needed: test-harness leak (see Test Evidence): a helper coroutine returning another's await, or an inner class extending `@abstract LoadingTask`, in a suite run with `cell_states_world_query_test` leaks 27 scripts at exit in 4.7.2. Whether to record this in `tests/` guidance or `docs/engine-reference/godot/` is the lead's (both outside this story's files).

---

## Dependencies

- Depends on: `story-005-loaded-place-ledger-and-views.md`, `story-007-place-root-and-load-place-task.md`
- Unlocks: `story-009-failures-abandon-retry-and-strays.md`, `story-010-teardown-frees-everything.md`, `story-013-app-builds-world-structure-and-loads-gate-court.md`; hits `story-033-nothing-saved-leaving-spends-shots.md` (its `area_left`)

## Lead rulings (2026-12-14, after build)

1. `WorldQuery.forget_faults()` at the end of a visit: App connects `area_left` to it in `wire_world_query` as a new R row (owed with the app wiring, before story 013). World structure does not hold the query.
2. The leak traps are recorded in `tests/README.md` under "Known leak traps".
3. Criterion 3's ray-casting listener is a deferred (D) listener, as ADR-0008 Decision 8 reads. Accepted.
