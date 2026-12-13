# Story 077: In CI every baked place draws the same picture with `PieceCuller` on and off from every eye of its benchmark route and 500 seeded walkable eyes, and its worst view stays within the counts with culling on

> **Epic**: Place pipeline
> **Status**: Ready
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

- [ ] **GIVEN** every baked place, **WHEN** CI runs, **THEN** at every eye of its benchmark route and at 500 walkable eyes drawn from a seeded stream, the world picture with culling on equals the picture with it off, 0 pixels different.
- [ ] **GIVEN** a planted miss (one bit cleared in one row of a fixture), **THEN** the check fails naming the place, the eye and the missing piece.
- [ ] **GIVEN** the same seed, **THEN** the same 500 eyes are drawn on every run.
- [ ] **GIVEN** each place's worst view with culling on and the far picture included, **THEN** it is within 1,000 draw calls and 300,000 primitives, or the check fails naming the eye and the count.

---

## Implementation Notes

- A miss found is fixed by an opening the script forgot or by raising `pvs_rays_per_sample` for that place (ADR-0020 Decision 2).

---

## Out of Scope

- Real-card runs: ADR-0020 Verification Required 1, the measuring epic's.

---

## Files

- `tests/picture/places/culling_same_picture_test.gd`
- `tools/ci/culling_check.sh`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/picture/places/culling_same_picture_test.gd`, must exist and pass under the picture runner in CI.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-022-drawing-follows-the-table.md`
- Depends on: `production/epics/place-pipeline/story-039-long-sight-budgets-measured.md`
- Depends on: `production/epics/place-pipeline/story-076-loader-records-piece-rids.md`
- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md`
- Depends on: `production/epics/period-rendering/story-033-far-picture-viewport.md`
- Unlocks: none
