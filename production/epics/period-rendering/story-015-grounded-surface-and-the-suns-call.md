# Story 015: A grounded surface draws the plain picture until something casts on it, and a mover's shadow falls only where the bake found sun, fading with the haze

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Ground, floors, walls and stairs are grounded: shaded, with ambient light and highlights off, taking their light only through the shared `light()` of `env_ground_light.gdshaderinc` (ADR-0002 Decisions 5 and 7). In the sun's call that function lays the bake and the haze, and the mover's shadow only on the lit share `v_lit`, scaled by `s`, the baked share of sun per vertex. With nothing casting and no dynamic light, a grounded surface must draw exactly what an unshaded one would. The real `s` and bake come from ADR-0001 (Blocked); here the test geometry carries them, written by the fixture.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in. Art bible, "Only movers move the shadows" and "The place owns the light".
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 7's include, as its listing gives it: `v_sun = CUSTOM0.r` in `vertex()`; in `fragment()` `lit = min(tex * bake * 2.0, 1.0)`, `hazed = mix(lit, haze_colour, h)`, `albedo = max(hazed, 0.004)`, `ALBEDO = to_screen(albedo)`, `v_lit = to_light(lit) * (1.0 - h) / to_light(albedo)`, `v_base = 1.0 - v_lit`; in `light()`, for the sun, `DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut) * patch` with `cut = v_sun * (1.0 - ATTENUATION)` (the skirt and patch terms are story 018). Results of the shared function come back in `out` arguments. `CUSTOM0` as RGBA float, r is `s`. Decision 5: `spatial_env_baked`, `render_mode ambient_light_disabled, specular_disabled`. Pass lines: a mover on an upper floor or over `s` 0 ground changes 0 pixels; on open ground, no haze, a broad caster's full shadow keeps `shadow_keep` within 0.02. The shadow keeps 0.679 of the display luminance near the eye (h 0.12) and 0.988 at 30 m (h 0.52) (light spike, `l1`).
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. The real bake's `s`, haze colour and `shadow_keep` (ADR-0001, Proposed) are stood in by the fixture. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `ATTENUATION` carrying a directional light's shadow in `light()`, `LIGHT_IS_DIRECTIONAL`, `CUSTOM0` through a varying (not named in `fragment()` or `light()`): measured in 4.7.2, not in the pinned reference. Never `render_mode vertex_lighting` (it skips `light()`). The sun in the test is a `DirectionalLight3D` set to look C by hand (story 016 makes the bridge's code for it).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a grounded shader switches off ambient light and highlights and takes its light only through the shared `light()`; the bake and the haze are added in the sun's call. (ADR-0002 D5, D7)
- Required: the sun's split into `v_lit` and `v_base` keeps `to_light()`. (ADR-0002 D2)
- Forbidden: never the bake or haze through `EMISSION`; never `render_mode vertex_lighting`; never `shadow_keep` typed into a scene or knob. (ADR-0002 Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 3, Decision 7's pass lines, and the `l1` yardstick:*

- [ ] **GIVEN** a stand-in view with no mover and no dynamic light, **WHEN** drawn once with `spatial_env_baked` and once with every grounded shader forced unshaded, **THEN** the two pictures match to 0 in 255, and the `l1` yardstick holds (mean 0.000, max at most 1).
- [ ] **GIVEN** a box caster 3.2 m over ground with `s` 0, and the same caster on open ground with `s` 1 and no haze, `shadow_keep` set to (0.30, 0.32, 0.36), **WHEN** drawn, **THEN** the `s` 0 ground changes 0 pixels and the open ground's full shadow keeps `shadow_keep` of its light within 0.02 per channel, never darker; **AND** under haze the shadow keeps 0.679 of the display luminance at h 0.12 and 0.988 at h 0.52, each within 0.02.

---

## Implementation Notes

- `env_ground_light.gdshaderinc` holds the varyings (`v_sun`, `v_world`, `v_lit`, `v_base`, `v_tex`, `v_patch`), the shared fragment function and `light()`. This story writes the sun's branch; story 017 the dynamic light's; story 018 the patch and skirt (until then `patch` is 1 and the skirt term 0).
- The joined spike's `shaders/env_ground_light.gdshaderinc` is read for the comment lines written as code; not copied.
- The fixture writes `CUSTOM0` with `Mesh.ARRAY_CUSTOM_RGBA_FLOAT` shifted by `Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT`, and gba the place's haze colour.
- `shadow_keep` is a global the test sets (story 005 adds it); in game it comes from the manifest (story 029).

---

## Out of Scope

- Story 016: the shadow's look and edge. Story 017: dynamic lights. Story 018: patch and skirt. Validation 4 in a real place with a floor over a floor (Blocked, ADR-0001; EPIC.md).

---

## Files

- `src/render/shaders/env_ground_light.gdshaderinc`, `src/render/shaders/spatial_env_baked.gdshader`
- `tests/picture/render_grounded_surface_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-015-grounded-surface/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (the plain and grounded views, the caster over `s` 0 and `s` 1 ground) in `production/qa/evidence/period-rendering-story-015-grounded-surface/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_grounded_surface_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-014-screen-and-haze-includes.md`
- Unlocks: stories 016 to 020 of this epic.
