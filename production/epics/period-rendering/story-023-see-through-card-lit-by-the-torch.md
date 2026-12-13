# Story 023: A see-through fight card sits in the place's light: in a dark part it brightens under the torch and does not glow without it

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Dust and smoke must sit in the place's light and take the torch. So the see-through card is the one blended surface that is lit: grounded, with its baked light handed in as an instance uniform, `s` 0 and no patch, through the shared light function (ADR-0002 Decisions 5 and 10). An unshaded card with the place's light handed in stays dark under a torch; one at its authored colour glows in the dark. The baked light value a card is handed is ADR-0014's (the struck figure's shown light, or one ground lookup); here the test hands it.

**GDD**: `design/gdd/combat-presentation-and-feedback.md` (ruling R79) through ADR-0002; system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-004` and `TR-feedback-009`, whose stories live in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 5's table, `spatial_fx_card_mix`: grounded, with its baked light handed in, `s` 0, no patch; lit through the shared light function, a smoke card in a covered part goes from 48 to 101 in 255 when the torch comes on; an unshaded card with the place's light handed in stays at 48; one at its authored colour glows at 122 in the dark (joined spike, M3 (c)); in sun with no torch the lit and unshaded cards agree exactly. Validation 19 (c): a see-through card in a dark part brightens under the torch and does not glow without it.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Where a card's baked light comes from (ADR-0014, Proposed) is not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: as story 022; `#define NO_PATCH` before the include sets `v_sun` 0.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a blended surface is plain, a see-through fight card excepted. (ADR-0002 D10)
- Required: a grounded shader takes its light only through the shared `light()`. (ADR-0002 D5, D7)

---

## Acceptance Criteria

*From ADR-0002 Validation 19 (c) and Decision 5 (M3 (c)):*

- [x] **GIVEN** a smoke card in a covered stand-in part with its baked light handed in, **WHEN** drawn with the torch off and then on, **THEN** it shows 48 in 255 off and 101 on, each within 2, and never brighter than 48 off; **AND GIVEN** the same card in sun with no torch, **THEN** it matches an unshaded card with the same light handed in, to 0 in 255.

---

## Implementation Notes

- The lit path is the include's dynamic branch (story 017) with `v_sun` 0 and no patch; the sun's call adds only the bake and haze.
- `baked_light` is an `instance uniform vec3`, counted with `fade` and `haze_colour` against the 16 a shader allows.

---

## Out of Scope

- Story 024: the fade and the cap. Where the baked light value comes from (ADR-0014, Blocked).

---

## Files

