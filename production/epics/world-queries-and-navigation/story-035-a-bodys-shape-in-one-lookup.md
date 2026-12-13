# Story 035: `MoverRegistry` answers a body's feet, radius and height in one lookup, and `bodies_near` gets cheaper, with the same answers and order

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/world_query/`; Core by lead ruling 4 on story writing)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Hits story 037 timed AC-47's busiest frame (32 bursts over 16 receivers, plus 64 shots) in the agents' container. Its throwaway probe found about 1.9 ms of the frame in two registry costs that are not Hits' own code:
- **`bodies_near`:** about 30 us a burst, about 0.96 ms over the 32 bursts.
- **`feet_of`, `radius_of` and `height_of`:** three separate lookups per body, about 28 us for 16 bodies, about 0.89 ms over the frame.

Lead ruling 1 (a) on Hits story 037 owes this story: one lookup for a body's whole cylinder, and a cheaper `bodies_near`. Neither may change an answer. Hits' order and harm depend on `bodies_near`'s bearer order (Hits rule 13's ties), so the same ids must come back in the same order.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD.
**Requirement**: none of this module's own. Serves `TR-hits-019` (AC-47a, the busiest frame's time) through Hits.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0010 Decision 8: `bodies_near(centre, reach, out)` answers bodies in bearer order; Decision 2: every query writes a caller-owned `out` and allocates nothing. Amendment 2026-12-13 (fourth): `has_body`, `feet_of`, `radius_of` and `height_of` read a body back as last given to `set_body`, zero with no body. ADR-0013 Decision 3: a proposed time never blocks; Decision 10: the blocking suites assert work, never time; a container time is written "container".
**ADR Version**: ADR-0010 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating); no engine call here.
**Engine Notes**: none. Plain GDScript arithmetic over `Vector3`, `Vector2i` and typed arrays.

**Control Manifest Rules (Core, World queries)**:
- Required: every registry query writes into a caller-owned `out`, cleared then filled. (ADR-0010 D2)
- Guardrail: no allocation in the query hot path. (ADR-0010 D2; ADR-0013 D8 (a))
- Required: no test reads or asserts a time. (ADR-0013 D10)

---

## Acceptance Criteria

- [x] **(a)** **GIVEN** a body set, moved and removed, **WHEN** a new `MoverRegistry.body_shape(id, out)` is asked, **THEN** it fills a caller-owned `BodyShape` with the feet, radius and height last given to `set_body`, through one lookup, and answers true; with no body it answers false and writes zero to every field, so nothing from an earlier call is left. No allocation is made per call.
- [x] **(b)** **GIVEN** a varied set of bodies (every kind of bearer, set in a scrambled order, on and off grid lines, below zero, radii and heights from 0 to several squares, moved and removed between asks), **WHEN** `bodies_near` is asked at many centres and reaches (0, exact edge distances, and reaches wide enough to walk every body), **THEN** it returns the same ids in the same order as the reference (every body whose nearest point is within `reach`, in bearer order, measured by the same arithmetic as before), and it costs less (the probe in Completion Notes).
- [x] **(c)** **GIVEN** Hits' gathers and its middle-of-body read, **WHEN** they read a body's feet, radius and height, **THEN** they use `body_shape`, and every Hits suite passes unchanged.
- [x] **(d)** (ADVISORY, never gates) **GIVEN** `godot --headless --fixed-fps 60 --path . -s tests/perf/hits/hits_busy_frame_time_perf.gd`, **WHEN** run three times before and three times after, **THEN** the container mean falls, and both sets are recorded below, written "container".

---

## Implementation Notes

- `BodyShape` is a caller-owned record like `ClipResult` and `PartMotion`: every field typed, written whole by each call.
- `bodies_near` keeps the same squares and the same nearest-point distance arithmetic, done inline with the same operations so each comparison gives the same bits. What changes is how the work is done: one dictionary read a square, the distance worked inline in place of two calls, and bearer order compared on a kept integer key per body in place of a `BearerId.before` call per step of the insertion.
- The comparison test's reference is the old meaning written over public calls: every body whose `nearest_point(id, centre).distance_to(centre)` is within `reach`, sorted by `BearerId.before`. The same suite is run against the code before the change, to show the reference is the old answer.
- Measure first. Keep the probe in the scratchpad, not in the repo.

---

## Out of Scope

- `bodies_in_box`, `bodies_along` and `clip_move` (not in the measured frame's cost).
- Removing `feet_of`, `radius_of` or `height_of` (other callers use one at a time; a public API is not removed without a deprecation period).
- Hits' own logic and the reference-class run (the measuring-and-budgets epic).

---

## Files

- `src/core/world_query/body_shape.gd` (new)
- `src/core/world_query/mover_registry.gd`
- `src/gameplay/hits/hits.gd`
- `tests/unit/world_query/world_query_body_shape_test.gd` (new)
- `tests/unit/world_query/world_query_bodies_near_same_answers_test.gd` (new)

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: gate skipped: run under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/world_query/world_query_body_shape_test.gd` and `tests/unit/world_query/world_query_bodies_near_same_answers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `world_query_body_shape_test.gd` 5 of 5, `world_query_bodies_near_same_answers_test.gd` 4 of 4 (`bash tests/run.sh tests/unit/world_query`: 80 of 80; `bash tests/run.sh`: 1955 of 1955, 273 suites)

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-002-mover-registry-holds-bodies-in-a-grid.md` (Complete)
- Asked for by: `production/epics/hits/story-037-the-busiest-frame-gets-cheaper.md` (lead ruling 1 (a))
- Unlocks: nothing blocked on it.

