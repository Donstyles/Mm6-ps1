# Story 030: A creature's fall is charged by formula 7 as a direct strike with the reason `fall`, never above `harm_cap`

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Formula 7 for creatures (ruling R67): Creature behaviour issues a creature's fall as a direct strike with the reason `fall`, priced by formula 7 on the creature's health limit and capped at `harm_cap` (999).

**GDD**: `design/gdd/hits-damage-and-defence.md` (formula 7; AC-57)
**Requirement**: `TR-hits-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0018 Decision 5: `fall_cost` is a pure rule any issuer may price with; ADR-0010 Decision 9: the creature's height fallen is Creature behaviour's (rule 37).
**ADR Version**: ADR-0018 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Core, play module contracts)**:
- Forbidden: rules never call other modules. (ADR-0018 D1)

---

## Acceptance Criteria

*From Hits AC-57 (formula 7, a creature's fall, with Creature behaviour; ruling R67):*

- [ ] **GIVEN** a stand-in creature with a health limit of 20,000, **WHEN** it falls 200 m, **THEN** it is charged 999 (`harm_cap`), by a direct strike with the reason `fall`. **GIVEN** one with a limit of 100 and a fall of 8 m, **THEN** it is charged 20 (20%).

---

## Implementation Notes

- Hits' part: `fall_cost` with `harm_cap`, and a direct strike with `ignores_armour`, `ignores_wards` and reason `fall` accepted and applied. The issuing is Creature behaviour's.

---

## Out of Scope

- Story 025: the party's falls.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/integration/hits/hits_creature_fall_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_creature_fall_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`, `production/epics/hits/story-029-strikes-in-one-frame-resolve-in-order.md`
- Other epics: creature-behaviour (no stories yet): a creature's fall.
- Unlocks: none
