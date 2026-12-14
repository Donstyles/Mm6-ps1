# Story 007: The bridge makes `PartyView` with the one `Camera3D`, and `present` writes it last each frame from the shown pose and `fov`

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built; Builder notes below)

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

**Status**: [x] Created and passing: `bash tests/run.sh render_camera_written_last`: 15 passed, 0 failed (2026-12-14).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`, `story-006-world-display-and-world-viewport.md`
- Other epics: `PartyViewSource`, `ViewKnobs`, `FixedPartyView` (party-movement-and-view; lead decision 14).
- Unlocks: story 008; the party view's picture in `production/epics/party-movement-and-view/EPIC.md`.

---

## Builder notes (2026-12-14, engine-programmer, under the owner's standing leave)

**Built.**
- `src/render/render_bridge.gd`: `setup` makes `PartyView` (a `Node3D`) with one child `Camera3D` named `Camera`, set before the tree: perspective, `KEEP_HEIGHT`, `near` `view_near`, `far` `view_far`, `cull_mask` `VIEW_CULL_MASK`, `current = true`; added to nothing. `party_view_node()`. `_write_camera()`, still last in `present`, now first reads the shown pose into a `ViewPose` made once and writes the camera's `transform` from `ViewPose.to_transform()` (`Basis.from_euler(Vector3(pitch, yaw, 0))`, the origin), and `fov` from `fov_deg()` only when above 0; then the far camera from the camera as just written (story 034, unchanged). `teardown` frees `PartyView` when it has no parent, and leaves one in the tree to its parent. `hand_camera` is removed (decision 2).
- `src/app/boot_stages.gd` (the lead's leave for `src/app/`): stage 10 (e) hands `render_bridge.party_view_node()` to `WorldStructure.setup` as its `party_view` (ADR-0017 Guideline 6 (e)), null when the bridge was not built. The camera enters the tree under `PlaceRoot` and is `WorldViewport`'s camera from Boot.
- Tests: new `tests/integration/render/render_camera_written_last_test.gd` (15). Moved off `hand_camera` onto the bridge's own camera, driven through the rig's `FixedPartyView`: `render_far_camera_test.gd`, `render_place_loaded_test.gd`, `render_far_picture_test.gd`, and the picture suites `render_far_camera_picture.gd`, `render_far_picture_picture.gd`, `render_far_forms_one_air_picture.gd`. App: `world_structure_boot_test.gd` (PartyView is World structure's one standing child; its camera is `WorldViewport`'s), `app_builds_world_display_and_render_bridge_test.gd` (+1: each frame writes the camera from the keeper's shown pose and the handed `view_fov`, no fault). `world_structure_shot.gd` now shoots through the real camera and takes `--stand-at-arrival`.

**Decisions.**
1. **Cull mask is layers 1 to 19** (`(1 << 19) - 1`, 524287), as the Implementation Notes say until lead decision 8: the room layers 2 to 19 plus held-back layer 1. Layer 20 is not drawn.
2. **`hand_camera` is gone.** Keeping it would leave a second camera the bridge writes (ADR-0017 D6: "only one `Camera3D` in `WorldViewport`; a picture test moves the render bridge's own camera"). Every user now adds `party_view_node()` where its camera was and moves the view through `FixedPartyView`. Story 029's note "story 007 hands its camera to `hand_camera`" is met by `setup` setting the bridge's own `_camera`.
3. **Doppler off is left at the engine's default**, not written: `spine_check.sh` bans `doppler_tracking` outside frame and app code. The test asserts `DOPPLER_TRACKING_DISABLED`.
4. **`fov` before any options is never written.** The engine refuses a `fov` under 1 with an `ERROR:` line, so the "only above 0" rule is also what keeps that line out.
5. **Teardown frees an unadded `PartyView`.** A bridge set up and never handed to World structure (the rigs, a Boot that stops before (e)) would otherwise leave an orphan node. One in the tree goes with its parent (`PlaceRoot`, freed with App's tree).
6. **The near test compares to 1e-6.** The camera keeps 32-bit floats, so 0.1 comes back as the nearest one.
7. **The stage 10 (e) hand-over is done here**, though Out of Scope names it the world-structure epic's: without it the camera is never in the tree and Exploring stays grey, which this story was asked to end. It is one argument at the call world story 013 left null for it.

**Seen failing.** Before the build the new suite failed with script errors (`Nonexistent function 'party_view_node'`). Deliberate breaks, each restored (diff clean): (a) no pose write failed 3 tests (the 30 degree projection, the pose in and out of the tree); (b) `fov` written when -1: the assertions pass, because the engine refuses the value, but the run fails on its `ERROR: Condition "p_fov < 1 || p_fov > 179"` lines (exit 3); (c) layer 20 in the mask failed `test_the_camera_is_set_before_the_tree_as_decision_6_says`; (d) App handing null for the party view failed 3 app tests (the new frame test, `world_structure_boot_test`, `app_start_up_try_again_test`); (e) the world camera written after the far camera failed `test_the_far_camera_is_written_from_the_same_pose_and_fov_in_the_same_present` and `render_far_camera_test::test_the_far_camera_has_the_world_cameras_pose_and_fov_every_frame`.

**Runs.** `bash tests/run.sh render`: 322 passed, 33 suites, `render_camera_written_last` 15 passed; `bash tests/run.sh app`: 205 passed, 29 suites; picture suites `render_far_camera` (4 checks), `render_far_picture` (11), `render_far_forms_one_air` (33) PASS; `spine_check.sh`, `render_check.sh`, `persistence_call_check.sh` exit 0. Full `bash tests/run.sh`: 3504 passed, 1 failed (`tests/unit/party/party_natural_test.gd::test_only_the_build_and_raise_natural_write_the_natural_table`, on another builder's uncommitted `src/party/heroes_and_party.gd`; not this story's).

**Shots** (`production/qa/evidence/period-rendering-story-007-the-one-camera/`, `run-log.txt` has the lines; `xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 --audio-driver Dummy res://tests/integration/app/world_structure_shot.tscn -- --shot-dir=<dir> [--stand-at-arrival]`, exit 0 both; `gl_compatibility`; `PartyView` under `PlaceRoot`, its camera `WorldViewport`'s; `black_frames=[]`):
- `01-loading-first-frame-1280x720.png` (read back): flat grey `4d4d4d`, the viewport's clear colour before `place_loaded`. No Loading screen yet (interface epic).
- `02-exploring-first-frame-gate-court-1280x720.png` (read back): the whole window is the place's far haze colour `d4d7c9`, flat. The real camera is current and cleared by the bridge on `place_loaded`, at the keeper's eye: origin (0, 1.6, 0), yaw 0, fov 60, near 0.1, far 1000, cull mask 524287. **App never places the party**: Movement's `place_at` is not in the launch list, and Movement walks over the `NoWorldQuery` stand-in, so the eye is at the world origin, where nothing of `gate_court` is in front of it. This is the game as it stands.
- `03-exploring-first-frame-gate-court-stood-at-arrival-1280x720.png` (read back): the same run, but the shot script stands the party at `gate_court/arrival/road` with Movement's `start_at` (feet (15, -1.27, 47.5)) once the load is `DONE`, still in Loading. Drawn by the bridge's camera from the keeper's shown pose (eye y 0.33, facing up the road): the pale ground falling away, the gatehouse with its dark arch at the centre on the horizon, wall runs to the left and right, the far haze sky above. The wall feet still show the serrated dark line (place-pipeline story 018's). Nothing is black.
- At quit both runs print the known `8 ObjectDB instances were leaked`, `6 resources still in use` and the `haze_*` shader-global warnings: world-structure story 013 ruling 2 gives them to story 013b. Not changed here.

