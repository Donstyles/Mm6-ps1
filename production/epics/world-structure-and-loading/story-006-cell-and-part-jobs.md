# Story 006: A `CellJob` builds one cell in order (each chunk's body in a scratch space, every body moved to the world and proved by the probe, the scene instanced, one region per size class), and a `PartJob` builds one part

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13 (built test-first)

## Context

Decision 4, `LoadPlaceTask` step 2, per cell in this order: (a) per chunk: take the shape, check `is ConcavePolygonShape3D` (else `sys.loading.wrong_type`), make the body, shape first, in the scratch space (the Jolt build); (b) every chunk body to the world space in `PlaceCell.chunks` order on layer 1 (`body_only`: layer 3; parts: layer 2), check each with `body_get_space` (else `sys.loading.cell_probe_failed`), then the probe ray with every part's body excluded: it must hit one of this cell's bodies within 0.01 m of the expected point (else the same key); the cell is `QUERYABLE`; (c) take the scene, check `is PackedScene`, `instantiate()`, add under `Place/Cells`; (d) per class with a mesh in this cell: take it, check `is NavigationMesh`, make the region (async off, transform, mesh, the class map), `NavMaps.set_region`, record the map's id. A cell with no collision is `QUERYABLE` once its scene is in. Then per part: body built in the scratch space, moved to the world at its rest transform, `PartRegistrar.add_part` with `PlacePart.id`, picture under `Place/Parts`. Each step enters what it makes in the ledger in the same call.

This story also writes the in-memory test place every later test loads (Decision 12): two cells with two chunk shapes each, one navigation mesh per class, one part, two rooms (one with a sound id), no file written.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 3, 4 step 2, 5, 6; Key Interfaces `CellJob`, `PartJob`); ADR-0010: Collision, bodies and navigation (Decision 1, layers 1, 2, 3); ADR-0001: How places are made (chunks, probes, nav paths, parts)
**ADR Decision Summary**: ADR-0008 Decision 3: one server static body per chunk, each at most `collision_chunk_max` triangles. Decision 4: the step order above, the spike's best (chunk builds carry the Jolt cost; other steps 0.1 ms or less). Decision 5: a cell is `QUERYABLE` from the call in which every chunk body is in the space and its probe hit. ADR-0010 Decision 1: the engine holds only static bodies; chunks layer 1, parts layer 2, body-only chunks layer 3.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0010 2026-12-13; ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Jolt builds a trimesh on the main thread when a body first enters a space (spike: 7.7 ms for 10,082 triangles); a worker-thread build failed 13 in 100, so every server call is on the main thread. `PhysicsServer3D.space_create` for the scratch space (never active), `body_set_space`, `body_get_space`; `PhysicsDirectSpaceState3D.intersect_ray` with `exclude` for the probe; `NavigationServer3D.region_create`, `region_set_use_async_iterations(false)`, `region_set_navigation_mesh`, `region_set_map`, `map_get_iteration_id`. Check each in the 4.7.2 class reference.

**Control Manifest Rules (Core, Places and loading)**:
- Required: world bodies are server bodies made with `PhysicsServer3D`, each RID in the ledger. (ADR-0008 D6)
- Required: server calls on the main thread only. (ADR-0008 Guidelines)
- Forbidden: `StaticBody3D` and `NavigationRegion3D` nodes for cells and parts (ADR-0008 Avoided); work in tree callbacks under a Place. (ADR-0008 D6)

---

## Acceptance Criteria

