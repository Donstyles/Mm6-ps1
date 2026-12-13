# Story 033: A far picture, a child of `WorldViewport` with its own `World3D`, holds the sky and the far forms, the world's sky mesh shows it at `SCREEN_UV`, and it stops updating when no far form and no open-air piece is in the row

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Decision 4 and ADR-0002's third amendment: landmarks 2 to 8 km off are drawn in a second `SubViewport`, a child of the world viewport so the engine draws it first, the same size, with its own `World3D` holding only the sky mesh and the FAR-layer far forms, and no light. The sky's gradient moves into it, so "the camera clears to the place's far haze colour behind it" now describes the far picture; the world picture's sky mesh draws the far picture's texture at `SCREEN_UV`. Underground (no far-form bit and no open-air piece in the eye's row) the far viewport is set to `UPDATE_DISABLED`, saving the whole pass.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (the far picture) and Decision 3 (the far picture row); ADR-0002 amendment 2026-12-14 (third)
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m). ADR-0020 Decision 3: each frame in `f6_present` the render bridge's `PieceCuller` takes the eye piece from the shown eye (held on -1) and, on a change, applies the difference of the two rows with `RenderingServer.instance_set_visible` on the RIDs the loader collected; part pictures by their piece; `LightPool` leaves unlit a light whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when no far-form bit and no open-air piece is in the row; sound is never culled; no other code changes a cell mesh's visibility.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0002 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility (OpenGL 3.3); pictures on Mesa llvmpipe under Xvfb. The far picture's draw order within one frame is unmeasured (ADR-0020 Verification Required 3); check every engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: the render bridge alone writes the cameras, the sun, lights and shader globals, once a frame in `f6_present`. (ADR-0002, ADR-0017)
- Forbidden: any light in the far world. (ADR-0020 D4)

---

## Acceptance Criteria

- [ ] **GIVEN** Boot and a held place with FAR-layer forms, **THEN** the far `SubViewport` is a child of `WorldViewport`, the same size after every resize, with its own `World3D` holding only the sky mesh and those far forms, and no light.
- [ ] **GIVEN** the world picture, **THEN** its sky mesh shows the far picture's texture at `SCREEN_UV`, and the far picture clears to the place's far haze colour.
- [ ] **GIVEN** the eye moving from open air into a cave whose row has no far-form bit and no open-air piece, **THEN** the far viewport's update mode is `UPDATE_DISABLED` in that frame, and back to updating the frame the eye returns.
- [ ] **GIVEN** the far picture's frame, **THEN** it holds at most 32 draw calls and 100,000 primitives (the engine's counters), and they are counted in the frame's 1,000 and 300,000.
- [ ] **GIVEN** an open-air view and a cave view of the fixture, **THEN** retained screenshots of both are in `production/qa/evidence/`.

---

## Implementation Notes

- Moving the sky's gradient changes story 021's sky shader use; the plain sky shader itself is unchanged.

---

## Out of Scope

- The far camera: story 034. The far shader's haze: story 035.

---

## Files

- `src/render/far_picture.gd`
- `src/render/render_bridge.gd (the far viewport's switch)`
- `tests/integration/render/render_far_picture_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_far_picture_test.gd`, must exist and pass under `bash tests/run.sh` (or the picture runner); retained screenshots in `production/qa/evidence/`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-006-world-display-and-world-viewport.md`
- Depends on: `production/epics/period-rendering/story-021-plain-world-shaders-and-their-order.md`
- Depends on: `production/epics/period-rendering/story-029-place-loaded-points-the-sun.md`
- Depends on: `production/epics/place-pipeline/story-022-drawing-follows-the-table.md`
- Depends on: `production/epics/place-pipeline/story-076-loader-records-piece-rids.md`
- Unlocks: `story-034-far-camera-and-view-far.md`, `story-035-far-shader-one-air.md`; place pipeline story 077

## Completion Notes (2026-12-14)

Built: `src/render/far_picture.gd` (`FarPicture`), `far_row_source.gd` (`FarRowSource`, the seam for `PieceCuller`), `shaders/spatial_env_sky_far.gdshader`, the bridge's `far_picture()`, `hand_far_row_source()`, the far size in `_fit_world_viewport`, the clear colour in `_apply_place`, the update switch in `present`. `PlaceManifest` gained `view_far`, `far_near`, `far_far` (ADR-0020 Key Interfaces names).
Tests: `tests/integration/render/render_far_picture_test.gd` (7, headless) and `tests/picture/render_far_picture_picture.gd` (11 checks: clear colour, SCREEN_UV show mean 0.001 in 255, 9 far draw calls and 31,692 primitives with the sky and eight forms, cave switch). Stills in `production/qa/evidence/period-rendering-story-033-far-picture/`.
Seen failing: the suite did not load ("BROKEN ... the suite does not load") before the code. Deliberate breaks: the show flipped in v (mean 51.6, 3 checks fail); the update switch made a no-op (the update-mode test fails).
Open: the real `PieceCuller` answer to `FarRowSource`, the loader placing forms under `forms_root()` and giving the sky mesh `world_sky_material()` (place pipeline 022, 076).

## Lead rulings (2026-12-14)

1. `PieceCuller` (place pipeline stories 022 and 076) extends `FarRowSource`. Its `far_picture_wanted()` is true when the eye's row holds a far-form bit or an open-air piece. The App wiring `bridge.hand_far_row_source(culler)` is the lead's (wiring item 20). Until then the far picture always updates. Accepted.
2. The place loader (world-structure-and-loading epic) puts each FAR-layer far form under `bridge.far_picture().forms_root()`, gives the world's sky mesh `world_sky_material()`, and hands the place's sky to `set_sky_texture()`. Those stories carry it.
3. The bake writes `view_far`, `far_near` and `far_far` (place pipeline story 072). The other ADR-0020 manifest fields are added by the stories that bake them.
4. The `render_check.sh` rule banning `far_camera` and `FarCamera` outside the bridge stands. A new owner of the far camera changes the rule in the same commit.
5. The picture test file at `tests/picture/render_far_camera_picture.gd` is accepted, because the runner reads only `tests/picture/*_picture.gd`. Stills are written by running the suite directly with `-- --stills`.
6. The `near` 0.1 depth check does not discriminate on llvmpipe. It is kept as a guard, and the measuring epic owns the real-card check.
