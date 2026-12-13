# Story 018: In shade a figure keeps a soft patch at its feet, in sun a skirt widens its shadow's rim, both read from `mover_feet` and both readable as nothing when switched off

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3 (first casting figure)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Where the sun does not reach, a figure would float; so a soft dark patch is drawn at its feet. In sun the engine's soft edge is narrow round a thin body, so a soft ellipse along the sun widens the rim (ADR-0002 Decision 7; the sizes per kind are ADR-0014's). Both are applied in `light()`, never on `ALBEDO`, from the 16 by 4 `mover_feet` texture that `MoverFeet` writes. The figures that write it are Blocked (ADR-0014); here the test writes `MoverFeet` with the record's own figures (a 1.8 m figure, patch strength 0.85) under a stand-in caster.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Art bible, "Only movers move the shadows".
**Requirement**: none of this module's own. Serves `TR-feedback-009` (a creature grounded in shade) through Figures.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 7: `v_patch = (1.0 - v_sun) * strongest over the listed figures of strength * ellipse(r) * height(|dy|) * smoothstep(0.5, 0.9, n_world.y)`, ellipse `1 - smoothstep(0.3, 1.0, r)`, height `1 - smoothstep(0.05, patch_reach_h, |dy|)`, n.y signed (a ceiling takes none); `v_skirt` the strongest skirt ellipse x height x skirt strength, 0 where `v_sun` is 0 or `skirt_on` 0; in the sun's call `cut = max(v_sun * (1.0 - ATTENUATION), v_sun * v_skirt)`; `patch = mix(vec3(1.0), shadow_keep, v_patch)` multiplies the sun's lit share and each dynamic light's share. The include skips the patch's loop when `patch_on` is 0 or `s` is 1, and the skirt's when `skirt_on` is 0 or `s` is 0; the loop stops at `mover_count`. A shader that defines `NO_PATCH` has none. Validation 16 (b): with no haze, a 1.8 m figure in shade with strength 0.85 keeps 0.41 of the light (red) 0.15 m before its feet within 0.03, 1.000 at 0.60 m; 0 pixels changed where `s` is 1; under the torch the patch darkens the torch's light by the same share (red within 0.03 of 0.41 at 0.15 m).
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. The figures' patch and skirt sizes per kind (ADR-0014, Proposed) are stood in by the record's own test figures. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: a global `sampler2D` read with `texelFetch` inside `light()`'s inputs: measured (shadow spike); this is the one place a shader reads a texture in a loop.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: the shade patch in `light()`; the patch loop stops at `mover_count` and reads nothing when `shade_patch` and `shadow_skirt` are off. (ADR-0002 D7, Guidelines)
- Forbidden: never the patch on `ALBEDO`; never darken a point past `shadow_keep`. (ADR-0002 Guidelines)
- Guardrail: per pixel, with patch and skirt on, at most 64 texel reads. (ADR-0002 Performance Implications)

---

## Acceptance Criteria

*From ADR-0002 Validation 16 (b) and Decision 7 (the switches, the ceiling, the skirt only in sun):*

- [ ] **GIVEN** a stand-in caster 1.8 m tall on grounded ground with `s` 0, its patch written through `MoverFeet` at strength 0.85, no haze, **WHEN** drawn, **THEN** the floor keeps 0.41 of its light (red) 0.15 m before the feet within 0.03 and 1.000 at 0.60 m; on ground with `s` 1 the patch changes 0 pixels; under a torch the torch's added light keeps 0.41 (red) within 0.03 at 0.15 m; a ceiling over the figure takes no patch.
- [ ] **GIVEN** the same caster in sun (`s` 1) with a skirt written at strength 0.7, **WHEN** drawn, **THEN** the darkened area round the shadow is wider than with `skirt_on` 0 while the darkest point is unchanged within 0.02; on `s` 0 ground the skirt changes 0 pixels; **AND** with `shade_patch` and `shadow_skirt` both off the picture matches the no-figure-listed picture to 0 in 255.

---

## Implementation Notes

- The loop and the ellipse read the row layout of story 004 exactly; `mover_count` bounds the loop.
- The cost criterion (Validation 16 (a), the gorge walk on a real card) is Blocked with the first build; the real-card kit already measured +0.019 ms (patch) and +0.007 ms (skirt) on the owner's card.
- Signed `n_world.y` from `INV_VIEW_MATRIX * NORMAL`, as the listing writes it.

---

## Out of Scope

- Story 019: the shadow-tone bound with its failing fixtures. Figures' choice of the 16 nearest casting figures and their sizes (ADR-0014, Blocked). Validation 16 (c) in a dark covered part (Blocked; EPIC.md).

---

## Files

- `src/render/shaders/env_ground_light.gdshaderinc`
- `tests/picture/render_shade_patch_and_skirt_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-018-patch-and-skirt/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (patch in shade, patch under the torch, skirt in sun, both off) in `production/qa/evidence/period-rendering-story-018-patch-and-skirt/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_shade_patch_and_skirt_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-004-mover-feet-writes-its-rows.md`, `story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: `production/epics/period-rendering/story-019-never-past-the-shadow-tone.md`; Figures' shade (`production/epics/figures/EPIC.md`, Blocked on ADR-0014).
