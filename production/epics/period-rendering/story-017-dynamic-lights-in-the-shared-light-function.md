# Story 017: A dynamic light adds its light through the shared `light()`: a light of strength 1 lights a 0.5 grey floor 1 m below to 127, and it lights the colour under the haze, never the haze

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2 (the party's torch)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built; art-director sign-off owed)

## Context

The owner ruled that a torch and the lights of spells and shots must light the world, without shadows (ADR-0002 Context). Each is an `OmniLight3D` lit per pixel by the project's own `light()`: the non-directional branch adds `LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex * patch` (Decision 7), where `v_tex` is the texture's share before the haze, worked out with `engine_light()`. So `light_strength` 1.0 lights a surface 1 m away, facing it, as brightly as the sun does.

**GDD**: `design/gdd/combat-presentation-and-feedback.md` rule 10a and formula 9a (through ADR-0002); system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-006` (moving lights light the world), whose story lives in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 7: the dynamic light's branch of `light()` as listed, `facing = max(dot(NORMAL, LIGHT), 0.0)`, `v_tex = engine_light(tex) * (1.0 - h) / engine_light(albedo)`. Decision 9: a dynamic light lights the colour before the haze takes it, and the haze is not lit: one omni light 1 m over the floor adds 120.5 in 255 at 5 m with haze and 126.0 without, 22.9 against 40.9 at 40 m, and nothing where the haze is whole (light spike, L1). Key Interfaces: `light_energy = light_now`, `dyn_gain` 1.0, `omni_attenuation` 1.0. Validation 12: energy 1, white, range 10, 1 m straight over a 0.5 grey floor with no bake shows 127 in 255 within 2; with colour (1, 0.86, 0.68), 127, 108, 84 within 2; kept as a test.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `LIGHT_COLOR` is the light's colour through the sRGB curve times energy times PI, and the omni fall-off `max(1 - (d / omni_range)^4, 0)^2 x d^(-omni_attenuation)`: measured in 4.7.2 (light spike, `probe`), not in the pinned reference.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a share that scales a dynamic light's added light uses `engine_light()`. (ADR-0002 D2)
- Required: dynamic lights are `OmniLight3D` with shadow off, `omni_attenuation` 1.0. (ADR-0002 D4)
- Forbidden: never per-vertex lighting, a dynamic light with a shadow, or a `SpotLight3D`. (ADR-0002 D4, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 12 and Decision 9 (L1):*

- [ ] **GIVEN** an `OmniLight3D` of energy 1, white, range 10, shadow off, 1 m straight over a 0.5 grey grounded floor with no bake, **WHEN** drawn under Compatibility, **THEN** the floor under it shows 127 in 255 within 2; with colour (1, 0.86, 0.68) it shows 127, 108, 84 within 2.
- [ ] **GIVEN** the same light 1 m over a baked, hazed floor, **WHEN** drawn, **THEN** it adds 120.5 in 255 at 5 m with haze and 126.0 without, 22.9 against 40.9 at 40 m, each within 2, and adds nothing where the haze is whole.

---

## Implementation Notes

- This story writes the non-directional branch of `light()` in `env_ground_light.gdshaderinc` and its `v_tex`; `patch` stays 1 until story 018.
- The light in the test is made by the test (the `LightPool` of story 012 makes them in game; the two are independent).
- Both checks are kept as a picture-test suite (the record says "kept as a test").

---

## Out of Scope

- Story 012: which lights exist. Story 030: which rooms a light reaches (Blocked). Validation 13 (b) in a real place (Blocked; EPIC.md).

---

## Files

- `src/render/shaders/env_ground_light.gdshaderinc`
- `tests/picture/render_dynamic_light_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-017-dynamic-light/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (white light, warm light, the hazed floor near and far) in `production/qa/evidence/period-rendering-story-017-dynamic-light/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_dynamic_light_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created and passing: `tests/picture/render_dynamic_light_picture.gd` (16 checks) and the kept view `torch_corridor`; stills in `production/qa/evidence/period-rendering-story-017-dynamic-light/`. `evidence.md` with the `art-director`'s sign-off is NOT written (no agent could reach one).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-015-grounded-surface-and-the-suns-call.md`
- Unlocks: stories 018 to 020 and 023 of this epic.

---

## Completion Notes

Built: `src/render/shaders/env_ground_light.gdshaderinc` (`ground_prepare()` with `v_tex`, and `light()`'s dynamic branch; the sun's branch is story 015's, patch is story 018's), fixtures `spatial_test_ground_light.gdshader` and `spatial_test_ground_light_vertex.gdshader`, the suite `tests/picture/render_dynamic_light_picture.gd`, the view `tests/picture/views/torch_corridor_view.gd` (the real `LightPool` with a reach maximum of 12 m set through `RenderDataFactory`; torch strength 1.5, reach 8 m) and its kept picture. The stand-in corridor (`tests/fixtures/render/stand_in_corridor.gd`) gained face normals so a lit shader can draw it; its unshaded kept picture is unchanged (still passes at mean 0.000).

Measured (Compatibility, llvmpipe): white light 1 m over a 0.5 grey floor shows 128 128 128 (wanted 127 within 2); warm (1, 0.86, 0.68) shows 128 109 85 (wanted 127, 108, 84). Fall-off at 3 m and 6 m, the 5 m and 40 m hazed floors (126.0 and 112.0 against worked 126.3 and 112.7), the haze whole (0 0 0), a light under the floor (0), and a 0.5 texture on a dark bake (127.7 worked) all within 2.

Seen failing (before the include existed, `bash tests/picture/run_picture.sh render_dynamic_light`): the fixture shader did not compile (SHADER ERROR at `render_mode`), every quad drew the engine's grey 77: `PICTURE FAIL warm light 1 m channel 1 shows 77.0, wanted 108 within 2`, `PICTURE FAIL fall-off at 6 m shows 77.0, worked 45.8`, `PICTURE FAIL 40 m hazed shows 77.0, worked 112.7`, `PICTURE FAIL render_dynamic_light: 12 of 15 checks failed`. With the include in and a wrongly wound floor: `PICTURE FAIL white light 1 m channel 0 shows 0.0, wanted 127 within 2` (12 of 15 failed); fixed by winding the quad clockwise. The torch view before a kept picture: NOT RUN (no kept picture), then kept with `--keep`. The first torch keep was black on the floor (the stand-in had no normals): re-kept with a reason, see `tests/picture/kept/REPLACED.md`.

Deliberate breaks, each caught, each restored (include and fixture diffed against backups):
1. Light added on top of the haze (`v_tex` without `(1 - h)`): `3 of 15 checks failed` (40 m, haze whole, haze takes no share).
2. No `ATTENUATION`: 2 of 15 failed (3 m and 6 m fall-off). No `facing`: 1 of 15 failed (the light under the floor).
3. Fixture without the shared include: SHADER ERROR, `12 of 15 checks failed`, run exit 3.
4. `to_light()` in place of `engine_light()` in `v_tex`: first NOT caught (every check had albedo equal to the texture, where the two cancel); added the dark-bake check, then `PICTURE FAIL a 0.5 texture on a dark bake shows 100.0, worked 127.7`.

Gates (all exit 0): unit/render 90 passed; integration/render 33 passed; unit 1328 passed; selfcheck; spine_check; `render_check.sh`; `run_picture.sh` (4 suites: this suite 16 checks, story 014's 63, two views, selfcheck 11). A comment that held the word `vertex_lighting` tripped the ban check once; reworded.

Lead ruling needed:
1. Story 015 is not built, so `env_ground_light.gdshaderinc` did not exist; this story created it with only the dynamic branch. Directional lights add nothing through it until 015 adds the sun's branch (no sun is drawn yet).
2. ADR Decision 9's figures (120.5 and 126.0 at 5 m, 22.9 and 40.9 at 40 m) come from the light spike's own haze and floor, which the record does not give. The suite checks the same property against the production haze figures, worked independently in the test (126.0 and 112.0 measured at 5 m and 40 m); the ADR figures are printed as information only. Accepted, or give the spike's figures.
3. `ground_prepare()` takes the haze colour and h as arguments (the caller runs `env_haze`), so the include does not depend on the haze include. Story 015 may fold them.
4. The torch view's far end of the corridor is black (past the torch's reach, no sun or bake yet). Art-director note 1 (keep darks above the crush near 0.03) is owed to 015/019, which add the baked light.
5. The 40 m still shows a 2 m floor on the engine's default clear colour; the hazed floor reads only as a patch. Art-director to judge, or ask for a wider floor.
6. Art-director sign-off in `evidence.md` is owed; status stays In Review.

## Lead rulings (2026-12-14)

1. **No sun through the include yet:** accepted. Story 015 adds the sun's branch; until then directional lights add nothing.
2. **Decision 9's figures** came from the light spike's own haze and floor, which the record does not keep. Testing the same property (light under the haze, never on it) against the production haze figures is accepted; the ADR figures are printed as information.
3. **`ground_prepare()` takes the haze colour and h as arguments.** Accepted; story 015 may fold `env_haze` in.
4. **The far end of the torch corridor is black** because no bake or sun exists yet. The art-director's "darks above the crush" note is owed to stories 015 and 019.
5. **The 40 m still** is a 2 m floor on the clear colour; the art-director judges it, or asks for a wider floor.
6. The lead looked at `tests/picture/kept/torch_corridor.png`: a warm torch pool on the floor and both walls, falling to black past the reach. The art-director sign-off in `evidence.md` is still owed; In Review until then.
7. **Art-director sign-off (2026-12-14): SIGNED OFF** in `production/qa/evidence/period-rendering-story-017-dynamic-light/evidence.md`, the 40 m still accepted as it is. Its notes for stories 015, 018, 019, 023 and 030 are owed to those stories (above all: 015 re-keeps the torch corridor once the bake is in, so the far end falls to the place's shadow tone, never black). Story Complete.
