# Story 015: A grounded surface draws the plain picture until something casts on it, and a mover's shadow falls only where the bake found sun, fading with the haze

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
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

**Status**: [x] Created, awaiting art-director sign-off in `evidence.md` (not written by this run)

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-014-screen-and-haze-includes.md`
- Unlocks: stories 016 to 020 of this epic.

---

## Completion Notes

Built (2026-12-13): the sun's branch in `src/render/shaders/env_ground_light.gdshaderinc` (`v_sun`, `v_lit`, `v_base`, `global uniform vec3 shadow_keep`, `ground_prepare_sun()`, and `light()` with `cut = v_sun * (1 - ATTENUATION)`; `ground_prepare()` kept for story 017's fixtures; patch factor 1 and skirt 0 until story 018), the new `src/render/shaders/spatial_env_baked.gdshader`, fixtures `tests/fixtures/render/baked_mesh.gd` (writes `s` and the room haze colour in CUSTOM0, the bake as vertex colour) and `spatial_test_baked_unshaded.gdshader`, and `tests/picture/render_grounded_surface_picture.gd` (30 checks, PASS). `spatial_test_ground_light_vertex.gdshader` and `views/torch_corridor_view.gd` gained the sun and a baked shade of 0.30; `torch_corridor` re-kept with a reason. `tests/picture/run_picture.gd` was edited (two settle frames after a view is freed, and the bridge now uses the engine's real global writer, since a recording writer left `shadow_keep` unadded and the engine warned).

Seen failing first (before the include and shader existed): `ERROR: Cannot load shader: res://src/render/shaders/spatial_env_baked.gdshader`; `SHADER ERROR: Unknown identifier in expression: 'v_sun'.`; `PICTURE FAIL the grounded corridor differs from the unshaded one by up to 131 in 255 (wanted 0)`; `PICTURE FAIL the l1 yardstick fails: mean 39.149, max 131`; `PICTURE FAIL render_grounded_surface: 26 of 28 checks failed`.

Measured (llvmpipe, Compatibility): grounded against unshaded corridor mean 0.000, worst 0. Box 3.2 m over `s` 0: 0 pixels changed. Open `s` 1 ground, no haze: the full shadow keeps 0.298 0.320 0.361 of the LIGHT (shadow_keep 0.30 0.32 0.36), 0.576 0.596 0.631 of the display value. Under haze the display ratio is 0.630 0.647 0.668 at h 0.12 and 0.799 0.818 0.810 at h 0.52, against the ADR formula worked in the test 0.630 0.648 0.667 and 0.796 0.812 0.804. Torch corridor far floor 78 69 50, end wall 137 85 33 (above the crush). Receding floor 0 to 400 m: worst row step 1.07 in 255; the torch at 40 m adds 16.6 hazed against 19.6 clear (h 0.236).

Deliberate breaks, each caught, then restored: `cut` without `v_sun` (box over `s` 0 changed pixels, worst 86); `v_base` left out of the sum (plain picture off by 90, haze ratios fail); `shadow_keep` replaced by 0 (shadow keeps 0.000, never-darker fails). NOT caught: swapping `to_light` for `engine_light` in the `v_lit` split (the suite still passed; the two curves differ by under the 0.02 tolerance on the test's mid-grey ground and the plain-picture check is blind to it because h is small). A darker ground or a larger h would catch it; not added.

Stills: `production/qa/evidence/period-rendering-story-015-grounded-surface/` (12 PNGs and stamp.txt, drawn views on a named near-black background; written only with `-- --stills` run through godot directly, since `run_picture.sh` passes its trailing arguments to the engine, not to the suite). Looked at: the torch corridor (far end is a dark baked shade, not black), the receding floor, the caster stills.

Lead ruling needed:
1. The ADR's 0.679 (h 0.12) and 0.988 (h 0.52) cannot be reproduced: the light spike's ground, haze and shadow_keep are not in the record, and with one ground and one `shadow_keep` the two figures are not both reachable from the formula. The suite checks the same property worked from the ADR formula with production figures (within 0.02, agreement 0.003) and prints the ADR figures.
2. "Keeps `shadow_keep` of its light" is read in LIGHT (the sRGB curve of the output), as Compatibility multiplies light and encodes; in display values the same shadow keeps 0.576, not 0.30. The story's wording ("of its light") is followed.
3. The room colour from the vertex is mixed in by h directly (ruling 2 of story 014). The receding floor therefore carries each edge's distance tone in its vertices, as the bake would write it; how the bake writes it is ADR-0001's.
4. A torch 1 m over a pale sunlit floor (strength 1) clips to 255 255 255 (sun alone 190 182 168). Per the art-director this is a design call for the lead on torch brightness in daylight, not a shader fix.
5. The 40 m torch pool is faint in the receding-floor still (the check is numeric); art-director to judge.
6. A static world mesh must have casting off (`SHADOW_CASTING_SETTING_OFF`), or it shadows itself under the sun; the loader (ADR-0001) must do this.
7. The unused first form of `spatial_test_ground_light_vertex` is gone (story 017's torch view only used it). Story 017's `render_dynamic_light_picture` still passes unchanged.
8. Art-director sign-off is owed: Status stays In Review.

## Lead rulings (2026-12-14)

1. **The ADR's 0.679 and 0.988 shadow figures** came from the spike's own ground, haze and keep, which the record does not keep. Checking the same property against the ADR formula, worked in the test, is accepted (as story 017's ruling 2); the ADR figures are printed as information.
2. **`shadow_keep` is read in light (0.30)**, not in display value (0.576). Shader maths is in light; accepted.
3. **A torch 1 m over a pale sunlit floor clips to white.** Accepted for now: a torch in daylight is a design call for 11 Spells and schools (it may dim the party light by the place's daylight). Written here for that system; the art-director judges the still.
4. **The uncaught break** (`to_light` swapped for `engine_light` in the `v_lit` split) is owed a check: story 019 (never past the shadow's keep) adds a case on a dark bake where the two differ, as story 017 did for `v_tex`.
5. **Static world meshes cast no shadow;** the loader sets it (ADR-0001, Blocked). Recorded for the loader's story.
6. The lead looked at the re-kept `torch_corridor`: the far end falls to a dark shade, not black, and the torch pool still reads. Art-director sign-off owed; In Review.
7. **Edits outside the story's files** (`tests/picture/run_picture.gd`: two settle frames and the engine's real global writer; story 017's vertex fixture gains the sun branch): accepted.
8. **Art-director sign-off (2026-12-14): SIGNED OFF** in `production/qa/evidence/period-rendering-story-015-grounded-surface/evidence.md`. The torch clipping to white in daylight is accepted for now, with a rule owed to 11 Spells and schools: in a sunlit place the party's light never takes any colour channel to 255, and on sunlit Mortar it stays a faint warm lift, red above blue at the pool's centre. Story Complete.
