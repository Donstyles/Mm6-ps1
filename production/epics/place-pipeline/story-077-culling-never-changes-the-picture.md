# Story 077: In CI every baked place draws the same picture with `PieceCuller` on and off from every eye of its benchmark route and 500 seeded walkable eyes, and its worst view stays within the counts with culling on

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tests/picture/`, `tools/ci/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The table is sampled, not conservative (ADR-0020 Decision 2): this check is how a sampling miss is caught before the owner sees one. It runs on the software renderer under Xvfb with Compatibility (period rendering story 013's runner, `tests/picture/`). It also re-runs story 039's worst-view count with culling on and the far picture included (ADR-0020 Validation 2).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 2 ("Not conservative, and caught") and Validation 1 and 2; ADR-0013 Decision 5
**ADR Decision Summary**: ADR-0020 Decision 2: the bake writes, for each piece, the pieces and far forms seen from any eye in it, by rays: opaque builder triangles occlude (parts never do; every door counts open); eye samples every `pvs_eye_step` (2 m) on the rule-25 mesh at `eye_height` and at the jump rise, plus drop columns; `pvs_rays_per_sample` (1,024) rays on a fixed seeded spiral to `view_far_max`, marking every piece box crossed and the hit piece; rays through every opening on a `pvs_opening_step` (0.25 m) grid; a `pvs_guard` (4 m) guard; far forms marked by rays continued past the bound; one bit set a piece. Not conservative: misses are caught by the CI picture check and the marking mode's culling key. Reused while its hash (occluders, room boxes, openings, rule-25 mesh) is unchanged. ADR-0020 Decision 3: each frame in `f6_present` the render bridge's `PieceCuller` takes the eye piece from the shown eye (held on -1) and, on a change, applies the difference of the two rows with `RenderingServer.instance_set_visible` on the RIDs the loader collected; part pictures by their piece; `LightPool` leaves unlit a light whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when no far-form bit and no open-air piece is in the row; sound is never culled; no other code changes a cell mesh's visibility.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility on Mesa llvmpipe under Xvfb, as every ADR-0020 probe ran; counts are exact on the software renderer.

**Control Manifest Rules (Foundation, places and Test Rules ("picture test"); ADR-0020 Guidelines)**:
- Forbidden: any code but `PieceCuller` changing a cell mesh's or part picture's visibility; `Node3D.visible` on them. (ADR-0020 Guidelines)
- Required: picture tests live in `tests/picture/` with their own xvfb runner. (manifest Test Rules, "picture test")

---

## Acceptance Criteria

- [x] **GIVEN** every baked place, **WHEN** CI runs, **THEN** at every eye of its benchmark route and at 500 walkable eyes drawn from a seeded stream, the world picture with culling on equals the picture with it off, 0 pixels different.
- [x] **GIVEN** a planted miss (one bit cleared in one row of a fixture), **THEN** the check fails naming the place, the eye and the missing piece.
- [x] **GIVEN** the same seed, **THEN** the same 500 eyes are drawn on every run.
- [x] **GIVEN** each place's worst view with culling on and the far picture included, **THEN** it is within 1,000 draw calls and 300,000 primitives, or the check fails naming the eye and the count.

---

## Implementation Notes

- A miss found is fixed by an opening the script forgot or by raising `pvs_rays_per_sample` for that place (ADR-0020 Decision 2).

---

## Out of Scope

- Real-card runs: ADR-0020 Verification Required 1, the measuring epic's.

---

## Files

- `tests/picture/places/culling_same_picture.gd` (renamed by ruling 6)
- `tools/ci/culling_check.sh`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/picture/places/culling_same_picture.gd` (renamed by ruling 6), must exist and pass under the picture runner in CI.

**Status**: [x] Created and passing (`bash tools/ci/culling_check.sh`, 2026-12-14, 501 eyes, 0 pixels)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-022-drawing-follows-the-table.md`
- Depends on: `production/epics/place-pipeline/story-039-long-sight-budgets-measured.md`
- Depends on: `production/epics/place-pipeline/story-076-loader-records-piece-rids.md`
- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md`
- Depends on: `production/epics/period-rendering/story-033-far-picture-viewport.md`
- Unlocks: none

---

## Lead rulings (2026-12-14, night)

1. Story 039 (benchmark routes) is not built. Until it is, the eyes are each place's arrival eye plus the 500 seeded walkable eyes. 039 adds its route's eyes to this check.
2. Period rendering story 033 (the far picture) is not built. Until it is, the check compares the world picture only, and the worst-view counts leave out the far picture. 033 adds both halves.
3. This story is the observation story 022 owes (022 ruling 8). The picture is drawn through the real loader, PieceTable and PieceCuller, the same path the game takes, not a rig that skips them.
4. Draw counts come from `RenderingServer.get_rendering_info` in the picture runner's drawing mode. If they read zero there, criterion 4 is recorded as owed to a run with a real device, and the same-picture half stands alone.
5. Run time: if 500 eyes times two pictures per place takes more than 5 minutes in CI, the eye count becomes a knob in `tools/place/data/`. CI runs it at a count that fits, and the full 500 run in a nightly job. The figures go in the story's Completion Notes.
6. (After the first build.) The check is the SceneTree script `tests/picture/places/culling_same_picture.gd`, not `*_test.gd`, because the unit runner would report a SceneTree script as broken. `tools/ci/culling_check.sh` runs it, and the lead's verify calls it beside the picture run.
7. The repository's CI workflow has no picture step and no virtual display. Adding one (xvfb and mesa) is devops work recorded as a follow-up. Until then, the picture run and this check run in the lead's verify before every push.
8. The eyes stand on the `small` navigation mesh, because the rule-25 walked mesh is not kept after the bake.
9. Not covered here: the light pool, the bridge sun and figures. A culled piece's light or shadow reaching a figure belongs to period rendering stories 032 to 034, which build the light pool's hidden lights.

---

## Completion Notes (2026-12-14)

**Files**
- `tests/picture/places/culling_same_picture.gd`: the SceneTree check (ruling 6).
- `tests/support/fakes/culling_switch_piece_view.gd`: a `PieceView` over the ledger's real one that switches one real `PieceCuller` between the baked table and an all-bits row, and plants a miss.
- `tools/ci/culling_check.sh`: runs the check under `xvfb-run` with the project's renderer (Compatibility on llvmpipe), launched as `tests/picture/run_picture.sh` launches its suites.

**Design.** Every place is baked by `tools/bake_all.gd --out-root user://culling_check`, read by `PlaceCatalog` and loaded with `ThreadedPlaceFiles` through the real `LoadPlaceTask` into `PlaceHarness`'s ledger (ruling 3). One real `PieceCuller` over `CullingSwitchPieceView` drives the drawing; culling off is an all-bits row under a stand-in eye piece, culling on is the baked table. Each eye is drawn off then on into a 960x540 harness viewport and compared pixel for pixel (0 allowed). A differing eye is searched: each hidden piece is drawn back alone and the ones that change the picture are named. The eyes are the arrival eye (ruling 1) plus seeded eyes on the `small` nav mesh (ruling 8), area-weighted, raised by `pvs_eye_height`, with seeded yaw and pitch; the list is drawn twice and compared, and its fingerprint printed. The world picture only, no far picture (ruling 2). Draw counts come from `RenderingServer.get_rendering_info` (ruling 4).

**Fixes on the first run.** The script used `PlaceHarness` from `_initialize`, before the root Window enters the tree (`get_tree()` null in `step`); `_run` now awaits one `process_frame` first. Added a note of how many piece pairs the baked table hides.

**Results (two full runs, 500 eyes, seed 77).**
- gate_court: 501 eyes drawn off and on, 0 differed. Both runs PASS, 517 checks.
- Fingerprint 2ddebf820f05c067 in both runs (5-eye runs: -46734ea1057903d in both).
- Planted miss (piece 0's own bit cleared in its own row) caught: "gate_court: eye 0 (arrival, at (15.00, 0.33, 47.50) looking at (23.13, 0.33, 41.67), piece 0): culling on differs from off by 287127 pixels; missing: piece 0 (cell 0_0, room outside)".
- No visibility miss found; no knob changed.
- Finding: gate_court has 3 pieces and its table hides 0 of 9 piece pairs, so culling hides nothing there and criterion 1 holds trivially for it. The check will bite on the first place whose table clears bits.

**Run time.** 55 s wall a run: bake 30.5 s, 501 eyes on and off 23 s. Well under ruling 5's 5 minutes, so no eye-count knob was added; CI runs the full 500. `CULLING_EYES` overrides the count for local runs.

**Counts (criterion 4, culling on, world picture only).** Worst view: 5 draw calls and 78,796 primitives at the arrival eye, within 1,000 and 300,000. The counters read non-zero under xvfb/llvmpipe, so criterion 4 is judged here, not owed.

**Rulings applied.** 1: arrival eye plus 500 seeded eyes, no route. 2: world picture only, counts without the far picture. 3: real loader, PieceTable and PieceCuller. 4: counters non-zero, judged. 5: 55 s, no knob. 6: SceneTree script, run by `tools/ci/culling_check.sh`. 7: not in the CI workflow; runs in the lead's verify. 8: `small` nav mesh. 9: lights, bridge sun and figures not covered.

**Other checks.** `bash tools/ci/spine_check.sh .` exit 0. `bash tests/run.sh`: 4053 passed, 0 failed, 454 suites.
10. (After the run.) The check passes on gate_court at 0 pixels over 501 eyes. But gate_court's baked table hides 0 of 9 piece pairs, so it hid nothing and the pass proves only the harness. The planted miss proves the check can fail. A pass that means something needs a baked place whose table hides pieces: story 090 adds a small layered proving place that CI bakes, and this check runs on it. Criteria 1 and 3 are marked done for the check itself. What they prove on a hiding place is 090's.
11. The counters read non-zero under xvfb with llvmpipe, so criterion 4 is judged in this run: the worst view is 5 draw calls and 78,796 primitives, at the arrival eye.
