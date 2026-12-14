# Story 076: The loader records each piece's mesh instance RIDs and each part picture's in `PlaceRenderView`, puts the world-layer far forms under `Place`, and builds the far world at load

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Core (World structure's `LoadPlaceTask` and `PlaceRenderView`, ADR-0008)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`PieceCuller` hides through the rendering server, so it needs the instance RIDs of each piece's meshes, collected by the loader at the cell's scene step (ADR-0008 amendment 2026-12-14), in packed arrays made once per place. After the parts, `LoadPlaceTask` adds the WORLD-layer far forms under `Place` and the FAR-layer far forms in the far picture's own `World3D` (one step each, no collision, no navigation); the ledger frees them with the place.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 3 (the RIDs row) and Decision 4 (the two layers); ADR-0008 amendment 2026-12-14
**ADR Decision Summary**: ADR-0020 Decision 3: each frame in `f6_present` the render bridge's `PieceCuller` takes the eye piece from the shown eye (held on -1) and, on a change, applies the difference of the two rows with `RenderingServer.instance_set_visible` on the RIDs the loader collected; part pictures by their piece; `LightPool` leaves unlit a light whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when no far-form bit and no open-air piece is in the row; sound is never culled; no other code changes a cell mesh's visibility. ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0008 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Loading runs tasks a bounded slice a frame (ADR-0004); every RID is kept in the one ledger and freed by hand (ADR-0008).

**Control Manifest Rules (Core, places and loading (ADR-0008); ADR-0020 Guidelines)**:
- Required: every RID made for a place is in the ledger and freed with the place. (ADR-0008)
- Forbidden: any code but `PieceCuller` changing a cell mesh's or part picture's visibility; `Node3D.visible` on them. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** the stacked fixture loaded through `LoadPlaceTask`, **THEN** `PlaceRenderView` gives, for each piece, exactly the instance RIDs of that piece's meshes (their count equals the cell scenes' meshes of that room), and for each part the RIDs of its picture.
- [x] **GIVEN** the cell steps of one load, **THEN** the RID arrays are sized once per place and never grow.
- [~] (moved to story 070, ruling 2) **GIVEN** a place with one WORLD-layer and two FAR-layer far forms, **THEN** the first stands under `Place` and the others in the far world, none with collision or navigation, each in its own loading step; **AND** after leaving the place, the ledger's count is back to its count before the load.
- [x] **GIVEN** the render bridge and creature behaviour, **THEN** both read `PlaceRenderView` and `PieceTable` through read-only bases (no setter reachable).

---

## Implementation Notes

- **Lead ruling needed:** this epic's lead ruling 3 gives the loader to World structure, which has no stories yet; ADR-0020 lists this work under the place pipeline. Default: this story is tracked here and its code goes in World structure's files; if World structure's stories exist when it is reached, it moves there.

---

## Out of Scope

- The far viewport node itself: period rendering story 033.

---

## Files

- `src/world/loading/load_place_task.gd (steps)`
- `src/world/place_render_view.gd (fields)`
- `tests/integration/places/place_loader_piece_rids_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_loader_piece_rids_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-14, 4033 passed)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Depends on: `production/epics/place-pipeline/story-070-kingdom-layout-and-far-forms.md`
- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/world-structure-and-loading/story-005-loaded-place-ledger-and-views.md` and `story-007` there (the ledger and `LoadPlaceTask` this story writes into)
- Unlocks: `story-022-drawing-follows-the-table.md`, `story-077-culling-never-changes-the-picture.md`; period rendering story 033

## Lead rulings (2026-12-14)

1. `PieceCuller` extends `DrawnPieces` (`src/render/drawn_pieces.gd`, period-rendering story 032), which extends `FarRowSource` (story 033). The bridge runs its `cull_step` before the light pool presents. `far_picture_wanted()` is true when the eye's row holds a far-form bit or an open-air piece. The App hands it to the bridge with `hand_far_row_source`.

---

## Lead rulings (2026-12-14, night)

1. The loader work is tracked here, and its code goes in World structure's files (`src/world/`), as the Implementation Notes' default says.
2. The third criterion (far forms under `Place` and in the far world) moves to story 070. Far forms do not exist until 070 bakes them. This story drops 070 as a dependency and builds the piece and part RIDs now. Story 070 gains that criterion as written here, with the ledger count check.

## Completion Notes (builder, 2026-12-14)

- Mesh to piece: `PlaceCellWriter` already writes one `MeshInstance3D` a room, shader and tile, each tagged with `room` metadata, so a cell scene's meshes separate by room with no bake change. At the cell's scene step `LoadedPlace.add_scene` calls `HeldPlace.record_cell_meshes`: the cell's run of pieces (`piece_lookup`), each piece taking the instance RIDs of the meshes whose `room` is its room, in tree order. A mesh with room -1 joins no piece. Part pictures: `record_part_picture`, every `MeshInstance3D` of the picture, by the part's index in `parts`.
- Sizing: the outer tables (one slot a piece, one a part) are sized once in `hold`; each piece's `Array[RID]` is made once at its exact size at its cell's scene step and made read-only, so it cannot grow. Godot has no packed RID array, so these are typed read-only `Array[RID]`, not packed arrays; accepted by the lead's ruling 3. One flat array sized once per place would need the bake to write each piece's mesh count in the manifest.
- Read-only bases: new `PieceView` (`src/world/piece_view.gd`), which `PieceTable` now extends; `LoadedPlace.piece_view()` hands the ledger's one `PieceTable` (refilled in `hold`, emptied in `free_all`). `PlaceRenderView` gains `piece_mesh_rids` and `part_picture_rids`.
- A holder can still cast `PieceView` back to `PieceTable`; accepted by ruling 4. Handing `piece_view()` to the render bridge and Creature behaviour (src/app wiring) is story 022's (ruling 5).
- Test: `tests/integration/places/place_loader_piece_rids_test.gd` with `tests/support/factories/stacked_test_place.gd` (a loft stacked over the hall: 4 pieces, a 3-mesh part picture). All 3 tests were seen failing on their assertions with the recording and refill calls taken out (empty RID arrays, 0 fills, 0 pieces), then passing with them in.
- Runs on 4.7.2: the story's suite 3/3; `world` 662/662; `place_` 509/509; full `bash tests/run.sh` 4033/4033, exit 0, no leak lines; `render_check.sh` and `spine_check.sh` exit 0.
3. (After the build.) Godot has no packed RID array. The per-piece and per-part tables are sized once in `hold`. Each piece's `Array[RID]` is made once at its exact size at its cell's scene step, then made read-only. That meets "sized once, never grows". A flat array would need the bake to write mesh counts; that is not wanted now.
4. The read-only bases follow the project's narrow-base pattern. A cast back to the concrete class is not policed in GDScript, the same as every other narrow base.
5. Handing `piece_view()` to the render bridge and to creature behaviour is wiring in `src/app`. Story 022 does it, together with `PieceCuller`. Creature behaviour story 102 takes its own wire.
