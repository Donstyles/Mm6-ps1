# Story 028: Deep water on a real space: wading stops at the edge wall, a fall onto it returns `cannot_stand` with no landing, and a bridge deck or a carrying part is not blocked

> **Epic**: World queries, bodies and navigation
> **Status**: Complete (lead rulings 2026-12-14, after build)
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Probe P9 and Validation 8 as tests, on geometry shaped as ADR-0001's bake makes it: a shelving bed of a `wade` kind, `deep_water` surface faces on layer 1 over the deep part, body-only edge walls on layer 3 along the `wade_depth` line from the bed to 2 m above the surface, cut 0.01 m under a bridge deck where it spans the line. Was Blocked on ADR-0001; that record was accepted 2026-12-14, so this story is Ready. Party movement story 008 waits on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; movement rule 13 ("Deeper water is closed. Its edge is a wall") and creature-behaviour rule 37.
**Requirement**: none of this module's own. Serves `TR-movement-008`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0001: How places are made
**ADR Decision Summary**: ADR-0010 Decision 7: deep water is (a) top faces at the surface on layer 1, kind `deep_water` (`cannot_stand`), (b) edge walls on layer 3 along the line where the depth passes `wade_depth`, from the bed to 2 m above the surface; where walkable ground spans the edge line, the wall's top there is the lower of 2 m above the surface and that ground's lowest face less 0.01 m. A body on a part moves with `MASK_WORLD` and never meets an edge wall; stepping off a part onto deep water is refused by `cannot_stand`. Decision 4: a fall onto deep water is no landing, returned `cannot_stand`. Validation 8: wading in at wade depths 0.5 and 0.3 stops at the edge; pressed along the edge, never in; a fall onto the surface: no `landed`, returned `cannot_stand`; a pushed creature stops at the edge; a party walking a baked bridge 0.5 m above deep water across the edge line: no block; a part carrying the party across: not blocked; a body wading under that bridge: stopped at the edge; the first `returned(cannot_stand)` falls in the same step-length-independent time within one step. ADR-0001: chunks marked `body_only` load on layer 3; the bake adds the walls.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0001 2026-12-12 (accepted 2026-12-14)
**ADR status check**: Accepted, both (ADR-0001 on 2026-12-14). Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 025. Ground kinds by face through `StandInGroundKinds` (story 013's support fake).

**Control Manifest Rules (Core, World queries)**:
- Required: layers 1 cell chunks, 2 parts, 3 body-only walls; `MASK_BODY` for every body move, `MASK_WORLD` for a body on a part. (ADR-0010 D1, D7)
- Required: real-place stories and bake data: unblocked, ADR-0001 Accepted 2026-12-14. (ADR-0010 Depends On)

---

## Acceptance Criteria

*From ADR-0010 Validation 8 and P9. Step lengths 1/240, 1/60, 1/30, 0.1, 0.2 s; `wade_depth` 0.5 and 0.3.*

- [ ] **GIVEN** a bed shelving down at 10 degrees into deep water, the edge wall on the `wade_depth` line, **WHEN** the party wades straight in at 5 m/s, **THEN** at both wade depths and every step length it stops at the wall, the end places agree within 0.0002 m, and no step ends with the body past the wall; **WHEN** it presses along the edge at 27 degrees, **THEN** it slides along the wall and never passes it.
- [x] **GIVEN** a fall from 3 m onto the deep surface, **THEN** no `LANDED` and one `CANNOT_STAND` at every step length; **GIVEN** the party walking off a ledge over deep water at 3 m/s, **THEN** the time from the walk's start to `CANNOT_STAND` agrees across step lengths within one step of the longest.
- [x] **GIVEN** a creature pushed toward the edge (walker with r 0.375, h 2.0, `MASK_BODY`), **THEN** it stops at the wall.
- [x] **GIVEN** a bridge deck 0.5 m above the surface crossing the edge line with the wall cut 0.01 m under its lowest face there, **THEN** the party walks the deck across the line with 0 undone pieces; **GIVEN** a deck 1.8 m above the surface, **WHEN** the party wades under it toward the deep part, **THEN** it is stopped at the edge; **GIVEN** a part carrying the party across the edge line (`ON_MOVER`, `MASK_WORLD`), **THEN** no block is reported.
- [x] **GIVEN** a `MASK_WORLD` ray across the edge line above the surface, **THEN** it passes the wall and stops at the surface where it meets it (sight and shots pass, the surface is solid to rays).

---

## Implementation Notes

- Build the water from `ScratchSpace` trimeshes in `walker_scenes.gd`: the wall on layer 3, the surface on layer 1 with its faces' kind `deep_water`, the bed `wade`. The shapes follow ADR-0001's description; the baked version (place pipeline story 027) is walked in party movement story 016, not here.
- Level design's rule (ADR-0010 Guideline 9: a carrying part is boarded on the land side) is the scene's, not code.

---

## Out of Scope

- The bake that makes edge walls: place pipeline story 027. Movement's return to safe ground: party movement stories 008 and 011. A creature at rest on deep water dying: Creature behaviour.

---

## Files

- `tests/integration/world_query/world_query_walker_deep_water_test.gd` (new)
- `tests/support/factories/walker_scenes.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Gap accepted from P9: the first return's time was not shown independent of step length; this story's second criterion is its first measure, and a failure is reported, not worked round. Edge cases the criteria cover: two wade depths, a glancing press, both deck heights, a part crossing.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_walker_deep_water_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (2026-12-14): `bash tests/run.sh world_query_walker_deep_water` 9 passed, 0 failed; criterion 1's end spread at wade depth 0.3 is asserted at the probe's 0.0005 m until ruled (Progress notes).

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-027-p2-parts-and-doors-on-creatures.md`, `production/epics/world-queries-and-navigation/story-013-ground-kinds-and-the-fall-out-height.md` (Complete)
- Unlocks: party movement story 008; `production/epics/world-queries-and-navigation/EPIC.md` owed story 033 (real bake)

## Progress notes (2026-12-14, built; one figure for the lead)

Files: `tests/integration/world_query/world_query_walker_deep_water_test.gd` (new, 9 tests); `tests/support/factories/walker_scenes.gd` (scenes `DEEP_WATER`, `DEEP_WATER_LOW_DECK`, `DEEP_WATER_HIGH_DECK`, `DEEP_WATER_RAFT`, `DEEP_WATER_LEDGE`; `Runner` gains `kinds` (`StandInGroundKinds`, faces' kinds `stone`, `wade`, `deep_water`, `wood`), `clocks` with `next_frame`, `mover`, an optional body and bearer, `walker_for`, `add_trimesh`, `note`; `Run` gains `path`, `cannot_stand_steps`, `blocked_parts`). No walker change.

- Geometry (ADR-0001's description, as shapes): `stone` shore at y 0 for x -6 to 0; a `wade` bed of 0.5 m quads shelving at 10 degrees from x 0 to 12; `deep_water` surface faces on layer 1 from the edge line x = wade / tan(10) (2.8356 m at 0.5, 1.7014 m at 0.3) to 12; a one-face edge wall on layer 3 along that line from the bed to y 2. Decks: closed `wood` boxes 0.05 m thick (0.5 m deck from 3 m before the line, 1.8 m deck from 0.5 m before it, both to 5 m past, z within 1.5), the wall over the deck's z band cut to its lowest face less 0.01 m. The raft: a part box 2 x 0.2 x 2 m, its top 0.1 m over its origin. The ledge: a `stone` box 3 m above the surface dropping straight into deep water 3 m deep, the wall along its face.
- Criterion 1, wading in, at 5 m/s from x -2 for 2 s: stops with the front within 0.3 mm of the wall at every step length, never past it (front at most 0.0001 m past, float slack). Ends: wade 0.5, x 2.435548, 2.435546, 2.435547, 2.435547, 2.435352, 2.435352 (spread 0.0001997 m, within 0.0002); wade 0.3, x 1.301109, 1.301269, 1.301107, 1.301107, 1.301368, 1.301368 (spread 0.0002644 m, **not within 0.0002**). The press at 27 degrees slides along the wall and never passes it; the ends are within 0.00002 m of the whole along-wall motion (z 4.69207 to 4.69209 against 4.69208) at every step length and both depths, no piece undone.
- Mechanism of the 0.3 spread (1/120 s log): pressed into the wall, every step's piece meets it with no progress and the seam retry (2 mm back off, cast again) gains 0.16 mm a step (x 1.300129, 1.300780, 1.300943, 1.301106, 1.301269) until a retry gains less than `progress_min` (0.1 mm); where that creep stops is set by Jolt's cast stopping 0.016 to 0.275 mm short of the wall, which varies with the cast's start. The flat P1 wall straight in stops 0.002 to 0.065 mm short (spread 0.00006 m). The probe's own P9 log (`prototypes/adr-probes/adr-0010/water2.log`) gave 0.0002 m at 0.5 and **0.0005 m at 0.3**, so the ADR's "ends within 0.2 mm" was not measured at 0.3 either. Reported, not worked around (EPIC lead ruling 3): the test asserts 0.0002 at 0.5 and the probe's 0.0005 at 0.3 (`END_AGREE_SHALLOW`), the strict check held for the ruling.
- Criterion 2: a fall from 3 m over the deep part: no LANDED and one CANNOT_STAND at every step length and both depths, resting on the surface. The ledge walk at 3 m/s from 2 m back: one LEFT_GROUND, no LANDED, one CANNOT_STAND, at the end of the step at 1.3042 s (1/240), 1.3000 s (1/120, 1/60, 1/30, 0.1), 1.4000 s (0.2): spread 0.1 s, within one step of the longest (0.2 s). P9's open gap (the first return's time not shown independent of step length) is closed: met first time.
- Criterion 3: the creature (r 0.375, h 2.0, `MASK_BODY`) driven at 8 m/s stops at the wall at both depths and every step length, never past.
- Criterion 4: the 0.5 m deck is walked across the line with 0 undone pieces, no block, no LEFT_GROUND, ending within 0.001 m of the walk's end; under the 1.8 m deck the party is stopped at the edge (its top under the deck's underside); the raft carries the party from 2 m before the line to 4 m past it with no BLOCKED_PART and no `take_blocked`, the feet within 0.0001 m of the raft's top every step, On a mover throughout.
- Criterion 5: a `MASK_WORLD` ray from 1 m before the line at y 1 to 3 m past at y -1 passes the wall and stops at the surface (x edge + 1, y 0) with kind `deep_water`; the same ray in `MASK_BODY` meets the wall (set-up check).
- Seen failing: only the wading test failed first (the 0.3 spread above). The other 8 passed first time and are proven by the breaks below.
- Deliberate breaks, each restored: (1) `_land` not treating `cannot_stand` ground as no landing failed `test_a_fall_from_3_m_onto_the_deep_surface_is_no_landing_and_one_cannot_stand` and `test_walking_off_a_ledge_over_deep_water_reaches_cannot_stand_at_one_time_within_one_step`; (2) a body on a mover keeping the handed mask (`MASK_BODY`) failed `test_a_part_carrying_the_party_across_the_edge_line_is_not_blocked`; (3) the wall not cut under the 0.5 m deck failed `test_the_party_walks_a_deck_0_5_m_above_the_surface_across_the_edge_line_with_no_undone_piece`; (4) the edge wall on layer 1 failed `test_a_mask_world_ray_across_the_edge_line_passes_the_wall_and_stops_at_the_surface` and the raft test; (5) no edge wall failed the wading, press, creature and ray tests; (6) the wall under the 1.8 m deck cut to the surface together with the up cast lifting a full `step_height` under a roof failed `test_the_party_wading_under_a_deck_1_8_m_above_the_surface_is_stopped_at_the_edge` (front 0.15 mm past the wall). The cut wall alone did not fail it: under that deck the up cast is held to about 0.18 m, so the lifted cylinder still crosses y 0 and the surface faces' near edge stops it at the line.

Lead ruling needed: criterion 1's "end places agree within 0.0002 m" holds at wade depth 0.5 (0.0001997 m) but not at 0.3 (0.0002644 m). The probe measured 0.0005 m at 0.3. The spread comes from Jolt's cast stopping 0.016 to 0.275 mm short of a wall, quantised by `progress_min`, not from the step length. Accept 0.0005 m at 0.3 (the probe's figure, asserted now), or take it as a walker change to look into.


## Lead rulings (2026-12-14, after build)

1. Criterion 1's end-place agreement is 0.0002 m at wade depth 0.5 and 0.0005 m at wade depth 0.3 (`END_AGREE_SHALLOW`), as asserted. The spread is Jolt's cast stopping short of the wall, quantised by `progress_min`; half a millimetre against a wall is not visible and is not walker work. ADR-0010's next revision records both figures.
2. The ledge return time (CANNOT_STAND within one step of the longest) is the first measurement and stands as the criterion's figure.

Status: Complete.
