# Story 007: The bridge makes `PartyView` with the one `Camera3D`, and `present` writes it last each frame from the shown pose and `fov`

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Movement owns the view's values; the render bridge owns the one `Camera3D` and alone writes it, once a frame, last in its `f6_present` step (ADR-0017 Decisions 1 and 6; ADR-0002 Key Interfaces). This is the second of ADR-0017's Migration Plan stories, camera half: `PartyView` and its camera made in `setup`, `party_view_node()`, `present(clocks)`, and the one private writing function `_write_camera()`. The kick and `PictureView` are story 008.

**GDD**: `design/gdd/party-movement-and-camera.md` rules 19 and 20 (the view, drawn from 0.1 m), through ADR-0017; system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-movement-014` (one camera, `view_fov`, drawn from 0.1 m), whose story lives in the party-movement-and-view epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017: The party view; ADR-0002: The rendering path; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0017 Decision 6: a `Node3D` named `PartyView` with one child `Camera3D`, set before the tree: perspective, `keep_aspect = KEEP_HEIGHT`, `near = view_near`, `far = view_far`, doppler off, `cull_mask` per ADR-0002 Decision 12, `current = true`; no `add_child` (World structure adds it at stage 10 (e)). Written once a frame in `present`, after Combat presentation and Sound: the camera's `transform` (its parent stays at identity) from the drawn pose, `Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)`, and `fov` from `PartyViewSource.fov_deg()`, written only when above 0; near and far set once at Boot. ADR-0002 Key Interfaces: `party_view_node() -> Node3D`; `present(clocks: ClockView)`: the sun if a `place_loaded` was recorded, light strengths and masks, the clocks' globals, and last the camera through `_write_camera()`. ADR-0004 Decision 2: RenderBridge is the last `f6_present` step.
**ADR Version**: ADR-0017 2026-12-13; ADR-0002 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0017 and ADR-0002 Knowledge Risk)
**Engine Notes**: ADR-0017's probe ran Validation 15 headless under a `SubViewport`; it measured that the camera added this way is the viewport's camera and that a later camera does not take it. An orthographic camera striped the sun's shadow (ADR-0002): perspective only.

**Control Manifest Rules (Core, The party view; Presentation, Combat presentation and the camera)**:
- Required: the render bridge alone writes the camera, last in its `present`. (ADR-0017 D5, D6; ADR-0002 Key Interfaces)
- Required: `Camera3D` and `get_camera_3d` appear only under `src/render/`; `Camera3D.new()` only in `render_bridge.gd`. (ADR-0017 Guidelines)
- Forbidden: never `Camera3D` attributes, environment or compositor, `h_offset`/`v_offset`/`frustum_offset`, or a Tween on the camera. (ADR-0017 Alternatives)

---

## Acceptance Criteria

*From ADR-0017 Validation 15 (the camera parts):*

- [ ] **GIVEN** a bridge set up with a `FixedPartyView` (fov 60) and `ViewKnobs` `view_near` 0.1 and `view_far` 1000, its `party_view_node()` added to a 960 by 540 `SubViewport`, **WHEN** `present` runs, **THEN** the camera is the viewport's camera, perspective, `KEEP_HEIGHT`, near 0.1, far 1000, doppler off and current; its transform is the shown pose's, `PartyView` stays at identity, and a point 30° above the view line projects to picture y = 0.
- [ ] **GIVEN** the view's `fov_deg()` changed to 75, **WHEN** the next `present` runs, **THEN** the camera's `fov` is 75; **AND GIVEN** a `FixedPartyView` whose `fov_deg()` is -1.0, **THEN** `present` leaves `fov` unchanged and the bridge logs nothing (the keeper's one fault is the record).

---

## Implementation Notes

- The camera's `cull_mask`: the room layers 2 to 19 (ADR-0002 Decision 12). Whether it also holds held-back layer 1 waits on ADR-0001 naming the layer of plain surfaces built under no room: lead decision 8. Until then set 2 to 19 plus 1, and say so in the completion notes.
- `_write_camera()` reads the kick record (story 008); until story 008 lands, the drawn pose is the shown pose.
- `present`'s order is fixed now even where its parts are empty: place_loaded work (story 029), lights (story 012), clocks (story 009), camera last.

---

## Out of Scope

- Story 008: `ViewKick` and `PictureView`. Movement's keeper and the shown pose: party-movement-and-view epic. Adding `PartyView` under `PlaceRoot`: world-structure epic (stage 10 (e)). Registering `present` in `f6_present`: Boot stage 12 (boot epic). `make_current()` on `place_loaded`: story 029.

---

## Files

- `src/render/render_bridge.gd`
- `tests/integration/render/render_camera_written_last_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/render/render_camera_written_last_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`, `story-006-world-display-and-world-viewport.md`
- Other epics: `PartyViewSource`, `ViewKnobs`, `FixedPartyView` (party-movement-and-view; lead decision 14).
- Unlocks: story 008; the party view's picture in `production/epics/party-movement-and-view/EPIC.md`.
