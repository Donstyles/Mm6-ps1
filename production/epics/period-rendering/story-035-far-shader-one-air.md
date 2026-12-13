# Story 035: Far forms take the held place's haze by true distance, paler at each layer and never past 92 percent, and the composed frame passes the art director's value checks

> **Epic**: Period rendering and the render bridge
> **Status**: In Review
> **Layer**: Foundation (`src/render/`) and the far shader
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

The art director's conditions 4 and 5 (ADR-0020 Decision 4, accepted 2026-12-14). **One air: the held place's.** The one plain far shader uses the held place's haze colour and the world picture's own haze curve (ADR-0002's), by true distance, with the height term if adopted; the curve reaches `haze_most` at the far end of the reach, not at 1.5 km, so layers at 2, 3.5 and 5 km still step paler, and never passes 92 percent. **Nearer than 400 m, shown beside the real thing.** A far form whose nearest view is under 400 m is shown in the picture test beside its source exterior; if it reads flat, the grid tightens or the layout moves it out.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (the art director's conditions 4 and 5) and Validation 11a; ADR-0002 amendment 2026-12-14 (third)
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility (OpenGL 3.3); pictures on Mesa llvmpipe under Xvfb. The far picture's draw order within one frame is unmeasured (ADR-0020 Verification Required 3); check every engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: shaders hand display values to the screen through `to_screen()`. (ADR-0002)
- Forbidden: `TIME` in any shader. (ADR-0002, render ban check)

---

## Acceptance Criteria

- [ ] **GIVEN** a far form at one distance drawn once in the world picture and once in the far picture, **THEN** the composed frame shows the same value in both within 1 percent.
- [ ] **GIVEN** far layers at 2, 3.5 and 5 km, **THEN** each is paler than the nearer, the farthest reaches `haze_most` at the reach's far end, and no layer passes 92 percent haze.
- [ ] **GIVEN** a landmark, **THEN** it stays at least 10 percent of the value range from its haze layer; **AND** the last land layer sits within 10 percent of the sky at the horizon across the seam of the two pictures.
- [ ] **GIVEN** a far form whose nearest view is under 400 m, **THEN** the picture test shows it beside its source exterior, and the art director signs the pair or names the fix.
- [ ] **GIVEN** these views, **THEN** retained screenshots are in `production/qa/evidence/` with the art director's sign-off.

---

## Implementation Notes

- The shader's file name is proposed as `spatial_env_far.gdshader`, beside the plain world shaders (story 021).

---

## Out of Scope

- Silhouette, treeline and colour of the far form: place pipeline story 071.

---

## Files

- `assets/shaders/spatial_env_far.gdshader`
- `tests/picture/render/far_forms_one_air_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: `tests/picture/render/far_forms_one_air_test.gd`, must exist and pass under the picture runner; retained screenshots and the art director's sign-off in `production/qa/evidence/`.

**Status**: [x] Created and passing (art director sign-off owed)

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-014-screen-and-haze-includes.md`
- Depends on: `production/epics/period-rendering/story-033-far-picture-viewport.md`
- Depends on: `production/epics/period-rendering/story-034-far-camera-and-view-far.md`
- Depends on: `production/epics/place-pipeline/story-071-far-forms-keep-profile-treeline-colour.md`
- Unlocks: place pipeline story 065 (its far-silhouette stills)

## Completion Notes (2026-12-14, In Review)

