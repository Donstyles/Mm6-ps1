# Story 078: In the non-release marking mode a key turns culling off and on, and the owner can mark what vanished at that spot

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (the marking mode, `tools/` and `src/render/piece_culler.gd`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Decision 2: the non-release marking mode (ADR-0001 Decision 4, story 019) gains a key that turns culling off and on, so the owner can see a miss and mark it ("something vanished here"). The mark carries the eye's piece so the fix (an opening the script forgot, or more rays) can be found from it.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 2 ("Not conservative, and caught"); ADR-0001 Decision 4 (the marking mode)
**ADR Decision Summary**: ADR-0020 Decision 2: the bake writes, for each piece, the pieces and far forms seen from any eye in it, by rays: opaque builder triangles occlude (parts never do; every door counts open); eye samples every `pvs_eye_step` (2 m) on the rule-25 mesh at `eye_height` and at the jump rise, plus drop columns; `pvs_rays_per_sample` (1,024) rays on a fixed seeded spiral to `view_far_max`, marking every piece box crossed and the hit piece; rays through every opening on a `pvs_opening_step` (0.25 m) grid; a `pvs_guard` (4 m) guard; far forms marked by rays continued past the bound; one bit set a piece. Not conservative: misses are caught by the CI picture check and the marking mode's culling key. Reused while its hash (occluders, room boxes, openings, rule-25 mesh) is unchanged.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14)
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Non-release code is left out of release exports as story 019 does it.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: any code but `PieceCuller` changing a cell mesh's or part picture's visibility; `Node3D.visible` on them. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a non-release run in marking mode, **WHEN** the key is pressed, **THEN** every piece is drawn (draw calls equal the culling-off count of story 077's harness); pressed again, the eye's row applies again.
- [ ] **GIVEN** culling off, **WHEN** the owner makes a mark, **THEN** the mark's note is prefilled "something vanished here" and records the eye's piece and position.
- [ ] **GIVEN** a release export, **THEN** the key does nothing and the culling-off path is not reachable.
- [ ] **GIVEN** the fixture's grating view, **THEN** a retained screenshot of culling on and off is in `production/qa/evidence/`.

---

## Implementation Notes

- **Lead ruling needed:** which key. Default: the next free key in the marking mode's own bindings, listed with them.

---

## Out of Scope

- Applying marks to the layout: story 019.

---

## Files

- `src/render/piece_culler.gd (switch)`
- `the marking mode's key table`
- `tests/integration/places/place_culling_key_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_culling_key_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame of each state in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-019-apply-marks-and-marking-mode.md`
- Depends on: `production/epics/place-pipeline/story-022-drawing-follows-the-table.md`
- Unlocks: none