---

## Completion Notes

**Completed**: 2026-12-13

- Built: `BodyShape` (`src/core/world_query/body_shape.gd`, a caller-owned record of `feet`, `radius` and `height`) and `MoverRegistry.body_shape(id, out) -> bool`. It does one dictionary read and copies the three fields into `out`. With no body it answers false and writes zero to every field. Nothing is allocated.
- `bodies_near`: the same squares and the same nearest-point arithmetic, so each comparison gives the same bits. Four things changed in how the work is done:
  - one `_cells.get(square, _NO_BODIES)` read a square, in place of `has` and then `[]`;
  - the distance is worked inline, in place of `_distance_to` calling `_nearest_on`;
  - each body keeps its `key` (`Vector3i(kind, slot, creature)`), and `Vector3i`'s `<` is bearer order, so the insertion compares keys and never calls `BearerId.before`;
  - the bodies met are put in order in the registry's reused `_found` buffer, then written to `out` once.
- The distance test keeps the first form's `<=`, written `not d <= reach`, so a NaN distance is still never taken.
- The whole-list path (more squares than bodies) uses `_keep_near`. The grid path repeats its body in place to spare a call a body; a comment says both must stay the same, and the comparison suite asks through both.
- Hits: `_gather_reach`, `_gather_burst` and `_middle_of` read through `body_shape` into one kept `_shape`. `_push_direction`'s reach still reads `feet_of` alone, since it needs one field. Every Hits suite passes unchanged: `bash tests/run.sh hits`, 359 of 359.
- No tuning value is used.

**Seen failing first** (tests before code):
- `world_query_body_shape_test.gd`: `SCRIPT ERROR: Parse Error: Could not find type "BodyShape" in the current scope.` at line 19, before `BodyShape` existed. With the code, 5 of 5 passed at once.
- `world_query_bodies_near_same_answers_test.gd` was run against the code before the change first, and passed 4 of 4. That is the point: it shows the reference written over public calls is the first form's answer. It was then seen failing only against the breaks below.

