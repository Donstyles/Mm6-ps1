# Story 038: Far ridges and mountains are layered silhouettes each paler than the nearer, and every landmark has a cheap far form with its own top profile

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

Huge scale inside the budgets: `far_layer(name, profile, distance, height)` builds a ridge or mountain silhouette as one cheap mesh or card at the place's rim, tinted by the haze at its distance; `landmark` marks get a far form: the same kit piece built at `detail = far` (at most 10 percent of its triangles). Art bible: a landmark is never hidden by distance; each owns one top profile no other shares; landmarks lean or are broken. ADR-0002 leaves 'which meshes are far ground' to this record; no separate streaming (see EPIC).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** four layers, **THEN** each layer's mean haze luminance is greater than the nearer layer's by at least `layer_step` (6 in 255) and each layer is within 600 triangles.
- [x] **GIVEN** a landmark and its far form, **THEN** the far form has at most 10 percent of the triangles and its silhouette area is within 10 percent of the full piece seen from the vista anchor.
- [x] **GIVEN** two landmarks, **THEN** their top profiles differ by more than a set silhouette distance or the bake warns naming both.
- [x] **GIVEN** a landmark mark, **THEN** from each `overlook` anchor naming it, a ray to its top is unobstructed by cell geometry or the bake fails naming anchor and landmark.

---

## Implementation Notes

- Lead ruling needed: far versions of cells (an ask of ADR-0008 that it still leaves open). Default: none; the place is wholly resident (ADR-0008 Decision 2), far forms are ordinary meshes in the rim cells, and streaming is a later amendment.

---

## Out of Scope

- Budget measurement (039).

---

## Files

- `tools/place/kit/far_layer.gd, landmark.gd`
- `tests/unit/places/kit_far_forms_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_far_forms_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4510 tests); frames in `production/qa/evidence/place-pipeline-story-038-far-forms/`

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-037-painted-sky-and-per-place-haze.md`
- Unlocks: `story-039-long-sight-budgets-measured.md`, `story-040-composition-rules-for-place-scripts.md`, `story-044-towers-keeps-ramparts.md`, `story-059-vertical-burg-route-generator.md`, `story-065-look-sky-distance-composition.md`

## Lead rulings (2026-12-18, at start)

1. **Far versions of cells: none.** The place is wholly resident. Far layers and far landmark forms are ordinary meshes baked into the rim cells; no streaming. The story's default stands.
2. **Far layer.** `far_layer(name, profile, distance, height)` builds one ridge or mountain silhouette as a single vertical strip mesh standing beyond the place's rim at `distance` from the place's vista anchor (or its middle if none), following an arc so it closes the horizon in that direction. `profile` names a seeded top-line recipe from a small set (`ridge`, `peaks`, `mesa`, `broken`) in a knobs file; the top line is drawn from `seed_for` with the layer's name. Within `far_layer_triangles_max` (600). It draws on `spatial_env_far` if that shader is what period-rendering means for far ground (read it and the period-rendering story that defines it); it never collides, never enters navigation, casts nothing, and takes no baked sun split.
3. **Paler with distance.** A far layer's colour is the haze's doing: the bake gives its corners the haze at their true distance by the place's `HazeFigures`, so with the manifest's figures each layer is paler than the nearer one. The bake fails if a layer's mean haze luminance does not exceed the nearer layer's by `layer_step` (6 in 255), naming both. Knobs in `place_bake_knobs.json` or a new far-forms knobs file.
4. **Landmark far form.** A kit piece that can be a landmark takes `detail = far` and builds at most 10 percent of its full triangles with a silhouette area within 10 percent seen from the vista anchor (the same measure story 033 uses for tree far forms: reuse `kit_silhouette.gd` if it fits). Do this for the kit pieces that make sense as landmarks and already exist: the tower and the keep at least. A `landmark` mark in the layout names its piece; the place script builds the full piece where it stands and may ask for the far form of a landmark that stands outside the place.
5. **Distinct top profiles.** For every pair of landmarks in a place, the bake compares their top profiles (the upper outline of the silhouette, normalised to width) and warns naming both when the distance is under `landmark_profile_gap_min`.
6. **Never hidden.** For each `overlook` anchor naming a landmark, a ray from the anchor's eye height to the landmark's top must be clear of cell geometry, or the bake fails naming anchor and landmark. Read how anchors are declared today (stories 012 and 015) and add `overlook` and `landmark` in that manner.
7. **Proving ground.** `terrain_proving` gains four far layers to the east beyond the ridge (profiles differing, distances stepping out from about 150 m to 600 m), a ruined tower as a landmark on a knoll, a second landmark's far form outside the rim, and one `overlook` anchor at the arrival naming the tower. The sky dome's reach (`sky_dome_margin`) must still enclose the far layers; raise the knob if needed and say so. Signed stills must not change (they show `gate_court`).
8. **Tests:** `tests/unit/places/kit_far_forms_test.gd` for the four criteria on fixtures, and `tests/integration/places/terrain_far_forms_bake_test.gd` for the baked place. Each seen failing.
9. **Evidence:** three retained 960x540 frames you have read yourself, from the game-view rig of story 037 (`place_sky_game_view_shot.gd`) or the shot rig: the four layers stepping paler behind the ridge under `brown_fog`, the same under `lilac_valley`, and the tower landmark from the overlook with its far twin beyond the rim.
10. Report triangles per layer and per far form, the layers' mean luminances, and bake seconds per place.

