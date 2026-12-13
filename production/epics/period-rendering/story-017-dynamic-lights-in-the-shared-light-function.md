# Story 017: A dynamic light adds its light through the shared `light()`: a light of strength 1 lights a 0.5 grey floor 1 m below to 127, and it lights the colour under the haze, never the haze

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 2 (the party's torch)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-015-grounded-surface-and-the-suns-call.md`
- Unlocks: stories 018 to 020 and 023 of this epic.
