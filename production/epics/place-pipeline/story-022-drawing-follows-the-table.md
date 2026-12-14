# Story 022: `PieceCuller` hides, when the eye changes piece, every cell mesh and part picture the eye piece's row rules out, through the rendering server, so a crowd one floor down costs nothing to draw

> **Epic**: Place pipeline
> **Status**: Done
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

- [x] **GIVEN** the stacked fixture (story 021) with 24 stand-in movers' pictures registered as part pictures on the lower floor and the eye on the upper floor, **WHEN** a frame is drawn, **THEN** the engine's draw call and primitive counters equal those of the same fixture with the lower floor and the crowd removed; **AND** with the eye over the grating, the crowd is drawn.
- [x] **GIVEN** a frame in which the eye stays in its piece, **THEN** `cull_step` makes one `piece_at`, one compare and no `instance_set_visible` call (counted through a server seam), and allocates nothing after the first frame.
- [x] **GIVEN** the eye crossing into another piece, **THEN** the calls made are exactly the instances of the pieces entering and leaving the row, and the step's time is recorded against row 14's proposed 0.3 ms (advisory until the benchmark runs).
- [x] **GIVEN** the eye at a point where `piece_at` gives -1, **THEN** the last piece is kept and nothing changes.
- [x] **GIVEN** a lift part travelling from a hidden piece into a drawn one, **THEN** its picture is shown in the frame its centre enters the drawn piece, and its body and collision were never touched.
- [x] **GIVEN** the render ban check (period rendering story 026), **WHEN** a script outside `piece_culler.gd` that calls `instance_set_visible` on a cell mesh or sets `visible` on a cell mesh node is planted, **THEN** the check fails naming the file and line.
- [x] **GIVEN** `is_drawn(piece)`, **THEN** it answers from the current row for every piece and is false for every piece with no place held.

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

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-14, 4053 passed)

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

---

## Lead rulings (2026-12-14, night)

1. Ownership: the code is the render bridge's (`src/render/piece_culler.gd`). It is written here and signed by the period-rendering lead, as the default says.
2. Wiring (story 076 ruling 5): this story hands `LoadedPlace.piece_view()` and `PlaceRenderView` to the render bridge in `src/app`, and steps `cull_step` once a frame after the camera is placed. The frame phase is the one where the one camera is written (period-rendering story 007).
3. The stacked fixture is story 076's `tests/support/factories/stacked_test_place.gd` (a loft over a hall), grown here with a grating and a lift if it lacks them. The draw counters come from `RenderingServer.get_rendering_info` in a test that draws real frames. If headless drawing gives zero counters, the test counts calls through the server seam and says so, and the counter half waits for story 077's CI picture run.

## Lead rulings after the first build (2026-12-14, night)

4. Frame order: the culler steps on the shown pose in `present`, before the light pool and the far switch. The camera is written from that same pose later in the same frame. That meets ruling 2's intent, which is to cull on the pose the frame draws.
5. `PartCentres`: `PartMover` (src/core/world_query/part_mover.gd) owns where parts are. This story wires PartMover, or a thin adapter over it, as the culler's `PartCentres` at App stage 10(b), so criterion 5 runs on the real mover and not only a fake. If PartMover has no per-part centre or move count yet, add the smallest read-only query to it and test it.
6. The wider ban rules are accepted:
   - `.visible`, `hide()` or `show()` anywhere in src/world and src/render, except piece_culler.gd and light_pool.gd;
   - any line reaching a mesh through `scene_of` or `part_picture`.
   The period-rendering lead signs them with this story. A later need for a third exception names itself in the ban check with its own reason.
7. Evidence: this is an Integration story, and culling is meant to change nothing on screen. The picture suite's gate_court views, drawn with the culler on in the full verify, are the observation. No separate screenshot is needed.

---

## Completion Notes

**Design.** `PieceCuller` (`src/render/piece_culler.gd`) extends `DrawnPieces`, so it is also the far switch's `FarRowSource` (ruling 1). It takes a place when the ledger's manifest is done and the piece table's `fill_serial` is current. It starts with every piece's bit set and places each part by its rest centre. On each step it makes one `piece_at` of the eye. When that is a new piece it copies the piece's row, and only the instances of pieces whose bit changed go through its inner `Server`, the one `instance_set_visible` call in src (rulings 1 and 6). Part pictures follow their part's piece. A travelling part is asked again only in a frame `PartCentres.move_serial` changed. -1 keeps the last eye piece. `RenderBridge.present` steps it on the shown pose, before the light pool and the far switch, and the camera is written from the same pose later in that frame (ruling 4). App stage 10(b) builds one culler over the ledger's `piece_view()` and `render_view()`. It hands that culler to the bridge (`hand_piece_culler`), as the far row source and to the light pool's `hand_drawn_pieces` (ruling 2). For ruling 5 it also hands a `PartMoverCentres` over stage 9's `PartMover`. That adapter keeps only the mover's two new read-only queries as `Callable`s, so render code holds no way to move a part. `PartMover` gained `move_count()` and `last_move_to(part_id, otherwise)`, both recorded in `move_part` with no registry change. A part's centre is its `local_box` centre carried by its last move, or by its `rest_transform` before any move.