**Lead rulings needed.**
1. Placing the party at the launch: add Movement's `place_at(arrival)` to the launch tasks (ADR-0008 Decision 4), and build `WorldQuery` in App so `place_at` finds ground. Until then the game's first Exploring frame is shot 02 (haze only), not shot 03. Which story takes it (party-movement's App story, or world-structure's)?
2. Confirm decision 2 (`hand_camera` removed) and decision 7 (the stage 10 (e) hand-over landed here).
3. Lead decision 8 is still open: the camera draws layer 1 until ADR-0001 names the layer of plain surfaces built under no room.
4. `Services.party_view` (ADR-0005, "`Services.party_view` is the render bridge's node") is not added; nothing reads it yet. Add it with the first reader, or now?

## Lead rulings (2026-12-14, after build)

1. Placing the party at launch goes to world-structure story 013c (the launch places the party at the arrival point), which needs world-queries story 014 (App hands the real `PhysicsWorldQuery`). Until both land, the game's first Exploring frame is shot 02 (flat haze), not shot 03.
2. Decision 2 (`hand_camera` removed, one camera written, ADR-0017 Decision 6) and decision 6 (the stage 10 (e) hand-over of `party_view_node()` done here) are confirmed.
3. Lead decision 8 stays open: the camera draws layer 1 until ADR-0001 names the layer for surfaces built under no room.
4. `Services.party_view` is added with its first reader, not now.
5. Story 029's notes are updated: the camera is the bridge's own; `hand_camera` no longer exists.
6. The lead looked at shot 03: gate court through the real camera from the arrival point, the gatehouse and its arch at the centre.

Status: Complete.