Built:
- `src/render/shaders/spatial_env_far.gdshader`: the one plain far shader. Vertex colour (the bake's, story 071), sunk into the held place's haze tone (`haze_tone(dist)`) by true distance (`length(VERTEX)`), by `far_haze_amount(dist, haze_end)`; no texture, `to_screen()` last. Deviation: the story proposes `assets/shaders/`; it sits in `src/render/shaders/` beside every other world shader.
- `env_haze.gdshaderinc` gains `far_haze_amount`: the world curve `1 - exp(-(d / r)^curve)` with its reach stretched to `r = end / (-ln(1 - top))^(1 / curve)`, so it reaches `top = min(haze_most, 0.92)` at `end` and holds there. Twin `HazeFormulas.far_haze_amount` and `HazeFormulas.FAR_HAZE_CEILING`; `HazeFormulas.far_haze_end(far_far, view_far, knob_view_far)`.
- `FarPicture.far_form_material()` (one material for every far form, both layers) and `set_haze_end()`; the bridge sets `haze_end` in `_apply_place` (`far_far`, else `view_far`, else the knob's).
- Fix to story 033 found here: the world picture's sky mesh (`spatial_env_sky_far`) covered every world surface behind it when it drew last (a 50 m mesh writes no depth but is still depth-tested nearer). Its `vertex()` now moves each point along its own view ray to `sky_distance` (`skip_vertex_transform`), and the bridge's `_write_camera` sets that to 0.99 of the world camera's far through `FarPicture.set_world_sky_distance()`. Render priority, and a clip-space z at either end of the depth range, did NOT fix it on Compatibility here (probed).

Tests: `tests/unit/render/render_far_haze_test.gd` (6), `tests/integration/render/render_far_haze_end_test.gd` (4), `tests/picture/render_far_forms_one_air_picture.gd` (32 checks, PASS, gl_compatibility, llvmpipe). Deviation: the story names `tests/picture/render/far_forms_one_air_test.gd`; the runner reads only `tests/picture/*_picture.gd` (story 034 lead ruling 5). `tests/integration/render` 108 passed, `tests/unit/render` 138 passed.
Measured: the 1,500 m form reads 153 160 157 in both pictures (difference 0). Layers at 2, 3.5, 5 and 5.3 km show haze 0.673, 0.826, 0.905, 0.914 (formula 0.675, 0.828, 0.905, 0.916); value steps 5.6, 2.8 and 0.4 percent of the range; with `haze_most` 0.97 the same (the ceiling holds at 0.92). Landmark at 2 km is 11.3 percent from its layer. The last land layer is 3.0 percent from the sky at the horizon. 350 m pair: source exterior 1,409 px, value 0.690; far form 1,468 px, value 0.506 (gap 18.3 percent).
Seen failing: unit suite "1 suites do not load" before `far_haze_amount`; integration "1 passed, 3 failed ... Nonexistent function 'far_form_material'"; picture suite before the sky fix: "channel 0 differs by 55.40 in 255 between the two pictures" and "the 350 m pair did not both draw (0, 0 px)".
Deliberate break: the far shader using the world's capped `haze_amount(dist)`: 16 of 32 checks fail (layers not paler, haze past 92 percent at `haze_most` 0.97, landmark 2.9 percent from its layer). Restored: PASS.
Stills: `production/qa/evidence/period-rendering-story-035-far-forms-one-air/` (`one_form_both_pictures.png`, `layers_haze_most_92.png`, `layers_haze_most_97.png`, `near_350m_source_beside_far_form.png`, `stamp.txt`). Art director sign-off owed.

Lead ruling needed: condition 4's curve. Built as read literally: the world curve with its distance stretched so it reaches `haze_most` at the far end of the reach (`far_far`). This contradicts the art bible table (Section 2: "Very far, 1.5 km to the horizon, 88 to 92 percent"): with this fixture a far form takes 67 percent at 2 km. A curve held to 88 to 92 percent from 1.5 km makes the 3.5 and 5 km layers differ by under 1 step in 255, which defeats the condition's "layers at 2, 3.5 and 5 km still step paler". The art director chooses; the curve is one function in `env_haze.gdshaderinc` and its twin in `HazeFormulas`.
Lead ruling needed: because of that, a far form nearer than 400 m reads far clearer than its source exterior under the world haze (the 350 m still: 18.3 percent of the value range darker). Condition 5's pair shows it; the art director signs it or names the fix (for example, world-layer far forms take the world curve).
Lead ruling needed: "the held place's haze colour" is read as the place's haze tone (`haze_tone(dist)`, `haze_far_rgb` past `haze_tone_span`), not `PlaceManifest.haze_colour`. "The far end of the reach" is read as `far_far` (else `view_far`, else the knob), not `far_reach` 8,000 m.
Lead ruling needed: "a landmark stays at least 10 percent from its haze layer" is measured against the land layer at its distance (art bible Section 3, "the one shape in its band"). The shader cannot guarantee it: it holds only for colour and distance pairs that story 071 and the layout choose.
Lead ruling needed: no height term (art bible Section 2 marks low ground paler a proposal; ADR-0002 has not adopted it).
Lead ruling needed: the loader (lead ruling 2 of story 033) gives each far form `far_form_material()` as well as giving the sky mesh `world_sky_material()`.
Open: the real far forms and source exteriors are place pipeline story 071's; the 350 m pair here is a fixture keep (a masonry stand-in and its mean). Not yet run: the full suite and the Mobile advisory run for the new shader.

## Lead rulings (2026-12-14)

1. The far haze curve (builder's ruling 1) and the near-form pair (ruling 2) go to the art director with the stills. The art director chooses the curve. If it changes, the change is one function in `env_haze.gdshaderinc` and its twin in `HazeFormulas`, and the picture checks follow.
2. The readings are accepted: the haze colour is the place's `haze_tone(dist)`, and the far end of the reach is `far_far`, else `view_far`, else the knob.
3. The landmark check is measured against the land layer at the landmark's distance. Place pipeline story 071 owns the colours that keep it.
4. No height term until the art bible adopts one.
5. The place loader gives each far form `far_form_material()` and the world's sky mesh `world_sky_material()` (world-structure-and-loading epic).
6. The sky mesh fix to story 033 (pushed to 0.99 of the world camera's far) is accepted. Story 033's picture checks still pass with it.
7. The shader stays in `src/render/shaders/` with the others, and the picture file at `tests/picture/render_far_forms_one_air_picture.gd`, where the runner finds it.
