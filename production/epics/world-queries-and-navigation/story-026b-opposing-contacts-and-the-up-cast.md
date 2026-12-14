# Story 026b: The walker turns only on contacts that oppose the motion, and the up cast is motion only

> **Epic**: World queries and navigation
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Manifest Version**: 2026-12-14

## Context

Story 025 measured two gaps on a real space. (1) With a part overlapped, the sweep's rest info can name that part with a normal that does not face against the motion, and the walker turns the slide along it, so a body brushing a part beside a wall ends up to 0.24 m short of a clear wall's slide. (2) The up cast is a full sweep with rest info, so under a roof the engine counts one query a piece more than ADR-0010 Decision 3 counts (up to 20 a step at `pieces_max`). ADR-0010's Key Interfaces (revised 2026-12-14) names the fix: `WorldQuery.up_cast_fraction(feet, rise, radius, height, mask) -> float`, one engine motion cast with no rest info.

## Acceptance Criteria

- [x] **GIVEN** a sweep whose rest info names a contact with `normal.dot(motion) >= 0`, **THEN** the walker does not turn along it: a contact naming a part is cast once more from the same place with that part excluded, as one of the 3 slide casts, so the face that stopped the sweep is found and turned along (lead ruling 1); a contact naming no part is not turned along (the body moves the cast's safe fraction and the rest turns along the last opposing contact of the sweep, or goes on unturned when there is none). Story 025's part-overlapped rest-info test asserts the clear wall's slide distance within 0.01 m.
- [x] `WorldQuery.up_cast_fraction` exists on the base, `PhysicsWorldQuery` (one `cast_motion`, no `get_rest_info`) and `FakeWorldQuery`; the walker's up cast uses it.
- [x] **GIVEN** the P1 roof scenes on a real space, **THEN** `PhysicsWorldQuery.engine_queries()` equals the walker's `queries_last_step` on every step.
- [x] Every world_query and movement test still passes.

## Files

- `src/core/world_query/cylinder_walker.gd`, `world_query.gd`, `physics_world_query.gd`, `tests/support/fakes/fake_world_query.gd`
- `tests/integration/world_query/world_query_walker_p1_test.gd`
- Also: `src/app/stand_ins/no_world_query.gd` (the one method, lead ruling 2), `tests/support/factories/walker_scenes.gd`, `tests/unit/world_query/world_query_walker_slide_test.gd`, `world_query_walker_counts_test.gd`, `world_query_walker_flat_test.gd`, `world_query_fake_test.gd`, `tests/integration/world_query/world_query_sweep_overlap_test.gd`, `world_query_not_loaded_test.gd`

## Lead rulings (2026-12-14, after build)

1. The exact ground-ray count for a gap-rule answer from the along pair (3 when the hit lies on the along pair's vertical, else the worst 5) is confirmed for ADR-0010 Decision 3's count rule; the bound is unchanged. It joins ADR-0010's next revision with story 026's `_landing_ground` reading.

## Dependencies

- Story 025 (Complete).

## Progress notes (2026-12-14, stopped at the coordinator's word after the tests were written)

Nothing of this story is built in `src/`. Only the tests exist so far: written, run and seen failing, then held out of the tree so `bash tests/run.sh world_query` stays green.

- `tests/support/factories/walker_scenes.gd`: `Run.engine_differs_steps` and `engine_differs_first` (steps whose engine count differs from `queries_last_step` either way). In the tree, unused until the held tests come back.
- Held (seen failing), in the builder's scratch file `world_query_walker_p1_026b_held_test.gd` (a whole replacement for `tests/integration/world_query/world_query_walker_p1_test.gd`):
  - `test_a_wall_stop_with_a_part_still_overlapped_slides_the_clear_walls_distance` (the story 025 test tightened to the clear wall's slide within 0.01 m) fails at every step length. Over 1 s it ends at z 2.449663 (1/240 s), 2.385407 (1/120), 2.302073 (1/60 and 1/30) and 2.260487 (0.1 and 0.2) against 2.5.
  - `test_under_a_roof_the_engines_query_count_equals_the_walkers_every_step` (`WALL_UNDER_ROOF`, lift 0.01, every step length) fails: the counts differ in 240 of 240 steps at 1/240 s, 120 of 120, 60 of 60, 29 of 30, 10 of 10 and 5 of 5.
- Measured on the real space (`WALL_BESIDE_PART`, the first 1/60 s piece, lifted 0.4): the piece's cast stops at fraction 0.009766 at the wall, and its rest info names `crate` with normal (0, 0, 1), which does not oppose the motion (0.072, 0, 0.042). From that stop an along-wall cast (0, 0, 0.042) is clear. The same cast again names `crate` (fraction 0.0039). The same cast with `exclude_part` `crate` names the wall, normal (-1, 0, 0), at the same fraction.
- Planned build (not started): `WorldQuery.up_cast_fraction` is concrete on the base, a default through `sweep`. `src/app/stand_ins/no_world_query.gd` extends `WorldQuery` and cannot be edited here, so an `@abstract` method would leave it unbuildable. `PhysicsWorldQuery` overrides it with one `cast_motion` and no rest info (`cast_queries` 1, `rest_queries` 0), and a cell that is not loaded answers 0. `FakeWorldQuery` overrides it with an `up_casts` tally and logs each up cast as a sweep straight up, so `up_sweeps()` and the walker's existing sweep tallies hold. The walker's `_up_cast` and `_step_up`'s up cast both use it.

Lead ruling needed: criterion 1's rule, read as written (turn along the last opposing contact of the sweep, else move the cast's safe fraction with the rest unturned), cannot reach the clear wall's slide. In the part-overlapped scene the first cast of every piece names only the crate, so no opposing contact exists to turn along, and the unturned rest re-meets the wall at fraction 0.0039 again and again. Choose one: (a) a contact naming a part whose normal does not oppose the motion is cast once more with that part excluded (`exclude_part`), as one of the 3 slide casts, so the wall's normal is found (measured: (-1, 0, 0)); (b) the walker keeps the last opposing normal across pieces and steps (none exists on a first touch, as here); or (c) the 0.01 m criterion is relaxed.
Lead ruling needed: `WorldQuery.up_cast_fraction` is `@abstract` in ADR-0010 Key Interfaces, but `NoWorldQuery` (src/app, story 014 deletes it) does not implement it. Accept a concrete base default (through `sweep`) until story 014, or add the method to `NoWorldQuery` in src/app.

## Lead rulings (2026-12-14, mid-build)

1. Option (a): a contact naming a part whose normal does not oppose the motion is cast once more with that part excluded, as one of the 3 slide casts. Criterion 1 rewritten to say so.
2. `up_cast_fraction` stays `@abstract`; the one method is added to `NoWorldQuery` (src/app, that method only) so it loads.

## Completion notes (2026-12-14)

- `WorldQuery.up_cast_fraction` is `@abstract` on the base. `PhysicsWorldQuery` makes one `cast_motion` with no rest info, and a cylinder reaching into a closed cell answers 0 with no engine query. `FakeWorldQuery` has an `up_casts` tally and logs each up cast as a sweep straight up, so `up_sweeps()` and the old sweep tallies hold. `NoWorldQuery` answers 1.0. The walker's `_up_cast` and `_step_up`'s up cast use it.
- `CylinderWalker._slide_sweep` follows criterion 1 as ruled. Only opposing contacts are kept for the seam retry and the roof re-sweep. The air step's wall turn is unchanged: no non-opposing contact was measured there.
- Criterion 3 needed one more change. With the up cast fixed, the roof scene still differed in one step a run: the middle ground ray fell on a floor-quad seam (z 0.5) and missed, and the along gap pair answered with 3 engine rays, while the walker counted a gap answer at the worst, 5. The walker now counts a gap-rule answer as 3 when its hit lies on the along pair's vertical (`gap_radius` off the middle along `along`, within 0.1 mm); otherwise it still counts 5. This count also feeds a creature's ray cap (`_ground_rays_spent`), which is exact or the same as before. The count is never under what was cast.
- Measured: the part-overlapped slide ends within 0.000001 m of the clear wall's at every step length, with 0 retries (was 0.050 to 0.240 m short). Under the roof the engine's sum equals the walker's at every step length: 1616, 812, 406, 346, 262 and 252.
- Tests (all passing): `world_query_walker_p1_test.gd` 11 (the two held tests back: `test_a_wall_stop_with_a_part_still_overlapped_slides_the_clear_walls_distance`, `test_under_a_roof_the_engines_query_count_equals_the_walkers_every_step`); `world_query_walker_slide_test.gd` +2 (`test_a_part_named_by_a_contact_not_against_the_motion_is_cast_again_without_it_and_the_wall_slid_along`, `test_a_static_contact_not_against_the_motion_is_not_turned_along`); `world_query_walker_counts_test.gd` +1 (`test_a_gap_answered_by_the_along_pair_counts_its_3_rays_as_the_fake_casts_them`); `world_query_fake_test.gd` +1 (`test_up_cast_fraction_answers_the_safe_fraction_under_a_roof_and_1_when_clear`); `world_query_sweep_overlap_test.gd` +1 (`test_up_cast_fraction_is_one_motion_cast_with_no_rest_info_and_the_sweeps_safe_fraction`); `world_query_not_loaded_test.gd` +1 (`test_an_up_cast_over_a_closed_cell_answers_0_with_no_engine_query`); `world_query_walker_flat_test.gd` (an `up_casts` assertion added to `test_a_0_9_m_move_is_nine_pieces_each_up_cast_swept_and_grounded`).
- Seen failing before the build: both P1 tests (figures in the progress notes) and both slide tests (part: z 0.02 against 0.5, 70 casts against at most 30; static: the rest turned, dot 0.866). The fake, flat, sweep-overlap and not-loaded checks failed with script errors on the missing `up_cast_fraction` and `up_casts`. After the up cast was built, the roof test still failed (1 differing step a run, as above) until the ground count was made exact.
- Deliberate breaks, each restored: (1) the gap-rule ground counted at its worst again failed `test_under_a_roof_the_engines_query_count_equals_the_walkers_every_step` and `test_a_gap_answered_by_the_along_pair_counts_its_3_rays_as_the_fake_casts_them`. (2) No re-cast without the part failed `test_a_wall_stop_with_a_part_still_overlapped_slides_the_clear_walls_distance` and `test_a_part_named_by_a_contact_not_against_the_motion_is_cast_again_without_it_and_the_wall_slid_along`. (3) The up cast back to a full sweep failed `test_under_a_roof_the_engines_query_count_equals_the_walkers_every_step` and `test_a_0_9_m_move_is_nine_pieces_each_up_cast_swept_and_grounded`. (4) A non-opposing contact turned along again failed both P1 and slide tests of criterion 1 and `test_a_static_contact_not_against_the_motion_is_not_turned_along`.
- `bash tests/run.sh world_query` 316 passed (32 suites); `movement` 243 passed (19 suites); `app` 152 passed (22 suites); `tools/ci/spine_check.sh` and `render_check.sh` exit 0.

Lead ruling needed: criterion 3 also needed the walker's ground-ray count made exact for a gap-rule answer from the along pair (3, read from the hit's place, in place of the worst 5), because a floor seam under the middle line otherwise left one step a run where the walker counted 2 more than the engine. Confirm for ADR-0010 Decision 3's count rule; the bound (worst 5) is unchanged.
