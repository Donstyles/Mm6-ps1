# Story 013: In a test place a reach misses above its height band, behind a wall and on an untouchable creature, and bodies never block it

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 2, 7 and 11 in the engine: a reach touches only within its height band, only with a clear world-only line of sight, and never an untouchable receiver; bodies are not in the engine, so one creature never hides another. A strike that touches nothing is answered "touched nothing" and a whiff is announced.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 2, 7, 11; AC-06, AC-07, AC-02)
**Requirement**: `TR-hits-003`, `TR-hits-007`, `TR-hits-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decisions 8 and 10: reach is formula 1 on `MoverRegistry` cylinders; sight is one `WorldQuery.ray` with `MASK_WORLD` per strike and receiver that passed distance, angle and height; bodies never block rays. ADR-0018 Decision 4: `is_untouchable` on the receiver.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Real `PhysicsWorldQuery` over a test place's static bodies (Jolt default since 4.6; ADR-0010 measured rays starting on a surface hit at their start).

**Control Manifest Rules (Core, world queries)**:
- Required: every world question goes through `WorldQuery`. (ADR-0010)

---

## Acceptance Criteria

*From Hits AC-06 (rule 7), AC-07 (rule 11) and AC-02 (rule 2):*

- [x] **GIVEN** a stand-in creature on a ledge with its feet 2.3 m above the party's feet and 1 m away on the flat, **WHEN** a hero strikes, **THEN** it is not touched. With its feet 2.1 m above, it is.
- [x] **GIVEN** a wall between the party and a stand-in creature 1 m away, **WHEN** a hero strikes, **THEN** the creature is not touched. **GIVEN** no wall and a second stand-in creature standing between them, **WHEN** a hero strikes with most receivers 2, **THEN** both are hit.
- [x] **GIVEN** a stand-in creature marked untouchable standing 1 m in front of the party, **WHEN** a hero strikes, **THEN** the answer is "touched nothing" and a whiff is announced.

---

## Implementation Notes

- The test place (flat floor, wall, ledge, pit of stated sizes, GDD Acceptance Criteria preamble) is built in `tests/harness/` per ADR-0008 D12; stand-in creatures are registry cylinders answered by `RecordingHarmReceivers`.

---

## Out of Scope

- Story 024: pressing through. Story 014: bursts.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_reach_in_place_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_reach_in_place_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `bash tests/run.sh tests/integration/hits` (8 tests in this file)

---

## Dependencies

- Depends on: `production/epics/hits/story-003-reach-touches-by-formula-1-nearest-first.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Other epics: `PhysicsWorldQuery` and `MoverRegistry` (world-queries-and-navigation, no stories yet) and the place harness `tests/harness/` (world-structure-and-loading, no stories yet). Cannot be built until both exist.
- Unlocks: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`

## Completion Notes (2026-12-13, Complete)

- **Already built by story 010.** The reach gather (height band, one world-only sight ray, untouchable left out, bodies never in the engine) was built there against `FakeWorldQuery`. This story's test was written first and ran green at its first run, 8 of 8, with no change to `src/`. It was then proven by breaking the gather on purpose, each caught, then restored:
  - band ignored: `line 103: feet 2.3 m up are above the band's 2.2 m`, `line 104: nothing harmed expected 0, got 1`, `line 105: a whiff is announced (rule 26) expected 1, got 0`, `line 106`, `line 131: the band failed before sight expected 0, got 1`;
  - sight ignored: `line 149: the wall cuts the line ...`, `line 150`, `line 151`;
  - untouchable kept: `line 179: touched nothing` to `line 183`;
  - a body hiding the one behind it: `line 163: ... expected PackedStringArray("creature 2", "creature 1"), got PackedStringArray("creature 1")`, `line 165`.
  A first layout put the high ledge's lip on the sight line, so the 2.3 m case failed only on its ray count with the band ignored. The lip was moved (`LEDGE_EDGE` 0.7 m) so that the band alone decides AC-06.
- Built (tests only): `tests/harness/hits_test_place.gd` (`HitsTestPlace`, a new `class_name`). It is a `ScratchSpace` holding a floor, a wall, two ledges (tops 2.1 m and 2.3 m), a pit 2 m deep and a pillar, each at its own station, with every size a constant. It is asked through a real `PhysicsWorldQuery` (Jolt) over the rig's real `MoverRegistry`. `HitsRig` takes an optional `world_query`. `tests/integration/hits/hits_reach_in_place_test.gd`: AC-06 both heights, AC-07 both cases, AC-02. It adds the Edge Cases pit (a stand-in whose top is below `reach_low` is not touched, and no ray is cast), plus the floor and not-untouchable controls.
- No new knob, no new `src/` class. `hits.gd` is unchanged by this story; story 014 changed it.
- Lead ruling needed: (1) **The test place is not ADR-0008 Decision 12's `PlaceHarness`.** That harness needs World structure, `PlaceCatalog`, `CellStates` and the rest, none of which are built yet. `HitsTestPlace` stands in for it with static geometry only. When the harness lands, move the stations into `test_place_maker.gd` or keep this as Hits' own fixture. (2) **AC-07's second case:** two 0.35 m stand-ins cannot both stand between a party edge at 0.4 m and a creature 1 m away. The test reads it as the second stand-in 1 m ahead and the first behind it at 1.9 m (formula 1's example distance), both dead ahead. Both are hit, nearer gap first, with one ray each.

## Lead rulings (2026-12-13)

1. **The test place:** accepted. `HitsTestPlace` is Hits' own fixture with static geometry. It stays when ADR-0008's `PlaceHarness` lands; the place-level stories built on World structure prove the same rules again in a real place. No story moves its stations.
2. **AC-07's second case:** accepted as laid out (one stand-in 1 m ahead, the other behind it at 1.9 m, both dead ahead). The AC's point is that a stand-in hides nothing behind it from a reach, and this layout proves it with one ray each.
