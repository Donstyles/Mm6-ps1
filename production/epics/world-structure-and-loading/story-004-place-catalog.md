# Story 004: `PlaceCatalog` reads every baked manifest once, refuses a wrong class, a missing file, a duplicate cell id or stale navigation classes, and a refused launch place stops Boot

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (built test-first)

## Context

Decision 11: `PlaceCatalog.load_all` reads every `assets/baked/<place>/manifest.res` in a Boot stage after the data and before Save and load. Per manifest it checks: the class is `PlaceManifest`; every path exists (cell scenes, chunk files, navigation files, part scenes and shapes); cell ids are unique; its `nav_classes` equal the data file's (`NavClass.same_list`). A failure is one `REFUSED` in ADR-0007's `ValidationReport`, naming the file and the check, and that place cannot be loaded (`sys.loading.place_unknown`). A refused launch place is a `STOP`. `add_manifest` runs the same checks but the paths' existence, for tests. Unblocked by ADR-0001's acceptance on 2026-12-14.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own (EPIC.md).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decision 11, Key Interfaces `PlaceCatalog`); ADR-0001: How places are made (the manifest); ADR-0007 (the `ValidationReport`)
**ADR Decision Summary**: ADR-0008 Decision 11: manifests read and checked once at Boot, kept until quit, handed to `SaveFile.read` later; `has_place`, `manifest_of` (null when unknown or refused), `manifests()`. ADR-0001: the bake writes `PlaceManifest` with cells, chunks, nav paths, parts, a copy of the nav classes; build output, never edited by hand.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0001 2026-12-12, accepted 2026-12-14
**ADR status check**: Accepted, both (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level); this story reads resources with `ResourceLoader` at Boot only
**Engine Notes**: `ResourceLoader.exists` for the path checks; `DirAccess` to list `assets/baked/`. In an exported build list the folder through `ResourceLoader.list_directory` if `DirAccess` does not see remapped files; check the 4.7.2 reference.

**Control Manifest Rules (Core, Places and loading)**:
- Required: baked chunks, manifests and loading a baked place: unblocked, ADR-0001 Accepted 2026-12-14. (ADR-0008 D3, D11)
- Required (Foundation, places): baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D10)

---

## Acceptance Criteria

- [x] **GIVEN** `add_manifest` with a valid two-cell manifest and the matching class list, **THEN** the report holds no entry, `has_place` is true and `manifest_of` gives that manifest; an unknown name gives false and null.
- [x] **GIVEN** in turn a resource that is not a `PlaceManifest`, a duplicate cell id, and `nav_classes` that differ from the data list in one figure or in order, **THEN** each adds exactly one `REFUSED` naming the place and the check, and that place's `manifest_of` is null.
- [x] **GIVEN** `load_all` over a test folder in `user://` holding one good bake and one whose manifest names a chunk file that does not exist, **THEN** the good place is held, the other is one `REFUSED` naming the missing path, and `is_refused` is true for it and false for the good one and for a name never seen.

---

## Implementation Notes

- `is_refused(place_name)` is added beside ADR-0008's interface so App can turn a refused launch place into a `STOP`; that `STOP` is App's and is proved in story 013.
- The data list comes from `world_nav_classes.json` (world queries story 029); the tests pass `NavClass` rows directly.

---

## Out of Scope

- `SaveFile.read`'s use of `manifests()` (ADR-0003, Blocked).

---

## Files

- `src/world/place_catalog.gd`
- `tests/unit/world/place_catalog_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 3 writes files to `user://`, which the Independence rule allows only because the class under test is a file reader. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world/place_catalog_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14)

- `tests/unit/world/place_catalog_test.gd`: 12 tests, 12 pass. Criterion 1: a valid two-cell manifest held with no entry; an unknown name false and null. Criterion 2: a null manifest and a `manifest.res` holding a `BoxShape3D` (wrong class), a duplicate cell id, `nav_classes` differing in one figure and in order: each exactly one `REFUSED` naming the place and the check, `manifest_of` null. Criterion 3: `load_all` over `user://place_catalog_test` with a good bake and one whose manifest names a chunk file never written: the good place held, the other one `REFUSED` naming the missing path, `is_refused` true for it and false for the good one and a name never seen. Plus: a name taken from the manifest's folder, the same place added twice (first kept), `add_manifest` not checking paths, a root that does not exist.
- Seen failing: `BROKEN res://tests/unit/world/place_catalog_test.gd: the suite does not load` before `src/world/place_catalog.gd` existed.
- Deliberate break 1: the path check skipped (`if false and check_paths:`); `test_load_all_holds_the_good_bake_and_refuses_the_missing_chunk` FAILED (11 passed, 1 failed). Restored, 12 pass.
- Deliberate break 2: the `NavClass.same_list` check skipped; both `nav_classes` tests FAILED (10 passed, 2 failed). Restored, 12 pass.

### Choices made

- `PlaceManifest` holds no place name, so `add_manifest` takes one: `add_manifest(manifest, report, place_name: StringName = &"")`. When omitted the name is the folder holding `manifest.resource_path` (`res://assets/baked/gate_court/manifest.res` gives `gate_court`), so ADR-0008's two-argument call still works for a loaded manifest; an in-memory manifest with no name and no path is refused.
- Lead ruling needed: accept `PlaceCatalog.add_manifest(manifest: PlaceManifest, report: ValidationReport, place_name: StringName = &"")` (ADR-0008 Key Interfaces names two arguments, but `PlaceManifest` carries no place name; the harness in story 007 should pass the test place's name).
- One `REFUSED` per manifest, for the first failed check in the order class, unique cell ids, `nav_classes`, paths (so a manifest with two missing files names the first). The entry's file is the manifest's path, its key path the check (`class`, `cells[N].cell_id`, `nav_classes`, `paths`), its consequence "place <name> cannot be loaded (sys.loading.place_unknown)". Each refusal is also one `warn` line on the `world` tag; `load_all` ends with one `info` count line.
- A place folder with no `manifest.res` is refused (check `file`); a second manifest under a held name is refused and the first kept; a `root` that does not exist holds and reports nothing.
- Lead ruling needed: confirm a place folder under `assets/baked/` with no `manifest.res` is one `REFUSED` (chosen), not skipped, since anything in `assets/baked/` is bake output (ADR-0001 D10).
- The folder is listed with `ResourceLoader.list_directory` (probed on 4.7.2: gives `["a/", "b/"]` for subfolders, `[]` for a missing folder, no error), which the engine note suggests for exported builds; `DirAccess` is not used. Empty paths are not checked. `ResourceLoader.load` of a corrupt manifest prints the engine's own `ERROR:` lines; not tested, since those fail `tests/run.sh`.
- No `assets/data` file was added, so no Schema registration is owed.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md` (the manifest classes)
- Unlocks: `story-007-place-root-and-load-place-task.md`, `story-012-real-baked-place-through-threaded-files.md`, `story-013-app-builds-world-structure-and-loads-gate-court.md`
