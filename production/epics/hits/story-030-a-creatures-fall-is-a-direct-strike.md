# Story 030: A creature's fall is charged by formula 7 as a direct strike with the reason `fall`, never above `harm_cap`

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a stand-in creature with a health limit of 20,000, **WHEN** it falls 200 m, **THEN** it is charged 999 (`harm_cap`), by a direct strike with the reason `fall`. **GIVEN** one with a limit of 100 and a fall of 8 m, **THEN** it is charged 20 (20%).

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

**Status**: [x] Created and passing (5 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`, `production/epics/hits/story-029-strikes-in-one-frame-resolve-in-order.md`
- Other epics: creature-behaviour (no stories yet): a creature's fall.
- Unlocks: none

---

## Completion Notes (2026-12-13)

**Built**: no source change was needed. `HitsRules.fall_cost` (story 025) already holds the price to `harm_cap`, and a direct strike with `ignores_armour`, `ignores_wards` and reason `fall` is accepted and applied as it stands. The new test `tests/integration/hits/hits_creature_fall_test.gd` (5 tests) proves AC-57 through a stand-in issuer (`_StandInFall`, inside the test file, not a class of any epic) that reads the creature's `max_health`, prices with `fall_cost` and issues the direct strike on a creature wearing armour 50.

**Seen failing**: the behaviour already existed, so the test was proved by breaking the code on purpose (rule 1):
- B6, `fall_cost` without `HARM_CAP` in its clamp: `line 104: 20,000 limit, 200 m: no fault expected 0, got 1` and `line 136: 200.0 m on a limit of 20,000 is priced harm_cap expected 999, got 20000`.
- B7, armour meets a fall (`ignores_armour` ignored in `HitsRules.harm`): `line 109: 20,000 limit, 200 m: charged 999 expected 999, got 949` and `line 109: 100 limit, 8 m: charged 20 expected 20, got 5`.
- B8, formula 7's per cent made 25 per cent too large: `line 109: 100 limit, 8 m: charged 20 expected 20, got 25`.
Each break was restored and the restore checked with `diff` against a saved copy.

**Lead ruling needed**: the fall strike's label. Rule 5 refuses a strike with no label, and story 027 ruling 1 gives a landing an empty label; Creature behaviour's rule 37 needs a text key for a creature's fall (the test uses `act.test_fall.name`). Also whether a fall priced 0 (at or below `safe_fall`) is issued at all; the test does not issue one.

**Re-run owed**: Creature behaviour's rule 37 story re-runs AC-57 against its real issuer.

## Lead rulings (2026-12-14)

1. **The fall strike's label** is Creature behaviour's own text key (for example `act.fall.name`), added with its issuer. The test's `act.test_fall.name` stands in.
2. **A fall priced 0 is not issued.** There is nothing to harm and nothing to tell, as story 027 ruling 1 rules for the party.
