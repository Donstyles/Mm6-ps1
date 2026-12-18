# Story 038: Far ridges and mountains are layered silhouettes each paler than the nearer, and every landmark has a cheap far form with its own top profile

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** four layers, **THEN** each layer's mean haze luminance is greater than the nearer layer's by at least `layer_step` (6 in 255) and each layer is within 600 triangles.
- [ ] **GIVEN** a landmark and its far form, **THEN** the far form has at most 10 percent of the triangles and its silhouette area is within 10 percent of the full piece seen from the vista anchor.
- [ ] **GIVEN** two landmarks, **THEN** their top profiles differ by more than a set silhouette distance or the bake warns naming both.
- [ ] **GIVEN** a landmark mark, **THEN** from each `overlook` anchor naming it, a ray to its top is unobstructed by cell geometry or the bake fails naming anchor and landmark.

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

**Status**: [ ] Not yet created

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
