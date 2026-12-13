# Story 026: A return to safe ground costs a share by formula 8 but never the last point, and a landing and a return within `fall_merge_time` are charged as one

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 23 and formula 8: a return to safe ground for `fell_out` or `cannot_stand` costs each Standing hero `return_pct` of the health limit, rounded up, leaving at least 1; `stuck` costs nothing; Down heroes are not called; the reason is `return`. A landing and a return within `fall_merge_time` (1.0 s) of each other cost the larger of the two in all, whichever comes first.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 23; formulas 7, 8; AC-35, AC-36, AC-48)
**Requirement**: `TR-hits-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0018 Decision 5: `HitsRules.return_cost` (formula 8, `fall_merge_time`). ADR-0004: charged in `w4_landings`, merge measured on the world clock.
**ADR Version**: ADR-0004 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `charge_landings` in w4_landings. (ADR-0004 D2)

---

## Acceptance Criteria

*From Hits AC-35, AC-36 and AC-48 (rule 23, formula 8):*

- [ ] **GIVEN** Aldith at 60 health, Tobin at 4, Corm at 1 and Wenna Down, **WHEN** the party is returned to safe ground with the cause `fell_out`, **THEN** Aldith is left with 43, Tobin with 1, each with the reason `return`, and Corm and Wenna are not called. **WHEN** the cause is `cannot_stand`, **THEN** the same. **WHEN** the cause is `stuck`, **THEN** nobody is called.
- [ ] **GIVEN** a landing of 8 m and a return 0.5 s later, **THEN** Aldith loses 22 and then nothing more. **GIVEN** a landing of 5.5 m and a return 0.5 s later, **THEN** she loses 11 and then 6. **GIVEN** the same two 1.5 s apart, **THEN** she loses 11 and then 17.
- [ ] **GIVEN** Aldith at full health (108), **WHEN** the party is returned with the cause `cannot_stand` and lands from 8 m 0.5 s later, **THEN** she loses 17 and then 5, leaving 86. **WHEN** instead it lands from 15.5 m 0.5 s after the return, **THEN** she loses 17 and then 91, and is Down. **GIVEN** the same return and an 8 m landing 1.5 s apart, **THEN** she loses 17 and then 22.

---

## Implementation Notes

- The merge window per hero (what was charged and when) lives in `hits_store.gd`. `return_cost` unit cases in `tests/unit/hits/hits_return_cost_test.gd`.

---

## Out of Scope

- Story 027: where in the frame a return is charged and what is announced.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/unit/hits/hits_return_cost_test.gd`, `tests/integration/hits/hits_return_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_return_test.gd` and `tests/unit/hits/hits_return_cost_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`
- Other epics: party-movement-and-view (no stories yet): the return announcement with its cause.
- Unlocks: `production/epics/hits/story-027-where-falls-are-charged-and-what-is-told.md`
