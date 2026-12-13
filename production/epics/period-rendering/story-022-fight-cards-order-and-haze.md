# Story 022: Fight cards share one priority above every other blended surface, draw back to front added and see-through together, and take the haze by kind

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/shaders/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 3 (the fight)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a smoke card, a fire card and a smoke card on one line from the eye, **WHEN** drawn at every front-to-back arrangement, **THEN** the picture is within 2 in 255 of the true back-to-front blend, and the cards draw above water, falls, mist and glows overlapping them.
- [x] **GIVEN** an added card and a see-through card at h 0.5, **WHEN** each is drawn, **THEN** each is within 2 in 255 of the same card drawn in clear air with the haze laid over it as its kind's rule says (added: x (1 - h); see-through: colour toward the haze, see-through value kept).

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

**Status**: [x] Created: `tests/picture/render_fight_cards_order_and_haze_picture.gd` passes (46 checks); 12 stills and `stamp.txt` in `production/qa/evidence/period-rendering-story-022-fight-cards/`. The `art-director` signed off in `evidence.md`, round 3 (2026-12-14).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-021-plain-world-shaders-and-their-order.md`
- Unlocks: stories 023 and 024 of this epic; Combat presentation's card stories (`production/epics/combat-presentation/EPIC.md`).

## Lead carry-over (2026-12-14)

- Story 021, ruling 4: under Compatibility, an added channel below about 0.2 composites short (0.05 showed as about 7 in 255, not 13). Judge added fight cards at their real colours.

## Completion Notes

Built 2026-12-13. Status **In Review**: the `art-director`'s sign-off on the stills is owed (`evidence.md` is not written; the reviewer writes it).

### What was built

- `src/render/shaders/spatial_fx_card_add.gdshader`: unshaded, `blend_add`, `depth_draw_never`, `skip_vertex_transform`; the card is a unit quad the shader turns to the eye (the node's scale is its size); scaled by (1 - h), never mixed toward the haze colour; no light. Instance uniform: `fade` (1 of the 16). It declares no `haze_colour`: an added card never mixes toward the haze colour.
- `src/render/shaders/spatial_fx_card_mix.gdshader`: grounded (shared `light()` through `env_ground_light.gdshaderinc`), `blend_mix`, `depth_draw_never`, `NO_PATCH`, `v_sun` 0, normal toward the eye, haze colour from the instance, colour mixed toward the haze and the see-through value kept. Instance uniforms: `baked_light` (read as light x 2, like the bake's vertex colour), `haze_colour`, `fade` (3 of the 16). Its lit path is exercised by story 023.
- `src/render/render_priorities.gd` is unchanged: `FIGHT_CARD` (5) already existed from story 021, above `GLOW` (4); both cards take it from there.

### Test, seen failing first

- `tests/picture/render_fight_cards_order_and_haze_picture.gd` (36 checks): `PICTURE FAIL spatial_fx_card_add.gdshader does not exist`, `PICTURE FAIL spatial_fx_card_mix.gdshader does not exist`, `PICTURE FAIL render_fight_cards_order_and_haze: 2 of 4 checks failed`. Then, with the shaders written: the add card missing `skip_vertex_transform` drew at twice the distance: `PICTURE FAIL an added card at h 0.5 is 57.5 in 255 from the clear card x (1 - h) (over 2): (49, 49) red: clear 229, hazed 57, clear x (1 - h) 114.5` (fixed).

### Deliberate breaks, each caught and restored (compared byte for byte)

1. `FIGHT_CARD` 4 (equal to the glows'): `PICTURE FAIL FIGHT_CARD (4) is not above the glows' priority (4)`.
2. The fire card at its own priority 6 (a fixed order by kind): `PICTURE FAIL the fight cards do not draw back to front above the plain surfaces: 71.0 in 255 off (plains_fire-smoke_a-smoke_b: drew (214.0, 202.0, 198.0), the true blend gives (143.0, 148.0, 152.0))`.
3. The added card mixed toward the haze tone, still carrying (1 - h): `PICTURE FAIL an added card at h 0.5 is 28.5 in 255 from the clear card x (1 - h) (over 2): (39, 39) red: clear 229, hazed 86, clear x (1 - h) 114.5`.
4. The see-through card's alpha scaled by (1 - h): `PICTURE FAIL a see-through card at h 0.5 is 69.3 in 255 from the clear card with its colour toward the haze and its see-through value kept (over 2): (39, 39) red: hazed 69, expected 138.3`.

### Figures (Compatibility on llvmpipe)

- Smoke, fire, smoke in all 6 depth orders, alone and with water, a fall, mist and a glow nearer the eye: worst 2.0 in 255 from the true back-to-front blend (the test allows 2 plus 0.01 for float noise in the mean of 9 pixels). 5 of 6 orders differ by 6 or more from a fixed order by kind.
- An added card at h 0.50: worst 0.5 in 255 from the clear card x (1 - h) over 2304 pixels. A see-through card at h 0.50: worst 0.7 in 255 from alpha x mix(colour, haze, h); in clear air 0.8 from alpha x colour.

