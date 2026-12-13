# Story 004: `PlaceCatalog` reads every baked manifest once, refuses a wrong class, a missing file, a duplicate cell id or stale navigation classes, and a refused launch place stops Boot

> **Epic**: World structure and area loading
> **Status**: Ready
> **Layer**: Core (`src/world/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `add_manifest` with a valid two-cell manifest and the matching class list, **THEN** the report holds no entry, `has_place` is true and `manifest_of` gives that manifest; an unknown name gives false and null.
- [ ] **GIVEN** in turn a resource that is not a `PlaceManifest`, a duplicate cell id, and `nav_classes` that differ from the data list in one figure or in order, **THEN** each adds exactly one `REFUSED` naming the place and the check, and that place's `manifest_of` is null.
- [ ] **GIVEN** `load_all` over a test folder in `user://` holding one good bake and one whose manifest names a chunk file that does not exist, **THEN** the good place is held, the other is one `REFUSED` naming the missing path, and `is_refused` is true for it and false for the good one and for a name never seen.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md` (the manifest classes)
- Unlocks: `story-007-place-root-and-load-place-task.md`, `story-012-real-baked-place-through-threaded-files.md`, `story-013-app-builds-world-structure-and-loads-gate-court.md`
