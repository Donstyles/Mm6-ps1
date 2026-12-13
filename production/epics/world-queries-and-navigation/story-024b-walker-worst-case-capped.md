# Story 024b: The walker's worst case is capped

> **Epic**: World queries and navigation
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Manifest Version**: 2026-12-14

## Context

Story 024 counted the walker's queries and found its worst case above ADR-0010 Decision 3's 419 (its lead ruling 1). Three paths reach past it: the roof-edge unlifted re-sweep (story 018 ruling 7), a step-up try at every wall cast in an air round, and `pieces_max` applied per walk round instead of per step.

## Acceptance Criteria

- [x] An air round makes at most one step-up try, however many wall casts it meets; the try is the first wall cast's.
- [x] `pieces_max` counts every piece of one `step`, across all its walk rounds; a step that reaches it stops walking as story 018 already stops at the cap.
- [x] A test builds each costly path on the fake (roof-edge re-sweep on every piece, a wall at every air cast, walk, air, walk, air) and asserts `queries_last_step` stays at or under the new counted worst, written as a constant derived in the test from the per-unit counts.
- [x] Every existing world_query and movement test still passes.
- [ ] (lead edit owed; derivation below) ADR-0010 Decision 3's figure and its air-round line are revised to the capped count (lead edit; the builder writes the derivation in this story's Test Evidence).

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_counts_test.gd`

## Lead rulings (2026-12-14, after build)

1. The counted worst is 718 + 2 per pushing part (three air rounds, since air rounds can follow one another). The builder's ADR-0010 wording is taken as written; the ADR-0010 and ADR-0013 revisions are applied by the technical director in one docs commit, which checks this story's last criterion.

## Dependencies

- Story 024 (Complete): the counters.

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14): `bash tests/run.sh world_query_walker_counts` gives 10 passed, 0 failed; the whole `world_query` folder 283 passed, 0 failed (28 suites); `movement` 202 passed, 0 failed (14 suites); `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .` exit 0.

**Tests added** (4): `test_a_roof_edge_at_every_piece_re_sweeps_each_piece_unlifted_within_the_counted_worst` (20 roofs a piece apart, undersides 2.2 down by 0.015: every piece's lifted sweep and seam retry meet the next face with no progress and the unlifted re-sweep walks on; asserts 20 unlifted sweeps), `test_an_air_round_with_a_wall_at_every_cast_makes_one_step_up_try_at_the_first` (a tall wall and a scripted ghost contact where the body meets it, so all 3 casts meet a wall; asserts 1 up cast, and that it is the 2nd sweep, starting where the first cast met the wall), `test_walk_air_walk_air_stays_within_the_counted_worst` (off a ledge, meeting a block's face in the air and stepping up onto it, over a rise on the block, off its far edge: 4 rounds, 18 pieces), `test_pieces_max_counts_the_pieces_of_every_walk_round_of_a_step` (the same scene with the far edge past the step's pieces). The story 024 bound constants (`FRAME_BOUND` 419, `PIECE_BOUND` 19, `AIR_ROUND_BOUND` 18) are replaced by the derived `FRAME_WORST`, `PIECE_WORST`, `AIR_ROUND_WORST`, which the story 024 tests now assert.

- **Seen failing** (walker before the change): 8 passed, 2 failed. `test_an_air_round_with_a_wall_at_every_cast_makes_one_step_up_try_at_the_first`: "one step-up try in the round expected 1, got 3". `test_pieces_max_counts_the_pieces_of_every_walk_round_of_a_step`: "expected 21, got 25" up casts, rounds "expected 3, got 4", where "expected 0, got 2" (In the air off the far edge), no carried rest. The roof-edge and walk-air-walk-air tests passed there too: those paths are counted by the new worst, not capped by this story; kept as the guards on the bound.
- **Deliberate break 1**: `tried` left false at the first wall cast (a try at every wall cast, as before): `test_an_air_round_with_a_wall_at_every_cast_makes_one_step_up_try_at_the_first` failed. Restored.
- **Deliberate break 2**: the walk's cap read from `pieces_max` each round (per round, as before) in place of `_pieces_left`: `test_pieces_max_counts_the_pieces_of_every_walk_round_of_a_step` failed. Restored: `world_query_walker` 100 passed.

**Built** (`src/core/world_query/cylinder_walker.gd`): `_pieces_left`, set to `pieces_max` at each `step` and taken down by one at every piece started (a piece undone or left from included); a walk's cap is what is left (a creature's, `pieces_max` 0, is still its ray cap); a walk round with none left walks nothing and carries its whole motion into `carry_over` (story 021), ending the step's walking. `_air_step` keeps a `tried` flag a round: the first wall cast makes the step-up try (whether or not it casts), every later wall cast in the round only slides. No public API changed.

Measured on the fake (`queries_last_step`, worst piece, worst air round, rounds): roof edge at every piece 162 (2 overlaps + 20 pieces of 8: up 1, lifted cast hit 2, back-off 1, retry cast hit 2, unlifted 1, ground 1), piece 8; wall at every air cast 8, air round 7 (was 10 with 3 tries, each up cast stopped by the ghost); walk, air, walk, air 78, piece 7, air round 8, 4 rounds; the capped scene 72, 3 rounds, 21 up casts (was 96, 4 rounds, 25 up casts); story 024's scenes unchanged (101, 7, 36, 29, 5).

**Derivation of the capped worst** (written as constants in the test, from the per-unit counts `queries_last_step` keeps: a sweep that hits 2, one that misses 1, an up cast 1, a `ground_at` at worst 5, an overlap 1):

- Lifted sweep at worst: 3 casts hitting (6), the seam retry's back-off cast clear (1), 3 casts hitting again (6): **13**. (A back-off that hits costs 2 and ends the retry, so the clear one is the worst.)
- Piece at worst: up cast 1 + lifted sweep 13 + a roof edge's unlifted re-sweep (story 018 ruling 7) 13 + ground 5 = **32**.
- Step-up try (one a round, at the first wall cast): failing after its up cast, forward cast that hits and far ground: 1 + 2 + 5 = **8**; holding, a second ground: **13**.
- Air round at worst: 3 casts hitting (6), the first a wall whose try fails (8), the last a floor with no ground under the middle (5), then the lip carry's 3 casts hitting (6): **25**. A held try ends the round at its first cast: 2 + 13 = 15, under it. A creature's top: 1 + 6 = 7.
- Fixed a step: stuck overlap 1, push overlap 1, on a mover the carry sweep 1 (one that hits ends the step): **3**; each pushing part 2.
- Step: at most `pieces_max` (20) pieces across all its walk rounds; at most 4 rounds, so with any walk at most 3 air rounds (air rounds can follow one another: a finished lip carry or a try that holds onto a far lip leaves the body In the air with time left). **3 + 20 x 32 + 3 x 25 = 718, plus 2 a pushing part.** With no walk at all: 3 + 4 x 25 = 103. The criterion's walk, air, walk, air (2 air rounds) is 693; the 3-air-round order (walk, air, air, air) is the worst.

- Lead ruling needed: ADR-0010 Decision 3's "**Queries.**" paragraph, replace from "Per piece:" to "419 + 2 per pushing part." with: "Per piece: typically 3 (up cast, sweep, ground ray), worst 32 (up cast, a cast with no rest info: only its safe fraction is used; 3 casts and 3 rest infos; the seam retry's back-off cast and 3 more casts and rest infos; under a roof's front face the same lifted sweep once more unlifted, 13; ground ray and 4 gap rays). `pieces_max` counts the pieces of all of a step's walk rounds. Per air round: worst 25 (3 casts and 3 rest infos; one step-up try a round, at its first wall cast: up cast 1, forward cast and rest info 2, ground 5, and a second ground 5 when it holds; a floor contact's ground 5; a lip or creature-top carry's 3 casts and rest infos). **Worst per frame: 3 + 2 per pushing part + 32 x 20 + 3 x 25 = 718 + 2 per pushing part** (20 pieces across the walk rounds and an air round in each of the other 3 of the 4 rounds)." The "Measured:" sentence after it is unchanged.
- Lead ruling needed: ADR-0010 Decision 3's **`pieces_max`** paragraph, after "(party 20, data)" insert ", counted across all of a step's walk rounds (a walk after an air round has only the pieces the earlier walks left)".
- Lead ruling needed: ADR-0013 Decision 8's party-move row ("worst 29 (bound 419 + 2 a pushing part)") and story 024's title ("never more than 419 plus 2 a pushing part") still name 419; they follow the revision to 718.
