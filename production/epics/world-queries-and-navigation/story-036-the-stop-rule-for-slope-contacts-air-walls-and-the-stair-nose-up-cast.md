# Story 036: The stop rule for walkable contacts in the lifted sweep, the air step's wall contacts, and the up cast that starts in a stair nose

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/world_query/`; Core by lead ruling 4 on story writing)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.6
> **Last Updated**: 2026-12-14 (written by the place-pipeline story 085 builder from that story's lead ruling 9)

## Context

Place-pipeline story 085 found that a walker stop made at a cast's exact safe fraction can leave the body touching what stopped it. Jolt's `cast_motion` leaves out a body the shape touches at its start, and a baked chunk is one body holding walls, floors and stairs, so the next cast passes the whole chunk. Story 085 landed the stop rule (ADR-0010 amendment of 2026-12-14, seventh) for a blocked lift (`_up_cast`) and for an opposing wall contact in `_slide_sweep`: each ends one `skin` clear.

The amendment's "Not covered" lists three more cases of the same fault class. None has been seen in play:

1. **A walkable contact in the lifted sweep.** `_slide_sweep` turns the rest up a slope at the exact safe fraction, with no set-back.
2. **The air step's wall contacts.** The air step stops at its casts' safe fractions the same way.
3. **The up cast that starts in a stair nose or a slope.** The flat cylinder overlaps stair noses (Decision 3, the stuck test), so the up cast starts touching the chunk and passes it: a roof in the same chunk may be missed.

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation (Decision 3; Guideline 3; amendment 2026-12-14, seventh).
**ADR Decision Summary**: every stop at a safe fraction ends one `skin` clear of what stopped it, reached by retracing the cast, with the retraced length given back to the rest; the stuck overlap at a step's start is the detector, and no query is added (Decision 3's counts unchanged).
**ADR status check**: Accepted. Ready, except case 3, which needs a lead ruling on the remedy before it is built (see Notes).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (module rating). Jolt's start rule and its stepped safe fraction (gaps of 0.15 to 0.72 mm seen from a cast 1 mm off a wall in story 085).

## Acceptance Criteria

- [ ] **GIVEN** `FakeWorldQuery` with shared bodies and `start_touch` (story 085), skin 0 and `start_touch` 1e-6, **THEN** a test for each of the three cases is seen failing on the walker before this story.
- [ ] **GIVEN** a walkable slope and its floor in one body, met in the lifted sweep, **THEN** the body ends a skin off the slope's face and its flat distance along the slope is the exact walker's (the set-back given back, as the amendment's rule 2 does for walls).
- [ ] **GIVEN** the air step meeting a wall in one body with the floor, **THEN** it ends a skin off the wall, its fall and landing unchanged, and a later step never passes the wall.
- [ ] **GIVEN** a stair in one body with a roof over its nose, **THEN** the up cast from a body that overlaps the nose does not pass the roof, by the remedy the lead rules (Notes).
- [ ] **GIVEN** the walker's query counts (`world_query_walker_counts_test`, TR-movement-018), **THEN** `queries_last_step` is unchanged on every existing count test.
- [ ] **GIVEN** P1, P3, P4 and P12 on a real space and `movement_step_rate_test`, **THEN** each passes with its figures unchanged; any failure is reported with the ends at each step length, not loosened.

## Files

- `src/core/world_query/cylinder_walker.gd` (`_slide_sweep`'s walkable branch, `_air_step`, `_up_cast`).
- Tests: `tests/unit/world_query/world_query_walker_clearance_test.gd` (story 085's), `world_query_walker_air_contacts_test.gd`, `world_query_walker_slide_test.gd`.

## Test Evidence

**Story Type**: Logic
**Status**: [ ] Not yet created

## Dependencies

- Place-pipeline story 085 (the stop rule for lifts and wall contacts; `FakeWorldQuery`'s shared bodies).

## Notes for the builder

- Case 3 has no remedy ruled yet. The amendment rejects a start-overlap guard in the query (cost, and every lift on stairs would block). Ask the lead before building it; write the failing test first either way.
- Story 085 saw that the stop rule's end distance off a wall is `skin` plus Jolt's safe-fraction gap of the stopping cast (0.08 to 0.40 mm in P1's wall at 30 degrees, by step length). Read story 085's builder notes before touching P1's agreement figures.

## Case 4 (added 2026-12-14 from place-pipeline story 087, ruling 22): the walker passes into the gate court's rampart near x 61.6

Reproduction: `tests/integration/places/gate_court_walk_test.gd::test_story_087_a_party_sliding_at_45_degrees_along_the_rampart_at_x_58_to_62_holds_the_face` on the 2026-12-14 bake (worn paving walked as the roll alone, wall-foot dirt drawn only, so no walkable wedge at the foot). A `CylinderWalker` (radius 0.4) starts on the ground at (58.0, y, court_ne.z - 0.45), velocity (1, 0, 1) normalized x 3.0 m/s, steps of 1/60 s, `WorldQuery.MASK_BODY`. It slides the face from x 58 to about x 61.5 holding it. From step 113, feet (61.569, 0.009, 45.546), a STUCK event fires on every step and the feet move on into the face along +z at the full 0.035 m a step: step 114 (61.604, 0.008, 45.581) up to step 119 (61.816, 0.004, 45.793), against the face's limit of 45.546 (the warped face found by rays along +z at y 0.05 to 2.2, less the radius' half chord). The casts of the step at step 113 were not logged (the builder stopped at the context limit); the next reader should log each piece's casts there.

### Case 4 resolution (2026-12-14, builder; awaiting a lead ruling for ADR-0010)

**Cause, from the casts logged at steps 87 to 115.** Not the walked floor. The flat cylinder at the feet does overlap the paving's fade (grid triangles up to 8 mm above the up cast's start within the radius, normal tilted 1.2 degrees), so every up cast there passes the chunk (case 3), but the lifted body at 0.41 m is clear of the floor. What the lifted body touches is the rampart's face in the same walked chunk: the crease at y 1.752 between triangles #1440 and #1443, z 45.9445 to 45.9454. From step 90 (x 61.15), Jolt's rest info (margin `rest_margin`, 0.02 m) names not the crease but a point on the inner diagonal of the upper quad, 2.7 to 9 mm off the cylinder, with the cylinder's radial normal (0.0208, 0, -0.9998), 1.1 degrees off the crease's (0.0009, 0, -1). The stop rule's gap, measured from that point, read 2.7 to 9.2 mm, was clamped to a skin, and nothing was set back: the body ended touching the crease. The slide then ran along the tilted normal, 2.1 percent into the crease, every first cast stopped at fraction 0, the party slid at half speed with a seam retry every other step, and at step 112 a cast started touching the crease and passed the chunk; from step 113 the stuck overlap names wall triangles #1440 and #1443. On HEAD (no walked paving, feet 9 mm lower) the same crease is named by the rest info with its own normal, the body holds a skin off, and the test passes; the paving only changed which contact Jolt's rest info picked.

**What changed in the walker's contract.** In `_slide_sweep`'s wall branch the gap is no longer only clamped: a rest point that reads more than `skin` (plus `REST_POINT_SLACK`, 0.01 mm of float32 slack) off the body's side is not the contact that stopped the cast, since a cast stops within a skin of what stopped it (Jolt's safe gap 0.15 to 0.72 mm, the addendum). Its gap is taken as 0, so the whole skin is set back along the cast (at most what it travelled) and any remainder is taken along the flat normal. A reading of a skin or less is the addendum's rule, unchanged. No query is added. Test: `world_query_walker_clearance_test.gd::test_a_45_degree_slide_whose_rest_point_reads_3_mm_off_the_wall_never_walks_into_it` (`FakeWorldQuery.add_far_rest_point`), seen failing before the change (through the wall to x 4.53, 98 to 199 STUCK events a run). The rampart slide now holds at 1/30, 1/60, 1/120, 1/240 and 0.1 s a step, with no STUCK event and no seam retry.

**P12.** Before this change one step at the seamed wall (1/240 s) took a retry from feet 2 micrometres off the wall: the same fault. Now no step at the wall takes one, so `world_query_walker_p12_seams_test.gd` takes the seventh amendment's ruled branch: it asserts and prints 0 retries, and the second wall's block is pinned on the fake alone.

**Not covered, for the lead.** A wrong rest point that reads within a skin still sets back too little. A reported normal tilted toward the face still drifts the turned rest into it; at the rampart's tilt the drift stays under a skin a piece, but a steeper tilt or a longer piece can meet the face again with the reported normal along the motion (`into` about 0), and a static contact that does not oppose the motion is still left at its safe fraction (story 026b), touching.

**ADR-0010.** The addendum's formula is now conditional, so it needs another addendum recording the rule above; not written here.
