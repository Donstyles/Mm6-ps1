# Story 085: The gate court's east wall holds a party sliding along it: no hitch, no stick, no walking into the wall

> **Epic**: Place pipeline
> **Status**: Done 2026-12-14 (the stop rule measured from the face, lead ruling 10; criterion 4 moved to story 086)
> **Layer**: Core (`src/core/world_query/`): the cause is the walker (lead ruling 3)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (lead, ruling 10 and close)

## Context

A probe run of movement story 017's walk held W into the gate court's east wall at 45 degrees and kept going. The log is kept at `production/qa/evidence/party-movement-story-017-gate-court-walk/probe-wall-overrun-run-log.txt`. With 0 blocked pieces throughout:

1. From frame 1013 to 1024 the slide is clean: x held at 83.69 to 83.692 (the face about 0.09 m out of true), z falling 0.059 m a frame.
2. It hitches at z 25.4 and z 24.1 (z speed 0.017 to 0.03 m a frame) and nearly sticks at z 23.6 (0.003 m a frame for 7 frames). Movement GDD rule 12 says a party never sticks.
3. From frame 1072 it walks into the wall. The wall is solid from x 84 to 86 (`wall_thick` 2.0), but the feet reach x 85.53, step down to y -0.35 at x 84.76 and back up, then go south to z 17.97 inside the wall.

Story 017's final walk stops its slide before z 25.4, so its evidence does not reach this.

**ADR Governing Implementation**: ADR-0001 (places are made by the pipeline; the collision bake), ADR-0010 (world queries and the cylinder walker); whichever the cause names.

## Acceptance Criteria

- [x] **GIVEN** the probe's route, **THEN** the cause of each of the three faults is named with evidence (the collision faces under the feet at each frame, the walker's undone pieces and seam retries), and written in the Builder notes before anything changes.
- [x] **GIVEN** a test that slides a party at 45 degrees along the gate court's whole east wall face (z 46 down to 16) in the baked collision, **THEN** x never passes the face less the body radius by more than 0.02 m, z speed never falls under half its free speed except at the corner, and the feet never leave y 0 by more than the paving's own relief. Seen failing on today's bake first.
- [x] **GIVEN** the fix, **THEN** gate court's bake still passes its own checks (including movement story 016's world-measure check), the picture suite passes, and any change to the bake outputs is listed.
- [ ] **GIVEN** the fault class (a wall's collision open or thin where its drawn face is solid), **THEN** a bake check that would have found it is added if one can be (for example: every solid wall part's collision holds a probe cylinder pressed into it), or the Builder notes say why not. *Moved to story 086 by lead rulings 4 and 9.*

## Files

- To be named by the cause: `tools/place/bake/collision_bake.gd`, `tools/place/builder/`, `tools/places/gate_court/place.gd`, or `src/core/world_query/cylinder_walker.gd`; a new test under `tests/integration/places/`.
- Named (third pass): `src/core/world_query/cylinder_walker.gd`; `tests/support/fakes/fake_world_query.gd`; new `tests/unit/world_query/world_query_walker_clearance_test.gd`; the ruling 8 tests (`world_query_walker_flat_test.gd`, `world_query_walker_ground_test.gd`, `world_query_walker_slide_test.gd`, `world_query_walker_p12_seams_test.gd`); `tests/integration/places/gate_court_walk_test.gd`.

## Test Evidence

**Status**: [x] Failing test written, seen failing on today's bake: `tests/integration/places/gate_court_walk_test.gd::test_story_085_a_party_sliding_at_45_degrees_along_the_east_wall_holds_the_face`. Passes with the stop rule (third pass), with no STUCK event on the route.
[x] `tests/unit/world_query/world_query_walker_clearance_test.gd` (8 tests, rulings 6 and 7): seen failing 7 of 8 on the walker before the stop rule, passing 8 of 8 after.

## Dependencies