## Lead rulings (2026-12-18, after the first pass)

The first builder delivered the far layers (criterion 1) and stopped at its budget. Read by the lead: both frames show the layers stepping paler, but the place looks as if it sits in a smooth bowl.

11. **Beside the cells is accepted.** Ruling 1's "baked into the rim cells" is replaced: far layers are saved once as `far.scn` beside `sky.scn`, named by `manifest.far_path`, outside collision, navigation, light bake and the visibility table. No cell bound moves.
12. **Haze by the shader is accepted.** Ruling 3's "the bake gives its corners the haze" is replaced: the far shader hazes by true distance, the vertex colour is one dark tone, and the bake checks the step with the shader's own sum. `haze_end` in the far-forms knobs must equal the movement view knob `view_far`; a test reads both and fails when they differ.
13. **The top lines read as land, not a bowl.** A recipe's `bumps` count per 90 degrees of arc, not per whole arc. The frames must show, per layer, at least six distinct rises across the 960 px frame for `ridge`, sharp separate summits for `peaks`, flat tops with steep shoulders no wider than a tenth of the frame each for `mesa`, and clear notches for `broken`. No smooth swell wider than a quarter of the frame. The two ends of every layer taper to the foot over the last tenth of the arc, so no hard vertical end shows at any arc; the arc knob may then come down.
14. **Farther layers stand taller.** Each layer's highest point is at a greater elevation angle from the vista than the nearer layer's mean top, so all four read. Heights in `terrain_proving` are chosen for that (the 620 m peaks near 170 m). The four must read as four in both frames; where the last two merge under `brown_fog`, move distances until every step is at least 8 in 255 there.
15. **The game draws the far layers.** The loader loads `far.scn` when `manifest.far_path` is set and the far picture shows it, wired the way story 037's second pass wired `sky.scn` (`load_place_task.gd`, `loaded_place.gd`, `held_place.gd`, the render views, `render_bridge.gd`, `far_picture.gd`). A place with no far path draws as before. An integration test loads `terrain_proving` through the game's loader and finds the four layers under the far picture. One retained frame comes from the game-view rig `place_sky_game_view_shot.gd`.
16. **Bake time.** The far layers are written after the timed steps and add nothing to them. The builder reports `terrain_proving`'s step seconds with the four `far_layer` calls and with them commented out, on the same machine in the same hour. No cap moves.
17. **Landmarks (rulings 4 to 6, criteria 2 to 4) stand as written** and are the second half of this pass. Order of work: rulings 13 and 14, then 15, then landmarks. If the budget runs out, stop with the finished parts whole and say which.

