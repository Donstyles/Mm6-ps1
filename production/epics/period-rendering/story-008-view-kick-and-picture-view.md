# Story 008: The kick turns only the drawn picture, and `PictureView` places a world point where it is drawn, faulting once when asked before this frame's kick

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3 (the fight: Combat presentation writes the kick and places marks)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A blow jolts the picture by two small angles, never the eyes play reads (ADR-0017 Decision 5). The bridge makes `ViewKick` and hands it to Combat presentation only; Combat presentation writes it every frame; the bridge lays it on the shown pose in `_write_camera()`. `PictureView` is the one way to ask where a world point falls in the drawn picture, for marks drawn over it; it calls `_write_camera()` through a `Callable` first, so a mark placed after this frame's kick matches the picture.

**GDD**: `design/gdd/combat-presentation-and-feedback.md` rules 32, 33 and formula 6 (through ADR-0017); system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-012` (the kick half), whose story lives in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017: The party view; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0017 Decision 5 and Key Interfaces: `ViewKick extends RefCounted` (`yaw_deg`, `pitch_deg`, `written_frame` -1 before the first write; `set_kick(yaw, pitch, frame)`), made once by the bridge; the drawn pose is yaw + `deg_to_rad(yaw_deg)`, pitch + `deg_to_rad(pitch_deg)`, pitch not clamped; the bridge clears nothing. Decision 6: `PictureView extends RefCounted`, holds Callables of the bridge only; `picture_point(point) -> Vector2` first calls `_write_camera()`; a `written_frame` that differs from the bridge's `ClockView.frame_index()` is "before this frame's set_kick": one fault, last frame's kick; `is_behind(point) -> bool`. Formula 6's yardstick: 3° at fov 60 and 540 lines is 24.5 px.
**ADR Version**: ADR-0017 2026-12-13; ADR-0002 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0017 Knowledge Risk)
**Engine Notes**: `Camera3D.unproject_position` and `is_position_behind`, as ADR-0017's probe used them.

**Control Manifest Rules (Presentation, Combat presentation and the camera)**:
- Required: Combat presentation writes the kick's two angles every frame, before `picture_point`. (ADR-0017 D5, Guidelines)
- Forbidden: `ViewKick` and `PictureView` appear only in `src/render/`, `src/presentation/combat/` and `src/app/`. (ADR-0017 Guidelines)
- Forbidden (Core, The party view): never read the shown or kicked view in play. (ADR-0017 D2)

---

## Acceptance Criteria

*From ADR-0017 Validation 15 (the kick and `picture_point` parts) and Validation 13:*

- [ ] **GIVEN** the bridge's camera in a 960 by 540 `SubViewport` at fov 60, **WHEN** `ViewKick.set_kick(3.0, 0.0, frame)` is written and `present` runs, **THEN** a point straight ahead moves 24.5 ± 0.5 px in the drawn picture and in `picture_point`, and the keeper's `eye_pose` and `shown_pose` are unchanged.
- [ ] **GIVEN** a frame in which `set_kick` has not yet been called, **WHEN** `picture_point` is asked, **THEN** it logs one fault and answers with last frame's kick; **AND** `is_behind` is true for a point behind the camera and false for one ahead.

---

## Implementation Notes

- `view_kick()` and `picture_view()` are made once in `setup` and return the same objects every call.
- `PictureView` holds `Callable`s of the bridge (`_write_camera` and a frame reader), never the bridge itself (ADR-0005 Decision 3, rule 4).
- The kick's formula and its writing every frame are Combat presentation's story; the test writes the kick by hand.

---

## Out of Scope

- The kick's size and its clock (Combat presentation). The CI greps on `ViewKick` and `PictureView` (story 026).

---

## Files

- `src/render/view_kick.gd`, `src/render/picture_view.gd`, `src/render/render_bridge.gd`
- `tests/integration/render/render_kick_and_picture_view_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_kick_and_picture_view_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-007-the-one-camera-written-last.md`
- Unlocks: Combat presentation's kick and mark stories (`production/epics/combat-presentation/EPIC.md`); the boot epic's stage 10 (d) hand-over of `view_kick()` and `picture_view()`.