**Deliberate breaks** (each applied by script, run, restored from a copy and checked with `cmp`):
- B1, `body_shape` with no body leaves `out` as it was: `line 93: never set, after a full read: feet expected Vector3(0, 0, 0), got Vector3(-3, 0.25, -9.5)` (and the radius and height lines 94, 95).
- B2, `body_shape` answers a kept stale copy of the first read: `line 93: after the move, not the stale cylinder: feet expected Vector3(-3, 0.25, -9.5), got Vector3(1, 0.5, 2)`.
- B3, `bodies_near` grid path not ordered (set order): `line 124: after moves and removals, centre (4.0, 0.0, 0.0), reach 5.001: expected [hero 0, creature 9, creature 33], got [hero 0, creature 33, creature 9]`; `line 69: asks that differ from the reference expected 0, got 31`.
- B4, the body's `key` never kept (every key zero): `line 69: ... expected 0, got 92`.
- B5, `<` in place of `<=` on the grid path: `line 124: as set, centre (0.0, 0.0, 0.0), reach 0.0: expected [creature 26], got []`; `line 124: edge of hero 0, centre (0.0, 0.0, 0.0), reach 1.44830107688904: expected [hero 0, creature 26], got [creature 26]`.
- B6, the whole-list path not ordered: `line 124: after moves and removals, centre (0.0, 0.0, 0.0), reach 500.0: expected [party, hero 0, hero 1, ...], got [creature 17, hero 0, creature 250, ...]`.
- B7, `_found_count` not reset per ask: `line 124: ... reach 3.0: expected [hero 0], got [hero 0, hero 0]`.
- B8, Hits' burst gather reads `_shape` without filling it (the previous body's): `hits_burst_push_test.gd line 157: one hero hit expected 1, got 0`, and more.
- B9, Hits' reach gather swaps radius and height: `hits_busy_frame_counts_test.gd line 100: one ray, for the one creature that passed expected 1, got 5`; `hits_reach_in_place_test.gd line 118: expected PackedStringArray("creature 1"), got PackedStringArray()`.
- B10, Hits' `_middle_of` without the fill: `hits_frame_order_falls_test.gd line 103: direct: creature 1's place is (0.0, 0.8, -1.0), got (0.0, 0.0, 0.0)`.

**Container figures** (written "container": the agents' container, the editor's debug binary, not the reference class; ADVISORY, never gates).

`godot --headless --fixed-fps 60 --path . -s tests/perf/hits/hits_busy_frame_time_perf.gd`, 300 timed frames, exit 0 each run:

| Runs | Mean (ms) | Median (ms) | p95 (ms) | Worst (ms) |
|------|-----------|-------------|----------|------------|
| Before, run 1 | 11.0073 | 10.7770 | 12.3240 | 15.4380 |
| Before, run 2 | 11.1366 | 10.7530 | 13.6280 | 14.8710 |
| Before, run 3 | 10.7607 | 10.7250 | 10.9240 | 12.2070 |
| After, run 1 | 10.2302 | 9.9690 | 11.6220 | 17.1530 |
| After, run 2 | 10.1891 | 10.0620 | 11.0670 | 16.9280 |
| After, run 3 | 10.3311 | 10.1980 | 11.2840 | 15.3420 |

- The mean of the three means fell from about 10.97 ms to about 10.25 ms, about 0.7 ms, under Hits story 037's 11.5 ms ceiling.
- A throwaway probe in the scratchpad, not kept, used AC-47's layout: the party and 15 creatures, one burst of 5.001 m at (0, 3, -0.5), 20,000 asks, three rounds.
  - `bodies_near`: about 29.8 us before, about 19.8 us after.
  - The three single reads for 16 bodies: about 27 us.
  - `body_shape` for 16 bodies: about 9.9 us.
- That is about 27 us a burst, about 0.86 ms over 32 bursts, which agrees with the timed fall.
- The worst frames are noisy in this container both before and after; only the mean is read.

**Deviations**: none from the criteria.

**Lead ruling needed:** ADR-0010's Key Interfaces does not list `body_shape(id: BearerId, out: BodyShape) -> bool` or the `BodyShape` record. Amendment (fourth) added the three single reads the same way. Should a fifth amendment of ADR-0010 record them? The builder did not edit the ADR.

**Lead ruling needed:** `feet_of`, `radius_of` and `height_of` are kept, not deprecated. Callers that read one field use them: Hits' `_push_direction`, and two Hits integration tests. Keep all four reads, or deprecate the three for callers reading more than one?

**Lead ruling needed:** `bodies_near`'s grid path repeats `_keep_near`'s arithmetic in place, which saves about 3 us an ask in the probe (about 23 us with the call, about 20 us without). The comparison suite guards both copies. Accept the repetition, or keep the one helper and the 3 us?

**Lead ruling needed:** `bodies_in_box` still orders with `_insert_in_order` and `BearerId.before`. It is not in the measured frame, so it was left alone as Out of Scope. Should it get the same key-ordered insert in a later story?

## Lead rulings (2026-12-14)

1. **ADR-0010 gains a fifth amendment** recording `body_shape` and `BodyShape`. The lead wrote it.
2. **All four reads stay.** `feet_of`, `radius_of` and `height_of` serve callers that want one field, and `body_shape` serves callers that want all three. Nothing is deprecated.
3. **The repeated arithmetic in `bodies_near`'s grid path is accepted.** It is on the hottest path in the busiest frame, and the old-against-new suite guards both copies. Anyone who edits `_keep_near` must edit the grid path to match. A comment at each copy should say so; if it is not there, add it in the next story that opens the file.
4. **`bodies_in_box` is left as it is.** It is not on a measured path. It gets the keyed insert only if a measure ever shows it costing.
5. **Complete.** The container mean fell from about 10.97 ms to about 10.25 ms, under Hits story 037's 11.5 ms ceiling.
