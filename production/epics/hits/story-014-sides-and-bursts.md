# Story 014: Strikes harm only the sides they name, and a burst reaches the nearest point of a body behind no pillar

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 3: every receiver and strike has a side, and a strike harms only the sides it names; a striker is never in its own burst; a strike from the world (no striker) harms the party and `hostile` but not `folk`. Rule 9 and formula 9: a burst touches every receiver whose body's nearest point is within its radius, with a clear line from the centre, the nearest first by rule 13.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 3, 9, 13; formula 9; AC-03, AC-49, AC-16)
**Requirement**: `TR-hits-005`, `TR-hits-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decision 8: `bodies_near(centre, reach, out)`, formula 9, sight from the centre. ADR-0018 Decision 5: `burst_touches`, `order_burst` (by distance, ties by bearer order); Decision 4: `side_of`.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 013.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-03, AC-49 (rule 3) and AC-16 (rule 9, formula 9):*

- [x] **GIVEN** two stand-in creatures 1 m and 2 m from the party, **WHEN** a hero issues a burst of radius 5 m centred on the party's own body with most receivers 8, **THEN** both creatures are hit and no hero is. **GIVEN** a creature whose reach touches both the party and another creature, **THEN** only the party is hit.
- [x] **GIVEN** a strike from the world (no striker): a burst of radius 3 m with the party, a stand-in creature and a stand-in of side `folk` all inside it, **THEN** the party and the creature are hit and the `folk` stand-in is not. **GIVEN** a stand-in creature that issues a burst of radius 3 m centred on itself whose data lists `hostile` among the sides it harms, with a second stand-in creature 1 m away, **THEN** the second is hit and the striker is not.
- [x] **GIVEN** a burst of radius 3 m on the floor, **WHEN** its centre is 3.2 m from the party's middle, **THEN** the party is hit; at 3.5 m it is not; at 3.2 m with a pillar between, it is not. **GIVEN** nine stand-in creatures inside a burst with most receivers 8, **THEN** the eight nearest its centre are hit.

---

## Implementation Notes

- `burst_touches` and `order_burst` get their own unit cases in `tests/unit/hits/hits_burst_test.gd`; the criteria above run in the test place.

---

## Out of Scope

- Story 028: a burst's push direction. Story 034: the cost of a crowded frame.

---

## Files

- `src/gameplay/hits/hits_rules.gd`, `src/gameplay/hits/hits.gd`
- `tests/unit/hits/hits_burst_test.gd`, `tests/integration/hits/hits_sides_and_bursts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_sides_and_bursts_test.gd` and `tests/unit/hits/hits_burst_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/hits/hits_burst_test.gd` (13 tests), `tests/integration/hits/hits_sides_and_bursts_test.gd` (8 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Unlocks: `production/epics/hits/story-028-a-burst-pushes-from-its-centre.md`, `production/epics/hits/story-034-one-busy-frame-is-bounded.md`

## Completion Notes (2026-12-13, Complete)

- Seen failing first (both tests written before any code):
  - unit: `SCRIPT ERROR: Parse Error: Static function "burst_distance()" not found in base "HitsRules".`, the same for `burst_touches()`, `burst_centre_inside()` and `harms_side()`;
  - integration, 0 of 8: `line 82: one answer expected 1, got 0` with `strike refused (shape_not_built) ...` on every burst, and `line 132: only the party; creature 2 is of its own side expected PackedStringArray("hero"), got PackedStringArray("hero", "creature 2")`.
- Broken on purpose after green, each caught, then restored:
  - sides ignored: `line 132`, `line 135`, `line 158: the folk stand-in is not`, `line 159`, and unit `line 200` (direct) and `line 221` (shot);
  - the striker's own body kept: `line 174: ... got ("creature 1", "creature 2")`, unit `line 167`, `line 177`, `line 178`;
  - distance to the middle in place of the nearest point: `line 189: 2.8 m to the body's nearest point, within 3`, `line 190`, `line 203`;
  - a burst's sight ignored: `line 202: the pillar cuts the line`;
  - bearer order in place of `order_burst`: `line 225: ... got ("creature 1", ..., "creature 8")`;
  - formula 9's edge excluded: unit `line 72: exactly the radius touches`.
