# Story 007: `WorldStructure` is the `PlaceRoot` node, and its `LoadPlaceTask` builds a whole place a bounded slice a frame behind Loading, puts `Place` in the tree last, waits for every class map to sync, then announces `cell_loaded` and `place_loaded`

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13 (built test-first)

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

- [x] **GIVEN** the place harness with the test place and `load_steps_per_slice` 1, **WHEN** Loading runs `[load_place_task(&"test_place")]` then Exploring, **THEN** the task is `DONE` in the same frame count on three runs, no cell answers a ray before its probe step, `Place` enters the tree only after the last part, and Exploring follows (Validation 5).
- [x] **GIVEN** a recording listener on the five signals, **THEN** `cell_loaded(place, cell_id)` is heard once per cell and then `place_loaded(place)` once, all in the `DONE` slice's frame and not before; at that point every cell is `QUERYABLE` and navigation-ready for every class, `render_view().manifest()` is non-null and `held_place_name()` is the place.
- [x] **GIVEN** a test place whose cells have navigation meshes for classes 0 and 1 only, **THEN** classes 2 and 3 do not hold `DONE` back (Validation 6); **AND GIVEN** `load_steps_per_slice` 3, the task finishes in fewer frames and no slice runs more than 3 steps (counted through `units_done()`).
- [x] **GIVEN** `load_place_task(&"nowhere")`, **THEN** its first slice is `FAILED` with `sys.loading.place_unknown`; **AND** `setup` with the three standing nodes adds them under `PlaceRoot` and makes nothing else; a grep of `src/` finds no `change_scene_to`.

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

**Status**: [x] Created and passing (2026-12-13)

