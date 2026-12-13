# Story 007: `WorldStructure` is the `PlaceRoot` node, and its `LoadPlaceTask` builds a whole place a bounded slice a frame behind Loading, puts `Place` in the tree last, waits for every class map to sync, then announces `cell_loaded` and `place_loaded`

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 1: `WorldStructure` is a `Node3D`, the `PlaceRoot`, under `WorldViewport`; it holds one `Place` (with `Sun`, `Cells`, `Parts`) at a time and swaps it, never through `change_scene_to_*`. `setup` stores references only, before `add_child`, and adds the three standing nodes (figures, party view, effects) under `PlaceRoot`. Decision 4, `LoadPlaceTask` (`&"load_place"`): `begin()` frees a place this run built (silently, story 008's `free_held`), resolves the name, finds its manifest (none: the first slice fails with `sys.loading.place_unknown`), makes `Place` and `Sun` (not in the tree), one `CellJob` a cell and one `PartJob` a part, the scratch space, requests every file chunks first, and sets every cell `LOADING`. Each slice polls each open request once, runs at most `load_steps_per_slice` steps whose files are in, then adds `Place` under `PlaceRoot` after the last part; when every class map has synced (a class with no region in the place counts as synced at once) it frees the scratch space, marks every cell navigation-ready, announces `cell_loaded` per cell and `place_loaded(place)`, and is `DONE`. `WorldTuning.load_steps_per_slice` (1 to 64, starts at 1) is data.

The place harness (Decision 12) is written here, since this is the first story that loads a place: a `SubViewport` with its own `World3D`, a set-up `WorldStructure`, `PlaceCatalog.add_manifest` of the test place, `MemoryPlaceFiles`, `NavMaps`, `CellStates`, a real `MoverRegistry` (its `registrar()`), `PhysicsWorldQuery`, the real `GameFlow` with a `FrameLoop` not driven by the engine; `step(n)` runs one frame then awaits one physics tick.

The store side of `DONE` (`WorldState.cell_loaded`, `game/world.place`) waits on ADR-0003: story 014.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-flow-012 and TR-flow-013 (Loading as the base mode, tasks a slice a frame).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 1, 2, 4, 5, 12; Guidelines 1, 7, 13; Key Interfaces `WorldStructure`, `LoadPlaceTask`, `WorldTuning`, `PlaceHarness`); ADR-0004: Frame order, modes and clocks (the `LoadingTask` contract, F0); ADR-0005: State and dependency injection (`setup` before `add_child`); ADR-0006: Event architecture (typed past-tense signals, emitted in F0)
**ADR Decision Summary**: ADR-0008: a whole place loads behind Loading; one `Place` swapped under `PlaceRoot`; the step order of Decision 4; the place goes into the tree last so nothing is drawn until every cell is in; `DONE` only when every class map's `map_get_iteration_id` has moved past its largest recorded id. ADR-0004: a slice never waits and reads no machine time; `begin()` leaves the task safe to run from its start. ADR-0006: `place_loaded` is heard by the parts' owner (D) and the render bridge (R).
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0004 2026-12-12; ADR-0005 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: Accepted, all. ADR-0008 and ADR-0005 list ADR-0003 (Proposed) as a dependency; only their store parts rest on it, and those are story 014 (control manifest, Blocked Until Accepted). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: tests run under `--fixed-fps 60`; hand-stepped frames never sync navigation (P5), so the harness awaits `get_tree().physics_frame` once a stepped frame. `PhysicsServer3D.space_create` and `free_rid` for the scratch space.

**Control Manifest Rules (Core, Places and loading)**:
- Required: `PlaceRoot` holds one `Place` and swaps it; a whole place loads behind Loading. (ADR-0008 D1, D2)
- Required: place tests use `tests/harness/place_harness.gd` and `MemoryPlaceFiles`, one physics tick per stepped frame. (ADR-0008 D12)
- Required: every loading list runs `RenderBridge.warm_up_task()` after the creature task and `figures_task`. (ADR-0008 D4) (App's lists, story 013)
- Forbidden: `change_scene_to_file`, `change_scene_to_packed`. (ADR-0008 D1)
- Guardrail: longest F0 slice 8 ms or less; `load_steps_per_slice` starts at 1. (ADR-0013 D6)

---

## Acceptance Criteria

- [ ] **GIVEN** the place harness with the test place and `load_steps_per_slice` 1, **WHEN** Loading runs `[load_place_task(&"test_place")]` then Exploring, **THEN** the task is `DONE` in the same frame count on three runs, no cell answers a ray before its probe step, `Place` enters the tree only after the last part, and Exploring follows (Validation 5).
- [ ] **GIVEN** a recording listener on the five signals, **THEN** `cell_loaded(place, cell_id)` is heard once per cell and then `place_loaded(place)` once, all in the `DONE` slice's frame and not before; at that point every cell is `QUERYABLE` and navigation-ready for every class, `render_view().manifest()` is non-null and `held_place_name()` is the place.
- [ ] **GIVEN** a test place whose cells have navigation meshes for classes 0 and 1 only, **THEN** classes 2 and 3 do not hold `DONE` back (Validation 6); **AND GIVEN** `load_steps_per_slice` 3, the task finishes in fewer frames and no slice runs more than 3 steps (counted through `units_done()`).
- [ ] **GIVEN** `load_place_task(&"nowhere")`, **THEN** its first slice is `FAILED` with `sys.loading.place_unknown`; **AND** `setup` with the three standing nodes adds them under `PlaceRoot` and makes nothing else; a grep of `src/` finds no `change_scene_to`.

---

## Implementation Notes

- `setup` takes ADR-0008's parameters except `store` and `collect_step`, which are ADR-0003's (Blocked); story 014 adds them. Record this as the deviation from the Key Interfaces in the story's notes when built.
- `assets/data/world/world_knobs.json` with its `WorldTuning` schema registered at Boot (ADR-0007's form); `load_steps_per_slice` whole, 1 to 64, 1 to start, raised only from a benchmark file.
- `units_done()` and `units_total()` are on the concrete task for logs and the harness.
- The tasks may hold `WorldStructure` in a `var` (Decision 6); the adapter `WorldPlaceTasks` over ADR-0005's `PlaceTasks` base is story 014 (boot story 006 lists `PlaceTasks` as blocked on ADR-0003). Until then the tasks are made by `WorldStructure.leave_place_task(to)` and `load_place_task(name)` directly.

---

## Out of Scope

- Leaving and the played flag (story 008); failures, abandon and retry (story 009); App's Boot (story 013); the store (story 014). Far forms and piece RIDs at load: place-pipeline story 076.

---

## Files

- `src/world/world_structure.gd`, `src/world/load_place_task.gd`, `src/world/world_tuning.gd`, `src/world/world_schema.gd` (or the existing schema home)
- `assets/data/world/world_knobs.json`
- `tests/harness/place_harness.gd`
- `tests/integration/world/load_place_task_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 1's "same frame count on three runs" is deterministic only with `MemoryPlaceFiles` and one awaited physics tick a frame. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/load_place_task_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-cell-states.md`, `story-002-nav-maps.md`, `story-003-place-files.md`, `story-004-place-catalog.md`, `story-006-cell-and-part-jobs.md`; frame-loop `story-012-loading-runs-one-slice-a-frame.md`
- Unlocks: `story-008-leave-place-task-and-free-held.md`, `story-009-failures-abandon-retry-and-strays.md`, `story-011-arrival-placements.md`, `story-012-real-baked-place-through-threaded-files.md`; place-pipeline `story-017-gate-court-baked-and-walked.md` (its load criterion), `story-076-loader-records-piece-rids.md`
