# Story 012: A place written by the real bake loads from disk through `PlaceCatalog.load_all` and `ThreadedPlaceFiles` within the frame limit, with the same cell states, bodies and regions as the same place from `MemoryPlaceFiles`

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** the fixture court baked to a `user://` root, **WHEN** `PlaceCatalog.load_all` reads that root, **THEN** the place is held with no `REFUSED`, every cell's chunk files and scene path exist, and `manifest_of` is a `PlaceManifest` loaded from disk.
- [ ] **GIVEN** that place, **WHEN** `LoadPlaceTask` runs with `ThreadedPlaceFiles` and the test awaits engine frames, **THEN** it is `DONE` within 600 frames, every cell is `QUERYABLE`, every probe passed, `place_loaded` was announced once, and `open_count()` is 0.
- [ ] **GIVEN** the same manifest's files read synchronously into `MemoryPlaceFiles`, **WHEN** the place loads through that, **THEN** the cell states, the count of chunk bodies per cell, the scene node names under `Place/Cells` and `live_rid_count()` equal the threaded run's; and leaving it brings `live_rid_count()` back to 0.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-003-place-files.md`, `story-004-place-catalog.md`, `story-007-place-root-and-load-place-task.md`; place-pipeline `story-011-cells-written-and-packed.md`, `story-012-collision-chunks-kinds-probes-bound.md` (both Complete)
- Unlocks: `story-013-app-builds-world-structure-and-loads-gate-court.md`; place-pipeline `story-017-gate-court-baked-and-walked.md` (its load criterion)