## Lead rulings (2026-12-18, after the second pass)

Read by the lead: the lilac frame shows four tones of separate summits, mesas and rises with no bowl. The game-view frame shows only peak tips over the place's own ridge; it proves the wiring.

18. **Rulings 12 to 15 are met.** Layers at 130, 190, 310 and 620 m, 558 triangles each; steps of 8.2 or more in 255 under `brown_fog`.
19. **Ruling 16 is withdrawn.** The layers are written after the timed steps; the clean-copy bake of the first half showed no place over its cap.
20. **Third pass is landmarks only:** rulings 4, 5, 6, the rest of 7, 8 and 9; criteria 2 to 4. The overlook anchor in `terrain_proving` stands high enough (on the ridge crest or the knoll) that the far layers and the tower's far twin both show in the third frame. Small leftovers ride along: the report note prints each layer's top elevation, the unit test header is corrected, and the 8-in-255 line gets its own mutation (a layer at 290 m).
21. **Follow-up, not this story:** the `broken` recipe's notches do not read as notches; a look story takes it.

## Lead rulings (2026-12-18, after the third pass)

Read by the lead: the overlook frame shows the ruin's far form 26 m from the eye as a flat black slab on a green knoll. A far form is a distant silhouette on one tone; that close it is a cut-out, not a tower.

22. **Rulings 4, 5 and 6 are met** on fixtures: far forms at 2.5 to 4.2 percent of the full triangles, silhouette areas 0.969 to 1.002 of the full piece, profile gap warning, overlook ray.
23. **A far form stands far.** The bake refuses a far form nearer than `far_form_distance_min` (100 m, far-forms knobs) to any overlook anchor or to the place's cells, naming the form and the distance. A unit test covers the refusal.
24. **Ruling 7's ruin on a knoll is withdrawn.** The knoll terrain shape leaves `terrain_proving` (it cost the bake about 9,000 triangles and pushed it near its cap). The ruin's far form moves beyond the rim, at least 100 m from the overlook, apart from the far keep by at least 30 degrees of bearing as seen from `crest_overlook`. The full kit tower failing this place's bake four ways is a follow-up for the look stories, not this one.
25. **Landmark forms separate from the layers.** A landmark far form is drawn a step darker than a far layer at its distance (`far_form_tone`, its own knob) so it does not merge with the layer behind. The retaken overlook frame must show both forms distinct from the layers.

## Lead rulings (2026-12-18, closing)

Read by the lead: from `crest_overlook` under `brown_fog`, two small towers stand on two mesa tops against paler peaks, 31 degrees apart, with four layers stepping back. It reads as a far country with two holds in it.

26. **Rulings 23 to 25 are met.** The ruin's far form stands 190 m off and the far keep 200 m, each about 118 m from the cells. A far form that is not drawn (the outline of a full piece standing in the place) is exempt from the distance rule; that reading is confirmed.
27. **Accepted as it stands:** the forms read where they break the skyline; against the mesa they are only 4 in 255 apart, because haze at 200 m swallows the tone. Their feet are placed for this one overlook.
28. **Follow-ups for the look stories:** a landmark far form that reads in front of a nearer layer (a haze share of its own, or placement before the layer); feet that sit right from every eye; the `broken` recipe's notches; a ruined crown that reads at distance; the full kit tower failing `terrain_proving`'s bake four ways (stair proxy fit under `kept` wear, terrain in the `floor_0` room box, loopholes measured as passages, buried corners on a plinth). `terrain_proving` bakes at 50 to 58 s on a slow machine against its 60 s cap; the next addition to it goes to a new proving place.
29. **Done.** 4510 tests.
