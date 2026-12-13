# Story 012: A place written by the real bake loads from disk through `PlaceCatalog.load_all` and `ThreadedPlaceFiles` within the frame limit, with the same cell states, bodies and regions as the same place from `MemoryPlaceFiles`

> **Epic**: World structure and area loading
> **Status**: Complete (2026-12-13)
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13

## Context

The first load of baked files. Until 2026-12-14 this part was blocked on ADR-0001 ("Baked chunks, manifests and loading a baked place"); ADR-0001 is Accepted and the bake already writes each cell's scene, materials, collision chunks with face tables and a probe, and the manifest (place-pipeline stories 011, 012; navigation per class is story 013, owed). Validation 14: `ThreadedPlaceFiles` loads the test place, written to disk for this one test, within the frame limit, with the same cell states as `MemoryPlaceFiles`. This story uses the bake's own fixture court (as `tests/integration/places/place_collision_test.gd` does), baked to `user://`, so it does not wait for `gate_court`; `gate_court` itself loads at Boot in story 013.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 3, 7, 11, 12; Validation 14); ADR-0001: How places are made (the baked output and its paths)
**ADR Decision Summary**: ADR-0008: manifests read once at Boot; the loader checks each resource's class itself; a threaded test awaits engine frames until `DONE` within its frame limit and asserts no frame count. ADR-0001: baked output is build output under the bake's root, never edited by hand; chunks of at most `collision_chunk_max` triangles with a probe per cell.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, both (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs as its own process (place-pipeline story 007, `tools/bake_place.gd`); the test either runs it into `user://` or reuses the fixture bake the place tests already write. Threaded loads complete on engine frames, so this test awaits real frames, not hand-stepped ones.

**Control Manifest Rules (Core, Places and loading)**:
- Required: baked chunks, manifests and loading a baked place: unblocked, ADR-0001 Accepted 2026-12-14. (ADR-0008 D3, D11)
- Required: `PlaceFiles`: `use_sub_threads` false; `load_threaded_get` only after the status has left IN_PROGRESS. (ADR-0008 D7, G5)
- Guardrail: place load 5 s or less. (ADR-0013 D6) (measured on the reference machine, not here)

---

## Acceptance Criteria

- [x] **GIVEN** the fixture court baked to a `user://` root, **WHEN** `PlaceCatalog.load_all` reads that root, **THEN** the place is held with no `REFUSED`, every cell's chunk files and scene path exist, and `manifest_of` is a `PlaceManifest` loaded from disk.
- [x] **GIVEN** that place, **WHEN** `LoadPlaceTask` runs with `ThreadedPlaceFiles` and the test awaits engine frames, **THEN** it is `DONE` within 600 frames, every cell is `QUERYABLE`, every probe passed, `place_loaded` was announced once, and `open_count()` is 0.
- [x] **GIVEN** the same manifest's files read synchronously into `MemoryPlaceFiles`, **WHEN** the place loads through that, **THEN** the cell states, the count of chunk bodies per cell, the scene node names under `Place/Cells` and `live_rid_count()` equal the threaded run's; and leaving it brings `live_rid_count()` back to 0.

---

## Implementation Notes

- Navigation: while place-pipeline story 013 is not built, `nav_paths` are empty and every class counts as synced at once (story 007's rule for a class with no region). When 013 lands, this test gains its regions without change.
- The `user://` bake root is the test's; nothing is written to `assets/baked/` by a test.

---

## Out of Scope

- `gate_court` at Boot (story 013); timing on the reference machine (ADR-0008 Validation 16 to 19).

---

## Files

- `tests/integration/world/baked_place_load_test.gd`
- `src/world/threaded_place_files.gd`, `src/world/place_catalog.gd` (fixes only, if the real files show one)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 2 states a frame ceiling, not a count, as Decision 12 requires of threaded tests. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world/baked_place_load_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created; 4 tests, 4 pass (`bash tests/run.sh baked_place_load_test`, exit 0; `bash tests/run.sh /world/`, 105 pass, exit 0)

---

## Dependencies

- Depends on: `story-003-place-files.md`, `story-004-place-catalog.md`, `story-007-place-root-and-load-place-task.md`; place-pipeline `story-011-cells-written-and-packed.md`, `story-012-collision-chunks-kinds-probes-bound.md` (both Complete)
- Unlocks: `story-013-app-builds-world-structure-and-loads-gate-court.md`; place-pipeline `story-017-gate-court-baked-and-walked.md` (its load criterion)

---

## Build notes (2026-12-13)

**Files**: `tests/integration/world/baked_place_load_test.gd` (new, 4 tests); `tests/harness/place_harness.gd` (`_init` takes optional `given_files: PlaceFiles` and `given_catalog: PlaceCatalog`; new `place_files` member, the one World structure loads through; `files` stays the `MemoryPlaceFiles`); `src/world/load_place_task.gd` (a part with no files is left out). `threaded_place_files.gd` and `place_catalog.gd` needed no fix.

**Tests**: criterion 1 `test_the_baked_court_read_by_load_all_is_held_with_every_file_present`; criterion 2 `test_the_baked_court_loads_through_threaded_files_queryable_within_the_frame_limit`; criterion 3 `test_the_baked_court_through_memory_files_equals_the_threaded_run_and_leaves_no_rid`; the finding below `test_a_part_the_bake_wrote_no_files_for_is_left_out_and_the_place_loads`.

**What the real files showed**:
1. Navigation is now baked (place-pipeline 013b): every cell has 4 `nav_paths`, so the implementation note's "nav_paths are empty" no longer holds; the test loads and compares the regions (nav readiness per class is part of the compared cell states).
2. The bake writes the court's part with empty `shape_path` and `scene_path` (place-pipeline story 014 not built). `LoadPlaceTask` requested `""` and failed `sys.loading.file_failed`. **Deviation**: `LoadPlaceTask.begin` now leaves out a part with neither path, with one warning line; a part with one path empty still fails as before.
3. **Engine leak (Godot 4.7.2)**: loading the cells' shader `res://src/render/shaders/spatial_env_baked.gdshader` for the first time on a loader thread leaks one RefCounted per `#include` (4) at exit. Probed alone: a threaded load of the shader leaks 4; a synchronous load leaks none; a threaded load of a `cell.scn` with the shader already held leaks none. The threaded tests hold the shader, loaded on the main thread, across the load.

**Seen failing** (before the fix): criterion 2 `no failure (every probe passed) expected &"", got &"sys.loading.file_failed"` (log: `load_place: '' failed to load`), and `every request taken expected 0, got 30`; criterion 3 `threaded DONE`, `memory DONE` false; the part test `expected &"", got &"sys.loading.file_failed"`. With the part fixed but no shader held: 4 pass, `WARNING: 8 ObjectDB instances were leaked at exit`, exit 3.

**Deliberate breaks** (each restored, suite green after):
1. Part skip disabled in `LoadPlaceTask.begin`: `test_a_part_the_bake_wrote_no_files_for_is_left_out_and_the_place_loads` failed, `no failure: ... got &"sys.loading.file_failed"`, `only the crate, which has files expected 1, got 0`.
2. `_end` removed from `ThreadedPlaceFiles.take`'s loaded branch: `test_the_baked_court_loads_through_threaded_files_queryable_within_the_frame_limit` failed, `every request taken expected 0, got 37`.

**Story 003's open test**: run 20 times alone, see story 003's note of 2026-12-13. Not reproduced; it does not block this story's close on that evidence.

Lead ruling needed: `src/world/load_place_task.gd` `begin()` (the `for part: PlacePart in _manifest.parts:` loop, and the class comment's `begin()` bullet): accept leaving out a part with no shape and no scene path, or have the bake stop writing pathless parts until place-pipeline story 014.
Lead ruling needed: the cells' shader leak. Godot 4.7.2 leaks one RefCounted per `#include` when a shader is first loaded on a loader thread. Who holds `spatial_env_baked.gdshader` (and every baked shader) on the main thread before a threaded place load: the render side's warm-up (`src/render/`, ADR-0002's `WarmUpTask`) or App (story 013)? Until then each first threaded place load in the game leaks 4 small objects.
Lead ruling needed: `tests/README.md`, section "Known leak traps", add: "a threaded load (`ThreadedPlaceFiles`) of a baked cell whose shader is not already held leaks one RefCounted per `#include` at exit (4 for `spatial_env_baked`); load the shader on the main thread and hold it across the load (world structure story 012)."

## Lead rulings (2026-12-14, after build)

1. A part with neither a shape nor a scene path is left out with one warning, until place-pipeline story 014 writes part files. From 014 on the bake refuses a pathless part, and this skip goes (noted on story 014).
2. The thread-loaded shader leak: the render bridge holds every shader in `WarmUpSource.SHADERS` on the main thread from boot (period-rendering story 040). The test's workaround stays until then.
3. The leak trap is recorded in `tests/README.md`.
4. Story 003's open test: 20 clean runs, cause unknown, kept open under its ruling 5 and not blocking.
