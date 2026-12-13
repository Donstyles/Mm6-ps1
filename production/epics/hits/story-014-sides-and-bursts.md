# Story 014: Strikes harm only the sides they name, and a burst reaches the nearest point of a body behind no pillar

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** two stand-in creatures 1 m and 2 m from the party, **WHEN** a hero issues a burst of radius 5 m centred on the party's own body with most receivers 8, **THEN** both creatures are hit and no hero is. **GIVEN** a creature whose reach touches both the party and another creature, **THEN** only the party is hit.
- [ ] **GIVEN** a strike from the world (no striker): a burst of radius 3 m with the party, a stand-in creature and a stand-in of side `folk` all inside it, **THEN** the party and the creature are hit and the `folk` stand-in is not. **GIVEN** a stand-in creature that issues a burst of radius 3 m centred on itself whose data lists `hostile` among the sides it harms, with a second stand-in creature 1 m away, **THEN** the second is hit and the striker is not.
- [ ] **GIVEN** a burst of radius 3 m on the floor, **WHEN** its centre is 3.2 m from the party's middle, **THEN** the party is hit; at 3.5 m it is not; at 3.2 m with a pillar between, it is not. **GIVEN** nine stand-in creatures inside a burst with most receivers 8, **THEN** the eight nearest its centre are hit.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
- Unlocks: `production/epics/hits/story-028-a-burst-pushes-from-its-centre.md`, `production/epics/hits/story-034-one-busy-frame-is-bounded.md`
