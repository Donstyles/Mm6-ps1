# Story 022b: The lip carry keeps a mover's speed, and its outward way comes from the motion on a part

> **Epic**: World queries and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from party-movement story 010 ruling 1)

## Context

Party-movement story 010 found that walking off a sliding platform, for the frames the foot rests on its lip (In the air, no fall speed), the walker's lip carry moves the body at `slide_speed` outward and leaves out the kept `carried` speed (rule 16: the mover's speed is kept while In the air). On a part, `last_ground` is a stale world point, so the outward way is wrong too.

## Acceptance Criteria

- [x] **GIVEN** a body leaving a part sliding at 3 m/s and resting on its lip, **THEN** each carry step moves it by the flat motion (the handed walk plus `carried`, which already holds the mover's speed) over the carry's time: in `_carry`, sweep `flat * (asked / slide_speed)` in place of `direction * asked`, so the lip frames read the fall's flat speed; the carry still ends when `need` is covered. Without a kept speed the carry is unchanged. *(Rewritten 2026-12-14 by lead ruling, option c: the first wording, `direction * asked + carried_flat * (asked / slide_speed)`, counted the mover's speed twice, since `flat` already holds it; the lip frames read x 2.40 against the fall's -0.54.)*
- [x] **GIVEN** a body on a part's lip with `carried` not zero, **THEN** "outward" is the flat motion, not `at - last_ground`.
- [x] **GIVEN** a still lip (no `carried`), **THEN** every existing lip test passes unchanged.
- [x] Party-movement story 010's walk-off test is extended to check the lip frames (x about -0.54, not -0.30).

## Files

- `src/core/world_query/cylinder_walker.gd`, `tests/unit/world_query/`, `tests/integration/movement/movement_riding_test.gd`.

## Lead rulings (2026-12-14, after build)

1. Criterion 1 vs criterion 4: option (c). `flat` already holds the kept speed, so adding `carried` to `direction * asked` counted it twice (lip frames x 2.40 against the fall's -0.54). On a lip with a kept speed the carry moves by `flat * (asked / slide_speed)`; `need` and the time stay counted at `slide_speed`. Criterion 1 rewritten by the builder to this. The creature-top carry is unchanged.
2. The walk-off test extension in `movement_riding_test.gd` was made by this builder by the lead's leave (that test function only).

## Dependencies

- Story 022 (Complete); party-movement story 010 (Complete).

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_lip_carried_test.gd` (new) and the extended walk-off test in `tests/integration/movement/movement_riding_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14): `bash tests/run.sh world_query_walker_lip_carried` gives 3 passed, 0 failed; `movement_riding` 13 passed; the whole `world_query` folder 286 passed, 0 failed (29 suites); `movement` 203 passed, 0 failed (14 suites); `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .` exit 0.

**Tests** (unit: the walk-off test's platform, 16 m by 4 m, top 0; the party In the air resting on its -Z lip with its middle 0.05 m past the edge, `carried` (3, 0, 0), the walk (-3.54, 0, -3.54) handed, `last_ground` a stale point at (6, 0, 5)):
- `test_a_carry_step_on_a_sliding_parts_lip_moves_by_the_flat_motion_walk_plus_kept_speed`: one 1/60 s step moves the feet by `(walk + carried) * (asked / slide_speed)`; still In the air, no fall speed, `carried` kept (criterion 1).
- `test_on_a_parts_lip_with_a_kept_speed_outward_is_the_flat_motion_not_from_last_ground`: the step's move is the flat motion's speed over the step, along the flat motion, not away from the stale last ground (criterion 2).
- `test_the_lip_frames_move_at_the_falls_flat_speed_and_the_carry_ends_in_a_fall`: every whole lip step moves at (-0.54, -3.54) m/s flat, the carry lasts 2 to 7 steps, then the body falls at the same flat speed with `carried` kept.
- Criterion 3: story 020's lip tests (`world_query_walker_air_contacts_test.gd`) and every other walker test pass unchanged.
- Criterion 4: `test_walking_off_a_sliding_platform_keeps_its_3_m_s_in_the_air_until_the_first_touch` now also counts the lip frames (In the air, no fall) and asserts each reads x `walk_x + 3` (-0.54) within 0.05, and at least 3 of them. Measured: frames 39 to 43 read (-0.54, 0, -3.54), the falling frames as before.

- **Seen failing, option (c) tests against the first (option a) code**: 0 passed, 3 failed. Test 1: x "expected -0.0089 within 0.0001, got 0.0400", z "expected -2.1089, got -2.1159". Test 2: "the flat motion's speed over the step expected 0.0596, got 0.0771", direction "expected 1.0, got 0.7675". Test 3: "lip step 0: x as the fall's expected -0.536 within 0.01, got 2.401" (each lip step), and the falling step's flat speed (0.616, -3.700). The walk-off test: "frame 39 on the lip: the walk's x plus the platform's 3 m/s expected -0.536 within 0.05, got 2.401" (frames 39 to 43). Against the walker before 022b: the walk-off test "got -0.302" on the same frames, and the earlier unit tests failed as recorded below.
- **Seen failing, the first tests against the walker before 022b**: 0 passed, 3 failed (x "got -0.0432", carry length "got 0.1061", direction "got 0.6045", "clear of the lip within 0.1 s and a step (8)").
- **Deliberate break** (option c): the lip's `along` left zero with a kept speed (the carry `direction * asked` only): all 3 `world_query_walker_lip_carried` tests and the walk-off test failed. Restored. (Under the first build, two more breaks were run: the kept speed's term left out, tests 1 and 2 failed; outward from `at - last_ground`, tests 1 to 3 failed.)

**Built** (`src/core/world_query/cylinder_walker.gd`): `_on_lip`, when `carried`'s flat part is not zero, takes `out` from the flat motion `flat` (not `at - last_ground`) and hands `_carry` `along = flat_flat / slide_speed`; `_carry(..., along)` sweeps `along * asked` in place of `direction * asked` when `along` is not zero, `need` and the time still counted at `slide_speed`; `_carry_stopped` compares what the sweep made with that motion's flat length. Without a kept speed `along` is zero and the carry is as before. The creature-top carry passes `along` zero: unchanged (the ruling names the lip only). `tests/integration/movement/movement_riding_test.gd`: only the walk-off test function was edited (by the coordinator's leave).

- Lead ruling given (2026-12-14): option (c), applied; criterion 1 rewritten to it.
