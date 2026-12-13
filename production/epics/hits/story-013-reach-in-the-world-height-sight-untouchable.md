# Story 013: In a test place a reach misses above its height band, behind a wall and on an untouchable creature, and bodies never block it

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** a stand-in creature on a ledge with its feet 2.3 m above the party's feet and 1 m away on the flat, **WHEN** a hero strikes, **THEN** it is not touched. With its feet 2.1 m above, it is.
- [ ] **GIVEN** a wall between the party and a stand-in creature 1 m away, **WHEN** a hero strikes, **THEN** the creature is not touched. **GIVEN** no wall and a second stand-in creature standing between them, **WHEN** a hero strikes with most receivers 2, **THEN** both are hit.
- [ ] **GIVEN** a stand-in creature marked untouchable standing 1 m in front of the party, **WHEN** a hero strikes, **THEN** the answer is "touched nothing" and a whiff is announced.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-003-reach-touches-by-formula-1-nearest-first.md`, `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
- Other epics: `PhysicsWorldQuery` and `MoverRegistry` (world-queries-and-navigation, no stories yet) and the place harness `tests/harness/` (world-structure-and-loading, no stories yet). Cannot be built until both exist.
- Unlocks: `production/epics/hits/story-014-sides-and-bursts.md`, `production/epics/hits/story-015-shots-fly-and-meet-what-is-in-their-path.md`
