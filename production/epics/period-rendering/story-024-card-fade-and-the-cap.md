# Story 024: A card's fade on an instance uniform draws as a material per card would, and a card past `instance_uniform_max` draws the same on its duplicated material

> **Epic**: Period rendering and the render bridge
> **Status**: In Review
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A card is at full strength in its first frame and fades over `fx_fade_out` (ruling R79) through an `instance uniform float fade` on its kind's one shared material, set each frame by the game (ADR-0002 Decision 10). Only so many instances hold instance uniforms, so past `instance_uniform_max` a card takes its own duplicated material carrying `haze_colour` and `fade` as ordinary values, and a debug build warns (Decision 7). Both forms must draw the same. This story makes each card shader's two forms and proves them equal; which form a card in game uses is decided by Combat presentation through `InstanceSlots` (story 010).

**GDD**: `design/gdd/combat-presentation-and-feedback.md` (ruling R79, `fx_fade_out`) through ADR-0002; system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-004`, whose story lives in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: Decision 10: the fade through an `instance uniform float` on one shared material per kind, one draw call a card; not a MultiMesh, not particles. Key Interfaces: `#define HAZE_FROM_INSTANCE` before the include picks the instance uniform; past `instance_uniform_max`, a duplicated material's ordinary `haze_colour` and `fade`. Validation 19 (d): 60 production cards with fades from 0 to 1 on the instance uniform draw within 2 in 255 of the same card with a material per card, both carrying the haze term, at h 0 and h 0.5. Validation 21 (c): with `instance_uniform_max` + 1 see-through cards in a dark room, the card past the cap draws with the right haze colour and fade (on its duplicated material) within 2 in 255 of one under the cap, and a debug build warns. ADR-0013 Decision 5: cards' share 96.
**ADR Version**: ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: past the per-scene cap the engine draws the default silently, prints an error each frame, and which instances lose is not the order they were made (real-card kit, finding 3): so the test never leans on the engine's past-cap behaviour; it keeps its own count under the cap.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: a card's fade is `instance uniform float fade` on its kind's one shared material. (ADR-0002 D10)
- Required: instance uniforms are taken through `InstanceSlots`; past it, a duplicated material, and a debug build warns naming the caller. (ADR-0002 Key Interfaces, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 19 (d) and 21 (c):*

- [x] **GIVEN** 60 see-through and 60 added production cards with fades from 0 to 1 on the instance uniform, **WHEN** drawn at h 0 and at h 0.5, **THEN** each is within 2 in 255 of the same card drawn with a material per card carrying the same fade and haze, with one draw call a card either way.
- [x] **GIVEN** a test `InstanceSlots` with a cards' share of 4 and 5 see-through cards in a dark stand-in room, **WHEN** the fifth is refused a slot and takes the duplicated material, **THEN** it draws with its haze colour and fade within 2 in 255 of a card under the cap, and a debug build logs one warning naming the caller.

---

## Implementation Notes

- Both card shaders compile in two forms from one source: with `HAZE_FROM_INSTANCE` (instance uniforms) and without (ordinary uniforms on a duplicated material). No second copy of the shader text.
- The duplicated material is made by whoever takes the card (Combat presentation); the test makes it the same way, with `duplicate()` of the kind's shared material and its two values set.
- A small cards' share in the test keeps the scene well under the engine's own per-scene cap, so nothing here depends on the engine past its limit.

---

## Out of Scope

- Combat presentation's card lifetimes and choice of form. The cap on the reference class (ADR-0013 S5, measuring epic).

---

## Files

- `src/render/shaders/spatial_fx_card_add.gdshader`, `src/render/shaders/spatial_fx_card_mix.gdshader`, `src/render/shaders/env_haze.gdshaderinc`
- `tests/picture/render_card_fade_and_cap_picture.gd`, `tests/fixtures/render/`
- `production/qa/evidence/period-rendering-story-024-card-fade-and-cap/`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained screenshots (the 60 cards in both forms at h 0 and 0.5; the five cards in the dark room) in `production/qa/evidence/period-rendering-story-024-card-fade-and-cap/` with `technical-director`'s sign-off on the figures in its `evidence.md`; `tests/picture/render_card_fade_and_cap_picture.gd` passing under `bash tests/picture/run_picture.sh`.

**Status**: [x] Created: `tests/picture/render_card_fade_and_cap_picture.gd` passes (44 checks); 7 stills and `stamp.txt` in `production/qa/evidence/period-rendering-story-024-card-fade-and-cap/`. The `technical-director`'s sign-off in `evidence.md` is owed (the reviewer writes it).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-010-instance-slots-count-takers.md`, `story-022-fight-cards-order-and-haze.md`
- Unlocks: Combat presentation's card stories (`production/epics/combat-presentation/EPIC.md`).

## Completion Notes

Built 2026-12-13. Status **In Review**: the `technical-director`'s sign-off on the figures is owed.

### What was built

Each card is now a body and two thin shaders, so there is one copy of the text: `fx_card_mix.gdshaderinc` and `fx_card_add.gdshaderinc` hold the code; `spatial_fx_card_mix.gdshader` / `spatial_fx_card_add.gdshader` (instance form: `define HAZE_FROM_INSTANCE`, resp. `CARD_FADE_FROM_INSTANCE`) and the new `spatial_fx_card_mix_own.gdshader` / `spatial_fx_card_add_own.gdshader` (ordinary uniforms) include them. `env_haze.gdshaderinc` gained `HAZE_FROM_UNIFORM` (an ordinary `uniform vec3 haze_colour`). The see-through card's own form holds `baked_light`, `haze_colour` and `fade` as ordinary uniforms; the added card's holds `fade`. The picture tests of stories 022 and 023 read the wrapper plus its body (`_source`); no check changed.

### Test, seen failing first

`tests/picture/render_card_fade_and_cap_picture.gd`: `PICTURE FAIL spatial_fx_card_add_own.gdshader does not exist` (and the three other new files).

### Deliberate breaks, each caught and restored (byte for byte)

1. The own form's haze colour halved (`env_haze`): `PICTURE FAIL at h 0.5 the instance-uniform cards differ from a material per card by 47 in 255 (34775 pixels over 2)` and `PICTURE FAIL the card past the cap differs from the one under it by 13 in 255 (506 pixels over 2)`.
2. The added card's own-form `fade` made a constant 1: `PICTURE FAIL at h 0.0 the instance-uniform cards differ from a material per card by 230 in 255`, and at h 0.5 by 107.

### Figures (Compatibility on llvmpipe)

120 cards (60 see-through, 60 added), fades 0 to 1, h 0 and 0.5: instance form against a material per card differ by 0 in 255 in every pixel; 120 draw calls either way. Five see-through cards in a dark room, share of 4: the fifth on its duplicated material (60, 46, 52) equals the one under the cap; 0 pixels differ; one log line naming `cards` (a warning in a debug build).

Lead ruling needed: `duplicate()` of the kind's shared material shares its `Shader`, which declares instance uniforms; `set_shader_parameter` cannot reach them. So the duplicated material must also swap in the own-values shader (`spatial_fx_card_*_own.gdshader`), which is what the test does. Combat presentation's card story should do the same. Say whether that stands.
Lead ruling needed: the `HAZE_FROM_UNIFORM` branch is a new option of `env_haze.gdshaderinc` (a third way to take the haze colour). The ADR's Key Interfaces list two. Say whether the ADR should name it.
Lead ruling needed: the 022 and 023 picture tests now read each card's wrapper and its included body, since the code moved to `fx_card_*.gdshaderinc` (outside this story's file list).

## Lead rulings (2026-12-14)

1. A card past the cap gets a duplicated material, and swaps in the `_own` shader, because `duplicate()` keeps a shader whose instance uniforms `set_shader_parameter` cannot reach. Combat presentation's card story does the same and carries this forward.
2. `HAZE_FROM_UNIFORM` is accepted as a third way to take the haze colour. The technical director names it in ADR-0002's next revision.
3. The edits to the 022 and 023 picture tests outside this story's file list are accepted: the code they read moved into the shared bodies, and both suites still pass.
4. Sign-off: the technical director signs off the figures, as this story's evidence line requires.
