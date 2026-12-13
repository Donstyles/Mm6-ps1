# Story 012: `LightPool` never has more than `fx_lights_max` + 1 lights alive, the party's light always among them, each a shadowless omni light hidden at strength 0

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (the party's torch in the walk); look lights at 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The game's own count is the only guard on lights (ADR-0002 Decision 4): no more than 8 lights other than the sun are ever alive, so the engine never has to leave one out, which it does unpredictably (joined spike, M2: the left-out light pops in at full strength). The lights are the one the party carries and up to `fx_lights_max` carried by looks. The bridge sets their strengths in its `present` through `LightPool`. This story builds the pool's count and its light settings; the masks by room are story 030 (Blocked).

**GDD**: `design/gdd/combat-presentation-and-feedback.md` rule 10a and formula 9a (through ADR-0002); system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-006` (at most `fx_lights_max` shadowless lights, +1 never above 8) and `TR-feedback-018` ("light follows"), whose stories live in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 4: one `OmniLight3D` a carrier plus the party's light, shadow off; at most `fx_lights_max` + 1 visible, `fx_lights_max` + 1 ≤ `max_lights_per_object` (8, kept at the default); a light at strength 0 is hidden and holds no place; a fading light counts until hidden. Key Interfaces (the mapping table): `omni_range` = `light_reach`; `omni_attenuation` 1.0, fixed; `light_color` = `light_colour`; `light_energy` = `light_now`, the strength handed each frame; `dyn_gain` 1.0. Guidelines: the light code asserts every `omni_range` it sets is at most `room_light_reach_max`. File: `src/render/light_pool.gd`.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready, with lead decisions 1, 11 and 12 (the pool's interface, which light loses when full, and `room_light_reach_max` still null).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `rendering/limits/opengl/max_lights_per_object` default 8, read in 4.7.2 (probe 0002b); the engine's fall-off at `omni_attenuation` 1.0 measured (light spike, `probe`).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: dynamic lights are `OmniLight3D` with shadow off, `omni_attenuation` 1.0, `omni_range` from `light_reach`, strength handed by the game each frame, hidden at strength 0; the light code asserts every `omni_range` is at most `room_light_reach_max`. (ADR-0002 D4, Key Interfaces, Guidelines)
- Required: at most `fx_lights_max` + 1 lights visible at once, and that sum never above `max_lights_per_object` (8); the game's own count is the only guard. (ADR-0002 D4)
- Forbidden: never an `OmniLight3D` the light code did not make; never rely on what the engine does past `max_lights_per_object`. (ADR-0002 D4, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 13 (a) and Decision 4:*

- [ ] **GIVEN** `fx_lights_max` 7 and the party's light lit, **WHEN** the pool is asked for `fx_lights_max` + 2 look lights (nine in all), **THEN** no more than 8 lights are alive, the party's light is among them, and the refused ask is answered as lead decision 11 rules; **AND GIVEN** `fx_lights_max` 8 handed to the pool (sum 9 above `max_lights_per_object` 8), **THEN** the pool refuses it at setup with one fault.
- [ ] **GIVEN** a look light handed strength 0.6, reach 6 and colour (1, 0.5, 0.2) this frame, **WHEN** the bridge's `present` runs, **THEN** its `OmniLight3D` has shadow off, `omni_attenuation` 1.0, `omni_range` 6, `light_energy` 0.6 and that colour; handed strength 0 it is hidden and no longer counted; **AND** a reach above `room_light_reach_max` fails the pool's assertion.

---

## Implementation Notes

- The pool's input interface is not in ADR-0002's Key Interfaces (only the file is named), and the record does not say who hands look lights to it (Combat presentation computes `light_now`; the party's light is 11 Spells and schools', not written). Lead decision 1: the technical director rules the interface before `/story-readiness`. The behaviour above holds whatever the method names.
- `fx_lights_max` and the light figures are Combat presentation's knobs; the pool takes `fx_lights_max` as a handed value, never reads that file.
- `room_light_reach_max` is null until 11 Spells and schools gives the party light its reach, and its getter errors while null (story 003). Lead decision 12: the walk's torch needs a value set first; the test sets one.
- Lights are made once (the pool's 8) and reused, hidden when free; never made per frame.
- Where a look's light stands (`light_stand_off`, the ray toward the eye) is Combat presentation's first story, not the pool's.

---

## Out of Scope

- Story 030: each light's `light_cull_mask` by room (Blocked, ADR-0001). The party light's strength and its sun share (11 Spells; R100 point 7). The look light's rise and fade (Combat presentation).

---

## Files

- `src/render/light_pool.gd`, `src/render/render_bridge.gd`
- `tests/unit/render/render_light_pool_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_light_pool_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`, `story-005-render-bridge-adds-the-global-shader-values.md`
- Unlocks: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md` (in game), `story-030-light-masks-by-room.md`; Combat presentation's light story (TR-feedback-006).