**Fix found while testing `drawn_box`.** A single-room cell has no room boxes, so its piece gave the light pool no drawn box. A light just outside the drawn piece, whose reach crossed into it, would have been left unlit. `_take_boxes` now enters such a cell's `bounds`. `test_drawn_boxes_are_the_room_boxes_of_exactly_the_drawn_pieces` was seen failing before the fix (piece 4, cell `1_0`, missing).

**Files.** New: `src/render/piece_culler.gd`, `src/render/part_centres.gd`, `src/render/part_mover_centres.gd`; `tests/integration/places/place_drawing_follows_table_test.gd`, `tests/integration/render/render_bridge_steps_culler_test.gd`, `tests/unit/render/render_part_mover_centres_test.gd`; `tests/support/fakes/counting_piece_server.gd`, `counting_piece_view.gd`, `fake_part_centres.gd`. Edited: `src/render/render_bridge.gd`, `src/app/boot_stages.gd` (stage 10 takes the mover as an optional last argument), `src/app/app.gd` (passes it), `src/core/world_query/part_mover.gd`, `src/world/piece_view.gd`, `piece_table.gd`, `place_render_view.gd` (`fill_serial`, doc), `tools/ci/render_check.sh` (ruling 6's rules), `tests/integration/render/render_ban_check_test.gd`, `tests/support/factories/stacked_test_place.gd` (`make_layered()`), `tests/unit/world_query/world_query_parts_test.gd`, `tests/integration/app/app_builds_world_display_and_render_bridge_test.gd`.

**Tests.** The story file has 10 tests: criteria 1, 2, 3, 4, 5 (fake centres and the real `PartMover`) and 7, plus `row_serial`, `far_picture_wanted` and `drawn_box`. Criterion 6 is in the render ban check test. Also new: 3 bridge tests (one step a frame on the shown pose; order `cull`, light pool row read, far switch; none handed, and let go at teardown), 1 App test (stage 10(b) hands one culler to the bridge, the far switch and the light pool, over the ledger's views and App's `PartMover`), 4 adapter tests and 2 `PartMover` tests. Every new test was seen to fail on a deliberate break of the code under test, each restored from a copy.

**Step time.** 0.0251 ms a crossing, 29 instances, averaged over 200 crossings, against row 14's proposed 0.3 ms (advisory until the benchmark runs). A same-piece frame makes one `piece_at`, no server call, and adds no objects or static memory over 1,000 frames.

**Counters (ruling 3).** A headless run draws nothing, so `get_rendering_info` reads 0 draw calls. The calls are counted through the `PieceCuller.Server` seam (`CountingPieceServer`, which also passes each call on to the engine). From the loft, every hall mesh and all 25 hall part pictures (the crate and the crowd of 24) are hidden. Over the grating they are shown. A crossing names exactly the instances that enter or leave the row. The draw-counter half waits for story 077's picture run.

**Rulings applied.** 1 (extends `DrawnPieces`, handed as the far row source), 2 (wired in `src/app` at stage 10(b)), 3 (stacked fixture grown with a grating, a crowd and a lift; seam counts stand in for the draw counters), 4 (`present` steps on the shown pose before the light pool and far switch), 5 (`PartMoverCentres` over `PartMover`, two read-only queries added and tested), 6 (the wider ban rules in `render_check.sh`, two exceptions), 7 (see Evidence).

**Evidence (ruling 7), open.** `bash tests/picture/run_picture.sh` passed: 23 suites, exit 0, `places_gate_court` 58 checks. That suite does not draw with the culler on, though. It builds its bridge through `RenderRig`, instances the cell scenes itself and draws with its own camera. It has no ledger, no piece table and no `PieceCuller`, and no picture suite boots App. So the pass shows the culler wiring changed no picture, not that culling changes nothing on screen. Ruling 7's observation needs a ruling: either the gate_court picture suite loads through the ledger and steps a `PieceCuller` before each still (a test-support change), or the observation waits for story 077's culling picture run.

**Runs.** Import clean; the new tests pass; `world` 665/665, `place_` 519/519, `render` 331/331; `render_check.sh` and `spine_check.sh` exit 0; full `tests/run.sh` 4053/4053, exit 0, no leak line (crossing time 0.0250 ms in this run); `run_picture.sh` 23 suites passed.
8. Ruling 7 corrected after the build: the gate_court picture suite builds its own rig and never runs the culler, so it cannot show that culling changes nothing on screen. Its pass shows only that the wiring changed no picture. That observation is story 077's, which draws every baked place with the culler on and off from the same eyes, and 077 is built next. This story closes on its seam tests, with criterion 1's counter half and the on/off picture owed to 077.
