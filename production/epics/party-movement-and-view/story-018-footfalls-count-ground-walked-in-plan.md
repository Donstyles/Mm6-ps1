# Story 018: Footfalls count ground walked in plan, so a stair's risers neither jolt the bob nor quicken the steps

> **Epic**: Party movement and the party view
> **Status**: Done (2026-12-14; see Builder notes)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: 2026-12-14 (built; written 2026-12-14 from the game designer's review of story 017's walk)

## Context

Story 017's walk (production/qa/evidence/party-movement-story-017-gate-court-walk/) showed a bug: `_count_footfalls` in `src/gameplay/movement/movement.gd` measures the move in 3D, so each 0.3 m riser counts as walked ground. The bob jumps on riser frames (the eye drops up to 0.037 m in the frame the feet rise: frames 1478, 1490, 1502, 1514, 1683, 1695 of that run) and stair footfalls come about 1.5 times as often as on flat ground. The game designer will state in design/gdd/party-movement-and-camera.md that formula 7 counts ground walked in plan only.

**GDD**: design/gdd/party-movement-and-camera.md formula 7 (the bob), rule 9 (step smoothing).

## Acceptance Criteria

- [x] **GIVEN** a walk up a stair of 0.3 m risers and 0.5 m treads at full speed, **THEN** footfalls per metre of plan distance equal those on flat ground (within one footfall over the flight), and no frame's bob changes by more than its largest change on flat ground at the same speed. Seen failing on today's code first.
- [x] **GIVEN** a walk on flat ground, a slope and a carried part, **THEN** footfalls and bob are unchanged from today (existing movement tests pass unchanged).
- [x] **GIVEN** the GDD, **THEN** formula 7's text says ground walked in plan (the game designer's change; this story checks it is there, and adds it if not).

## Files

- `src/gameplay/movement/movement.gd` (`_count_footfalls`), `tests/unit/movement/` (a new stair footfall test), design/gdd/party-movement-and-camera.md (formula 7 wording).

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_stair_footfalls_test.gd`, passing under `bash tests/run.sh`.
**Status**: [x] Created and passing, 2026-12-14: `bash tests/run.sh movement_stair_footfalls`, 2 passed, 0 failed; `bash tests/run.sh movement`, 258 passed, 0 failed (22 suites).
- AC-1: `test_a_stair_walked_at_full_speed_hears_flat_grounds_footfalls_per_plan_metre` and `test_no_frame_on_a_stair_changes_the_bob_more_than_flat_ground_does` (14 risers of 0.3 m, treads 0.5 m, 150 frames at 1/60 s, the same walk on flat ground beside it; the bob read as the lift with `view_bob` on less the lift with it off, so step smoothing's gap is not in it). Seen failing on the unfixed code first: stair 10 footfalls, flat 8; largest bob change a frame 0.0364 m on the stair, 0.0104 m on flat ground. After the fix both pass.
- AC-2: the movement suites (unit and integration, including the slope, riding and announcement tests) pass unchanged.
- AC-3: formula 7's `ground_speed` row now says the ground is counted in plan over a stair (it did not before).

## Dependencies

- Story 017 (its walk re-run after this story shows the stair bob smooth).

## Builder notes (2026-12-14)

**Built**
- `src/gameplay/movement/movement.gd`: `_count_footfalls` takes this move's step heights out of the feet's motion (new private `_stepped()`: each STEPPED_UP's rise up, each STEPPED_DOWN's drop down, from the walker's events). Used where the body stayed on its ground (and on a mover) and in the "left the ground" term from `last_ground`. A riser frame now walks only its tread's plan distance. Doc comment updated.
- `tests/unit/movement/movement_stair_footfalls_test.gd` (2 tests, `.uid` kept), written first and seen failing (see Test Evidence).
- `design/gdd/party-movement-and-camera.md`, formula 7 only: the `ground_speed` row says the ground is counted in plan over a stair, a riser is not ground walked, and a slope is walked along its face.

**For the game designer (a choice made, please confirm)**
- "In plan" is applied to steps, not to slopes. The walker climbs a slope at 5 m/s along its face (`test_a_40_degree_slope_is_climbed_at_5_along_it`), and AC-2 asks for slope footfalls and bob unchanged, so a slope still counts along its face. Counting every move in strict plan (horizontal only) would make a 40 deg slope's footfalls and bob 0.77 of today's (0.94 at 20 deg), against AC-2. If strict plan is wanted, `_count_footfalls` takes the horizontal length of the motion in place of `_stepped()`; say so and formula 7's row changes with it.
- On a stair the two readings give the same footfalls and bob (the treads are level).
