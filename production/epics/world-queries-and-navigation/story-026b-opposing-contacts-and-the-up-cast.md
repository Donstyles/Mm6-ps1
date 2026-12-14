# Story 026b: The walker turns only on contacts that oppose the motion, and the up cast is motion only

> **Epic**: World queries and navigation
> **Status**: In Progress
> **Layer**: Core
> **Type**: Logic
> **Manifest Version**: 2026-12-14

## Context

Story 025 measured two gaps on a real space. (1) With a part overlapped, the sweep's rest info can name that part with a normal that does not face against the motion, and the walker turns the slide along it, so a body brushing a part beside a wall ends up to 0.24 m short of a clear wall's slide. (2) The up cast is a full sweep with rest info, so under a roof the engine counts one query a piece more than ADR-0010 Decision 3 counts (up to 20 a step at `pieces_max`). ADR-0010's Key Interfaces (revised 2026-12-14) names the fix: `WorldQuery.up_cast_fraction(feet, rise, radius, height, mask) -> float`, one engine motion cast with no rest info.

## Acceptance Criteria

- [ ] **GIVEN** a sweep whose rest info names a contact with `normal.dot(motion) >= 0`, **THEN** the walker does not turn along it; it turns along the last contact that opposes the motion, or moves the full fraction when none does. Story 025's part-overlapped rest-info test asserts the clear wall's slide distance within 0.01 m.
- [ ] `WorldQuery.up_cast_fraction` exists on the base, `PhysicsWorldQuery` (one `cast_motion`, no `get_rest_info`) and `FakeWorldQuery`; the walker's up cast uses it.
- [ ] **GIVEN** the P1 roof scenes on a real space, **THEN** `PhysicsWorldQuery.engine_queries()` equals the walker's `queries_last_step` on every step.
- [ ] Every world_query and movement test still passes.

## Files

- `src/core/world_query/cylinder_walker.gd`, `world_query.gd`, `physics_world_query.gd`, `tests/support/fakes/fake_world_query.gd`
- `tests/integration/world_query/world_query_walker_p1_test.gd`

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