- Story 084 (committed first; it touched the collision bake's files).

## Lead rulings (2026-12-14)

1. Route: the start at `court_ne.z` less the radius less 0.3 m is right. The story's z 46 was a slip.
2. Slack: the 0.02 m is measured from the warped face under the feet (the face's x at that z, found by the `_face_holes` rays), not from the straight line x 84. The warp is drawn on purpose; a cylinder pressed on it should sit radius away from what it touches.
3. The cause is in the walker, so the fix goes in `CylinderWalker` (src), not the bake. Log undone pieces and seam retries per step on the test's route, find the step where the cylinder ends inside the face, then fix it. Check `_slide_sweep`, `_lifted_sweep` and the seam retry, plus how a face lying across two collision chunks is handled. Add a unit test in `tests/unit/movement/` that reproduces it without the bake if possible (two coplanar faces meeting at a seam).
4. Criterion 4's bake check must press the walker's own sweep into each wall. If that turns out large, it is written as a follow-up story rather than squeezed in.

## Builder notes (2026-12-14)

Nothing in `src/`, `tools/` or `assets/baked/` was changed. Only the test file above was edited.

**What the baked collision holds (evidence).** A dump of every face of `assets/baked/gate_court/1_0/collision_*.res` near the wall (scratch script, not kept) shows:

- The court face of `east_wall` is in the collision all the way down, warped by the builder's `_warp_flat` (`warp_amount` 1.0): its corners sit between x 83.93 and 84.06 (for example z 21.1 to 23.5: x 83.97 to 84.05). That warp is the "0.09 m out of true": the feet held at 83.69 where the face bulges to about 84.05 less the 0.4 radius, less the walker's skin. It is the drawn warp, not a bake fault.
- The face is split across chunks at their medians: rows for z up to about 23.5 are in chunk 9, the rows from about 23.5 north are in other chunks (chunk 9's AABB ends at z 32.25 and its face rows stop near z 23.97). The probe's faults start exactly there (hitch 25.4 and 24.1, near-stick 23.6, walk-through from 23.5), so a chunk seam on the face is the prime suspect for where it happens.
- The paving runs under the wall (x 83.5 to 84.75 at y 0, `UNDER_WALL`) and the wall's bottom is at y -0.35 (`wall_foot_sink`); the probe's step down to y -0.35 at x 84.76 is the party standing on the wall's own underside cap inside the wall once it is through.
- Rays along +x at y 0.3 and 1.0, every 0.1 m of z, from the north corner to the south corner, all meet a face within 0.2 m of x 84 (`_face_holes` in the new test returns none). The collision is not open where the drawn face is solid.

**The cause, as far as this run got.** Since the face is present and unbroken to rays, the walk-through is the walker's: `CylinderWalker` lets the cylinder end inside a face the rays find, with 0 blocked pieces. The new test reproduces it within 0.6 m of the start: sliding from the north corner (z 44.9) at 45 degrees, the feet hitch at z 45.06 (0.0144 m a step against a free 0.0354) and then walk straight on to x 83.856 (0.256 m past the face less the radius) by step 18. Not yet named: which of `_slide_sweep`, `_lifted_sweep` or the seam retry lets the motion through (whether the shape cast misses a face at a chunk seam, or the turned rest is not re-swept). The next step is to log those per step on this route.

**Criteria.**
1. Partly: the faces under the feet are listed above; the walker's undone pieces and seam retries per frame are not yet logged.
2. Test written and seen failing on today's bake (x overrun, slow-down). It is red until the fix lands, so `bash tests/run.sh gate_court_walk` fails 1 of 6.
3. Not started (no fix).
4. Not started. A "probe cylinder pressed into every solid wall part holds" bake check fits, but since the rays find the face, it should press with the walker's own sweep, not a ray, or it would pass on today's bake.

**Questions for the lead.**
- The story's route says z 46 down to 16; z 46 is inside the rampart walkway block (the court's north face is `court_ne.z`, about 45.3 with the radius). The test starts at `court_ne.z` less the radius less 0.3 m and ends at `court_sw.z` plus the same. Is that the route meant?
- The face's warp (up to about 0.06 m either side of x 84) is drawn; the test's 0.02 m slack is measured from the line x 84. Should the slack be against the warped face under the feet instead? With the warp the feet can rightly sit 0.05 m past 83.6.

**Run.** `bash tests/run.sh gate_court_walk`: 5 passed, 1 failed (the new test). No other suite, spine or render check was run, as nothing outside the test changed.

## Builder notes, second pass (2026-12-14, after the lead rulings)

**The cause, proven on the test's route.** Per-step logs of the walker (temporary prints, removed) show:

- At feet (83.5731, 0, 44.9166) the up cast answered a safe fraction of 0.99994 (the engine's cast is a stepped search of overlap tests; its fractions come in steps such as 1/64 and 1/256). The walker lifted by that fraction times `step_height` with no clearance, and `overlap` at the lifted place was true: the lifted cylinder's top rim (y 2.17) touched the wall face, which leans over the court (normal y about -0.04) and is warped.
- From that piece on, every sweep from the lifted place missed the wall: Jolt's `cast_motion` leaves out a body the shape overlaps at the start (the same as `world_query_sweep_overlap_test`'s "a sweep starting inside the part passes it"), and a baked chunk is one body holding the wall's face and the paving. So the whole chunk is ignored, nothing blocks, and the feet go straight into the wall (0 blocked pieces, 0 seam retries). Once in, the cylinder overlaps at the start of every cast, and it walks on through.
- The same happens on a slide: a sweep stopped at its exact safe fraction can leave the body touching, and the next cast passes through the chunk (seen at z 33.5 once only the lift was fixed).
- The hitches (z 45.06 here, 25.4 and 24.1 in the probe) are the slide using its 3 casts against the warp's creases at fractions such as 0, 0.375 and 0.0156.
- A chunk seam is not the cause: rays find the face unbroken, and the faults come from touching contacts within one chunk. The probe's faults near z 23.5 lie by a seam only by chance.

**The fix tried** (kept as a patch, not landed: `src/` is back to as it was). It does two things in `src/core/world_query/cylinder_walker.gd`:

1. In `_up_cast`, a blocked lift stops `skin` (0.001 m, `world_collision_knobs.json`) short.
2. In `_slide_sweep`, after a wall contact the body is set `skin` back along the wall's flat normal.

Backing off along the cast instead of the normal broke `movement_step_rate_test` (a 2.4 m spread between rates), so the normal was used.

With the fix:

- Passed: the story test, the rest of `gate_court_walk` (6 of 6), the `place` suite (372 of 372) and `movement_step_rate`.
- Failed, 9 walker contract tests that assume exact contact places:
  - `movement_walk_test` `test_a_gap_of_0_75_m_stops_the_party`
  - `world_query_walker_p12_seams_test` second wall 0.0015 m behind
  - `world_query_walker_p1_test` 30 degree wall and inner corner (0.2 mm agreement)
  - `world_query_walker_flat_test` ground ask
  - `world_query_walker_ground_test` riser
  - 3 seam-retry tests in `world_query_walker_slide_test`

These are ADR-0010 Decision 3's seam retry (a 2 mm back-off) and P1's agreement figures, so the clearance is a change to the walker's contract, not a local fix.

**Criteria now.**

1. Met: the cause of each fault is named above with the faces, the per-piece lift, overlap and casts. Undone pieces and seam retries were 0 on the route.
2. The test is in and seen failing on today's bake and code. With the warped-face slack (ruling 2), it passes with the fix.
3. Open: the fix is not landed.
4. Open, as a follow-up: a bake check would press the walker's own sweep along each solid wall. It needs the walker in the bake, so it is a story of its own.

**Tests.**

- Updated: `gate_court_walk_test.gd` story 085 test. Its limit is now the warped face's least x over the body's heights (`FACE_LIMIT_HEIGHTS`) and z offsets within the radius, less the cylinder's half-chord (`_face_limit`).
- Tried and removed: a scratch-space test without the bake (a leaning, warped wall and the paving in one trimesh). It passed on the unfixed walker too, so it proved nothing. The touching state depends on the stepped search landing exactly on the lean, which this synthetic wall did not reproduce.

**Runs, final state (walker unchanged).**

- Not rerun after the revert: `gate_court_walk` (expect 5 of 6, the story test red).
- Run with the fix in:
  - `movement`: 257 of 258.
  - `world`: 9 failing, listed above.
  - `place`: 372 of 372.
- `spine_check.sh` and `render_check.sh` printed nothing at their tail (run with the fix in; the fix has neither prints nor connects).

**Questions for the lead (second pass).**

- Does the walker get a clearance (`skin` off every contact and off a blocked lift), with ADR-0010 Decision 3 and P1/P12's figures amended and the 9 tests updated? Or should the guard go into `PhysicsWorldQuery.sweep` and `up_cast_fraction` instead? That guard would treat a start that overlaps a chunk as blocked, at the cost of one overlap query a cast, which Decision 3's query count would have to allow.
- Is a bake-side check for criterion 4 wanted now, or as a follow-up story?

## Lead rulings, second pass (technical director, 2026-12-14)

5. **Decision.** Neither the patch as it stands nor the guard in the query. The walker gets the
   **stop rule** of ADR-0010's amendment of 2026-12-14 (seventh): every lift or wall stop ends one
   `skin` clear of what stopped it, reached by retracing the cast, with the retraced length given
   back to the rest. The patch's blind step along the normal is what failed
   `test_a_gap_of_0_75_m_stops_the_party`. That test is not a contact-position test: at the gap's
   two corners the step put the party inside the other box, and it walked through. The query guard
   is rejected for its cost (2 + 5 a piece on open ground; past 718) and because it blocks every
   lift on stairs and turns walk-through into stuck.

6. **Implement**, in `src/core/world_query/cylinder_walker.gd` only:
   - `_up_cast`: as in the patch (`step_height` when clear, else
     `maxf(fraction * step_height - skin, 0.0)`).
   - `_slide_sweep`, in the opposing branch (after `exclude = &""`), in place of the patch's
     normal step:
     ```
     var travelled: Vector3 = rest * _hit.fraction
     at += travelled
     var given_back: Vector3 = Vector3.ZERO
     var flat_normal: Vector3 = Vector3(_hit.normal.x, 0.0, _hit.normal.z)
     if _hit.normal.y < _walkable_y and flat_normal.length_squared() > 0.0:
         flat_normal = flat_normal.normalized()
         var way: Vector3 = rest.normalized()
         var into: float = -way.dot(flat_normal)
         if into > 0.0:
             var back: float = minf(_knobs.skin / into, travelled.length())
             given_back = way * back
             at -= given_back
             var remainder: float = _knobs.skin - back * into
             if remainder > 0.0:
                 at += flat_normal * remainder
     # _contacted, _contact_normal, _contact_point as now
     rest = _turn(rest * (1.0 - _hit.fraction) + given_back, _hit.normal)
     ```
   - Do not change: `_lifted_sweep` and the seam retry, `PhysicsWorldQuery`, the knobs, or the
     query counting. `queries_last_step` must be unchanged on every existing count test.
   - Update the doc comments on `_up_cast` and `_slide_sweep` to cite the amendment. Leave the
     walkable contacts and the air step's wall contacts alone; they go to a follow-up (ruling 9).

7. **New tests.**
   - `FakeWorldQuery`:
     - gains an optional trailing `body: StringName = &""` on `add_plane` and `add_box`. By
       default each shape is its own body, so no existing test changes.
     - gains `start_touch: float = 0.0`.
     - A sweep or up cast that starts inside, or within `start_touch` of, any shape of a named body
       passes every shape of that body.
   - New `tests/unit/world_query/world_query_walker_clearance_test.gd`. Each test sets the fake's
     `skin` to 0 and `start_touch` to 1e-6, unless it says otherwise.
     - (a) A wall plane and the floor in one body, slid along at 45 degrees at 4 step lengths:
       x never passes the wall less the radius. **Run it on the walker as it is today and see it
       fail first.**
     - (b) A blocked lift is `fraction x step_height - skin`.
     - (c) After a 30 degree wall contact the feet are `skin` off the face (to 1e-6), and z is
       the motion's along-wall part.
     - (d) A cast starting 0.0004 m off the face it meets is set out to `skin` along the normal.
     - (e) A 45 degree inner corner, and a gap of 0.79 m between two boxes, each in one body:
       never passed, and `overlap` is false at every step's end.
   - Story test: also assert 0 STUCK events along the route.

8. **The nine tests.** Only these edits are allowed. Anything else that goes red stops the work and
   is reported with numbers; no figure is loosened.
   1. `movement_walk_test::test_a_gap_of_0_75_m_stops_the_party`: unchanged; must pass.
   2. `world_query_walker_p1_test` wall at 30 degrees: unchanged (`AT_WALL` 3 mm,
      `WALL_AGREE` 0.2 mm). The along-wall distance is exact at every step length, so it should
      pass. If it fails, report the ends at each step length.
   3. `world_query_walker_p1_test` inner corner: the same as item 2.
   4. `world_query_walker_flat_test::test_every_ground_ask_runs_from_the_lifted_bottom_to_below_a_step`:
      `_lifts()` returns `fraction * motion.y - SKIN` (floored at 0) for an up cast with fraction
      < 1.
   5. `world_query_walker_ground_test::test_a_riser_over_step_height_ends_the_walk_on_the_lower_floor`:
      add `SKIN` 0.001. Change the x assert to
      `assert_almost_eq(state.feet.x, STAIR_FOOT - RADIUS - 1.5 * SKIN, 0.5 * SKIN + TOLERANCE)`,
      which places the feet between one and two skins inside the radius line (the fake's skin plus
      the walker's).
   6. `world_query_walker_slide_test` ghost retried once: the ghost's normal becomes
      `Vector3(0, 0, 1)` (it stops the piece outright). Asserts unchanged.
   7. `world_query_walker_slide_test` never retried: the same ghost, with the second seam at
      `lifted + ghost * (SKIN + BACK_OFF)`, which is where the retry now starts.
   8. `world_query_walker_slide_test` second wall inside the back-off: the same ghost; the wall stays
      0.0015 m behind (more than a skin, inside skin + back-off). Asserts unchanged.
   9. `world_query_walker_p12_seams_test` second wall 0.0015 m behind: unchanged if the finder still
      finds a retry at the wall. If it finds none, the test instead asserts and prints that the 60
      runs take 0 retries, and items 6 to 8 pin the block.

   Also add one test to `world_query_walker_slide_test`: the old 30 degree ghost is slid along
   with 0 retries and z past 0.09.

9. **Runs and follow-ups.** Run `bash tests/run.sh` on `gate_court_walk` (6 of 6), `movement`,
   `world`, `place` and `movement_step_rate`, then `spine_check.sh` and `render_check.sh`, and list
   the results in the notes.
   - Criterion 4's bake check is a follow-up story, as ruling 4 allowed.
   - A second follow-up goes to world queries: the stop rule for walkable contacts and for the air
     step's wall contacts, and the up cast that starts in a stair nose (ADR-0010, "Not covered").

## Builder notes, third pass (2026-12-14, after the lead rulings of the second pass)

**What changed.**

- `src/core/world_query/cylinder_walker.gd` only, as ruling 6 gives it:
  - `_up_cast`: `step_height` when the up cast is clear, else `maxf(fraction * step_height - skin, 0.0)`.
  - `_slide_sweep`'s opposing branch: ruling 6's code exactly (set back along the cast by `skin / into`, at most the length travelled; the set-back given back to the rest before the turn; the remainder along the flat normal only when the cast began within a skin of the face).
  - Doc comments on both cite the amendment. `skin` is `_knobs.skin` (`world_collision_knobs.json`, 0.001); no figure is typed.
  - Not touched: `_lifted_sweep`, the seam retry, `PhysicsWorldQuery`, the knobs, the query counting, the walkable contacts, the air step.
- `tests/support/fakes/fake_world_query.gd`: `add_plane` and `add_box` take a trailing `body: StringName = &""` (each shape its own body by default); `start_touch: float = 0.0`; a sweep (and so an up cast) that starts inside, or within `start_touch` of, any shape of a named body leaves out every shape of that body.
- New `tests/unit/world_query/world_query_walker_clearance_test.gd` (ruling 7 (a) to (e), 8 tests).
- Ruling 8's edits, no figure loosened:
  - Item 4: `world_query_walker_flat_test.gd` `_lifts()`.
  - Item 5: `world_query_walker_ground_test.gd` `SKIN` and the riser's x assert.
  - Items 6 to 8: `world_query_walker_slide_test.gd`, the ghost `Vector3(0, 0, 1)` (`GHOST`), the second seam at `lifted + ghost * (SKIN + BACK_OFF)`.
  - The new slide test `test_a_ghost_at_30_degrees_is_slid_along_with_no_retry` runs two pieces (dt 0.2 at 1 m/s), not one. One piece turned along a 30 degree ghost covers only 0.075 m of z, so "z past 0.09" cannot hold in one piece.
  - Item 9: the finder found no step at the wall with a retry (0 retries in the 60 runs). The P12 test is now `test_a_seamed_wall_slid_along_under_the_stop_rule_takes_no_seam_retry_in_the_60_runs`. It asserts and prints 0 retries, and items 6 to 8 pin the block.
- Ruling 7's story-test line: `test_story_085_...` also asserts no STUCK event along the route.

**The clearance test, fail then pass.**

On the walker before the stop rule: 1 passed, 7 failed (the clear lift is the same either way).

- (a) Wall and floor in one body at 45 degrees: x reached 4.487 to 4.532 against a limit of 1.6, with 24 to 199 STUCK events, at all 4 step lengths.
- (b) Blocked lift 0.2000 (wanted 0.199). Within a skin: 0.0005 (wanted 0).
- (c) 30 degree wall: x 1.700 (walked 0.1 m into the wall; wanted 1.599).
- (d) Start 0.4 mm off: x 1.600 (wanted 1.599).
- (e) Corner: nearest -1.77 m behind a wall. Gap: least z -3.92 to -4.00, 19 to 166 steps ending overlapping.

With the stop rule: 8 of 8.

**Ruling 8 items 2 and 3 fail: P1's wall and corner end agreements.** `AT_WALL` (3 mm) and the along-wall slide hold. The 0.2 mm agreement does not.

P1 wall at 30 degrees, the ends at each step length (x, z; y 0; undone 0):

| dt | before the stop rule | with the stop rule |
|---|---|---|
| 1/240 | 4.599899, 4.999997 | 4.598610, 4.999997 |
| 1/120 | 4.599913, 5.000001 | 4.598827, 5.000001 |
| 1/60 | 4.599987, 4.999999 | 4.598600, 4.999999 |
| 1/30 | 4.599987, 4.999999 | 4.598600, 4.999999 |
| 0.1 | 4.599998, 5.000001 | 4.598917, 4.999998 |
| 0.2 | 4.599998, 5.000001 | 4.598917, 4.999998 |

Spread before 0.0001 m; with the stop rule 0.000317 m, against 0.0002.

P1 inner corner, the ends (x, z):

| dt | before | with the stop rule |
|---|---|---|
| 1/240 | 4.599882, 1.599930 | 4.598914, 1.598813 |
| 1/120 | 4.599888, 1.599927 | 4.598770, 1.598650 |
| 1/60 | 4.599974, 1.599970 | 4.598162, 1.598891 |
| 1/30 | 4.599974, 1.599970 | 4.598162, 1.598891 |
| 0.1 | 4.599980, 1.599961 | 4.598889, 1.598867 |
| 0.2 | 4.599980, 1.599961 | 4.598889, 1.598867 |

Spread with the stop rule 0.000756 m, against 0.0002.

**Why.** The along-wall distance agrees to 4 um, as the amendment says. The spread is across the wall. It is Jolt's safe-fraction gap of the stopping cast, which the stop rule now exposes.

- A probe (scratch, not kept) cast the party's cylinder at 30 degrees into P1's wall face. From 1 mm off (the stop rule's start), the safe fraction came back in coarse steps (1/64, 5/512) and left gaps of 0.72, 0.44, 0.30 and 0.15 mm for casts of 0.021, 0.042, 0.083 and 0.1 m. From 0.01 mm off (before the rule, starts were nearly touching), the fraction was 0 and the gap 0.01 mm at every length.
- So a stopped body now ends `skin` plus that gap off the face, and the gap depends on the piece length, so on the step length. Set out along the cast it is up to 0.4 mm here, and more in the corner.

The amendment's "to within the engine's slack" covers this for `AT_WALL`, but not for Validation 2's 0.2 mm. No test or figure was changed for it. **Lead decision needed**, for example one of:

- (i) Validation 2's wall and corner agreement measured against the engine's slack (amend ADR-0010).
- (ii) The set-back measured from the face, not from the safe point. For example, the rest info's contact point gives the true distance, so the body ends exactly `skin` off. That is a change to ruling 6's code.

Story 036 in world queries carries the same caution.

**Runs (2026-12-14, with the stop rule).**

- `bash tests/run.sh world`: 649 passed, 2 failed (P1 wall at 30 degrees and inner corner, above), 651 tests in 72 suites. The query count tests pass, so `queries_last_step` is unchanged.
- `movement`: 258 of 258, including `movement_walk_test`'s 0.75 m gap and `movement_step_rate_test`.
- `place`: 372 of 372, including `gate_court_walk` 6 of 6.
- `gate_court_walk` alone: 6 of 6.
- `app`: 243 of 243.
- `bash tools/ci/spine_check.sh .`: exit 0. `bash tools/ci/render_check.sh .`: exit 0.
- Not run: the whole suite, and `tests/picture/run_picture.sh`. Nothing that draws changed, and the bake does not use the walker.

**Criteria now.**

1. Met (second pass).
2. Met: the story test passes, including the new STUCK assert.
3. Not fully met. The bake is unchanged and passes its checks: nothing in `tools/` or `assets/baked/` changed, and the bake does not use the walker, so its outputs are unchanged by construction. The `place` suite passes, including the world-measure check. But the `world` suite has P1's two agreement failures, and the picture suite was not run.
4. Moved to story 086 by lead rulings 4 and 9.

**Follow-ups written.**

- Place-pipeline story 086 (the bake check, criterion 4).
- World-queries story 036 (the stop rule for walkable contacts, the air step's wall contacts, and the up cast that starts in a stair nose).

## Lead rulings, third pass (lead, 2026-12-14)

10. **The set-back is measured from the face (option ii), not by amending Validation 2.** The third pass left the body `skin` plus Jolt's own safe-fraction gap off the face, a gap of 0.15 to 0.72 mm that varies with the cast's length, so P1's wall at 30 degrees and inner corner spread 0.32 and 0.76 mm against 0.2 mm. The wall branch of `_slide_sweep` now takes that gap from the sweep's own contact: `gap = clamp((at - hit.point) . flat_normal - radius, 0, skin)`, sets back `(skin - gap) / into` along the cast (at most what it travelled), and takes any remainder `skin - gap - back * into` along the normal, as ruling 6 does. The body ends one skin off the face at every step length. No query is added: `SweepHit.point` comes with the cast. P1's figures stand unchanged and both tests pass.
11. **P12's original test is restored.** With ruling 10 in, the finder again finds a step at the wall that takes a seam retry (dt 0.0042, feet x 4.599998, z 8.035), so ruling 8 item 9's fallback does not apply: `test_a_second_wall_0_0015_m_behind_the_body_at_a_seam_takes_no_retry` is back as it was (1 retry alone, 0 with the second wall, the body never inside it).
12. **Criterion 3 is met by the lead's verify run** (whole suite, every bake, `bash tests/picture/run_picture.sh`); no bake tool changed, so the bake outputs do not change. The commit is pushed only if that run passes.

Runs after rulings 10 and 11 (lead, 2026-12-14): `world` 651 of 651, `movement` 258 of 258, `place` 372 of 372, `gate_court_walk` 6 of 6, `app` 243 of 243; `spine_check.sh` and `render_check.sh` exit 0.