### Stills

`production/qa/evidence/period-rendering-story-022-fight-cards/`: 9 PNGs and `stamp.txt` (`order_smoke_a_fire_smoke_b`, `order_smoke_a_smoke_b_fire`, `order_fire_smoke_a_smoke_b`, `order_plains_smoke_a_fire_smoke_b`, `order_plains_fire_smoke_b_smoke_a`, `added_card_clear_air`, `added_card_in_haze_h50`, `see_through_card_clear_air`, `see_through_card_in_haze_h50`), written with `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/render_fight_cards_order_and_haze_picture.gd -- --stills`. No kept picture changed.

Lead ruling needed: story 021 ruling 4 carried here: the added cards were judged at their real colours, every added channel 0.2 or more (fire (0.30, 0.25, 0.20); the haze view's card (0.90, 0.70, 0.50), 0.2235 minimum at h 0.5). A fire card whose dark channels fall under about 0.2 will composite short under Compatibility; Combat presentation's real fire colours need a look.
Lead ruling needed: `spatial_fx_card_add` declares no `haze_colour` instance uniform (the ADR's Key Interfaces list one for each kind of card), since an added card never mixes toward the haze colour and an undeclared uniform costs no slot. If Combat presentation sets `haze_colour` on every card alike, `set_instance_shader_parameter` on the added card will not find it. Say whether to declare it.
Lead ruling needed: both cards turn to the eye in `vertex()` from a unit `QuadMesh` (the node's scale is the size, `skip_vertex_transform`), so the game never turns them. The story did not say who faces a card. This is the joined spike's way; Combat presentation's card-making story should use `QuadMesh`.

## Lead rulings (2026-12-14)

1. Added cards were judged at their real colours, with every channel 0.2 or more. That stands. Combat presentation's card story carries this forward: a fire colour with any added channel under 0.2 gets a look in a picture before it ships.
2. `spatial_fx_card_add` declares no `haze_colour`. That is correct: an added card fades toward black, not toward the haze. Combat presentation sets `haze_colour` only on see-through (mix) cards. Its card story carries this forward.
3. A card turns to face the eye inside the shader, from a unit `QuadMesh` whose node scale is its size. Combat presentation's card story uses `QuadMesh` and carries this forward.
4. The calibrated scene stands. The ADR's figures (48 and 101) are reproduced, which is what the criterion asks. A real-card re-measure belongs to the owner's-machine row, with V17 and V25.
5. `SOFT_FACING` is not added now. A card lit less from behind or far to one side is accepted. If combat presentation's look calls for it, that is a new story, and it re-copies the planted fixtures as story 019 ruling 2 requires.
6. `baked_light` is read as light x 2, the same as the bake's vertex colour. Figures follow the same rule. This is recorded for the technical director's next ADR-0014 revision; that record is still Proposed.

### Rework after the art-director's refusal (2026-12-13)

- The corner arcs are not in the pixels. The new whole-card check measures every pixel the added card covers (60 by 60 = 3600, corners and edge band included) against the clear card x (1 - h): worst 0.5 in 255 at (34, 34). The retaken `added_card_in_haze_h50.png` holds exactly two colours, black and (115, 89, 63), over 14400 pixels at 2x, and `added_card_clear_air.png` the same with (229, 178, 127): a flat card. The arcs the review saw are an optical effect of a flat field beside black, not a drawn mark, so no shader fix was made and the check never failed on the real shader (`PICTURE PASS ... 38 checks`). To prove the check can see a corner fault, a deliberate break made the added card's haze distance grow with the distance from the card's centre in the view plane: `PICTURE FAIL an added card at h 0.5: pixel (34, 34) is 20.5 in 255 from the clear card x (1 - h) (over 2); clear 229, hazed 94` (restored byte for byte).
- All six depth orders alone now have stills (`order_smoke_b_smoke_a_fire`, the run's worst at 2.0 in 255, `order_smoke_b_fire_smoke_a` and `order_fire_smoke_b_smoke_a` added; the other three and the two with plains kept), and the test fails if one is missing (46 checks). `stamp.txt` carries the whole-card figure and its pixel.
- `evidence.md` was not touched.

## Lead ruling (2026-12-14, after round 3)

1. The art director's round 2 refusal saw corner arcs in `added_card_in_haze_h50.png`. The lead measured the file with Pillow: alpha is 255 on every pixel; there are 2 distinct RGBA values; and the card fills the box from (68,68) to (187,187) completely, 14400 pixels. The arcs came from how the image was shown, not from its pixels. The art director signed off in round 3. Story Complete.
