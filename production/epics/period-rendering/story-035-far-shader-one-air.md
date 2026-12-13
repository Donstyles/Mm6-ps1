# Story 035: Far forms take the held place's haze by true distance, paler at each layer and never past 92 percent, and the composed frame passes the art director's value checks

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`) and the far shader
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-014-screen-and-haze-includes.md`
- Depends on: `production/epics/period-rendering/story-033-far-picture-viewport.md`
- Depends on: `production/epics/period-rendering/story-034-far-camera-and-view-far.md`
- Depends on: `production/epics/place-pipeline/story-071-far-forms-keep-profile-treeline-colour.md`
- Unlocks: place pipeline story 065 (its far-silhouette stills)
