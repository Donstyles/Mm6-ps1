# Story 005: Formula 5 works out the harm of one hit, from roll to rounding, at its edges too

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 17 in six steps: roll the harm, add might if the strike uses it, multiply by quality, take off armour (if the kind is one armour meets) but never below the `armour_leak` share, apply the ward, round once, halves upward. Rule 19: a blow that lands always hurts at least 1 outside immunity. The result is never above `harm_cap`.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 17, 18, 19; formula 5; AC-25, AC-26)
**Requirement**: `TR-hits-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts
**ADR Decision Summary**: Decision 5: `HitsRules.harm` is formula 5, one `next_int(low, high)`, one rounding; the draw is the third of a hit's draws (hero pick, quality, harm). Decision 7: `armour_meets` comes from the kind's row.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none; pure arithmetic. Round halves upward explicitly; do not rely on `roundi` for negative values.

**Control Manifest Rules (Core, play module contracts)**:
- Required: the caller owns `out` records; the callee clears before filling. (ADR-0018 D2, G4)

---

## Acceptance Criteria

*From Hits AC-25 (rule 17, formula 5) and AC-26 (formula 5 at its edges):*

- [ ] **GIVEN** a striker with `might` 4, a strike of 14 to 22 that uses might, and a receiver with `armour` 2, **WHEN** the harm roll is 17 and the blow solid, **THEN** the harm is 19. **GIVEN** `might` 0, a strike of 4 to 7, `armour` 6, a roll of 5 and a glancing blow, **THEN** the harm is 1. **GIVEN** a strike of 18 to 26, `armour` 0, a roll of 22 and a telling blow, **THEN** the harm is 33. **GIVEN** an added kind that armour does not meet, a roll of 10, solid, and a ward of -50 against it, **THEN** the harm is 15.
- [ ] **GIVEN** a roll of 0, `might` -20, glancing, `armour` 200 and a ward of 90, **THEN** the harm is 1. **GIVEN** a roll of 999, `might` 200, telling, no armour and a ward of -100, **THEN** the harm is 999. **GIVEN** a blow of 8 after quality, **THEN** against `armour` 5 the harm is 3, against 6 it is 2, and against 10 it is 2.

---

## Implementation Notes

- `HitsRules.harm(...)` writes each step into the caller's account record (story 010 reads them: the roll, might, multiplier, armour and whether the leak applied, ward, harm).
- Ward is held within `ward_min` and `ward_max`. Whether the hit is "turned" (`turned_share`, rule 26) is worked out here as a flag; story 019 proves it is told.

---

## Out of Scope

- Story 016: immunity (harm 0, no roll applied). Story 010: the account record's full contents.

---

## Files

- `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_harm_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/hits/hits_harm_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-004-quality-by-formulas-3-and-4.md`
- Unlocks: `production/epics/hits/story-007-every-hit-worked-out-then-applied.md`
