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
