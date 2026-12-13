# Story 012b: Movement drives the eye: the keeper and the eye lift are fed every step, held or not

> **Epic**: Party movement and view
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (built; written by the lead from story 012's rulings)

## Context

Stories 012 and 013 built `PartyViewKeeper`, `EyeLift` and the lease without touching `movement.gd`. Nothing calls the keeper yet. This story wires them in.

## Acceptance Criteria

- [x] **GIVEN** a Movement, **THEN** it owns one `PartyViewKeeper` and one `EyeLift`, answers `view_keeper()`, and `set_options` hands `view_bob` to the eye lift.
- [x] **GIVEN** any `step()`, running or held, **THEN** the keeper's `set_eyes` is called once with the feet, facing, tilt and the eye lift's `advance(...)` result; while held the lift advances by 0 and the pose holds.
- [x] **GIVEN** the walker's `STEPPED_UP` event with its rise (a world-queries change: the walker appends it on each step-up, carrying the rise, not on a slope's climb), **THEN** Movement calls `EyeLift.note_rise(rise)`; a `LANDED` calls `note_landing(speed)`.
- [x] **GIVEN** a 0.4 m riser walked at 5 m/s at 60 steps a second, **THEN** the eye's height moves no more than story 012's bound in any frame.

## Files

- `src/gameplay/movement/movement.gd`, `src/core/world_query/cylinder_walker.gd` and `walk_event.gd` (the `STEPPED_UP` event, test-first in the walker's suite), `tests/integration/movement/`.

## Dependencies

- Stories 012, 013 (Complete). World-queries 021 and 022 (both edit the walker; build after them).

## Completion Notes

- Files: `src/core/world_query/walk_event.gd` (`Kind.STEPPED_UP` appended last, field `rise`); `src/core/world_query/cylinder_walker.gd` (`_ground_piece` appends STEPPED_UP through `_stepped_up` when walkable ground rose more than the larger of the old and new ground planes' climb along the piece, over `GROUND_BELOW_STEP`); `src/gameplay/movement/movement.gd` (owns `PartyViewKeeper` and `EyeLift`; `view_keeper()`; `set_options`; `_feel_the_move` and `_set_eyes` every step, held or not; formula 7's `ground_speed` kept from `_count_footfalls`; new `_init` parameter `walk_speed_base` after `max_world_step`); `tests/support/factories/movement_rig.gd` (hands `WALK_SPEED_BASE`).
- Tests: `tests/unit/world_query/world_query_walker_stepped_up_test.gd` (4) and `tests/integration/movement/movement_eye_test.gd` (8). `bash tests/run.sh world_query`: 263 passed, 0 failed. `bash tests/run.sh movement`: 153 passed, 0 failed.
- Seen failing: the walker suite before `_stepped_up` (one STEPPED_UP expected 1, got 0; five expected, got 0); the eye suite with the keeper owned but not fed (5 failed: eye at the origin, facing and tilt 0, the riser's lift -2.0).
- Deliberate break (walker): no slope climb taken off the rise: `test_a_40_degree_slope_walked_to_its_top_gives_no_stepped_up` failed (expected 0, got 48); restored.
- Deliberate break 1 (Movement): no `note_rise`: the riser's frame lift expected -0.4, got 0, and the eye moved 0.39 m in a frame (bound 0.10); restored.
- Deliberate break 2: no `note_landing`: the lowest lift after a 10 m fall was -0.030 (the bob only); restored.
- Deliberate break 3: the held step returns before `set_eyes`: the held eye stayed at the old feet; restored.
- The three questions raised at build were ruled below and built.

## Lead rulings (2026-12-14, after build)

1. `walk_speed_base` in `Movement._init`, from `party_walk_speed`'s `base_value` in `movement_stats.json`, handed by App in story 015. Accepted.
2. A step down a riser walked on the ground is reported too, as a new `Kind.STEPPED_DOWN` (appended at the enum's end) with a positive `rise` holding the drop, with the same slope-climb subtraction and the same `GROUND_BELOW_STEP` threshold. Movement calls `EyeLift.note_rise(-drop)`. The air step-up keeps reporting only LANDED.
3. `view_bob` is on before the first options arrive (the option row's default).

### Rulings 2 and 3 built

- `walk_event.gd`: `Kind.STEPPED_DOWN` appended last; `rise` holds the drop. `cylinder_walker.gd`: `_report_step` (was `_stepped_up`) appends STEPPED_UP or STEPPED_DOWN, the slope's climb or descent taken off, over `GROUND_BELOW_STEP`. `movement.gd`: STEPPED_DOWN calls `note_rise(-rise)`; `_view_bob` starts on.
- Tests added: walker suite 2 (a 0.4 m riser walked down gives one STEPPED_DOWN of 0.4; a 40 degree slope walked down gives none), eye suite 3 (walking down the riser the eye is left 0.4 above in that frame; at 5 m/s it moves at most 0.10 m a frame; `view_bob` on before the first options). Walker suite 6 tests, eye suite 11.
- Seen failing: "one STEPPED_DOWN expected 1, got 0"; the eye's lift at the drop expected 0.4, got 0; the eye moved 0.410 m in a frame (bound 0.100); the bob before options expected -0.03, got 0.
- Deliberate breaks, each restored: no slope descent taken off the drop: the slope test got 48 STEPPED_DOWNs; the drop fed as a rise: lift -0.4 and 0.810 m in a frame; `view_bob` off before options: the bob read 0.
- `bash tests/run.sh world_query`: 265 passed, 0 failed. `bash tests/run.sh movement`: 156 passed, 0 failed.
