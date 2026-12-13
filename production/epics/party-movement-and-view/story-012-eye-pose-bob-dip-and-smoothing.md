# Story 012: `PartyViewKeeper` builds the eye pose each frame from the feet, facing and tilt, with step smoothing, the step bob and the landing dip, and gives the view line

> **Epic**: Party movement and the party view
> **Status**: Complete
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

- [x] **GIVEN** the party standing with `view_bob` off, **THEN** the eye pose is 1.60 m above the feet; **GIVEN** standing with `view_bob` on, **THEN** level at 1.60 m; **GIVEN** walking at 5.0 m/s, **THEN** the eye height moves between 1.57 and 1.63 m, lowest at each footfall; **GIVEN** `view_bob` off, **THEN** it stays at 1.60 m while walking and landing. (AC-01, AC-21)
- [x] **GIVEN** formula 8 alone with landing speeds 3.6, 11.5 and 30 m/s, **THEN** the dips are 0, 0.035 and 0.12 m, each down in a straight line over the first quarter of `land_dip_time` and gone 0.2 s after the landing. (AC-21)
- [x] **GIVEN** `step_smooth_time` 0.08 and `step_height` 0.4, **WHEN** the body rises 0.2 m and 0.04 s later 0.2 m again, **THEN** at the second rise the gap is 0.3 m falling in a straight line to 0 at 0.08 s after it; rises of 0.3 then 0.3 give 0.4 (not 0.45); a rise of 0.3 then a drop of 0.3 give 0.15 the other way; **GIVEN** 0.40 m steps at 60 steps a second, **THEN** the eye height changes by no more than 0.10 m in one frame. (AC-43, AC-11 view part)
- [x] **GIVEN** the view at the eyes, **THEN** the view line starts at the eye pose and points along its `forward()`: level ahead for turn 0 and tilt 0, 30 deg up for tilt 30 deg; **GIVEN** no options handed, **THEN** `fov_deg()` is -1.0 with one fault on the first call only; **GIVEN** `ViewOptions` with `view_fov` 75, **THEN** 75 from the next step. (AC-23)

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
**Status**: [x] Created: 18 tests, 18 pass (`bash tests/run.sh movement_eye_pose`); the movement filter 128 pass

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`, `story-002-look-turns-and-tilts.md`
- Unlocks: story 013; story 005's `set_eyes` hook; story 015; period-rendering story 007's real input.

---

## Completion Notes (2026-12-14, gameplay-programmer)

- Built: `src/gameplay/movement/view_formulas.gd` (`ViewFormulas`: rule 9's gap, formula 7's bob, formula 8's dip and its shape, rule 20's ease, the short-way wrap), `eye_lift.gd` (`EyeLift`: the lift's state on the world clock; `note_rise`, `note_landing`, `advance`, `lift`, `reset`), `party_view_keeper.gd` (`PartyViewKeeper`: `set_eyes`, `eye_pose`, `shown_pose`, `at_eyes`, `fov_deg`, `set_options`). `tests/unit/movement/movement_fixtures.gd` gained `view_values` and `view_knobs`.
- Where the lift lives: `set_eyes` takes `lift` ready made (ADR-0017 Key Interfaces), so its state is a small object Movement owns, `EyeLift`, not the keeper. `view_bob` reaches it as an argument from Movement's stored options.
- Seen failing: the suite did not load before the build (`Identifier "ViewFormulas" not declared`).
- Deliberate break 1: `gap_after_step` returning `gap_left - rise` without the clamp: `test_two_rises_of_03_give_04_not_045` failed (expected -0.4, got -0.45); restored, 18 pass.
- Deliberate break 2: `DIP_DOWN_SHARE` 0.5: `test_the_dip_goes_down_straight_over_a_quarter_and_is_gone_at_dip_time` (expected 0.06, got 0.03) and `test_a_landing_during_a_smoothing_gap_adds_both` failed; restored, 18 pass.
- Deliberate break 3: `EyeLift.advance` not clearing the dip when `view_bob` is off: `test_bob_switched_off_mid_dip_ends_the_dip_at_once` failed (expected 0.0, got -0.024); restored, 18 pass.
- Fixed in code: `DIP_DOWN_SHARE` 0.25 (rule 19's "first quarter", the GDD's shape, as the ease is).
- Not built here (movement.gd is another builder's while stories 009 to 011 run): Movement making the keeper and an `EyeLift`, calling `set_eyes` at the seam in `step` (also while held), `view_keeper()` and `set_options`.
- Lead ruling needed: who wires `PartyViewKeeper` and `EyeLift` into `movement.gd` (the `set_eyes` seam, also with the world held, which today returns before it; `view_keeper()`; `set_options`), and in which story, since story 012 was told not to edit `movement.gd`.
- Lead ruling needed: how Movement measures a step's rise for `EyeLift.note_rise`. `CylinderWalker` reports no step event; the feet's height change on ground also holds slope travel, which rule 9 does not smooth.
- Observation for the game designer (AC-11's view part): a single 0.40 m riser moves the eye at most 0.083 m a frame at 60 frames a second (tested). A flight walked at full speed whose risers come less than `step_smooth_time` apart can exceed a quarter of a step in one frame, because rule 9 takes the part over `step_height` at once. Proved on real stairs in story 014 or 017.

## Lead rulings (2026-12-14, after build)

1. Wiring `PartyViewKeeper` and `EyeLift` into `movement.gd` (the `set_eyes` seam in `step()`, also while held; `view_keeper()`; `set_options`) is story 012b.
2. A step's rise comes from the walker: it reports a `STEPPED_UP` walk event carrying the rise of each step-up (not the slope's own climb). Movement feeds it to `EyeLift.note_rise`. Story 012b, with the walker change in world-queries.
3. Stair flights walked at full speed may move the eye more than a quarter step in a frame (rule 9 takes anything over `step_height` at once). Checked on real stairs in story 017.
