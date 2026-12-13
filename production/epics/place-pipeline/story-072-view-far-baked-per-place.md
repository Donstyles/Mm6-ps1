# Story 072: Each place's `view_far` is baked from its longest sight plus 5 percent, kept within 300 to 4,000 m, and the far picture's `far_near` and `far_far` are written beside it

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The world camera's far is now per place (ADR-0017 amendment 2026-12-14): the render bridge sets it from the manifest at `place_loaded`. The bake computes it from the visibility bake's own rays, and the far picture's depth range from the FAR-layer far forms.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (`view_far`, the far picture's near and far) and Decision 8 (`view_far` row); ADR-0017 amendment 2026-12-14
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0017 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture whose longest step-3 ray travels 1,800 m before its hit, **WHEN** baked, **THEN** `view_far` is 1,890 m, and is raised to cover the farthest point of every WORLD-layer far form.
- [ ] **GIVEN** a place whose figure would pass 4,000 m, **THEN** the bake fails naming the place and the eye of the longest ray.
- [ ] **GIVEN** two held-place surfaces 4 m apart along one ray at 2,500 m, **THEN** the bake warns naming their pieces (ADR-0020 V4: 8 m needed between 2,000 and 4,000 m); at 10 m apart, no warning.
- [ ] **GIVEN** FAR-layer far forms, **THEN** `far_near` is 90 percent of the nearest one's nearest distance and `far_far` 110 percent of the farthest one's farthest; past `far_reach` (8,000 m) the bake fails; with none, both are 0.
- [ ] **GIVEN** any baked `view_far`, **THEN** `view_far > view_near x 1000` holds (ADR-0017's check).

---

## Implementation Notes

- **Lead ruling needed:** a place whose longest sight is under 300 m. ADR-0020 says only that the figure lies inside 300 to 4,000 m. Default: written as 300 m (the range's floor), no failure.

---

## Out of Scope

- Setting the camera: period rendering story 034.

---

## Files

- `tools/place/bake/view_far.gd`
- `src/world/place_data/place_manifest.gd (fields `view_far`, `far_near`, `far_far`)`
- `tests/unit/places/place_view_far_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_view_far_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-021-room-visibility-table.md`
- Depends on: `production/epics/place-pipeline/story-070-kingdom-layout-and-far-forms.md`
- Unlocks: period rendering story 034

## Lead rulings (2026-12-14)

1. `PlaceManifest.view_far`, `far_near` and `far_far` already exist (period-rendering story 033). This story's bake writes all three. `far_near` is 90 percent of the nearest far form's nearest distance, and `far_far` is 110 percent of the farthest's, at most 8,000 m. Both are 0 when the place has no far picture.
