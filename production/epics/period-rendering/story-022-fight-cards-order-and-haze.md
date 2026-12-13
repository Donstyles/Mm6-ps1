# Story 022: Fight cards share one priority above every other blended surface, draw back to front added and see-through together, and take the haze by kind

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3 (the fight)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Combat presentation draws soft things as flat cards facing the view: see-through for dust, smoke and spray (`spatial_fx_card_mix`), added light for fire, sparks and magic (`spatial_fx_card_add`) (ruling R79; ADR-0002 Decisions 5 and 10). All share one `render_priority`, so the engine sorts them back to front together, which gives the true blend; a fixed order by kind is wrong by up to about 110 in 255. Haze treats the two kinds differently. This story builds the two shaders (one shared material a kind) with their order and haze; the see-through card's light is story 023, the fade on an instance uniform story 024. Making cards in game is Combat presentation's.

**GDD**: `design/gdd/combat-presentation-and-feedback.md` (soft effect cards, ruling R79; R100 points 3 and 4) through ADR-0002; system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-004`, `TR-feedback-008`, `TR-feedback-009`, `TR-feedback-014`, whose stories live in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 10: fight cards share one `render_priority` above water, falls, mist and glows; the engine sorts them back to front by distance from the eye's position to each card's centre; `blend_add` and `blend_mix`, `depth_draw_never`. An added card is multiplied by (1 - h), never mixed toward the haze (1.0 in 255 from the truth at 30 m, against 71.7 for mixing); a see-through card has its colour mixed toward the haze and keeps its see-through value. An added card takes no light. Key Interfaces: one shared material for each kind of card; `instance uniform vec3 haze_colour`. Validation 19 (a): smoke, fire, smoke on one line from the eye draw as back to front within 2 in 255; (b): an added card at h 0.5 is within 2 of the card in clear air with the haze over it, and so is a see-through card.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. The haze colour each card is handed comes from `haze_colour_at()` (story 031, Blocked); here the test sets it. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `instance uniform` in a spatial shader under Compatibility (at most 16 a shader, 255 instances a scene on llvmpipe and the owner's card) and the engine's distance sort of blended surfaces: measured (joined spike, M3, M5), not in the pinned reference.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: fight cards at one `render_priority`; a card's fade is `instance uniform float fade` on its kind's one shared material. (ADR-0002 D10)
- Required: an additive surface multiplies by (1 - h), a see-through card mixes toward the haze colour. (ADR-0002 D9)
- Forbidden: never fight cards as a MultiMesh or particles. (ADR-0002 D10)

---

## Acceptance Criteria

*From ADR-0002 Validation 19 (a) and (b):*

- [ ] **GIVEN** a smoke card, a fire card and a smoke card on one line from the eye, **WHEN** drawn at every front-to-back arrangement, **THEN** the picture is within 2 in 255 of the true back-to-front blend, and the cards draw above water, falls, mist and glows overlapping them.
- [ ] **GIVEN** an added card and a see-through card at h 0.5, **WHEN** each is drawn, **THEN** each is within 2 in 255 of the same card drawn in clear air with the haze laid over it as its kind's rule says (added: x (1 - h); see-through: colour toward the haze, see-through value kept).

---

## Implementation Notes

- `spatial_fx_card_add` is plain (no light); `spatial_fx_card_mix` is grounded with its baked light handed in, `s` 0 and `NO_PATCH`; its lit path is story 023, but it is written once here with the include.
- One `render_priority` constant for all cards, in the same place as story 021's order.
- Each shader declares the instance uniforms it will need (`fade`, `haze_colour`, and for mix `baked_light`), within the 16 a shader allows.

---

## Out of Scope

- Story 023: the see-through card lit by the torch. Story 024: the fade and the cap. Spreading a burst's cards in distance (Guidelines; Combat presentation, settled with the first real effect).

---

## Files

- `src/render/shaders/spatial_fx_card_add.gdshader`, `src/render/shaders/spatial_fx_card_mix.gdshader`, `src/render/render_priorities.gd`
- `tests/picture/render_fight_cards_order_and_haze_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-022-fight-cards/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (the three cards in each arrangement, each kind in haze) in `production/qa/evidence/period-rendering-story-022-fight-cards/` with `art-director`'s sign-off in its `evidence.md`; `tests/picture/render_fight_cards_order_and_haze_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-021-plain-world-shaders-and-their-order.md`
- Unlocks: stories 023 and 024 of this epic; Combat presentation's card stories (`production/epics/combat-presentation/EPIC.md`).

## Lead carry-over (2026-12-14)

- Story 021, ruling 4: under Compatibility, an added channel below about 0.2 composites short (0.05 showed as about 7 in 255, not 13). Judge added fight cards at their real colours.
