# Story 020: Blended ground, cut-out leaves and facing sprays are grounded too: each takes a mover's shadow and the torch's light like the ground

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Every world shader is grounded or plain, one shader a row (ADR-0002 Decision 5). Beside `spatial_env_baked` (story 015) three more are grounded through the same include: `spatial_env_blend` (two or three tiles running into each other, blended inside the shader, opaque), `spatial_env_cutout` (leaves, ivy, railings and standing cards cut by a threshold) and `spatial_env_sprite` (sprays of leaves turned to face the eye). Each must take the shadow and the torch as the ground does.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 5's table: `spatial_env_blend` grounded, takes the shadow and the light like any ground (light spike, L3: +24.3 and +26.4 in 255 under a torch); `spatial_env_cutout` grounded, the card and the ground seen through it take the shadow (0.547 and 0.562), the card takes a torch's light (+24.8); `spatial_env_sprite` grounded, takes a torch's light (+36.0) once its quad is wound with its front face to the eye, every light lighting it as if it faced the eye. Decision 10: cut-outs use `ALPHA_SCISSOR_THRESHOLD` and are never blended. Vertex colour carries the bake and in its alpha the sun flecks' weight; `UV2` the blend shader's weights and the sprite shader's offsets. Guidelines: filtering chosen in the shader (`filter_linear_mipmap` for world tiles); a sprite quad that takes light is wound front face to the eye.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `UV2` readable as a varying; the figures above were measured on llvmpipe (light spike L3; first form's reviewers for the cut-out's 0.547 and 0.562).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a world material is a `ShaderMaterial` on one of the project's shaders, each Grounded or Plain as Decision 5's table lists. (ADR-0002 D5)
- Required: cut-outs use `ALPHA_SCISSOR_THRESHOLD`. (ADR-0002 D10)
- Forbidden: never blend a cut-out. (ADR-0002 D10, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Decision 5's table (L3 and the reviewers' cut-out figures):*

- [ ] **GIVEN** a stand-in view with each of the three shaders under the light spike's torch, **WHEN** drawn, **THEN** the blended ground brightens by 24.3 and 26.4 in 255 on its two measured tiles, the cut-out card by 24.8 and the sprite by 36.0, each within 2; with nothing casting and no dynamic light each matches its forced-unshaded draw to 0 in 255.
- [ ] **GIVEN** a caster's shadow across a grounded cut-out card on `s` 1 ground, **WHEN** drawn with no haze, **THEN** the card keeps 0.547 and the ground seen through its holes 0.562 of their light, each within 0.02; a cut-out mover casts a shadow with its holes in it; a sprite quad wound back-face to the eye is caught by the check and fails it.

---

## Implementation Notes

- The tolerances (2 in 255, 0.02) are this story's, matching Validation 12's and Decision 7's; the record states the figures, not their tolerances. Lead may tighten.
- Each shader starts with its comment (what it draws, its texture reads, which surfaces use it).

---

## Out of Scope

- Story 021: plain shaders (water, falls, sky, glows). Story 028: imported textures and a far crown's outline on small mips (Validation 11).

---

## Files

- `src/render/shaders/spatial_env_blend.gdshader`, `spatial_env_cutout.gdshader`, `spatial_env_sprite.gdshader`
- `tests/picture/render_grounded_variants_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-020-grounded-variants/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots of each shader in light and shadow in `production/qa/evidence/period-rendering-story-020-grounded-variants/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_grounded_variants_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: none in this epic.