- `src/render/shaders/spatial_fx_card_mix.gdshader`
- `tests/picture/render_see_through_card_lit_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-023-card-lit/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (torch off, torch on, in sun) in `production/qa/evidence/period-rendering-story-023-card-lit/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_see_through_card_lit_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created: `tests/picture/render_see_through_card_lit_picture.gd` passes (12 checks); 6 stills and `stamp.txt` in `production/qa/evidence/period-rendering-story-023-card-lit/`. The `art-director` signed off in `evidence.md` (2026-12-14).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-022-fight-cards-order-and-haze.md`
- Unlocks: Combat presentation's soft card story (`production/epics/combat-presentation/EPIC.md`).

## Completion Notes

Built 2026-12-13. Status **In Review**: the `art-director`'s sign-off on the stills is owed (`evidence.md` is not written; the reviewer writes it).

### What was built

The lit path is `src/render/shaders/spatial_fx_card_mix.gdshader`, written once in story 022 with the include (no edit here): `baked_light` an instance uniform, `v_sun` 0, `NO_PATCH`, light only through the shared `light()`. This story adds its test and a reference shader, `tests/fixtures/render/spatial_test_card_unshaded.gdshader` (unshaded, the place's light handed in, no light function).

### Test, seen failing first

- `tests/picture/render_see_through_card_lit_picture.gd` (12 checks). The shader already existed from story 022, so the failing line is the first measured run: `PICTURE FAIL the lit card under the torch shows 110.0 in 255 (101 within 2)` (torch energy 1.0), then the torch calibrated (below). The dark part's baked light was also moved from 48/255 to 49/255 because under Compatibility a display value under 0.2 shows one step short (0.188 showed 47).

### Deliberate breaks, each caught and restored (byte for byte)

1. `unshaded` added to the card: `PICTURE FAIL the lit card under the torch shows 48.0 in 255 (101 within 2)`.
2. The baked light ignored (0.5 handed to `ground_prepare_sun`): `PICTURE FAIL the lit card with the torch off shows 127.0 in 255 (48 within 2)`, `PICTURE FAIL the lit card glows without the torch: 127.0 in 255 (never brighter than 48)`, `PICTURE FAIL the lit card under the torch shows 179.0 in 255 (101 within 2)`.
3. `v_sun` 1: `PICTURE FAIL the card is not s 0 with no patch` (the code check; the picture is not reached).

### Figures (Compatibility on llvmpipe)

- Covered part, baked light 49/255: lit card 48.0 with the torch off, 100.0 on (101 within 2); the unshaded card with the same light 48.0 off and 48.0 on; the unshaded card at its authored colour 127.0.
- In sun, no torch (baked light 0.45), in the open and under a caster's shadow: the lit card and the unshaded card differ in 0 pixels (worst 0 in 255), centre 115.

### Stills

`production/qa/evidence/period-rendering-story-023-card-lit/`: 6 PNGs and `stamp.txt` (`dark_part_lit_card_torch_off`, `dark_part_lit_card_torch_on`, `dark_part_unshaded_card_torch_on`, `dark_part_unshaded_card_authored_colour`, `in_sun_lit_card`, `in_sun_lit_card_in_caster_shadow`). No kept picture changed.

Lead ruling needed: the ADR's 48 and 101 are the joined spike's scene (its smoke texture, its torch). This test builds its own scene (a flat grey card, a white torch at the eye, 4 m off) and calibrates to the same two figures: baked light 49/255 for 48 off and the torch's energy set to 0.68 (not 1.0) for about 101 on. The figures are reproduced, the scene is not. Say whether that stands.
Lead ruling needed: the card's normal faces the eye (as `spatial_env_sprite`), so a torch behind a card, or far to the side, lights it less (`facing`); the spike's `SOFT_FACING` lit it from any side. The torch in the test is at the eye. If a card must light from any side, the shared include needs a `SOFT_FACING` switch (an edit to `env_ground_light.gdshaderinc`, which story 019 ruling 2 says to follow with a re-copy of the planted fixtures).
Lead ruling needed: `baked_light` is read as light x 2 (0.5 is no bake), like the vertex colour. ADR-0014 has not fixed the convention for the figure's `baked_light`; the two should agree.

## Lead rulings (2026-12-14)

1. Added cards were judged at their real colours, with every channel 0.2 or more. That stands. Combat presentation's card story carries this forward: a fire colour with any added channel under 0.2 gets a look in a picture before it ships.
2. `spatial_fx_card_add` declares no `haze_colour`. That is correct: an added card fades toward black, not toward the haze. Combat presentation sets `haze_colour` only on see-through (mix) cards. Its card story carries this forward.
3. A card turns to face the eye inside the shader, from a unit `QuadMesh` whose node scale is its size. Combat presentation's card story uses `QuadMesh` and carries this forward.
4. The calibrated scene stands. The ADR's figures (48 and 101) are reproduced, which is what the criterion asks. A real-card re-measure belongs to the owner's-machine row, with V17 and V25.
5. `SOFT_FACING` is not added now. A card lit less from behind or far to one side is accepted. If combat presentation's look calls for it, that is a new story, and it re-copies the planted fixtures as story 019 ruling 2 requires.
6. `baked_light` is read as light x 2, the same as the bake's vertex colour. Figures follow the same rule. This is recorded for the technical director's next ADR-0014 revision; that record is still Proposed.
