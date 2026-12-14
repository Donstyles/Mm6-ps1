# Story 026: On a real space, P3's chunk seams give no blocked piece or fall, and P4's landings and gaps match formula 5 and the gap rule

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Probes P3 and P4 as tests on `PhysicsWorldQuery` over a `ScratchSpace`: walking across the seams where four chunk bodies meet, and falling and crossing gaps with exact figures.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; movement rules 9 and 11, formula 5.
**Requirement**: none of this module's own. Serves `TR-movement-005`, `TR-movement-006`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: Validation 3: P3 seams (four chunk bodies; across, along and diagonally through their corner): 0 blocked pieces, 0 falls. Validation 4: P4 landing height within 0.001 m and speed within 0.01 m/s of formula 5 (5 m: 5.0000 m and 14.832 m/s; 20 m: 20.0000 m and 29.665 m/s); ends within 0.054 m from 1/240 to 1/30 s and 0.18 m with 0.1 and 0.2 s; gaps of 0.3 m (ground), 0.5 and 1.0 m (crossed at 5 m/s).
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14)
**ADR status check**: Accepted. Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 025 (Jolt named, main thread, edge removal on; free bodies before the space).

**Control Manifest Rules (Core, World queries)**:
- Required: layers 1 cell chunks, 2 parts, 3 body-only walls. (ADR-0010 D1)

---

## Acceptance Criteria

*From ADR-0010 Validations 3 and 4. Step lengths 1/240, 1/120, 1/60, 1/30, 0.1, 0.2 s.*

- [x] **GIVEN** four floor chunks (four separate trimesh bodies on layer 1) meeting at a corner, **WHEN** the party walks across one seam, along another and diagonally through the corner at 5 and 9 m/s, **THEN** at every step length `pieces_undone_last_step` is 0 every step and no `LEFT_GROUND` is appended.
- [x] **GIVEN** a 5 m ledge walked off at 5 m/s onto a floor, **THEN** at every step length one `LANDED` with `height` 5.0 within 0.001 and `speed` 14.832 within 0.01; **GIVEN** 20 m, **THEN** 20.0 within 0.001 and 29.665 within 0.01; the landing places agree within 0.055 m across 1/240 to 1/30 s (lead ruling 1), and within 0.18 m including 0.1 and 0.2 s.
- [x] **GIVEN** gaps between two slabs at the same height walked across at 5 m/s, **THEN** 0.3 m is walked over `ON_GROUND` (no `LEFT_GROUND`); 0.5 m is crossed (the far side reached) with every `LANDED` of height under 0.01 m (lead ruling 2); 1.0 m, between slabs with a thickness (lead ruling 3), is crossed with one `LEFT_GROUND` and one `LANDED`.
- [x] **GIVEN** each scene, run twice, **THEN** identical logs.

---

## Implementation Notes

- Scenes from `tests/support/factories/walker_scenes.gd` (story 025). The 0.5 and 1.0 m gaps are crossed with the lip carry of story 020; a 1.0 m gap crossed at 5 m/s from a level slab lands on the far slab's edge or beyond.

---

## Out of Scope

- Story 027: parts. Story 028: deep water. Baked chunks from a real place: story 033.

---

## Files

- `tests/integration/world_query/world_query_walker_p3_p4_test.gd` (new)
- `tests/support/factories/walker_scenes.gd`
- `src/core/world_query/cylinder_walker.gd` and `tests/unit/world_query/world_query_walker_air_contacts_test.gd` (the steep-edge landing fix, completion notes)

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Edge cases the criteria cover: the diagonal through a four-body corner; both fall heights; three gap widths around the rule's bounds.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_walker_p3_p4_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/world_query/world_query_walker_p3_p4_test.gd` (7 tests), with the walker fix's unit test in `tests/unit/world_query/world_query_walker_air_contacts_test.gd` (13 tests); `bash tests/run.sh world_query` 309 passed, 0 failed, 32 suites.

---

## Lead rulings (2026-12-14, mid-build)

1. Validation 4's figure: the ledge ends from 1/240 to 1/30 s (the story's rates, 1/120 s included) are within 0.055 m, not 0.054. The probe's own 0.0539 was measured at 1/144 s.
2. The 0.5 m gap: the criterion becomes "the far side is reached, and every LANDED of the crossing has height under 0.01 m". Two LEFT_GROUND and LANDED pairs of height 0 are Decision 5's gap rule and Decision 4's lip carry as written; Movement's landing dip already starts only past `dip_start_speed`.
3. The 1.0 m gap at 1/120 s: the test slabs get a thickness (closed boxes, as baked chunks are closed meshes); the criterion stands on that. A one-face slab's edge met from below is not a case a baked place makes.
4. The two walker changes found by story 025 go to story 026b.

## Lead rulings (2026-12-14, after build)

