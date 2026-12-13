# Story 034: The far camera is written in the same `_write_camera` call as the world camera, with its pose and `fov`, and the world camera's far follows the held place's `view_far`

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0017's amendment of 2026-12-14: `near` is set once at Boot, `far` per place from the manifest's `view_far` at `place_loaded` (back to the knob with no place held). The far camera is the render bridge's alone, written in the same `_write_camera` call, same shown pose and `fov`, `near` and `far` from `far_near` and `far_far`. Its proof is ADR-0020 Validation 10, including Verification Required 3 (the far picture drawn in the same frame as the world picture that shows it).

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` (amended 2026-12-14, third) and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (the far picture's camera; `view_far`); ADR-0017 amendment 2026-12-14
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0017 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Compatibility (OpenGL 3.3); pictures on Mesa llvmpipe under Xvfb. The far picture's draw order within one frame is unmeasured (ADR-0020 Verification Required 3); check every engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Foundation, Rendering (ADR-0002); ADR-0020 Guidelines until the manifest carries them)**:
- Required: the render bridge alone writes the cameras, the sun, lights and shader globals, once a frame in `f6_present`. (ADR-0002, ADR-0017)

---

## Acceptance Criteria

- [ ] **GIVEN** a held place, **WHEN** `place_loaded` is heard, **THEN** the bridge records only, and that frame's `present` sets the world camera's `far` to the manifest's `view_far`; with no place held it is the knob's `view_far`.
- [ ] **GIVEN** every frame, **THEN** the far camera has the world camera's pose and `fov`, and `near` and `far` from `far_near` and `far_far`.
- [ ] **GIVEN** a camera turning 3 degrees a frame for 60 frames, **THEN** a far marker and a world marker set on one line stay on one line within 1 pixel in every frame (Verification Required 3).
- [ ] **GIVEN** V4's set-up in the far picture (two tilted quads 2 m apart at 5 km, `near` at 1,000 m), **THEN** the nearer one shows over the whole overlap (share 1.00).
- [ ] **GIVEN** the render ban check, **WHEN** a script outside the bridge writes the far camera, **THEN** the check fails.

---

## Implementation Notes

- If Verification Required 3 fails (a frame late), the record's technical director is told before any other fix.

---

## Out of Scope

- The camera on a real card: the measuring epic's.

---

## Files

- `src/render/render_bridge.gd (`_write_camera`)`
- `tests/picture/render/far_camera_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/picture/render/far_camera_test.gd`, must exist and pass under the picture runner.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-007-the-one-camera-written-last.md`
- Depends on: `production/epics/period-rendering/story-029-place-loaded-points-the-sun.md`
- Depends on: `production/epics/period-rendering/story-033-far-picture-viewport.md`
- Depends on: `production/epics/place-pipeline/story-072-view-far-baked-per-place.md`
- Unlocks: `story-035-far-shader-one-air.md`

## Completion Notes (2026-12-14)

Built in `src/render/render_bridge.gd`: `_write_camera()` (last in `present`) sets the world camera's `far` from the manifest's `view_far` (the knob's with none held or none baked) and writes the far camera's pose, `fov`, `near` and `far` (`far_near`, `far_far`; the world camera's range when the place has no far picture); `far_camera()`; the far sky dome follows its eye. `tools/ci/render_check.sh` gained "far camera named outside render_bridge.gd", planted in `render_ban_check_test.gd`.
Tests: `tests/integration/render/render_far_camera_test.gd` (8, headless); `tests/picture/render_far_camera_picture.gd` (4 checks). Deviation: the story names `tests/picture/render/far_camera_test.gd`; the picture runner globs only `tests/picture/*_picture.gd`.
Measured: 60 frames at 3 degrees, worst far-to-world offset 0.50 px (Verification Required 3 holds, no frame late). V4 in the far picture: nearer shows over 1.000 at 2 m, 5 km, near 1,000.
Seen failing: 2 failed and script errors on the missing `view_far` and `far_camera()` before the code. Deliberate break: the far camera one frame late fails the pair check from frame 1. A break of `near` to 0.1 did NOT fail the V4 check (llvmpipe's depth is finer than the ADR's measure), so V4 here is a pass that does not discriminate; the real card is the measuring epic's.
Pose: until story 007 the far camera copies the handed world camera as it stands.

## Lead rulings (2026-12-14)

1. `PieceCuller` (place pipeline stories 022 and 076) extends `FarRowSource`. Its `far_picture_wanted()` is true when the eye's row holds a far-form bit or an open-air piece. The App wiring `bridge.hand_far_row_source(culler)` is the lead's (wiring item 20). Until then the far picture always updates. Accepted.
2. The place loader (world-structure-and-loading epic) puts each FAR-layer far form under `bridge.far_picture().forms_root()`, gives the world's sky mesh `world_sky_material()`, and hands the place's sky to `set_sky_texture()`. Those stories carry it.
3. The bake writes `view_far`, `far_near` and `far_far` (place pipeline story 072). The other ADR-0020 manifest fields are added by the stories that bake them.
4. The `render_check.sh` rule banning `far_camera` and `FarCamera` outside the bridge stands. A new owner of the far camera changes the rule in the same commit.
5. The picture test file at `tests/picture/render_far_camera_picture.gd` is accepted, because the runner reads only `tests/picture/*_picture.gd`. Stills are written by running the suite directly with `-- --stills`.
6. The `near` 0.1 depth check does not discriminate on llvmpipe. It is kept as a guard, and the measuring epic owns the real-card check.
