# Story 024: The walker's queries a step are bounded: 2 plus typically 3 a piece, never more than 419 plus 2 a pushing part a frame for the party, with no new objects

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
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

- [ ] **GIVEN** the party walking open level floor at 5 m/s, **WHEN** a 1/60 s step runs, **THEN** `queries_last_step` is 5 and the fake's tallies agree (2 overlaps, 1 up sweep, 1 lifted sweep, 1 `ground_at` of 1 ray); **WHEN** a 0.1 s step at 9 m/s runs, **THEN** 29.
- [ ] **GIVEN** a worst scene (an inner corner of seamed walls with scripted ghost contacts on every slide, gaps under the middle on every piece, the party at 17 m/s plus a 2 m/s push, `dt` 0.2, ending in two air rounds against a wall with a step-up try), **THEN** no piece counts more than 19, no air round more than 18, no step more than 4 rounds, and `queries_last_step` never exceeds 419 plus 2 per pushing part, over 100 steps of the scene.
- [ ] **GIVEN** 30 creature bodies in the registry within 10 m of the party and again none, **THEN** the party's step counts are identical (bodies are arithmetic, not queries).
- [ ] **GIVEN** 600 steps of the walking scene after one warm-up step, **THEN** the object count is unchanged (no record made per step).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-023-parts-push-creatures-out.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-025-p1-and-p12-on-a-real-space.md`; party movement story 014 (with 021)
