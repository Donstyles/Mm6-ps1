# Story 006: A `CellJob` builds one cell in order (each chunk's body in a scratch space, every body moved to the world and proved by the probe, the scene instanced, one region per size class), and a `PartJob` builds one part

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the test place's cell `0_0` and its files in `MemoryPlaceFiles`, **WHEN** `run_step` is called once per `next_step()` until `DONE`, **THEN** the steps come in the order CHUNK, CHUNK, MOVE_AND_PROBE, SCENE, NAV (one a class with a mesh), each step's file is the next in `paths()` (chunks first), and after MOVE_AND_PROBE the cell is `QUERYABLE` in `CellStates` and not before.
- [ ] **GIVEN** the cell built, **THEN** every chunk body is in the world space on layer 1 (a `body_only` chunk on layer 3), in `chunks` order, each entered in the ledger with its shape and chunk; the scene is under `Place/Cells` as `cell_0_0`; one region a class is on that class's map, set in `NavMaps`, with its iteration id recorded.
- [ ] **GIVEN** in turn a texture where a shape is expected, a probe whose expected point is 0.02 m off its triangle, and a chunk body forced out of the world space, **THEN** `run_step` returns false with `sys.loading.wrong_type`, `sys.loading.cell_probe_failed` and `sys.loading.cell_probe_failed`; and a cell whose probe ray first crosses the part's body still passes, because every part body is excluded.
- [ ] **GIVEN** the test place's part, **WHEN** its `PartJob` runs, **THEN** its body is on layer 2 at the rest transform, registered through `PartRegistrar.add_part` with its id as a `StringName`, its picture is under `Place/Parts`, and the ledger holds body, shape and picture with the part's kind tables.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-001-cell-states.md`, `story-002-nav-maps.md`, `story-003-place-files.md`, `story-005-loaded-place-ledger-and-views.md`
- Unlocks: `story-007-place-root-and-load-place-task.md`
