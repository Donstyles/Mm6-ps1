# Story 022: `PieceCuller` hides, when the eye changes piece, every cell mesh and part picture the eye piece's row rules out, through the rendering server, so a crowd one floor down costs nothing to draw

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`src/render/piece_culler.gd`, held by the render bridge)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story); brief rewritten 2026-12-14 against ADR-0020

## Context

Rewritten 2026-12-14 against ADR-0020 Decision 3, which replaces this story's first brief (`visible` flags per room, movers hidden by cell). The render bridge's `PieceCuller` step runs once a frame in `f6_present`: the eye piece is `PieceTable.piece_at` of the shown eye position (ADR-0017), held when it gives -1; when it changes, the difference between the old and the new row is applied with `RenderingServer.instance_set_visible` on the instance RIDs story 076 collects into `PlaceRenderView`. Part pictures are hidden by the piece of their centre, a travelling part re-asked when it moves; bodies, motion and collision are untouched. `is_drawn(piece)` is the one question Figures, Combat presentation and `LightPool` ask. The engine's frustum culling still runs on what is left; `OccluderInstance3D` and `visibility_range_*` are not used.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 3 (and Decision 8's `PieceCuller` row); ADR-0002: The rendering path (amendment 2026-12-14, third); ADR-0008 (amendment 2026-12-14, `PlaceRenderView`); ADR-0013: Performance budgets
**ADR Decision Summary**: ADR-0020 Decision 3: each frame in `f6_present` the render bridge's `PieceCuller` takes the eye piece from the shown eye (held on -1) and, on a change, applies the difference of the two rows with `RenderingServer.instance_set_visible` on the RIDs the loader collected; part pictures by their piece; `LightPool` leaves unlit a light whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when no far-form bit and no open-air piece is in the row; sound is never culled; no other code changes a cell mesh's visibility.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14; ADR-0008 amended 2026-12-14; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `RenderingServer.instance_set_visible` was measured in 4.7.2 at 0.04 to 0.26 µs an instance (ADR-0020 V3), against 0.36 to 1.1 µs through `Node3D.visible`; check any other name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Foundation, Rendering (ADR-0002) and places; ADR-0020 Guidelines until the manifest carries them)**:
- Forbidden: any code but `PieceCuller` changing a cell mesh's or part picture's visibility; `Node3D.visible` on them. (ADR-0020 Guidelines)
- Forbidden: game rules reading `PieceCuller`; play reads `PieceTable` through `CreatureActivity`. Sound is never culled by the table. (ADR-0020 Guidelines)
- Required: `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after their first use; rows are copied into packed arrays made once. (ADR-0020 Guidelines)
- Required: the render bridge alone writes the camera and render state, once a frame in `f6_present`. (ADR-0002, ADR-0017)

---

## Acceptance Criteria

- [ ] **GIVEN** the stacked fixture (story 021) with 24 stand-in movers' pictures registered as part pictures on the lower floor and the eye on the upper floor, **WHEN** a frame is drawn, **THEN** the engine's draw call and primitive counters equal those of the same fixture with the lower floor and the crowd removed; **AND** with the eye over the grating, the crowd is drawn.
- [ ] **GIVEN** a frame in which the eye stays in its piece, **THEN** `cull_step` makes one `piece_at`, one compare and no `instance_set_visible` call (counted through a server seam), and allocates nothing after the first frame.
- [ ] **GIVEN** the eye crossing into another piece, **THEN** the calls made are exactly the instances of the pieces entering and leaving the row, and the step's time is recorded against row 14's proposed 0.3 ms (advisory until the benchmark runs).
- [ ] **GIVEN** the eye at a point where `piece_at` gives -1, **THEN** the last piece is kept and nothing changes.
- [ ] **GIVEN** a lift part travelling from a hidden piece into a drawn one, **THEN** its picture is shown in the frame its centre enters the drawn piece, and its body and collision were never touched.
- [ ] **GIVEN** the render ban check (period rendering story 026), **WHEN** a script outside `piece_culler.gd` that calls `instance_set_visible` on a cell mesh or sets `visible` on a cell mesh node is planted, **THEN** the check fails naming the file and line.
- [ ] **GIVEN** `is_drawn(piece)`, **THEN** it answers from the current row for every piece and is false for every piece with no place held.

---

## Implementation Notes

- **Lead ruling needed (ownership):** ADR-0020's "What the epics must build" lists `PieceCuller` under Rendering; this story was this epic's from the start and keeps it. Default: the code is the render bridge's (`src/render/`), written here, signed by the period-rendering lead; period rendering stories 032 to 034 depend on it.
- Repeat the first criterion on `high_burg` (story 060) when it exists.
- Build order: after stories 068, 021 and 076 although numbered before them.

---

## Out of Scope

- Which creatures think: Creature behaviour (ADR-0020 Decisions 5 to 7).
- Hiding figures and fight cards: the Figures and Combat presentation epics (ADR-0020 Decision 3 table, through `is_drawn`).
- `LightPool`'s hidden lights and the far picture's update switch: period rendering stories 032 and 033.

---

## Files

- `src/render/piece_culler.gd`
- `tests/integration/places/place_drawing_follows_table_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_drawing_follows_table_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame of the eye above the crowd and over the grating in `production/qa/evidence/` (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-021-room-visibility-table.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Depends on: `production/epics/place-pipeline/story-076-loader-records-piece-rids.md`
- Depends on: `production/epics/period-rendering/story-007-the-one-camera-written-last.md`
- Depends on: `production/epics/period-rendering/story-026-render-ban-checks.md`
- Unlocks: `story-077-culling-never-changes-the-picture.md`, `story-078-culling-key-in-marking-mode.md`; period rendering stories 032, 033

## Lead rulings (2026-12-14)

1. `PieceCuller` extends `DrawnPieces` (`src/render/drawn_pieces.gd`, period-rendering story 032), which extends `FarRowSource` (story 033). The bridge runs its `cull_step` before the light pool presents. `far_picture_wanted()` is true when the eye's row holds a far-form bit or an open-air piece. The App hands it to the bridge with `hand_far_row_source`.
