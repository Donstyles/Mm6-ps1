# Story 024: The walker's queries a step are bounded: 2 plus typically 3 a piece, never more than 419 plus 2 a pushing part a frame for the party, with no new objects

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The work bound the walker owes ADR-0013's query table and Movement AC-39: counted, never timed (ADR-0013 Decision 10). The walker keeps its own count by Decision 3's rule and the tests compare it with the fake's tallies on typical and worst scenes. Party movement story 014 waits on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; the criterion is `design/gdd/party-movement-and-camera.md` AC-39.
**Requirement**: none of this module's own. Serves `TR-movement-018`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0010 Decision 3: per move 2 fixed (stuck overlap, push overlap), 3 on a mover (plus the carry sweep), plus 2 per pushing part. Per piece typically 3 (up cast, sweep, ground ray), worst 19 (up cast counted as a cast with no rest info; 3 casts and 3 rest infos; the seam retry's back-off cast and 3 more casts and rest infos; ground ray and 4 gap rays). Per air round worst 18 (3 casts, 3 rest infos, ground 5, step-up try 3 plus ground 4). Worst per frame: 3 + 2 per pushing part + 19 x 20 + 2 x 18 = 419 + 2 per pushing part. Measured: 5 walking at 60 fps; 23 to 29 at 7 to 9 m/s in 0.1 s. ADR-0013 Decision 8: party move typical 5, worst 29 (bound 419 + 2 a pushing part); Decision 10: blocking suites assert work, never time. Lead ruling 2 (EPIC): the up cast is counted as Decision 3 says.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0013 2026-12-13
**ADR status check**: Accepted, both. Unit tests on `FakeWorldQuery`. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Performance.get_monitor(Performance.OBJECT_COUNT)` for the no-new-objects check, as other count tests in `tests/unit/` do.

**Control Manifest Rules (Core, World queries; Performance)**:
- Required: query results go into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2)
- Required: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From ADR-0010 Decision 3's counts and ADR-0013 Decision 8's table.*

- [x] **GIVEN** the party walking open level floor at 5 m/s, **WHEN** a 1/60 s step runs, **THEN** `queries_last_step` is 5 and the fake's tallies agree (2 overlaps, 1 up sweep, 1 lifted sweep, 1 `ground_at` of 1 ray); **WHEN** a 0.1 s step at 9 m/s runs, **THEN** 29.
- [x] **GIVEN** a worst scene (an inner corner of seamed walls with scripted ghost contacts on every slide, gaps under the middle on every piece, the party at 17 m/s plus a 2 m/s push, `dt` 0.2, ending in two air rounds against a wall with a step-up try), **THEN** no piece counts more than 19, no air round more than 18, no step more than 4 rounds, and `queries_last_step` never exceeds 419 plus 2 per pushing part, over 100 steps of the scene.
- [x] **GIVEN** 30 creature bodies in the registry within 10 m of the party and again none, **THEN** the party's step counts are identical (bodies are arithmetic, not queries).
- [x] **GIVEN** 600 steps of the walking scene after one warm-up step, **THEN** the object count is unchanged (no record made per step).

---

## Implementation Notes

- Add a read-only `queries_last_step: int` on `CylinderWalker`, reset at each `step` and `push_by_part`, counted by Decision 3's rule: ray 1 (gap rays each 1), overlap 1, a sweep that hits 2 (cast and rest info), a sweep that misses 1, the up cast always 1 (lead ruling 2).
- **Open for the technical director (noted, not blocking)**: `PhysicsWorldQuery.sweep` always asks a rest info on a hit, so an up cast under a roof costs 2 engine queries, not 1; the real-space worst could be up to 20 above the counted bound (one per piece). Story 025 prints the engine-side tally beside the walker's for the record.
- The fake's tallies (`sweeps`, `overlaps`, `grounds`, `ground_rays`) are the cross-check; the bound is asserted on `queries_last_step`.

---

## Out of Scope

- Times (advisory, `tests/perf/`; story 034 and party movement story 014). Creature path walks' counts (Creature behaviour).

---

## Files

- `src/core/world_query/cylinder_walker.gd`
- `tests/unit/world_query/world_query_walker_counts_test.gd` (new)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Gap accepted: the up cast's engine cost under a roof (noted above). Edge cases the criteria cover: typical at 60 fps and 0.1 s; a constructed worst; creatures present and absent; allocation.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_walker_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh world_query_walker_counts` gives 6 passed, 0 failed; the whole `world_query` folder 279 passed; `movement` 179 passed; `tools/ci/spine_check.sh` and `render_check.sh` exit 0 (2026-12-14).

