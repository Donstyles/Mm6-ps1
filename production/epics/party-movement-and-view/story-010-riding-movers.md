# Story 010: The party rides a mover exactly and turns with it, keeps its speed stepping off into the air, is pushed aside or reports the mover blocked, and is never left inside anything

> **Epic**: Party movement and the party view
> **Status**: Complete
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 16 through ADR-0010 Decision 6 step 2: riding (`now * before.inverse() * feet`, the facing turned by the part's yaw), pushes by parts in `part_id` order along their flat displacement only, a part moving up or down onto the body blocked, every block told through `BlockReporter.report_blocked(part_id)`, and the carried speed kept In the air until the first touch. A mover above `platform_speed_max` logs one fault naming it. Parts are moved by a test owner through `PartMover` before Movement's step.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 16; AC-18.
**Requirement**: `TR-movement-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010 (Decision 6, Decision 7's `MASK_WORLD` on a mover); ADR-0004 (`w4_bodies` order: parts' owner, Movement, creature push, settle)
**ADR Decision Summary**: Only the parts' owner moves a part, through `PartMover`; Movement decides a body is blocked; the owner decides what the part does; no frame ends with a body inside a part; a blocked part may stop one frame's travel short.
**ADR Version**: ADR-0010 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: parts are server static bodies moved with `body_set_state`, never kinematic (`AnimatableBody3D` is one tick late).

**Control Manifest Rules (Core, World queries)**:
- Required: a part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- Forbidden: moving a part by changing its layer or as a kinematic body. (ADR-0010 D6)

---

## Acceptance Criteria

- [x] **GIVEN** the party standing on a lift rising at 2 m/s, a platform sliding at 3 m/s and one turning at 30 deg a second, each for 3 s, **THEN** it is within 0.02 m of its place on each and on the third its facing has turned 90 deg. (AC-18)
- [x] **GIVEN** a walk off the sliding platform over a drop, **THEN** its speed over the ground as it leaves includes the platform's 3 m/s, until the first touch of ground. (AC-18)
- [x] **GIVEN** a platform closing on a wall with the party between and free floor beside, **THEN** the party is moved aside and is never inside anything; **GIVEN** no free floor, **THEN** `report_blocked` names the part within one step of touching and the party is never inside anything; **GIVEN** a platform at 8 m/s, **THEN** the party stays on and one fault names that platform. (AC-18)

---

## Files

- `src/gameplay/movement/movement.gd`
- `tests/integration/movement/movement_riding_test.gd` (new)
- `tests/support/factories/movement_rig.gd` (parts: `add_part`, `place_part`, `frame_moving`, `settle`, `mover`)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Each run twice with identical logs (ADR-0010 Validation 5). Edge cases: two parts pushing at once (taken in `part_id` order); a lift rising into a roof with the party on it (blocked).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/movement/movement_riding_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing (2026-12-14): `bash tests/run.sh movement_riding` 13 passed, 0 failed; `bash tests/run.sh movement` 179 passed, 0 failed; `bash tests/run.sh world_query` 265 passed, 0 failed. `tools/ci/spine_check.sh` and `render_check.sh` exit 0.

- **Seen failing** (before the Movement change, after the rig's part helpers): 8 passed, 5 failed. Failed: `test_a_walk_against_a_sliding_platform_is_walked_on_it_as_on_still_ground` (velocity x 2.31, expected -2.0: the walk against the platform read as a wall loss and dropped), `test_walking_off_a_sliding_platform_keeps_its_3_m_s_in_the_air_until_the_first_touch` (x 2.79 in the air, expected -0.54; the same drop on the platform and In the air), `test_a_platform_at_8_m_s_keeps_the_party_on_and_one_fault_names_it` (0 faults), `test_walking_on_a_sliding_platform_counts_the_footfalls_of_the_walk_on_it` (0 footfalls, 6 on still ground), and `test_a_platform_closing_on_a_wall_with_no_free_floor_is_reported_within_one_step_of_touching` (the test's own touch threshold was one frame's travel, not one frame's push: fixed in the test to travel plus `PUSH_CLEARANCE`). Riding, pushes, blocks and the never-inside checks passed at once (the walker's story 022).
- **Deliberate break 1**: the carry not taken out of the world's loss (`made` without `- _carry / dt`): `test_a_walk_against_a_sliding_platform_is_walked_on_it_as_on_still_ground` and `test_walking_off_a_sliding_platform_keeps_its_3_m_s_in_the_air_until_the_first_touch` failed. Restored.
- **Deliberate break 2**: the fast part not remembered (a fault every step): `test_a_platform_at_8_m_s_keeps_the_party_on_and_one_fault_names_it` failed. Restored.
- **Deliberate break 3**: footfalls counted from `from` with the carry in (`start = from`): `test_standing_on_a_sliding_platform_hears_no_footfalls` and `test_walking_on_a_sliding_platform_counts_the_footfalls_of_the_walk_on_it` failed. Restored: 13 passed.

**Built** (`src/gameplay/movement/movement.gd`): `_read_ride(dt)` before the walker's step reads the ridden part's `PartMotion` and keeps its carry at the feet (`now * before.affine_inverse() * feet - feet`); a carry over `dt` faster than `platform_speed_max` logs one fault naming the part, once per part for the module's life (`_too_fast`). The walk is handed along the ground On a mover as On ground. `_keep_what_the_world_let` takes the mover's share out of the made velocity (the carry over `dt` On a mover, `carried` at the step's start In the air) and reads no loss in a step with a `BLOCKED_PART`, a step that left a mover for the air, or one that landed with a carried speed (the share is split in time there). `_count_footfalls` counts a step that began On a mover from the carried start (`from + _carry`): standing on a moving part hears nothing; a step that left a mover walked the lesser of its motion less the carry and its flat walk over `dt`; a step with a part blocked walked nothing. Riding, pushes in `part_id` order, the narrower reading, `report_blocked`, `MASK_WORLD` and `carried` are the walker's (world queries story 022), unchanged. Tests: the lift (2 m/s), sliding (3 m/s) and turning (30 deg/s, facing +90 deg) rides checked every frame within 0.02 m; the walk against a sliding platform; the walk off it over a 3 m drop (every falling frame's x is the walk's plus 3 m/s, every frame on the floor after the touch the walk's alone); the closing block pushed into a doorway beside the wall (free floor) and reported within one step against a full wall, each frame asserting no overlap after the owner settles; the same run twice with identical feet, reports and log; a lift into a roof; two parts in `part_id` order; the 8 m/s platform; footfalls on a mover.

- Lead ruling needed: the walker's lip carry drops the kept mover speed. Walking off the sliding platform, the 5 frames the foot rests on the platform's lip (In the air, no fall speed) move at `slide_speed` outward with no `carried` in them (x -0.30 where the walk plus 3 m/s is -0.54), against rule 16's "keeps the mover's speed while it is In the air". The test checks the falling frames only. Exact change: in `CylinderWalker._carry`, sweep `direction * asked + Vector3(state.carried.x, 0.0, state.carried.z) * (asked / _body.slide_speed)` in place of `direction * asked`; and in `_on_lip`, take `out` from `flat` (not `at - state.last_ground`) when `state.carried` is not zero, since `last_ground` is not kept on a part and is a stale world point under a moving one.
- Lead ruling needed: "moved aside where there is room" is read, under the narrower reading (push only along the part's flat motion), as the party pushed along the block's motion into free floor (a doorway in the wall on the party's line); there is no sideways step off the push line.
- Lead ruling needed: `platform_speed_max`'s fault is logged once per part for Movement's life (a part that slows and speeds again is not faulted twice), measured as the ridden part's whole carry at the feet over `dt` (a lift's rise counts). Parts that only push are not checked.
- Lead ruling needed: a part's push is not taken out of the world's loss (the walker does not tell Movement the pushed distance); walking into a part that pushes the party back drops the walk along the push, as a wall does. Exact walker change if wanted: a `PUSHED_BY_PART` event carrying the push made, which Movement would subtract as it does the carry.
- Lead ruling needed: no wall loss is read in a step that left a mover for the air or landed with a carried speed (the mover's share is split in time and Movement cannot see the split); such a step never drops the walk.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-006-steps-slopes-falls-and-gaps.md`
- Other epics: world-queries-and-navigation story 022 (riding and part pushes; owed); stories 005 and 006 (`PartMover`, `BlockReporter`; Complete).
- Unlocks: story 014.

## Lead rulings (2026-12-14, after build)

1. The lip carry dropping the kept mover speed is a walker gap. Fixed in world-queries story 022b (option c: on a lip with a kept speed the carry moves by the flat motion). Landed 2026-12-14: the walk-off test now checks the lip frames read the walk's x plus 3 m/s (-0.54), as the falling frames do.
2. "Moved aside where there is room" under the narrower reading (pushed along the part's motion into free floor). Accepted.
3. `platform_speed_max`'s fault once per part for Movement's life, measured as the whole carry at the feet. Pushing-only parts not checked. Accepted.
4. A part's push is not taken out of the world's loss; walking into a pushing part drops the walk along the push, as a wall does. No `PUSHED_BY_PART` event for now.
5. No wall loss read in a step that left a mover for the air or landed with carried speed. Accepted.
