# Story 014: World structure tells the store: it collects before `area_left`, tells `WorldState` of each cell at `DONE` and at the free, writes `game/world.place` through its `FieldWriter`, resolves `load_place_task(&"")` from the store, and hands its tasks to Save and load through `PlaceTasks`

> **Epic**: World structure and area loading
> **Status**: Complete (lead rulings 2026-12-14, after build; the App lines are carried by story 013)
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14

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

- [x] **GIVEN** a played place left through the harness with a `RecordingCollectStep` and a real `WorldState`, **THEN** exactly one collect comes before `area_left` in the same call, and afterwards the store has cleared the place's lost-on-unload fields (Validation 7, the store's part).
- [x] **GIVEN** a later task `FAILED` and "try again", **THEN** one collect in all, no `cell_unloaded` reached the store, and the store counts the cells once with `game/world.place` naming the place; the same after the load `DONE` and `place_at` `FAILED` on an unknown arrival, then "try again" (Validation 8).
- [x] **GIVEN** an owner that sets `place` in answer to `place_change_began` and one that does not, **THEN** the first keeps its lost-on-unload field across a crossing and across a crossing whose load fails once and is retried; the second loses it (Validation 9).
- [ ] **GIVEN** `load_place_task(&"")` (World structure's half done and tested; App's `bind_places` line is the lead's, held) after the store names `gate_court`, **THEN** it loads `gate_court`; **AND** App hands `world.place_tasks()` to `save_and_load.bind_places` at stage 10 (e), and `WorldPlaceTasks` holds only Callables.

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

**Status**: [x] Created and passing: `tests/integration/world/place_store_test.gd`, 10 tests (`bash tests/run.sh place_store_test`, exit 0). App's half is held for the lead (see Completion notes).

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

## Completion notes (2026-12-14)

Built after the blockers landed (world-state 001 to 011, boot 006b, save-and-load 001, place-pipeline 014). Where the story's text predates them, the code as built was followed:

1. `setup` takes `store: WorldState` and `collect_step: CollectStep` after `parts`, in ADR-0008's Key Interfaces order; the earlier `sun_maker: Callable = Callable()` stays last. Both are soft (ADR-0005): with no store no store call is made and `load_place_task(&"")` names no place; with no collect step a played place is left with no collect.
2. `PlaceTasks` is boot 006b's base in `src/world/place_tasks.gd` (not under `src/persistence/`). `WorldPlaceTasks` (`src/world/world_place_tasks.gd`) holds only the two Callables `leave_place_task` and `load_place_task`, made once in `setup`; `place_tasks()` returns it.
3. `register_fields(store)` registers kind `world`, field `place`, `StateClass.KEPT`, `TYPE_STRING_NAME`, and keeps the writer; a second call is one fault and keeps the first. Constants `WORLD_RECORD`, `WORLD_KIND`, `PLACE_FIELD` on `WorldStructure`.
4. `leave_held()` (slice 2): `collect()`, `area_left`, then `free_held(TOLD)`, which per cell calls `WorldState.cell_unloaded` then announces `cell_unloaded`. `SILENT` (unplayed, retry, teardown) makes no store call.
5. `announce_loaded` (`DONE`): per cell `WorldState.cell_loaded` then the announcement; then `game/world.place` through the writer (one fault if `register_fields` was not called); then `place_loaded`.
6. `LoadPlaceTask` keeps the asked name and resolves `&""` at every `begin()` through `WorldStructure.stored_place()` (new, for the tasks), so a task made before the store names a place still loads it, and "try again" re-reads it.
7. Test support: `tests/harness/place_harness.gd` now builds a real `WorldState` (`store`), a `RecordingCollectStep` sharing `journal`, calls `setup` with both and `register_fields(store)` before `add_child`, and gives `collect_calls()` (ADR-0008's harness interface). New fake `tests/support/fakes/scripted_place_at_task.gd` (`ScriptedPlaceAtTask`, Movement's `place_at` stand-in) for Validation 8's second case. The "gate_court" and "b" of the tests are the in-memory test place held in the catalog under those names.
8. Leak trap found: run alone, a suite holding the place harness and naming `WorldState` or `FieldWriter` in its own typed vars left world_state.gd, field_writer.gd, load_result.gd and log.gd in use at exit (exit 3). The suite holds them as `Object`. Worth a line in tests/README.md "Known leak traps" (not in this story's files).
9. Consequence of Guideline 10 worth the lead's eye: an unplayed place freed by a leave (or by a later load's `begin()`) keeps its cells counted in the store, since no store call is made. On a load of a save the store is replaced and on a new game cleared, so this matters only for a future crossing out of a never-played place.

Seen failing (before the code, stubs in place): 9 of 10 failed by assertion (the empty-store `place_unknown` test passed, as the old code already failed `&""`). Deliberate breaks, each restored: collect moved after `area_left` failed `test_leaving_a_played_place_collects_once_before_area_left_in_one_call_then_unloads_it_in_the_store`; a store `cell_unloaded` on every free failed the two retry tests, the retried-crossing traveller test and the unplayed test; `&""` resolved at `_init` instead of `begin()` failed `test_load_place_task_of_empty_reads_the_place_the_store_names_at_begin`.

Remaining (the lead's, `src/app/`): at stage 10 (e), once story 013 builds `Services.world`, pass `services.world_state, services.save_and_load` to `setup`, call `register_fields(services.world_state)` before `add_child`, and `services.save_and_load.bind_places(services.world.place_tasks())` after it. The held App test is `app_stage_ten_binds_places_test.gd` (to go to `tests/integration/app/`); `app_stage_ten_save_and_load_test.gd`'s `assert_false(save_and_load.places_bound(), ...)` flips to true with that line.

## Lead rulings (2026-12-14, after build)

1. World structure's side is Complete. The App stage 10 (e) lines (pass `services.world_state` and `services.save_and_load` to `setup`, `register_fields` before `add_child`, `bind_places(services.world.place_tasks())` after it, the `places_bound()` assertion flipped) and the held test `app_stage_ten_binds_places_test.gd` move to story 013, which builds `services.world`. The held test is kept at `production/epics/world-structure-and-loading/held/` as a .txt; story 013's builder copies it into `tests/integration/app/`.
2. The `tests/harness/place_harness.gd` edit is accepted: it is the one caller of `setup` and had to move with the signature.
3. The new leak trap (a harness suite holding typed `WorldState` or `FieldWriter` vars) is added to `tests/README.md`.
4. An unplayed place freed with no store call leaves its cells counted (ADR-0008 Guideline 10). Accepted: a load replaces the store and a new game clears it. A crossing out of a never-played place, if one is ever designed, carries this as its own criterion.
