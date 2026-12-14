# Story 014: App builds `PhysicsWorldQuery` at Boot stage 9, every owner is handed the real one, and the `NoWorldQuery` stand-in is deleted

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`, `src/app/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Today stage 10 hands Sound a `NoWorldQuery` (every ray clear) because `services.world_query` is null, and records `world_query` in `stand_ins_handed` (`src/app/boot_stages.gd`, boot story 014). ADR-0005 Decision 9's stage 9 builds `world_query` after `mover_registry`, its setup taking the ledger's `ground_view()`. This story makes that line real and removes the stand-in, as its own doc comment says.

**GDD**: `docs/architecture/architecture.md` (§ 6.6, § 13.3). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-sound-008`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection; ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0005 Decision 9: stage 9 builds `world_query` (setup takes `loaded_place.ground_view()`); `Services.world_query: WorldQuery` is pre-fillable (a test's fake is kept). ADR-0010 Key Interfaces: `PhysicsWorldQuery.setup(world: World3D, registry, cells, kinds, knobs, logger)`, taking the world viewport's `World3D` (architecture § 13.3). ADR-0008: `CellStates` and the `LoadedPlace` ledger are made at stage 7.
**ADR Version**: ADR-0005 2026-12-12; ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, all. Ready (the open question on the `World3D` below is answered by ADR-0010's amendment of 2026-12-13).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The `World3D` must be the one the place's chunk bodies are entered into (ADR-0008 Decision 4 enters them into the world space).

**Control Manifest Rules (Foundation, Composition root)**:
- Required: a stage builds a field only if it is still null, so a pre-filled fake is kept. (ADR-0005 D9)
- Required: a stand-in is never put in a `Services` field and is deleted by the story that builds its owner. (boot ruling 2026-12-13, `boot_stages.gd`)

---

## Acceptance Criteria

- [ ] **GIVEN** Boot run through stage 10 with no pre-filled `world_query`, **WHEN** stage 10 builds Sound, **THEN** `services.world_query` is a `PhysicsWorldQuery`, Sound holds that same object, `stand_ins_handed` no longer lists `world_query`, and `src/app/stand_ins/no_world_query.gd` no longer exists; **GIVEN** a test that pre-fills `world_query` with a `FakeWorldQuery`, **THEN** stage 9 keeps the fake.

---

## Implementation Notes

- Stage 9: `world_query` after `mover_registry`, with `services`' cell states and `loaded_place.ground_view()` from stage 7, `CollisionKnobs` and the logger. Remove `&"world_query"` from the absent-owners table and the stand-in branch in stage 10 (c).
- **Open question, logged in `EPIC.md`: answered 2026-12-13** by ADR-0010's amendment of that day ("the `World3D` that `PhysicsWorldQuery` is handed"), ruled by the technical director on ADR-0002's acceptance (Accepted 2026-12-13). App reads `WorldViewport.find_world_3d()` once at Boot stage 9, after `WorldDisplay` and `WorldViewport` are in the tree and before `world_query` is built, and hands that same `World3D` to `PhysicsWorldQuery.setup`; its `space` is the one handed to `WorldStructure.setup` at stage 10 (e). The earlier stand-in (the `World3D` the loader enters chunk bodies into) is the same object. The place harness keeps its own `SubViewport` and takes that viewport's world by the same rule.
- If stage 7 (cell states, ledger) does not exist yet, this story waits for it.

---

## Out of Scope

- Story 032: `nav_query` and `path_queue`.

---

## Files

- `src/app/boot_stages.gd`, `src/app/services.gd`, `src/app/stand_ins/no_world_query.gd` (deleted, with its `.uid`)
- `tests/integration/app/app_stage_9_world_query_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_stage_9_world_query_test.gd`, must exist and pass under `bash tests/run.sh`, with every existing app and sound test still passing.

**Status**: [x] Created, `app_stage_9_world_query_test.gd` 6 of 6 passing

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md`, `production/epics/world-queries-and-navigation/story-012-not-loaded-is-a-wall.md`
- Other epics: Boot stage 7's cell states and `LoadedPlace` ledger (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet).
- Unlocks: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md` (with the place harness)

---

## Builder notes (2026-12-14, engine-programmer, under the owner's standing leave)

**Built.**
- `src/app/boot_stages.gd`: `_build_world_query` in stage 9 after `_build_mover_registry` and before `InstanceSlots` and Movement: `PhysicsWorldQuery.setup(world_display.world_viewport().find_world_3d(), mover_registry, cells, loaded_place.ground_view(), world_collision_knobs, logger)`, only when `services.world_query` is null. `&"world_query"` is gone from `NOT_YET_BUILT` (3 entries now), and so are `_world_stand_in` and `_world_query()`. Movement and Sound are handed `services.world_query`.
- `src/app/services.gd`: the `world_query` doc comment now describes the real query.
- Deleted: `src/app/stand_ins/no_world_query.gd` and its `.uid`, and with them `tests/unit/world_query/world_query_stand_in_test.gd` and its `.uid`. That test only tested the stand-in, and it cannot load once the class is gone.
- Tests: new `tests/integration/app/app_stage_9_world_query_test.gd` (6 tests). It checks that the query is real and that Sound and Movement hold the same object, that no stand-in is handed and the file and class are gone, that the `World3D` is `WorldViewport`'s and its `space` is the one World structure was handed, the setup pieces (registry, cells, ground view, collision knobs, logger), that a prefilled `FakeWorldQuery` is kept and handed to both, and that stage 9 with no parent builds no query and logs no fault.
- Changed to match: `app_stage_ten_test.gd` (the prefill test uses `FakeWorldQuery`, `NOT_YET_BUILT.size()` is 3, and `world_query` is a `PhysicsWorldQuery`); `app_builds_world_display_and_render_bridge_test.gd` (size 3, `stand_ins_handed` empty); `app_closing_probe.gd` (see decision 3); `world_structure_boot_test.gd` (the interim filter in decision 4).
- `tests/README.md`: a new known-leak-trap entry (decision 5).

**Decisions.**
1. **No world display means no query, and no Movement.** `stage_9(services)` with no parent has no `World3D` to read, so it builds no query and logs nothing, the same as the display. Movement now also needs `services.world_query`. Without one, it is not built and nothing is logged. No current test builds Movement without a parent.
2. **A missing ledger or cell states are handed to `setup` as null**, which the class documents as "every cell queryable, no kinds". This only happens in tests that skip stage 7. Boot always runs stage 7 before stage 9.
3. **`app_closing_probe.gd` sets its `ManualClockSource` to the Title row's clocks** (level `STOPPED`, world not running). Before this change, the probe's manual clocks left the level at `RUNNING` on Title, which the game never does, so Movement walked. With the real query, that walk touched closed cells (`NOT_LOADED touched: cell (-1, -1)`) and `PROBE faults=1` failed `app_closing_test`. In the game, Title is `stopped` and Movement holds.
4. **Interim in `world_structure_boot_test.gd`.** Three tests reach Exploring with the party still at the world origin, because nothing places it until story 013c. The real query then logs `NOT_LOADED touched: cell (-1, -1)` and `cell (0, -1)` (gate_court's cells lie at positive x and z). `_fault_lines` drops lines that begin `NOT_LOADED touched:` until 013c, and 013c removes the filter.
5. **Leak trap.** Run alone, the new suite left 32 scripts in use at exit (`world_tuning.gd`, `world_state.gd`, `field_writer.gd`, `load_result.gd`, `log.gd` among them). I bisected it test by test and then line by line under `--verbose`. The cause is one read of `(services.world as Object).get(&"_space")`. Reading `services.get(&"world").get(&"_space")` instead is clean. This is a test-side trap, recorded in `tests/README.md`.

**Seen failing.** Before the build: 2 failures (no `PhysicsWorldQuery`, `world_query` still in `stand_ins_handed`) plus script errors on the null query. Deliberate breaks, each restored: (a) Sound handed `null` in place of `services.world_query` failed `test_boot_builds_a_physics_world_query_and_movement_and_sound_hold_that_same_one` and `test_a_prefilled_fake_world_query_is_kept_and_handed_to_movement_and_sound`; (b) `_build_world_query` not called failed `test_boot_builds...` (plus script errors on the null query).

**Runs.** `bash tests/run.sh app`: 211 passed, 30 suites. `sound`: 153 passed. `world_query`: 347 passed. `world`: 630 passed. `render`: 322 passed. `movement`: 251 passed. `spine_check.sh`, `render_check.sh` and `persistence_call_check.sh` exit 0.

Lead ruling needed:
1. Accept decision 1 (Movement is not built with no world query).
2. Accept decision 3 (the closing probe's clocks set to Title's).

## Lead rulings (2026-12-14, after build)

1. Decision 1 accepted: with no world display there is no `World3D`, no query and no Movement, and no fault.
2. Decision 3 accepted: the closing probe runs Title's clocks (level stopped, world not running), as the game does.
3. The leak trap found here is recorded in `tests/README.md`.

Status: Complete.
