# Story 012: `PartyViewKeeper` builds the eye pose each frame from the feet, facing and tilt, with step smoothing, the step bob and the landing dip, and gives the view line

> **Epic**: Party movement and the party view
> **Status**: Ready
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0017 Decisions 1, 2 and 9: `PartyViewKeeper extends PartyViewSource` (the base, `EyePoseSource`, `ViewPose` and `ViewKnobs` exist, made by period-rendering story 005; this story builds the keeper itself). `set_eyes(feet, yaw, pitch, lift, looked)` is called by Movement every frame in `w4_bodies`, also with the world held. `lift` is the step-smoothing gap (rule 9, ruling R87) plus the bob (formula 7) plus the landing dip (formula 8), each kept as pure formulas on the world clock. With no lease the shown pose is the eye pose and `at_eyes()` is true. `fov_deg()` is the handed `view_fov`, or -1.0 with one fault on the first call before any options. `set_options(ViewOptions)` records only.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 9 (view), 19, 21; Formulas 7 and 8; AC-01 (eye height), AC-11 (view part), AC-21 (Logic parts), AC-23, AC-43.
**Requirement**: `TR-movement-014`, `TR-movement-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0017: The party view (Decisions 1, 2, 8, 9; Key Interfaces); ADR-0015 (options through `OptionsHandout`)
**ADR Decision Summary**: Movement owns the view's values in a pure keeper (no node, no engine call); the eye pose (feet + `eye_height` + gap + bob + dip; yaw the body's facing; pitch the tilt) is never borrowed or kicked; play modules hold it as `EyePoseSource`; the render bridge alone writes the camera from the shown pose.
**ADR Version**: ADR-0017 2026-12-13; ADR-0015 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` bases (4.5); typed overrides return explicitly (4.7).

**Control Manifest Rules (Core, The party view)**:
- Required: Movement owns the view's values through the pure `PartyViewKeeper`; `set_eyes` is called every frame. (ADR-0017 D1, Guidelines)
- Required: yaw in [0, 2 pi), no roll. (ADR-0017 D2)
- Forbidden: reading the shown or kicked view in play; any `Camera3D` under `src/gameplay/`. (ADR-0017 D2, Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the party standing with `view_bob` off, **THEN** the eye pose is 1.60 m above the feet; **GIVEN** standing with `view_bob` on, **THEN** level at 1.60 m; **GIVEN** walking at 5.0 m/s, **THEN** the eye height moves between 1.57 and 1.63 m, lowest at each footfall; **GIVEN** `view_bob` off, **THEN** it stays at 1.60 m while walking and landing. (AC-01, AC-21)
- [ ] **GIVEN** formula 8 alone with landing speeds 3.6, 11.5 and 30 m/s, **THEN** the dips are 0, 0.035 and 0.12 m, each down in a straight line over the first quarter of `land_dip_time` and gone 0.2 s after the landing. (AC-21)
- [ ] **GIVEN** `step_smooth_time` 0.08 and `step_height` 0.4, **WHEN** the body rises 0.2 m and 0.04 s later 0.2 m again, **THEN** at the second rise the gap is 0.3 m falling in a straight line to 0 at 0.08 s after it; rises of 0.3 then 0.3 give 0.4 (not 0.45); a rise of 0.3 then a drop of 0.3 give 0.15 the other way; **GIVEN** 0.40 m steps at 60 steps a second, **THEN** the eye height changes by no more than 0.10 m in one frame. (AC-43, AC-11 view part)
- [ ] **GIVEN** the view at the eyes, **THEN** the view line starts at the eye pose and points along its `forward()`: level ahead for turn 0 and tilt 0, 30 deg up for tilt 30 deg; **GIVEN** no options handed, **THEN** `fov_deg()` is -1.0 with one fault on the first call only; **GIVEN** `ViewOptions` with `view_fov` 75, **THEN** 75 from the next step. (AC-23)

---

## Implementation Notes

- The bob's phase comes from distance walked on ground (formula 7, `step_length`), so it is the same at any step length; the footfall count of story 007 and the bob's low point share that distance.
- AC-23's lent and returning parts are story 013's.
- AC-21's picture parts (a mark 30 deg above the view line on the top edge; the horizon level) are drawn by the render bridge and proved in story 016.

---

## Files

- `src/gameplay/movement/party_view_keeper.gd`, `view_formulas.gd` (or in `movement_formulas.gd`)
- `tests/unit/movement/movement_eye_pose_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Heights to 0.005 m in Logic tests. Edge cases: a landing during a step-smoothing gap (both added); `view_bob` switched off mid-dip (the dip ends at once from the next step); set_eyes with the world held keeps bob, dip and gap where they are.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_eye_pose_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`, `story-002-look-turns-and-tilts.md`
- Unlocks: story 013; story 005's `set_eyes` hook; story 015; period-rendering story 007's real input.