- [x] **GIVEN** the test place's cell `0_0` and its files in `MemoryPlaceFiles`, **WHEN** `run_step` is called once per `next_step()` until `DONE`, **THEN** the steps come in the order CHUNK, CHUNK, MOVE_AND_PROBE, SCENE, NAV (one a class with a mesh), each step's file is the next in `paths()` (chunks first), and after MOVE_AND_PROBE the cell is `QUERYABLE` in `CellStates` and not before.
- [x] **GIVEN** the cell built, **THEN** every chunk body is in the world space on layer 1 (a `body_only` chunk on layer 3), in `chunks` order, each entered in the ledger with its shape and chunk; the scene is under `Place/Cells` as `cell_0_0`; one region a class is on that class's map, set in `NavMaps`, with its iteration id recorded.
- [x] **GIVEN** in turn a texture where a shape is expected, a probe whose expected point is 0.02 m off its triangle, and a chunk body forced out of the world space, **THEN** `run_step` returns false with `sys.loading.wrong_type`, `sys.loading.cell_probe_failed` and `sys.loading.cell_probe_failed`; and a cell whose probe ray first crosses the part's body still passes, because every part body is excluded.
- [x] **GIVEN** the test place's part, **WHEN** its `PartJob` runs, **THEN** its body is on layer 2 at the rest transform, registered through `PartRegistrar.add_part` with its id as a `StringName`, its picture is under `Place/Parts`, and the ledger holds body, shape and picture with the part's kind tables.

---

## Implementation Notes

- `tests/support/factories/test_place_maker.gd` builds the test place in memory (`TestPlace`: the manifest and a path-to-resource table for `MemoryPlaceFiles`). Its cells straddle x = 64 so the second cell is `1_0`.
- The scratch space is made and freed by `LoadPlaceTask` (story 007); a job takes it as a parameter, so this story's test makes one with `space_create()` and frees it.
- No script under `Place`: cell scenes and part pictures carry none (Guideline 4).

---

## Out of Scope

- Slicing jobs across frames, `Place` into the tree, the maps' sync (story 007). Piece RIDs at the scene step: place-pipeline story 076.

---

## Files

- `src/world/cell_job.gd`, `src/world/part_job.gd`
- `tests/support/factories/test_place_maker.gd`
- `tests/integration/world/cell_job_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; every criterion names its fixture and its failure key. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/cell_job_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-13)

- `tests/integration/world/cell_job_test.gd`: 12 tests, 12 pass, exit 0, no `WARNING` or `ERROR` line (no "RID allocations ... leaked at exit": every body and region is in the ledger and freed by `free_all` before the scratch space). Full suite after both stories: 2437 passed, 0 failed, 319 suites, exit 0. Criterion 1: cell `0_0` through `MemoryPlaceFiles` runs CHUNK, CHUNK, MOVE_AND_PROBE, SCENE, NAV, NAV, each step ready, each taken file the next in `paths()` (chunk 0, chunk 1, scene, both meshes), the cell `LOADING` after the chunks and `QUERYABLE` from MOVE_AND_PROBE on, every request taken; cell `1_0` has one NAV (its second class has no mesh) and no region for that class; a cell with no collision goes straight to SCENE and is `QUERYABLE` there. Criterion 2: both chunk bodies of `0_0` in the world space, layer 1, mask 0, entered with their chunk in `chunks` order and their shape's RID; `1_0`'s `body_only` wall on layer 3 (bit 4); `Place/Cells/cell_0_0` is the entered scene; one region a class, in `NavMaps`, on its class map two ticks later, async off, its iteration id the map's at the add; `rid_count()` 7. Criterion 3: a `PlaceholderTexture2D` for a chunk, then for the scene, then for the second mesh: `sys.loading.wrong_type` each (nothing made for the chunk; the first class's region stands); a missing file: `sys.loading.file_failed`; the probe's expected point 0.02 m off: `sys.loading.cell_probe_failed`, stopped at MOVE_AND_PROBE, never `QUERYABLE` (0.009 m off passes); a body left out of the world space (a test subclass's `_move_body`): `sys.loading.cell_probe_failed`; with the part built first, right under `0_0`'s probe, the cell passes with the part's body excluded and fails with it not excluded (the fixture proved). Criterion 4: the `PartJob` runs CHUNK, MOVE_AND_PROBE, SCENE; its body is in the world space, layer 2, at the rest transform, with the shape's RID; `RecordingPartRegistrar` saw `add_part` with the id as a `StringName` at the rest transform; the picture is under `Place/Parts` at rest; the ledger holds body and picture, and `ground_view()` gives the part's `wood` from its own table.
- Seen failing: `BROKEN res://tests/integration/world/cell_job_test.gd: the suite does not load` (Parse Error: Could not find base class "CellJob") before `src/world/cell_job.gd` existed.
- Deliberate break 1: the probe's `exclude = part_bodies` replaced by an empty list; `test_a_probe_ray_crossing_the_part_passes...` FAILED (`passes: sys.loading.cell_probe_failed`), 11 passed 1 failed. Restored, 12 pass.
- Deliberate break 2: `PROBE_TOLERANCE` 0.01 changed to 0.03; `test_a_probe_off_its_triangle_by_two_centimetres...` FAILED (the 0.02 m probe passed), 11 passed 1 failed. Restored, 12 pass.
- Deliberate break 3: every chunk put on layer 1 (`body_only` ignored); `test_a_built_cell_has_its_bodies...` FAILED (`body_only: layer 3 expected 4, got 1`), 11 passed 1 failed. Restored, 12 pass.

