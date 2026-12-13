# Story 014: App builds `PhysicsWorldQuery` at Boot stage 9, every owner is handed the real one, and the `NoWorldQuery` stand-in is deleted

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`, `src/app/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-007-app-builds-the-mover-registry-at-stage-9.md`, `production/epics/world-queries-and-navigation/story-012-not-loaded-is-a-wall.md`
- Other epics: Boot stage 7's cell states and `LoadedPlace` ledger (`production/epics/world-structure-and-loading/EPIC.md`, no stories yet).
- Unlocks: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md` (with the place harness)