- `tests/integration/world/load_place_task_test.gd`: 9 tests, 9 pass, exit 0, no `WARNING` or `ERROR` line. Criterion 1: three harness runs with `load_steps_per_slice` 1 hear `place_loaded` in the same frame; every frame, a cell not `QUERYABLE` answers no ray at its probe point, and whenever `Place` is in the tree every step is done; Exploring follows; `Place` ends under `PlaceRoot` with `Sun`, both cells and the part's picture, and `suns()` gives one. Criterion 2: the five signals heard are exactly `cell_loaded 0_0`, `cell_loaded 1_0`, `place_loaded`, all in the `DONE` frame; in the `place_loaded` handler both cells are `QUERYABLE`, every class is navigation-ready on both, every class map has moved past its regions' ids, `render_view().manifest()` is the manifest and `held_place_name()` the place; every unit done, every request taken, `live_rid_count()` 8 (scratch freed). Criterion 3: the place baked for four classes with meshes for 0 and 1 only is `DONE` in the same frame as with two classes, every class ready; with 3 steps a slice it finishes in fewer frames, no slice runs more than 3 steps (`steps_done()`) and one runs exactly 3 (`units_done()`, the first slice's files taken off); with 64 a slice every step runs in the first slice and `DONE` still waits until both maps synced. Criterion 4: `load_place_task(&"nowhere")` is `FAILED` in its first slice with `sys.loading.place_unknown`, nothing held or made; `setup` adds exactly `Figures`, `PartyView`, `Effects` and nothing else; no `.gd` under `src/` contains `change_scene_to`.
- `tests/unit/world/world_knobs_test.gd`: 4 tests, 4 pass: the shipped `world_knobs.json` loads clean through `WorldSchema` with `load_steps_per_slice` 1; 1 and 64 held; 0, 65 and 1.5 refused; the record sealed.
- Seen failing: `BROKEN res://tests/integration/world/load_place_task_test.gd: the suite does not load` (Parse Error: Could not find type "WorldStructure", "LoadPlaceTask") and `BROKEN res://tests/unit/world/world_knobs_test.gd` (Identifier "WorldSchema" not declared) before the classes existed. Then one test failed on a test bug (the files' count read before `begin()`), fixed in the test.
- Deliberate break 1: the sync wait skipped (`DONE` as soon as `Place` is in the tree). The first eight tests did NOT catch it (at one step a slice the maps sync long before the last part), so `test_a_load_whose_steps_fit_one_slice_still_waits_for_the_maps_to_sync` was added and FAILED under the break (`synced at place_loaded ... got [false, false]`), 8 passed 1 failed. Restored, 9 pass.
- Deliberate break 2: `Place` put in the tree in the first slice. First run: the engine crashed at teardown (signal 11, `free_all`), because `DONE` came before the steps and freed the scratch space with chunk bodies in it. `_finish` is now also gated on every step done. Run again under the break: `test_cell_loaded_per_cell...` FAILED (`frame 2: Place in the tree before the last step expected 14, got 1`, and every frame after). Restored, 9 pass.
- Deliberate break 3: the slice budget fixed at 64 in place of `load_steps_per_slice`; `test_three_steps_a_slice...` FAILED (`at most 3 steps ... got 14`, `fewer frames: 2 against 2`), 8 passed 1 failed. Restored, 9 pass.
- Full suite: 2480 tests, 3 FAIL until App registers the schema: `tests/integration/app/app_prefilled_services_test.gd`, `tests/unit/flow/flow_shipped_modes_test.gd`, `tests/unit/sound/sound_shipped_data_test.gd`, each on the one Boot WARNING `res://assets/data/world/world_knobs.json: (file): expected a file a schema declares, found no schema claims it; ignored`. They load `BootStages.shipped_schemas()`, which `src/app/` owns. Every other suite passes, including `render_ban_check`, `spine_check` and `schema_docs`.

### For the lead: the Boot line

In `src/app/boot_stages.gd`, `shipped_schemas()`, the return becomes (one schema added after `CollisionSchema.new()`, same slug `world`, its own file):

```gdscript
	return [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(), InputSchema.new(),
			KitLookSchema.new(), SoundSchema.new(), HitsSchema.new(), CollisionSchema.new(),
			WorldSchema.new(), RenderSchema.new(), CreaturesSchema.new(), MovementSchema.new()]
```

App then reads the record with `services.data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning` (story 013). The schema is not folded into `CollisionSchema`: that file is world queries' (`src/core/world_query/`), another builder's; two schemas may share a slug, the catalog refuses only a file claimed twice. `src/world/schema.md` is written from `WorldSchema` by `SchemaDoc.render` (the tool's function).

### Choices made

- Lead ruling needed: `tools/ci/render_check.sh` fails `DirectionalLight3D.new` outside `src/render/` (its story 026 ruling), but ADR-0008 Decision 4 has `LoadPlaceTask` make the `Sun`. `WorldStructure.setup` takes a last, optional `sun_maker: Callable` (`func() -> DirectionalLight3D`) and `make_sun()` calls it; with none, `Place` has no `Sun` (one `warn` line; the render bridge then faults on `place_loaded`). App should hand a render-side maker (none exists in `src/render/` yet: story 013 or period rendering adds one, e.g. `RenderBridge.make_sun`). The harness hands `DirectionalLight3D.new`.
- `setup` takes ADR-0008's parameters except `store` and `collect_step` (ADR-0003's, story 014), plus `sun_maker`. `register_fields`, `place_tasks()` and the `game/world.place` write are story 014's. `load_place_task(&"")` (the store's place) fails `sys.loading.place_unknown` until story 014.
- `WorldStructure` gives the tasks (which may hold it, Decision 6) reads named so as to shadow nothing of `Node3D`: `place_catalog()`, `place_files()`, `world_space()`, `class_maps()`, `cell_states()`, `ledger()`, `part_registrar()`, `tuning()`, `log_to()`, and `put_place_in_tree`, `announce_loaded`, `make_sun`. `free_held(FreeMode.SILENT | TOLD)`, `teardown()` (safe twice; frees the held place silently, then the class maps; `_exit_tree` is the net) and `_on_level_changed` (records `played`) are written here; stories 008 and 010 test them.
- The scratch space is in the ledger (`LoadedPlace.add_space` / `free_space`; `free_all` frees any left after every body); `LoadedPlace.held_manifest()` added. `CellJob` and `PartJob` gained `step_count()`.
- Progress units: one a file seen `LOADED`, one a step run (`units_total()` = files + steps); a rise of a file's fraction makes the slice `PROGRESSED` without a unit. `steps_done()` and `steps_total()` are added beside `units_done()`/`units_total()`. Every chunk of every cell is requested first, then each cell's scene and meshes, then the parts. Readiness uses the task's own poll (a path seen `LOADED`), so each open request is polled once a slice. Steps run strictly in order (cells in manifest order, then parts); a step whose file is not in ends the slice's steps.
- `Place` goes into the tree in the slice the last step runs; `DONE` needs `Place` in the tree, every step done and every class map with a region past its largest recorded id. At `DONE` every cell is marked navigation-ready for every class (a class with no mesh in a cell too).
- `abandon()` is minimal: it takes every request already in; what was built stays in the ledger. Strays, half-made cells and the scratch space at abandon are story 009's.
- The harness (`tests/harness/place_harness.gd`): `_init(scene_root, place, steps_per_slice = 1)`; Game flow rows `boot`, `exploring`, `notice`, `loading` (entered from `boot` and `exploring`); `launch(tasks, then)` starts from Boot; `request_loading`, `load_task_for`, `step(n)` (one `run_frames(1, 1/60)` then one awaited `physics_frame`), `step_until_top`, `teardown()`. Game flow's `level_changed` is connected to `_on_level_changed`. No `WorldState` or `RecordingCollectStep` until story 014.

---

## Dependencies

- Depends on: `story-001-cell-states.md`, `story-002-nav-maps.md`, `story-003-place-files.md`, `story-004-place-catalog.md`, `story-006-cell-and-part-jobs.md`; frame-loop `story-012-loading-runs-one-slice-a-frame.md`
- Unlocks: `story-008-leave-place-task-and-free-held.md`, `story-009-failures-abandon-retry-and-strays.md`, `story-011-arrival-placements.md`, `story-012-real-baked-place-through-threaded-files.md`; place-pipeline `story-017-gate-court-baked-and-walked.md` (its load criterion), `story-076-loader-records-piece-rids.md`

## Lead rulings (2026-12-14, after build)

1. The Sun is made by the render side. `WorldStructure.setup` takes the optional `sun_maker` as built. The render bridge gains `make_sun() -> DirectionalLight3D` (owed to period rendering, before world-structure 013), and App hands `render_bridge.make_sun` as the maker. Until then the harness hands `DirectionalLight3D.new`.
2. `WorldSchema` is registered in `BootStages.shipped_schemas()` after `CollisionSchema` (lead, 2026-12-14). The `world` slug is shared with the collision files; the catalog refuses only a file claimed twice.
3. The extra progress counters (`steps_done`, `steps_total`) and the scratch space in the ledger are accepted.
