# Story 034: In the busiest frame Hits asks at most 512 sight rays and 64 shot path tests, and adds no node

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

The cost criterion that blocks now: counts, not time. 16 receivers (the party as one), 32 instant strikes and 64 shots in one frame; one sight ray per strike and receiver that passed distance, angle and height; one path test per shot; no node added to the tree.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 11; AC-47)
**Requirement**: `TR-hits-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0013 D4 and D10: counts block now; blocking suites assert work done, never time taken. ADR-0010 Decision 10: one `ray` plus one `bodies_along` per shot per step; `FakeWorldQuery` counts calls by kind.
**ADR Version**: ADR-0013 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: count nodes with `get_tree().get_node_count()` before and after the frame.

**Control Manifest Rules (Test Rules)**:
- Blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From Hits AC-47 (cost):*

- [x] **GIVEN** 16 receivers (the party counted as one), 32 instant strikes issued in one frame and 64 shots in flight, with the engine's ray and path queries counted by the test, **WHEN** that frame runs, **THEN** this system asks for no more than 512 sight rays (one for each strike and receiver that passed the distance, angle and height tests) and no more than 64 shot path tests (one for each shot in that step), and adds no node to the scene tree in that frame.

---

## Implementation Notes

- A counting `WorldQuery` wrapper over the real one, or `FakeWorldQuery` with the receivers placed so every pair passes; state which in the completion notes.

---

## Out of Scope

- Story 035: the time of that frame.

---

## Files

- `tests/integration/hits/hits_busy_frame_counts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_busy_frame_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`
- Unlocks: `production/epics/hits/story-035-hits-cost-advisory.md`

---

## Completion Notes (2026-12-14)

**Built**: no change to `src/gameplay/hits/` was needed; stories 014 and 015 already ask one sight ray per strike and receiver that passed distance, angle and height, and one world ray plus one `bodies_along` per shot per step. This story adds the counting suite, `tests/integration/hits/hits_busy_frame_counts_test.gd`.

**Counting**: `FakeWorldQuery` with the receivers placed so every pair passes (the story's second option). It counts every `ray`; the test reads the count between the phases of one real `FrameLoop` frame (strikes in `w1_heroes`, the shots' step in `w4_shots`), so sight rays and path rays are told apart. A shot's path test is its one world ray; its `bodies_along` is `MoverRegistry` arithmetic, not an engine query, and is not counted. Nodes: `SceneTree.get_node_count()` before and after `run_frames(1)`; the `FrameLoop` is made before the count and never added to the tree.

**Tests**:
- `test_ac47_32_bursts_over_16_receivers_and_64_shots_ask_512_sight_rays_and_64_path_tests`: 15 creatures and the party, 32 world bursts each over all 16 bodies (`most_receivers` at `max_targets_limit`), 64 shots loosed the frame before: exactly 512 sight rays, exactly 64 path rays, 0 nodes added.
- `test_ac47_reaches_and_bursts_mixed_ask_one_ray_per_passing_pair`: 16 hero reaches (15 pairs each, rule 3 keeps the party out) and 16 bursts: 496 sight rays, 64 path rays, 0 nodes.
- `test_a_reach_asks_no_ray_for_a_body_out_of_range_behind_or_above_the_band` and `test_a_burst_asks_no_ray_for_a_body_out_of_its_radius_or_holding_its_centre`: a body that fails a test, or holds a burst's centre, costs no ray (without these, a ray asked for every near body would pass the busy frame, where every pair passes).

**Seen failing**: none of the four failed on first run, because the code they test was built by stories 014 and 015 before them; no code was written for this story. The deliberate breaks below are the evidence that each assertion can fail.

**Deliberate breaks** (each restored from a copy, restore checked with `diff`):
- B1, a burst asks its sight ray even when the centre is inside the body: `line 221: one ray: the body in range; none out of it or holding the centre expected 1, got 2`.
- B2, a reach asks its sight ray before the distance, angle and height test: `line 196: one ray, for the one creature that passed expected 1, got 15`.
- B3, a shot asks a second world ray each step: `line 160: one path test for each shot in the step expected 64, got 128`, `line 161: no more than 64 path tests expected at most 64.0, got 128.0`, and `line 177` in the mixed test.
- B4, `step_shots` adds a `Node` to the root: `line 162: no node added to the tree in the frame expected 0, got 1` and `line 178`.

Lead ruling needed: AC-47 counts "shot path tests"; this suite counts the one world ray per shot per step and leaves the `bodies_along` call uncounted, since it is not an engine query and `HitsRig` takes no registry wrapper. If the lead wants `bodies_along` counted too, `HitsRig` needs a counting `MoverRegistry` seam.

## Lead rulings (2026-12-14)

1. **Complete.** Stories 014 and 015 had already built what this story bounds, so these tests guard against regressions and none was seen failing on its first run. The four deliberate breaks (a ray for a body holding the centre, a ray asked before the cheap tests, a second ray per shot, a node added in `step_shots`) are accepted as the evidence that the tests bite.
2. **`bodies_along` stays uncounted.** AC-47's "shot path tests" are counted as the one world ray per shot per step. `bodies_along` is a walk over the mover registry's own list, not an engine query, so no counting `MoverRegistry` seam is added to `HitsRig`. If profiling later shows it costing anything, the performance pass adds the seam.
