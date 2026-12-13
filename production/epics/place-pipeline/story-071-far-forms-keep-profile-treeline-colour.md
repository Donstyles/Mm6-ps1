# Story 071: A far form keeps every anchored landmark's top profile within one pixel, brings its treeline, and takes its colour from the far place's own bake, and a stale far form is a warning

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The art director's conditions 1 to 3 (accepted 2026-12-14): **silhouette first** (the bake draws each far form and its source exterior from the held place's eye samples at the 540-line picture; an anchored landmark's top profile may differ by at most one pixel, the rest warn at two; a landmark that fails keeps its own triangles inside the 20,000); **the treeline comes too** (tree stands and crowns as opaque hulls of their cards' outline, coloured by their atlas's mean; conifers keep pointed tops where the grid allows); **colour from the baked far place** (the far place's baked light times its texture's mean, averaged in linear light, weighted by alpha, never relit by the held place). Integration because the profile check draws pictures under Xvfb.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (the art director's conditions 1 to 3)
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14)
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use. The profile drawing runs on the software renderer under Xvfb with Compatibility, as the picture test does.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: the bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a far form whose clustering bends an anchored landmark's top profile by 2 pixels from one eye sample, **WHEN** baked, **THEN** the bake fails naming the place, the landmark and the eye; **AND** with the landmark kept at its own triangles (inside 20,000) it passes. A non-landmark difference of 2 pixels is a warning, of 3 a warning naming the eye.
- [ ] **GIVEN** a wooded ridge of broadleaf and conifer stands, **THEN** the far form's top profile includes the crowns (within one grid cell of their tops), the conifers keep a pointed top where the grid is finer than the crown, and the hulls' colour is their atlas's alpha-weighted mean within 1 in 255.
- [ ] **GIVEN** a far place's baked vertex light and texture means, **THEN** each far-form vertex colour equals their product averaged in linear light within 1 in 255; **AND** changing the held place's sun leaves the far form's bytes unchanged.
- [ ] **GIVEN** a change to the source place's light or textures after its far form was baked, **THEN** the held place's bake warns that the far form is stale, naming both places, until it is rebaked.

---

## Implementation Notes

- The profile is the top edge of the drawn mask per pixel column; a landmark is any mark the source layout anchors as one (story 038).

---

## Out of Scope

- Conditions 4 and 5 (one air; nearer than 400 m shown beside the real thing): period rendering story 035.

---

## Files

- `tools/place/bake/far_form_checks.gd`
- `tests/integration/places/place_far_form_conditions_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_far_form_conditions_test.gd`, must exist and pass under `bash tests/run.sh` (or the picture runner, if it draws); a retained frame of one far form beside its exterior in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-070-kingdom-layout-and-far-forms.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: period rendering story 035; `story-065-look-sky-distance-composition.md` (re-read against far forms)
