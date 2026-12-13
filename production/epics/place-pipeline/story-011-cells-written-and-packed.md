# Story 011: Each cell is written as a scene of meshes only, one mesh per room and shader, with casting off, shared materials and a packing that passes the picture test

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13 (built; the still awaits the lead's look)

## Context

Decision 6 step 9 and Decision 7: `cell.scn` holds meshes only (no script, body, texture or light), materials and textures are shared files held once, `CUSTOM0` is RGBA float, grounded meshes carry normals, cell meshes cast no shadow. Packing flags are chosen by the period-rendering picture test (story 013) with `CUSTOM0` and normals in place.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a baked fixture, **WHEN** a cell scene is loaded, **THEN** it holds no script, physics body, texture or light, one mesh per room and shader, and every mesh has shadow casting off.
- [ ] **GIVEN** every surface, **THEN** it names a shader of ADR-0002's table or the bake fails; grounded meshes have normals and `CUSTOM0` as RGBA float.
- [ ] **GIVEN** two cells using one material and texture, **THEN** the files hold each once.
- [ ] **GIVEN** the packing flags, **THEN** the picture test passes with them and a flag that changes the picture, or leaves a mesh that cannot be read back, is refused; the report gives bytes per cell.

---

## Implementation Notes

- Mover-style parts are story 014; this story is cells.

---

## Out of Scope

- Warm-up (period-rendering 025).

---

## Files

- `tools/place/bake/cell_writer.gd, materials_store.gd`
- `tests/integration/places/place_cells_written_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_cells_written_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-13.

- `tests/unit/places/place_cell_writer_test.gd`, 9 tests (the writer in memory: meshes only, one a room and shader in room then shader order, casting off, the room's light-layer bit; corners copied clockwise from the front; colour light / 2, alpha 0, light over 2 clamped and counted; `CUSTOM0.r` is `s`; ruling 5, `CUSTOM0.gba` is `BakeMesh.corner_haze` on a hall with its own dark haze beside the open air's place haze, both seen; normals and `CUSTOM0` RGBA float; `spatial_char_mover` refused naming the shader and the call; part triangles left out; `ARRAY_FLAG_COMPRESS_ATTRIBUTES` refused naming the flag and "UV moved", `PACK_FLAGS` reads back; the store's one material a shader and texture, and a texture with no file refused before anything is written).
- `tests/integration/places/place_cells_written_test.gd`, 3 tests (from the draft): the baked court's cells are meshes only, one a room and shader, casting off, on their rooms' layers, naming only `materials/*.tres`, with a report line `cell <x>_<z>: <n> bytes` equal to each file's size and one material file; every bake triangle is drawn once or is the cage's (story 008 ruling 4), with normals and `CUSTOM0` RGBA float; two cells using one material and texture name the one material file, which names the texture once, and the folder holds one file.
- `tests/picture/place_cells_written_picture.gd` (xvfb, `bash tests/picture/run_picture.sh place_cells_written`): the court floor of cell 0_0 is drawn from above (167 in 255 off the background) and culled from below (0), so the bake's clockwise corners are the engine's front faces (story 002 ruling 3); the saved cell draws as its arrays unpacked, 0 in 255; `ARRAY_FLAG_COMPRESS_ATTRIBUTES` measured at mean 0.000, worst 1 (refused by read-back, not by the picture).
- Stills (story 002 ruling 3): `production/qa/evidence/place-pipeline-story-011-cells/` (`front_faces_from_above.png`, `back_faces_from_below.png`, `cell_as_saved.png`, `court_cell_0_0_oblique.png`, `stamp.txt`).
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find script for class "PlaceCellWriter".` (unit suite, the writer moved out); the integration suite before the step was listed: `line 31: the court's cells: 0` and `line 93: every triangle is drawn or is a part's expected 4688, got -1`.
- Deliberate break: step `cells` given the cut's stale lists (`context.read(&"cells")`) in place of `PlaceCellCut.cells`. `test_the_cells_hold_every_triangle_after_the_splits_with_normals_and_custom0_as_rgba_float` failed (`expected 4688, got 1956`); restored, it passes.
- Probes on 4.7.2: vertex colours read back moved by up to 0.99 of a step (not half), so the colour slack is one step; `ResourceSaver.FLAG_CHANGE_PATH` left a `user://` material's path empty, so the store calls `take_over_path` after saving.
- In the bake: step `cells` (step 9) after `haze_colour`; `PlaceBake.write_outputs` saves `materials/` first, then `<x>_<z>/cell.scn`, then the manifest with each `PlaceCell` (id, square, bounds, scene path, rooms). The court: 6 cells, 7 meshes, 4464 triangles drawn, 224 part triangles left out, 1 material, packing flags 0.

**Deviation**: the brief named `tests/unit/places/` for the draft; the draft bakes in a second process and the story's Files name `tests/integration/places/place_cells_written_test.gd`, so the draft went there and the writer's in-memory tests are the unit suite.

- Lead ruling needed: sprites. `PlaceWeld.weld` drops a sprite's two triangles as collapsed (every corner at its centre), so no sprite reaches a cell. The writer carries offsets into `UV2` by corner order for when they do. Default: story 003 or the weld's owner keeps zero-area sprite triangles through the weld.
- Lead ruling needed: a surface with no room (room -1) or a room with no light layer yet goes on the engine's first layer (`NO_ROOM_LAYERS`). Default: as built.
- Lead ruling needed: the materials folder is per place (`<out>/materials/`), so two places hold their own copies. Default: as built until a shared library is wanted.
- Lead ruling needed: ADR-0002 Criterion 20 asks for the picture test's views drawn packed and unpacked; with no flag chosen the check here is the saved cell against its own arrays. RGBA half for `CUSTOM0` was not tried. Default: as built; the first flag or RGBA half tried goes through the same picture suite.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Unlocks: `story-012-collision-chunks-kinds-probes-bound.md`, `story-014-parts-moving-and-baked.md`, `story-017-gate-court-baked-and-walked.md`, `story-022-drawing-follows-the-table.md`, `story-029-ground-blends-and-photo-textures.md`

## Lead rulings (2026-12-14)

1. The lead looked at the stills. The floor is drawn from above (167 in 255 off the background) and culled from below (0). The oblique still shows the cell loaded from `cell.scn` with baked sun and shadow: the wall's shadow and the shed's. The story's visual criterion is technical, so the lead signs it. The look of a real place is the art director's, in story 018. Story Complete.
2. Sprites: `PlaceWeld.weld` drops a sprite's two triangles as collapsed, so no sprite reaches a cell. This is a defect. The weld must keep triangles that the builder marks as sprites, whatever their area. It is fixed as story 006b, added below, before story 017.
3. A surface with no room, or a room with no light layer yet, goes on the engine's first layer (`NO_ROOM_LAYERS`). Accepted.
4. Materials are kept per place, in `<out>/materials/`. Accepted until a shared library is wanted.
5. No packing flag is chosen, so the check is the saved cell against its own arrays. The first flag tried, or RGBA half for `CUSTOM0`, goes through this same picture suite. Accepted.
6. The test bakes in a second engine process, so it lives in `tests/integration/places/`. Accepted.