- **Seen failing**: on the walker before the change, the run failed with script errors (`Invalid access to property or key 'queries_last_step'` x4, `'air_round_queries_max_last_step'` x2): `TEST RUN FAILED`. `test_600_walking_steps_after_a_warm_up_make_no_new_objects` reads no counter and passed there too (the walk already made no record a step); kept as the guard.
- **Deliberate break 1**: a sweep that misses counted 0: `test_walking_open_floor_at_5_is_5_queries_and_at_9_over_0_1_s_is_29` and `test_a_worst_scene_of_seamed_corner_and_gaps_stays_in_every_bound_over_100_steps` failed. Restored.
- **Deliberate break 2**: the air round's tally not kept: `test_an_air_round_against_a_wall_with_a_step_up_try_stays_in_every_bound_over_100_steps` and `test_two_air_rounds_off_a_ledge_stay_in_every_bound_over_100_steps` failed. Restored.
- **Deliberate break 3**: every `ground_at` counted 1 (gap answers included): the worst scene test failed (its heaviest step no longer over 100). Restored: 6 passed.

**Built** (`src/core/world_query/cylinder_walker.gd`): read-only `queries_last_step`, reset at each `step` and `push_by_part`, counted through three private wrappers (`_overlap`, `_sweep`, `_ground_at`) and the two up casts: an overlap 1; a sweep that hits 2, one that misses 1; the piece's up cast and the step-up try's up cast 1 always (only their safe fraction is read); a `ground_at` 1 when its middle ray found ground, else 5 (as story 021's `_ground_rays_spent`: the answer does not show how many gap rays ran, so the worst is counted, never less than the engine's). Also read-only, for the tests: `piece_queries_max_last_step` (the step's stuck overlap left out) and `air_round_queries_max_last_step`. `fall_out_height` is not counted (no engine query). Story 023's test now also asserts `queries_last_step` 3 and 0 for its door push.

Measured on the fake: walking 5 m/s at 1/60 s: 5 (2 overlaps, 1 up, 1 lifted, 1 ground of 1 ray); 9 m/s over 0.1 s: 29. Worst scene (inner corner, walls facing -X and -Z, every ground answered by the gap rule, a ghost seam where the party is pressed in, 19 m/s along X plus 2 m/s along Z, `dt` 0.2, restarted 0.3 m from the corner each of 100 steps): 101 a step, the corner piece 14, one piece undone a step. Air against a wall with a step-up try: 7 a step, the air round 6. Two air rounds off a ledge (resting landing, walk off the edge, lip and its carry): 36 a step, the air round 9, 3 rounds. 30 creature bodies within 10 m: counts identical to none. 600 steps: object count unchanged.

Deviations from the criterion's scene: the "2 m/s push" is velocity (across the run), not a pushing part, so the bound asserted is 419 (0 pushing parts). The worst scene and the two air rounds are separate tests: with the fake, a body walking off a ledge always meets the ledge's lip first, so a second air round into a wall with a step-up try was not built in one scene; the step-up try runs in its own air test.

- Lead ruling needed: the code's counted worst is above ADR-0010 Decision 3's 419. (a) A piece blocked under a roof edge makes the unlifted re-sweep (story 018 ruling 7): up to 3 casts hit, a back-off and 3 more, 13 more: worst piece 32, not 19. (b) `_air_step` makes a step-up try at every wall cast, up to 3 a round, and a try costs up to 8 failing (up 1, forward 2, ground 5) or 13 holding (two `ground_at`); a lip or creature-top carry adds a 3-cast slide sweep (6): worst air round 35, not 18. (c) Each walk round cuts its own motion by `pieces_max`, so walk, air, walk, air can run 1 + 20 pieces. Counted worst: 3 + 21 x 32 + 2 x 35 = 745 plus 2 a pushing part (472 without the roof-edge re-sweep). Either the ADR's figure is revised to the code's, or the walker is capped (one step-up try a round; pieces counted across a step's walk rounds). The tests assert 419 on built scenes, which do not reach these paths.
- Lead ruling needed: the step-up try's up cast is counted 1 like the piece's (only its safe fraction is read), and its `ground_at` calls 1 or 5 each; ADR-0010's air-round line counts "step-up try 3 plus ground 4".
- Lead ruling needed: a creature's own `step` is counted by the same rule (`queries_last_step`), but no bound is asserted for it here (out of scope: Creature behaviour); story 021 ruling 2's 15 rays a step is the ray cap only.

---

## Lead rulings (2026-12-14, after build)

1. The counted worst above 419: the walker is capped, not the ADR loosened. Story 024b caps it: one step-up try per air round, and `pieces_max` counted across all of a step's walk rounds. ADR-0010 Decision 3's figure is then revised once, to the capped count including story 018 ruling 7's unlifted re-sweep. Story 024 stays Complete: its counters and its built-scene tests are what 024b measures with.
2. The step-up try's up cast counts 1 and its `ground_at` calls 1 or 5. Accepted; ADR-0010's air-round line is corrected in the same revision.
3. A creature's own step is counted by the same rule; its bound belongs to Creature behaviour and is not asserted here. Accepted.

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-023-parts-push-creatures-out.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-025-p1-and-p12-on-a-real-space.md`; party movement story 014 (with 021)