1. `_landing_ground` is confirmed as Decision 4's reading: on a floor contact, walkable ground found deeper than the walkable landing depth (0.05 m plus skin) is not that contact's ground, so the contact is a lip; the extra `radius x tan(slope)` depth finds only steep ground. It joins ADR-0010's next revision. The `step_height` cap was rightly dropped (it fails the 50 degree slide).

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-025-p1-and-p12-on-a-real-space.md`
- Unlocks: `production/epics/world-queries-and-navigation/story-027-p2-parts-and-doors-on-creatures.md`

## Progress notes (2026-12-14)

Files: `tests/integration/world_query/world_query_walker_p3_p4_test.gd` (new, with `.uid`); `tests/support/factories/walker_scenes.gd` (scenes `CHUNK_SEAMS`, `LEDGE`, `GAP` added, ported from P3 and P4 of `prototypes/adr-probes/adr-0010/main.gd`). No walker change.

- Criterion 1 (P3), met: across x 20, along z 0, along x 20 (the middle line on the seam) and diagonally through the corner, at 5 and 9 m/s, at all six step lengths: 0 undone pieces in every step, no LEFT_GROUND, each walk ends where its motion says within 0.001 m.
- Criterion 2 (P4 falls), part met: one LANDED a run; heights 5.0 and 20.0 within 0.001; speeds 14.832 and 29.665 within 0.01; the ends agree within 0.18 m over all six step lengths (0.075009 m for 5 m, 0.074911 m for 20 m). Not met: from 1/240 to 1/30 s the ends spread 0.054421 m (5 m) and 0.054373 m (20 m) against 0.054. "Landing places" are read as the runs' ends (the same walk on after the landing, as Validation 4's "ends"), because the walker does not expose the touch point and the landing step's end feet include the walk after the touch.
- Criterion 3 (P4 gaps), part met: 0.3 m is walked over On ground (no LEFT_GROUND, no landing); 0.5 m is crossed onto the far slab at every step length. Not met: a 0.5 m gap gives 2 LEFT_GROUND and 2 LANDED (both height 0) at every step length, not 1 each; a 1.0 m gap at 1/120 s is not crossed (the body falls through the gap to the floor 3 m below, LANDED 3.0).
- Criterion 4, met: every scene run twice gives identical logs at every step length; query counts printed.
- Mechanism, 0.5 m gap (1/60 s log): the middle passes the near edge (x 5.08) with the far gap ray in the gap, so LEFT_GROUND; the lip carry moves it level and at x 5.23 the gap rule's pair (4.83 and 5.63) is ground, a LANDED of height 0; at x 5.40 the rear ray passes the near edge (5.0) before the middle is over the far slab (5.5), so LEFT_GROUND again, and a second LANDED at 5.62. The probe logged the same 2 and 2.
- Mechanism, 1.0 m gap at 1/120 s: after the lip carry (x 5.04 to 5.38) the body falls; at x 5.59 its feet are 0.0275 m below the far slab's top as its front reaches x 6.0. The slabs are one face thick (P4's geometry), so the body passes under the far slab's edge and lands on the floor below. At the other five step lengths it lands on the far edge. The lip carry also jitters by 0.000764 m in y on alternate steps at 1/120 s.
- Seen failing / passed first time: the P3 and twice-run tests and the 0.3 m gap passed first time. The first P3 draft failed at 0.2 s only because 1.5 s is not a whole number of 0.2 s steps (a test fault, fixed to 1.6 s). The ledge, 0.5 m and 1.0 m checks failed as above.
- Deliberate breaks, each restored: the walk's ground probe without the gap rule (gap radius 0) failed `test_a_0_3_m_gap_is_walked_over_on_the_ground`, both ledge tests and `test_walking_across_along_and_through_the_corner_of_four_chunks_never_undoes_a_piece_or_falls`; the landing speed raised by 0.1 percent failed `test_a_5_m_ledge_walked_off_lands_once_at_5_m_and_14_832_m_s_and_the_runs_end_within_0_18_m` and `test_a_20_m_ledge_walked_off_lands_once_at_20_m_and_29_665_m_s_and_the_runs_end_within_0_18_m`.
- Held-out checks (failing as written, kept for when they are ruled): `test_the_ledge_runs_end_within_0_054_m_from_1_240_to_1_30_s` and `test_gaps_of_0_5_and_1_0_m_are_crossed_with_one_fall_and_one_landing_each`, in the builder's scratch file `world_query_walker_p4_held_test.gd`, handed over in the report.

Lead ruling needed: Validation 4's "ends within 0.054 m from 1/240 to 1/30 s" is the probe's own measure at 1/240, 1/144, 1/60 and 1/30 s (0.0539); with the story's 1/120 s in place of 1/144 the walker's ends spread 0.054421 m (5 m) and 0.054373 m (20 m). Accept 0.055 as the figure, or take it as a walker defect to look into (the spread comes from where in a piece the middle passes the edge, which sets the lip carry's start).
Lead ruling needed: a 0.5 m gap is crossed with 2 LEFT_GROUND and 2 LANDED of height 0, by Decision 5's gap rule and Decision 4's lip carry as written (the probe measured the same). Change the criterion to "the far side reached, every LANDED of height under 0.01 m", or have the walker treat a gap-rule landing level with the feet as no fall (no LEFT_GROUND and LANDED pair).
Lead ruling needed: at 1/120 s a 1.0 m gap at 5 m/s is not crossed: the body, 0.0275 m below the far slab's top when its front reaches it, passes under the one-face slab's edge and falls 3 m. Either the test geometry should give slabs a thickness (baked chunks are closed meshes; story 033 measures real bakes) and the criterion stands on that, or the walker's air step must stop a body meeting a face edge from below (a step-up try onto it), which is a walker change.

## Completion notes (2026-12-14, under the mid-build rulings)

Files: `tests/integration/world_query/world_query_walker_p3_p4_test.gd` (the three held checks brought in), `tests/support/factories/walker_scenes.gd` (`GAP`'s slabs are closed boxes `SLAB_DEPTH` 0.5 m thick, ruling 3), `src/core/world_query/cylinder_walker.gd` (a fix, below), `tests/unit/world_query/world_query_walker_air_contacts_test.gd` (its regression test).

- Ruling 1: both ledge tests now also assert the 1/240 to 1/30 s spread within 0.055 m: 0.054421 m (5 m), 0.054373 m (20 m); all six 0.075009 and 0.074911 m. Passed first time (the figures were measured before).
- Ruling 2: `test_a_0_5_m_gap_is_crossed_onto_the_far_slab_with_every_landing_under_0_01_m`: the far side reached and every LANDED under 0.01 m at every step length (heights 0.0; 2 LEFT_GROUND and 2 LANDED from 1/240 to 0.1 s, 1 and 1 at 0.2 s on closed slabs). Passed first time.
- Ruling 3: `test_a_1_0_m_gap_between_closed_slabs_is_crossed_with_one_fall_and_one_landing`. Seen failing first on one-face slabs (1/120 s: end y -3.0, LANDED 3.0), and still failing on closed slabs with the same figures: the thickness was not the cause. Mechanism measured (1/120 s, step 135, feet (5.591664, -0.0275, 0), fall speed 1.1): the air sweep meets the far slab's top edge at (6.0, 0.0, 0.0) with normal (-0.994082, 0.108628, 0), y above `FLOOR_NORMAL_Y` 0.05, so a floor contact on a steep face; Decision 4's landing depth there is 0.05 + 0.4 x 0.994 / 0.1086 = 3.71 m, and `ground_at` down the middle line found the floor 3 m below, so the body was set down 3 m lower in one 1/120 s step (LANDED 3.0 at 1.14 m/s). The body never passed under the edge.
- Fix (`CylinderWalker._landing_ground`): on a floor contact, walkable ground found more than the walkable landing depth (0.05 m, plus `skin` for rounding) below the contact is not that contact's ground; the extra `radius x tan(slope)` depth only finds steep ground (the steep face under the middle, as Decision 4's reason says). Otherwise it is a lip and the lip carry takes the body on. A first candidate, the extra depth capped at `step_height`, failed `test_a_50_degree_slope_from_its_top_edge_is_slid_down_and_the_ends_agree` at 0.1 and 0.2 s (0.172 m spread) and was dropped. With the fix the 1.0 m gap lands on the far slab at height 0 at every step length (end x 9.79 to 9.95), one LEFT_GROUND and one LANDED each.
- Regression test `test_a_steep_edge_contact_over_a_drop_is_a_lip_not_a_landing_on_the_ground_below` (fake, the measured normal, a floor 3 m below): seen failing on the unfixed walker (LANDED 1, feet (0.633333, -3.0, 0)), passing with the fix.
- Deliberate breaks, each restored: `_landing_ground` answering true whenever ground was found failed `test_a_1_0_m_gap_between_closed_slabs_is_crossed_with_one_fall_and_one_landing` and `test_a_steep_edge_contact_over_a_drop_is_a_lip_not_a_landing_on_the_ground_below`; LANDED's height raised by 0.02 m failed `test_a_0_5_m_gap_is_crossed_onto_the_far_slab_with_every_landing_under_0_01_m` and both ledge tests.
- `bash tests/run.sh world_query` 309 passed (32 suites); `bash tests/run.sh movement` 229 passed (17 suites).

Lead ruling needed: ruling 3's closed slabs did not cross the 1.0 m gap at 1/120 s; the cause was Decision 4's steep landing depth (3.71 m for a slab's top edge met in the air, normal y 0.1086) reaching the floor under the gap. The walker now takes walkable ground found below the walkable landing depth (0.05 m) as no landing on a floor contact, so the extra `radius x tan(slope)` depth finds only steep ground. Confirm this reading of Decision 4 for ADR-0010's next revision, or name another (the `step_height` cap fails the 50 degree slide).
