# Story 019: A mover, its skirt and its patch together never take a point below `shadow_keep` of each light's own pass, and two broken includes fail the check

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`cut` is at most `s` and `v_patch` at most 1 - `s`, so the product of the shadow and the patch never goes below `shadow_keep` (ADR-0002 Decision 7, "Never darker than the shadow tone"). The bound is per light: Compatibility draws the shadowed sun in a pass of its own and adds the passes as display values, so each pass keeps its own share and the pixel's sum can fall a little short. Validation 25 checks each pass on its own and proves the check can fail with two planted faults.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Validation 25, as written: rendered with the production include under Compatibility at s 0, 0.5 and 1 with the sun alone and at s 0 under the torch, a figure with its skirt at strength 0.7 and its patch at 1.0, at h 0, no ambient light and no emission. Frames A without the figure and B with it; with the sun alone each ground pixel of B is at least `to_display(shadow_keep x to_light(A))` within 1 in 255. Under the torch, S (torch hidden, no figure) and T (torch hidden, figure): the sun's pass T at least `to_display(shadow_keep x to_light(S))`; the torch's pass B - T at least `to_display(shadow_keep x to_light(A - S))`; within 2. No channel of A at 255 (a clipped pixel is reported, not judged). The whole-pixel shortfall under the torch is written down and is no more than Decision 7's worked figure for the run's `shadow_keep` plus 1 (about 5.5 in 255 at 0.30). Two fixtures must fail: (1) `v_patch` without its `(1 - s)` fails the sun line at s 1 and 0.5; (2) the patch applied twice in the dynamic light's call fails the torch's pass.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: Compatibility's pass rule (a shadowed light in a pass of its own, passes added as display values): measured (light spike, `probe6`); the real-card kit ran this check (B7) on the owner's card against an earlier whole-pixel line.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Forbidden: never darken a point past `shadow_keep` (the patch and skirt included). (ADR-0002 Guidelines)
- Test rule: a regression test is watched failing before the fix. (test-standards)

---

## Acceptance Criteria

*From ADR-0002 Validation 25:*

- [ ] **GIVEN** the production include and a stand-in figure with skirt 0.7 and patch 1.0, `shadow_keep` (0.30, 0.32, 0.36), h 0, **WHEN** frames A, B, S and T are drawn at s 0, 0.5 and 1 with the sun alone and at s 0 under the torch, **THEN** every ground pixel meets its line (sun alone within 1 in 255; each pass under the torch within 2), clipped pixels are reported and not judged, and the whole-pixel shortfall under the torch is written into the evidence and is no more than Decision 7's worked figure plus 1.
- [ ] **GIVEN** fixture (1), the include with `v_patch` taken without `(1 - s)`, and fixture (2), the patch applied twice in the dynamic light's call, **WHEN** the same check runs on each, **THEN** (1) fails the sun line at s 1 and 0.5 and (2) fails the torch's pass, each naming the frame and the worst pixel.

---

## Implementation Notes

- The two fixtures are copies of the include under `tests/fixtures/render/`, each with its one planted change; never a switch in the production include.
- `to_display()` is `to_light()`'s inverse, written once in `tests/support/picture_measure.gd`.
- "A patch left out of that call cannot fail this line" (the record): Criterion 16 (b)'s share under the torch (story 018) catches it.

---

## Out of Scope

- Story 018: the patch's own shape and the skirt. A real figure (ADR-0014, Blocked).

---

## Files

- `tests/picture/render_shadow_tone_bound_picture.gd`
- `tests/fixtures/render/env_ground_light_patch_without_one_minus_s.gdshaderinc`, `tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc`
- `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained frames A, B, S, T at each `s` and the run's figures in `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/` with `technical-director`'s sign-off on the figures in its `evidence.md`; `tests/picture/render_shadow_tone_bound_picture.gd` passing under `bash tests/picture/run_picture.sh`, with both fixtures seen failing.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-018-shade-patch-and-skirt.md`
- Unlocks: none in this epic.
