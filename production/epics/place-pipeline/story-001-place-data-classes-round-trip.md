# Story 001: The manifest and its records are resources that save and load with every field, and a ground kind is read from a face number

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Everything the bake writes and the game reads is a `Resource` class (ADR-0001 Key Interfaces): `PlaceManifest`, `IdEntry`, `HazeFigures`, `RoomInfo`, `OpeningInfo`, `CellRooms`, `CellProbe`, `NavClass`, `PlaceCell`, `CellChunk`, `PlacePart`, `Placement`. The bake (tools) and World structure's `PlaceCatalog` and loader (src) both use them, so they live in the game's code root and this epic owns them; World structure's stories read them and do not redefine them.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0008: A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0008 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a manifest with 2 cells, 3 chunks (one `body_only`), 1 part, 2 rooms, 1 opening and an `ids_present` list holding one id twice, **WHEN** it is saved with `ResourceSaver` and loaded with `ResourceLoader` (cache mode ignore), **THEN** every field is equal and keeps its type (`PlacePart.id` is a `StringName`, `Placement.arrival` a bool), and `ids_present` keeps the duplicate in order.
- [ ] **GIVEN** two `NavClass` lists, **WHEN** `NavClass.same_list(a, b)` is asked, **THEN** it is true only when names, the four figures and the order all match (the check ADR-0008 Decision 11 runs at Boot against `world_nav_classes.json`).
- [ ] **GIVEN** a `CellChunk` with `ground_kinds` `[stone, wade]` and `ground_face_ends` `[10, 25]`, **WHEN** `kind_of_face(i)` is asked, **THEN** face 9 is `stone`, 12 is `wade`, and 25 or -1 gives `&""`.

---

## Implementation Notes

- Fields and types exactly as ADR-0001's table; no field is added here (a field that Decision 15's layers or ADR-0001's amendment needs is added by its own story).
- Loading a `.res` with a script class runs code from the file: acceptable for build output (ADR-0001 Decision 7).

---

## Out of Scope

- `PlaceCatalog` and its Boot checks: World structure's stories.

---

## Files

- `src/world/place_data/place_manifest.gd and one file a record class`
- `tests/unit/places/place_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: none
- Unlocks: `story-002-builder-core-rooms-seeds-surfaces.md`, `story-004-layout-nodes-and-reader.md`, `story-005-ids-list-and-part-id-check.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-052-puzzle-declaration-in-the-place-script.md`
