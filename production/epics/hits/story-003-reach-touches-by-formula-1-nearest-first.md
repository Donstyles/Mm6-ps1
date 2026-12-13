# Story 003: Formula 1 says whether a reach touches, and rule 13 takes the nearest receivers first

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 7 and formula 1: a reach touches a receiver whose upright cylinder is within range (the gap between bodies) and within the half-angle of the striker's facing, both edges inclusive. Rule 13: when a reach touches more receivers than it may harm, the ones nearest the facing by angle are taken, then by smaller gap. There is no chance in either.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 7, 13; formula 1; AC-05, AC-10)
**Requirement**: `TR-hits-003`, `TR-hits-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decision 8: reach is formula 1 on registry cylinders, our own arithmetic, never an engine shape. ADR-0018 Decision 5: `HitsRules.reach_touches` (formula 1); `order_reach(ids, angles, gaps, most, out)` keeps the first `most` by angle then gap, ties by bearer order, no chance.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Pure static functions over plain values; no engine call. `PackedFloat32Array` parallel arrays as in Key Interfaces.

**Control Manifest Rules (Core, play module contracts)**:
- Required: rule code is a `static func` in `hits_rules.gd` taking plain values. (ADR-0018 D1, G1)

---

## Acceptance Criteria

*From Hits AC-05 (rule 7, formula 1) and AC-10 (rule 13):*

- [ ] **GIVEN** a stand-in creature 1.9 m from the party's middle, **WHEN** a hero strikes with the creature 30° to the right, **THEN** it is touched; at 50° it is not; at 45.4° it is; at 45.8° it is not (the edge is at 45.61°). **GIVEN** the creature dead ahead, **THEN** at 2.12 m it is touched and at 2.18 m it is not (the edge is at 2.15 m). **GIVEN** formula 1 handed a gap exactly equal to the range and an off-angle exactly equal to the half-angle, **THEN** it touches.
- [ ] **GIVEN** three stand-in creatures in reach at 5° right, 20° right and 12° left, **WHEN** a hero strikes with most receivers 1, **THEN** the one at 5° is hit; with most receivers 2, the ones at 5° and 12°. **GIVEN** two at the same angle, **THEN** the one with the smaller gap is hit.

---

## Implementation Notes

- The off-angle is measured to the near edge of the receiver's cylinder, which is why the edge at 1.9 m is 45.61°, wider than 35°; formula 1 in the GDD (lines on "Whether a reach touches") gives the exact terms. Use the GDD's default stand-in (radius 0.35 m) and the party's `body_radius` from Party movement's data.
- The height band (rule 7's `band_low`, `band_high`) is a term of formula 1 but is proven in the world by story 013 (AC-06).
- Distances to within 0.02 m, angles to within 0.1° (GDD Acceptance Criteria preamble).

---

## Out of Scope

- Story 013: height and sight in a test place. Story 014: `burst_touches` and `order_burst`.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_reach_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_reach_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-002-a-strike-outside-its-limits-is-refused.md`
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`, `production/epics/hits/story-013-reach-in-the-world-height-sight-untouchable.md`
