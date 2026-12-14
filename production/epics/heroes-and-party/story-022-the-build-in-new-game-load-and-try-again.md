# Story 022: The building step in App's task lists: new game and the combat room's launch build the first party, a load builds from the store, "Try again" drops and rebuilds; H&P's fields are registered and its writer collected

> **Epic**: Heroes and party
> **Status**: Done
> **Layer**: Core (`src/party/`, `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (closed by the second builder)

## Context

ADR-0005 Decision 5: a new game, a load and "Try again" each end in a building step whose last announcement is `party_ready`. Rule 20 and ruling R69: in the combat room, the room's launch and Game flow's "Try again" (its rule 11b) each make the first party in the building step; on "Try again" the party goes Live, No party, Building, Live, so every hero starts Standing with full pools and no modifier but those the build adds; "restore party" is never called. ADR-0008 Decision 4's task lists name "build party" (`&"build_party"`). Game flow's "Try again" re-runs the launch tasks it was given (`game_flow.gd`, `_try_again_from_defeat`). ADR-0005 Decision 9 stage 9 ends with `register_fields(world_state)` for each saving module; stage 10 (a) hands `SaveAndLoad` the writers in order (Game flow, Movement, Conditions, Heroes and party).

**GDD**: `design/gdd/heroes-and-party.md`, rules 20, 21, 22; AC-33.
**Requirement**: `TR-party-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection (Decisions 5, 6, 9); ADR-0018 (Decision 9); ADR-0008: Scene management and area loading (Decision 4, the task lists); ADR-0004 (`LoadingTask`)
**ADR Decision Summary**: One task builds the party in each of the three paths; H&P is refilled in place; its fields registered at stage 9 and its writer collected last.
**ADR Version**: ADR-0005 2026-12-12; ADR-0018 2026-12-13; ADR-0008 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond App's.

**Control Manifest Rules (Foundation, Composition root; Save store)**:
- Required: each saving module registers in `register_fields(store)` at stage 9; writers handed to `SaveAndLoad` in the fixed order. (ADR-0005 D6, D9)
- Required: one owner per piece of state; refilled in place. (ADR-0005 D5)

---

## Acceptance Criteria

- [x] **GIVEN** the combat room with Game flow's stand-in Defeat, the party down, slot 4 at 10 of 66 mana and a test modifier on each hero, **WHEN** the player chooses "Try again" and Loading ends, **THEN** the party's states were LIVE, NO_PARTY, BUILDING, LIVE in that order; slots 1 to 4 hold health 108, 92, 63, 36 and mana 0, 0, 0, 66; no test modifier remains; `party_ready` was announced once; no `hero_raised` was announced; and `restore_party` was never called. (AC-33; R69)
- [x] **GIVEN** a new game from the title, **WHEN** its Loading ends, **THEN** the task list held `&"build_party"` after the store's `clear()` and the seed, and the party is the first party, Live, with `party_ready` the build's last announcement.
- [x] **GIVEN** a saved game, **WHEN** it is loaded from the title, **THEN** the load task list held `&"build_party"` with `from_save` true after `SaveFile.read`, and the party equals the saved one (story 020's round trip, through App); **WHEN** a load is made during play, **THEN** `drop_party` ran before the build.
- [x] **GIVEN** the booted App, **THEN** `heroes.register_fields(world_state)` ran once at stage 9 and `SaveAndLoad` holds H&P's writer last; a save then holds four `game/party/hero/<n>` records.
- [x] **GIVEN** `heroes.bind_build_parts` (when Hits and Conditions are built into App: their `build_part()`s, in that order), **THEN** it was called once at stage 9 (ADR-0018 Validation 12); until then it is called with an empty typed array and the gap is named in the completion notes.

---

## Implementation Notes

- Read `game_flow.gd`'s `start` and `_try_again_from_defeat` for how launch tasks reach it, and World structure's / save-and-load's task-list makers; add `heroes.drop_task()` and `heroes.build_task(...)` where ADR-0008 Decision 4 names "build party". Lead ruling needed if a task list owner is not yet built (the combat room launch belongs to world-structure-and-loading): default, add the lines to the existing launch list maker in `src/app/` and name any missing owner.
- `from_save` comes from which list is made (load: true; new game, launch, "Try again": false).

---

## Out of Scope

- Hits' and Conditions' `build_part()` (their epics). The save screen and slots (save-and-load epic).

---

## Files

- `src/app/boot_stages.gd` (stage 9 `register_fields`, `bind_build_parts`; stage 10 writer order), the task-list makers in `src/app/`, `src/flow/` or `src/world/` as found
- `tests/integration/app/app_party_build_paths_test.gd`, `tests/integration/flow/flow_try_again_rebuilds_party_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: "Try again" twice in a row gives the same party both times; a load that fails (`party.build.unknown_calling`) goes to Loading's failure path and never back into play (ADR-0003 D12's promise, ADR-0008's failed run).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests passing under `bash tests/run.sh`.
**Status**: [x] Created and passing: `tests/integration/flow/flow_try_again_rebuilds_party_test.gd` (3 tests, AC 1), `tests/integration/app/app_party_build_paths_test.gd` (7 tests, AC 3, 4, 5 and the failed load) and `tests/unit/party/party_build_again_test.gd` (8 tests, rulings 1 and 2). AC 2 is shown through the launch list (the Title's new-game list is a named gap, ruling 5); AC 3's `SaveFile.read` and load list are system 27's (ruling 5), so the load is shown through App's store and ruling 7's lazy build stand-in.

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-017-build-parts-and-the-building-state.md`, `story-020-the-party-built-from-a-save.md`, `story-021-app-builds-heroes-and-party.md`
- Other epics: world-structure-and-loading (the combat room's launch list), save-and-load (load task list, writer order), hits and conditions (their build parts).
- Unlocks: HUD's "redraw on `party_ready`" story; `story-023-bounded-work-and-the-half-millisecond.md`

## Lead rulings (2026-12-14, before build)

From story 021's builder notes:

1. H&P gains `teardown()` here (clears bound parts, the store and the writer) and an entry in `built` after `nav_maps`, before `movement`; update `app_boot_stage_one_test`'s expected order.
2. `PartyBuildTask.begin()` starts a DONE build again from step 1. Safe because `drop_party` always comes first in a launch list. `test_run_slice_after_done_changes_nothing` still holds.
3. The launch list gains `drop_task()` then `build_task(false)` at its front, before `load_place`; update `app_launch_places_party_test`'s id list.
4. Stage 9, after Movement: `heroes.bind_build_parts([] as Array[PartyBuildPart])` (Hits and Conditions are not built yet) and `heroes.register_fields(services.world_state)`. Stage 10: `services.heroes` last in `_save_writers` owners.
5. Missing owners (the Title's new-game list, system 35; Save and load's `SaveFile` and load task, system 27; Game flow's `leave_place_task` on "Try again", ADR-0008 Decision 4) are named as gaps in the Builder notes, not built. Test the `from_save` build through App's store with H&P's writer.
6. Save-and-load 002 (Done) already carries the `hero` kind in the snapshot, registered through the owner. When App registers `hero` here, its suite must still pass; update its header comment that says "until story 022".

## Builder notes (2026-12-14, first builder; partial, handed on)

**Built**

- `HeroesAndParty.teardown()` (ruling 1): drops incoming connections (it connects none), clears the bound parts, the store and the writer, sets a torn-down flag so the save writer then writes nothing and logs nothing; the binding stays taken; emits nothing; safe twice. Appended to `built` at stage 8 (after the nav maps, before Movement); `app_boot_stage_one_test` expects it there.
- `PartyBuildTask.begin()` starts a DONE build again from step 1 (ruling 2). Begun again on a party still Live, step 1 fails `party.build.party_exists` and changes nothing. `test_run_slice_after_done_changes_nothing` still passes.
- Launch list (ruling 3): `heroes.drop_task()`, then `heroes.build_task(false)`, then `load_place`, placing, warm-up. Ids updated in `app_launch_places_party_test` and `world_structure_boot_test` (which also finds the load task by type now rather than at index 0).
- Stage 9 (ruling 4): `_bind_heroes` after Movement: `bind_build_parts([] as Array[PartyBuildPart])`, then `register_fields(world_state)` (skipped silently with no store). It runs only in the `stage_9` call that closed the catalogue, so a second `stage_9` binds and registers nothing.
- Stage 10 (a): `_save_writers` owners are `[game_flow, movement, heroes]`, so H&P's writer comes last. Game flow and Movement have no `save_writer()` yet and are skipped. `app_stage_ten_save_and_load_test` now expects exactly H&P's writer, and `app_stage_seven_store_test`'s prefilled store now holds `hero` and `world`.
- Ruling 6: the header of `save_field_table_snapshot_test.gd` is updated. The persistence suite passes.

**Tests (new; each watched failing)**

- `tests/unit/party/party_build_again_test.gd`, 8 tests. With the old `begin()` and a no-op `teardown()`, 6 failed. The 2 that still passed were the failed-task restart (already the old behaviour) and the safe-twice case.
- `tests/integration/flow/flow_try_again_rebuilds_party_test.gd`, 3 tests (AC-33). With the old `begin()`, both App tests failed: the states were `[LIVE, NO_PARTY]` and `party_ready` came 0 times. The third test searches for the text `restore_party` in `src/app/` and `src/flow/`.
- Suites: party 464 passed, app 226, flow 218, persistence 140; all exit 0. `spine_check.sh` and `persistence_call_check.sh` pass.

**Left for the next builder**

- `tests/integration/app/app_party_build_paths_test.gd` (named in Files) is not written. It should cover:
  - AC 4: after Boot, `register_fields` ran once (the store's field table holds `hero`, and the store's `is_owned_by(&"hero", heroes._writer)`); a `collect()` through `services.save_and_load` gives four `game/party/hero/<n>` records.
  - AC 5: a later `bind_build_parts` is refused with "already bound (0 kept)".
  - AC 3 through App's store (ruling 5): collect, take the records, `clear()`, put them back through H&P's writer, drop, `build_task(true)`, and the party equals the saved one.
  - The edge case: a saved calling the data lacks makes the load fail through Pause, then `request_loading([], [drop, build(true)])`. Game flow's failure notice comes up, never Exploring, and the party stays in No party.
- The story's Test Evidence status, the AC boxes and the EPIC row.

**Gaps (ruling 5; not built)**

- The Title's new-game list, system 35. "New game" is unavailable on the title, so AC 2 can only be shown through the launch list.
- The load task list and `SaveFile.read`, system 27.
- Game flow's `leave_place_task` on "Try again" (ADR-0008 D4). For now `LoadPlaceTask.begin()` frees the held place SILENT.
- Hits' and Conditions' `build_part()`, still an empty array at stage 9 (ADR-0018 Validation 12).

**Lead ruling needed**

- A load made during play: system 27 makes that list while the party is Live, but `build_task(from_save)` refuses while a party exists. Story 005 tests that refusal (`test_build_task_while_live_is_refused_with_null_and_one_fault`). So a list of `[drop_task(), build_task(true)]` cannot be made in play. The options:
  - (a) Let `build_task` be made in any state and rely on step 1's `party_exists` check at run time. This changes story 005's test.
  - (b) System 27 makes the build task lazily, for example a wrapper task that calls `build_task(true)` at `begin()`.

## Builder notes (2026-12-14, second builder; closed)

- `tests/integration/app/app_party_build_paths_test.gd`, 7 tests, and `tests/support/fakes/lazy_party_build_task.gd` (ruling 7's lazy build as a stand-in for system 27's wrapper: it calls `build_task(true)` at `begin()`, after the drop). Each test was watched failing against a broken tree (no `register_fields` at stage 9, H&P's writer left out of stage 10, no `bind_build_parts` at stage 9, saved health not written by the build from a save, a build that ignores its step-1 failure, a drop task that drops nothing) and passing once restored. Suites: party 471, app 233, flow 218, persistence 140, all exit 0; `spine_check.sh` and `persistence_call_check.sh` pass. No source file changed in this pass.

## Lead rulings (2026-12-14, after the first build pass)

7. Loading a save during play: option (b). System 27 makes the build lazily (a wrapper task that calls `build_task(true)` when it begins, after the drop has run). `build_task` keeps refusing while a party exists, and story 005's test stands. Recorded for system 27's GDD.
8. The first pass (launch list, "Try again", `begin()` restart, `teardown()`, stages 9 and 10, 11 new tests, the changed tests) is accepted. A fresh builder writes `tests/integration/app/app_party_build_paths_test.gd` (AC 3 through App's store, AC 4, AC 5, the failed load through Pause) and closes the story.
