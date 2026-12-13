# Story 023: A see-through fight card sits in the place's light: in a dark part it brightens under the torch and does not glow without it

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a smoke card in a covered stand-in part with its baked light handed in, **WHEN** drawn with the torch off and then on, **THEN** it shows 48 in 255 off and 101 on, each within 2, and never brighter than 48 off; **AND GIVEN** the same card in sun with no torch, **THEN** it matches an unshaded card with the same light handed in, to 0 in 255.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-022-fight-cards-order-and-haze.md`
- Unlocks: Combat presentation's soft card story (`production/epics/combat-presentation/EPIC.md`).