### Choices made

- Lead ruling needed: `PartJob.run_step(files, ledger, space, scratch, registrar: PartRegistrar, part_bodies)`: ADR-0008's Key Interfaces give `PartJob` "CellJob's methods", but `CellJob.run_step` takes `maps` and `cells`, which a part does not use, and no `PartRegistrar`, which it needs. The part's body is appended to `part_bodies` in its CHUNK step, so later probes exclude it.
- `PartJob` reuses `CellJob.Step`: CHUNK (shape to body in scratch), MOVE_AND_PROBE (to the world, `body_get_space` check, `add_part`), SCENE (picture). A part shape is checked as any `Shape3D`, not only `ConcavePolygonShape3D` (the ADR names the check for chunks only). Lead ruling needed: a part body that fails `body_get_space` uses `sys.loading.cell_probe_failed` (no part key exists).
- Additions to the Key Interfaces' `CellJob`: `cell_id()`, `next_step_path()` (the file the next step takes, `""` for MOVE_AND_PROBE), the constants `LAYER_*`, `PROBE_MASK`, `PROBE_TOLERANCE`, `KEY_*`, and the statics `make_static_body` and `add_under` shared with `PartJob`. `_move_body` is an overridable seam for criterion 3's "forced out of the world space".
- A file that comes back null is `sys.loading.file_failed` (the task normally fails on `FAILED` while polling, Decision 4 step 2.1; the job checks again). A cell with chunks and no probe fails `sys.loading.cell_probe_failed` (it cannot be proved). The probe ray's mask is layers 1, 2 and 3 (`WorldQuery.MASK_BODY`'s bits), so a part not excluded is struck; `hit_back_faces` true, `hit_from_inside` false.
- The job never sets `LOADING` (story 007's `begin()` does) nor navigation-ready (story 007's `DONE`), and does not add `Place` to the tree. With no `Place` node or no `Cells`/`Parts` child, a scene or picture stays out of the tree, entered in the ledger, which frees it alone.
- The region is entered in the ledger right after `region_create()`, with `map_get_iteration_id(map)` read in the same call, then configured and set on its map and in `NavMaps`.
- The size class count comes from each cell's `nav_paths` (an empty entry means no mesh for that class); that the list matches `NavMaps` is the catalog's check at Boot (Decision 11).
- The test place is `TestPlaceMaker.make()` (`tests/support/factories/test_place_maker.gd`) giving a `TestPlace` (`tests/support/factories/test_place.gd`, a class the story's Files list did not name: the harness's `_init(scene_root, place: TestPlace)` needs it as a type): manifest, place name, the two size classes (`small`, `party`), cell size 64, navigation cell size and height 0.125, and the path table; `files()` gives a filled `MemoryPlaceFiles`, `cell(id)` a cell. It also holds one arrival placement (`test_place/arrival/gate`) for story 011. Probes sit inside triangles, off every quad diagonal.

---

## Dependencies

- Depends on: `story-001-cell-states.md`, `story-002-nav-maps.md`, `story-003-place-files.md`, `story-005-loaded-place-ledger-and-views.md`
- Unlocks: `story-007-place-root-and-load-place-task.md`
