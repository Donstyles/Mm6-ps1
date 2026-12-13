# Story 021: Sky, water, falls, mist and a place's glows are plain: they take no light and no shadow, show what lies beneath, and draw in their fixed order

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Plain surfaces are `unshaded`: what changes on them is only what shows through or behind them (ADR-0002 Decision 5). Water, falls and mist blend over what is behind them; a place's glow cards add light of their own; the sky softens its own horizon and takes no haze. Blended surfaces are few and ordered by `render_priority`: water, then falls, then mist, then glows, then all fight cards (Decision 10; the cards are story 022).

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 5's table: `spatial_env_sky` plain, nothing casts on it or lights it; `spatial_env_water`, `spatial_env_fall` plain, they blend over what is behind them, and the shadow and the light show on the ground beneath (light spike, L3: all of water's +13.1 is the floor seen through it); a shot flying over water does not light its surface; `spatial_fx_glow` plain, adds light of its own. Decision 9: every shader but the sky's applies `env_haze`; a surface that adds light (a glow) is multiplied by (1 - h), never mixed toward the haze colour. Decision 10: a blended surface uses `blend_mix` or `blend_add` only, `depth_draw_never`; fixed `render_priority` order water, falls, mist, glows, then fight cards. Key Interfaces (Time in shaders): these animate, if at all, from `world_time`; whether they do is 4 Period rendering's and the art bible's to say.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready, with lead decision 10 (whether any of them animates).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: blending happens after the shader; Compatibility blends in display values (Decision 3). `render_priority` orders blended surfaces before the engine's distance sort.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a blended surface is plain, `blend_mix` or `blend_add`, `depth_draw_never`, in the fixed `render_priority` order: water, falls, mist, glows, then all fight cards. (ADR-0002 D10)
- Required: every shader in the world picture but the sky's applies `env_haze`; an additive surface multiplies by (1 - h). (ADR-0002 D9)
- Forbidden: never `TIME`; never a `WorldEnvironment` setting fog, glow, ambient light or tone mapping. (ADR-0002 Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Decisions 5, 9 and 10:*

- [ ] **GIVEN** a water quad over a grounded floor, **WHEN** a torch 1 m above is switched on, **THEN** all of the change under the water is the floor's seen through it (the same view with the floor removed changes 0 pixels), and a caster's shadow on the floor shows through the water; the sky quad changes 0 pixels under the torch and the shadow.
- [ ] **GIVEN** water, a fall, mist and a glow card overlapping on one line from the eye in every depth order, **WHEN** drawn, **THEN** they always draw in the order water, falls, mist, glows; **AND** a glow card at h 0.5 is within 2 in 255 of the same card in clear air multiplied by (1 - h), never greyed toward the haze colour.

---

## Implementation Notes

- No shader here animates until lead decision 10 says which do (4 Period rendering has no GDD). If one does, it reads `world_time` wrapped (story 009), and Validation 22's held-world check is added to its story.
- The camera's clear colour (the place's far haze colour) is set from the manifest (story 029, Blocked); here the test sets it.
- Mist is drawn by `spatial_env_fall` or its own material on it; the record gives two shader names for three rows. Keep the two shaders and give mist its own `render_priority` value.

---

## Out of Scope

- Story 022: fight cards and their priority. A burst behind a waterfall (Decision 10's known limit), judged by `art-director` with the first waterfall a fight can happen behind (not in this epic's stand-ins).

---

## Files

- `src/render/shaders/spatial_env_sky.gdshader`, `spatial_env_water.gdshader`, `spatial_env_fall.gdshader`, `spatial_fx_glow.gdshader`
- `src/render/render_priorities.gd` (the fixed order, one place)
- `tests/picture/render_plain_surfaces_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-021-plain-surfaces/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (water over a lit and shadowed floor, the four overlapping, a glow in haze) in `production/qa/evidence/period-rendering-story-021-plain-surfaces/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_plain_surfaces_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md`
- Unlocks: `production/epics/period-rendering/story-022-fight-cards-order-and-haze.md`

## Lead carry-overs (2026-12-14)

- **Story 018, ruling 4:** every shader that includes `env_ground_light.gdshaderinc` writes `v_patch` and `v_skirt` (`tests/integration/render/render_ground_light_varyings_test.gd`).
- **Story 019, ruling 2:** if this story edits `env_ground_light.gdshaderinc`, copy both planted fixtures again (`tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc` and `env_ground_light_patch_without_one_minus_s.gdshaderinc`) and plant their faults again. The drift check in `tests/picture/render_shadow_tone_bound_picture.gd` names the first line that differs.
- **Story 020, ruling 6:** the sun flecks (the look test's `env_dapple`, read from vertex colour alpha) are built here for every grounded shader at once, `spatial_env_baked`, `spatial_env_blend`, `spatial_env_cutout` and `spatial_env_sprite` included, with a picture check that the flecks never lift a shadow past its keep.
- **Story 020, sign-off:** keep a still of a spray and a card standing in flecked shade.