- Built:
  - In `hits_rules.gd` (pure): `burst_distance` (formula 9's distance to the body's nearest point), `burst_touches(distance, burst_radius, sight_clear)`, `burst_centre_inside` (rule 11's exception) and `harms_side(harms_sides, side)` (rule 3).
  - In `hits.gd`:
    - The burst shape, `_gather_burst`. It asks `bodies_near(centre, radius)` and leaves candidates out as a reach does, through the shared `_may_touch`: the striker's own body (a hero's is the party's), a side the strike does not harm, and an untouchable creature or one that cannot be harmed. It keeps a candidate within the radius by formula 9, then casts one `WorldQuery.ray` at `MASK_WORLD` from the centre to the body's middle, with no ray when the centre is inside the body. It takes the first `most_receivers` by `order_burst`, and each takes the full harm.
    - Rule 3 on every shape: `_side_harmed` for reach and burst candidates, the names of a direct strike, and what a shot meets (a shot passes a receiver of a side it does not harm). The party's body is side `party` (`Hits.SIDE_PARTY`).
    - `FAULT_SHAPE_NOT_BUILT` and story 007's test of it in `hits_apply_test.gd` are removed, because every shape is now built.
    - `NEAR_PAD` (1 mm) pads the registry's question so that formula 9 decides at the edge. It is a numerical guard, not a design value.
- No new knob and no new `src/` class. `UNBUILT_TYPES` in `src/app/wiring_catalogue.gd` is untouched: no class there became built.
- Test support:
  - `HitsStrikes.burst(...)` and `HitsStrikes.sides_for(blow)` give rule 3's defaults by striker: a hero's strike harms `hostile`, a creature's harms `party`, and the world's harms `party` and `hostile`. `direct` and `shot` now apply them.
  - In `RecordingReceivers`, a side left unset answers the AC preamble's side: `party` for a hero and `hostile` for a creature. With these defaults, every existing Hits test stayed green under the side checks.
- Lead ruling needed:
  1. **Rule 13's burst distance** is read as formula 9's distance to the body's nearest point, not to its middle. Rule 9 measures to the nearest point, and the two give the same order for bodies of one radius on the level.
  2. **Sides on a direct strike and on a shot.** Rule 3 is applied to every shape ("a strike never touches a receiver whose side it does not harm"). Story 015 still proves the shot case in the place.
  3. **The own-striker exclusion** is applied to reach, burst and shot (Edge Cases, "Strikes"). It is not applied to a direct strike, which names its receivers and is not listed there.
  4. An empty `harms_sides` harms nobody and is not refused by `strike_fault`. Rule 5's limits do not name it; the issuers' row checks could refuse it.
  5. **AC-16:** a burst centred exactly on the floor casts one `WorldQuery.ray`, which costs two engine queries because the start rule re-casts. TR-hits-021's count of 512 sight rays counts `WorldQuery.ray` calls, not engine queries.

## Lead rulings (2026-12-13)

1. **Burst order** is by formula 9's distance to each body's nearest point, the same distance that decides whether the burst touches it. The GDD's rule 13 one-liner is owed a matching word ("nearest point"); listed for the designer.
2. **Sides on every shape:** accepted. Rule 3 reads "a strike never touches a receiver whose side it does not harm", with no shape named. Story 015 proves the shot case in the place.
3. **Own striker:** accepted for reach, burst and shot only. A direct strike names its receivers; an issuer that names its own striker means it (a hero's self-harm item, for example).
4. **Empty `harms_sides`:** accepted. It harms nobody and is not a fault. The issuers' row checks are where a row with no sides is refused, if one ever should be.
5. **TR-hits-021 counts `WorldQuery.ray` calls**, not engine queries. The start rule's re-cast is the world query's own cost, already inside ADR-0010's budget for a ray.
