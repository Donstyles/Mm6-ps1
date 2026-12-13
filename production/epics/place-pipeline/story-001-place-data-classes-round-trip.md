# Story 001: The manifest and its records are resources that save and load with every field, and a ground kind is read from a face number

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (implemented by tools-programmer)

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

- [x] **GIVEN** a manifest with 2 cells, 3 chunks (one `body_only`), 1 part, 2 rooms, 1 opening and an `ids_present` list holding one id twice, **WHEN** it is saved with `ResourceSaver` and loaded with `ResourceLoader` (cache mode ignore), **THEN** every field is equal and keeps its type (`PlacePart.id` is a `StringName`, `Placement.arrival` a bool), and `ids_present` keeps the duplicate in order.
- [x] **GIVEN** two `NavClass` lists, **WHEN** `NavClass.same_list(a, b)` is asked, **THEN** it is true only when names, the four figures and the order all match (the check ADR-0008 Decision 11 runs at Boot against `world_nav_classes.json`).
- [x] **GIVEN** a `CellChunk` with `ground_kinds` `[stone, wade]` and `ground_face_ends` `[10, 25]`, **WHEN** `kind_of_face(i)` is asked, **THEN** face 9 is `stone`, 12 is `wade`, and 25 or -1 gives `&""`.

---

## Implementation Notes

- Fields and types exactly as ADR-0001's table; no field is added here (a field that Decision 15's layers or ADR-0001's amendment needs is added by its own story).
- Loading a `.res` with a script class runs code from the file: acceptable for build output (ADR-0001 Decision 7).

## Implementation notes (2026-12-13)

- **Lead ruling needed:** ADR-0001's `Placement` is named `PlacementInfo` here. A global class `Placement` hides the sound module's enum `SoundKinds.Placement` in GDScript 4.7.2 and breaks its parse (`src/audio/sound_kinds.gd:32`, "Invalid cast. Cannot convert from int to Placement"), which stops Boot. Default: `PlacementInfo` (the other records are `RoomInfo` and `OpeningInfo`); ADR-0001's Key Interfaces (`PlaceManifest.placements`, `PlaceLayout.placements()`) need the same rename in the technical director's amendment.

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

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_data_test.gd`, 6 tests.

- Code: `src/world/place_data/` (`place_manifest.gd`, `id_entry.gd`, `haze_figures.gd`, `room_info.gd`, `opening_info.gd`, `cell_rooms.gd`, `cell_probe.gd`, `nav_class.gd`, `place_cell.gd`, `cell_chunk.gd`, `place_part.gd`, `placement_info.gd`), each with its `.uid`.
- Seen failing first: `SCRIPT ERROR: Parse Error: Identifier "IdEntry" not declared in the current scope.` (`run.sh` exit 3, before the classes existed).
- Deliberate break 1: `kind_of_face` with `<=` in place of `<`. Caught: `line 107: face 10, the first of the second kind expected &"wade", got &"stone"` and `line 110: face 25, one past the end expected &"", got &"wade"`. Restored.
- Deliberate break 2: `PlacePart.id` typed `String`. Caught by `test_a_loaded_manifest_keeps_its_types_and_the_duplicate_id_in_order`. Restored.
- The round trip compares every script field of every record, through arrays, value, type and element class alike (at least 120 comparisons, asserted), saved with `ResourceSaver` to `user://` and loaded with `CACHE_MODE_IGNORE`.
- Checks on 2026-12-13: `bash tests/run.sh` 2006 passed, 0 failed (278 suites); `bash tests/support/selfcheck.sh` passed; `bash tools/ci/spine_check.sh .` exit 0.

---

## Dependencies

- Depends on: none
- Unlocks: `story-002-builder-core-rooms-seeds-surfaces.md`, `story-004-layout-nodes-and-reader.md`, `story-005-ids-list-and-part-id-check.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-052-puzzle-declaration-in-the-place-script.md`

## Lead rulings (2026-12-14)

1. `Placement` is renamed `PlacementInfo`, to match `RoomInfo` and `OpeningInfo`. The reason stands: a global class `Placement` breaks the parse of `SoundKinds.Placement` and stops Boot. The rename goes into the technical director's next ADR-0001 amendment (place-pipeline ruling 5), covering `PlaceManifest.placements` and `PlaceLayout.placements()`.
