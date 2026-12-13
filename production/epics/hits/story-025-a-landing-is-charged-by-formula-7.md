# Story 025: A landing is charged by formula 7 in the landings step, ignoring armour and wards, and only once for the whole height

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 23 and formula 7 with Party movement and camera: a landing announced with a height costs each hero a share of their health limit, rounded up, nothing at or below `safe_fall`, doubling every `fall_double_m`, never more than `fall_pct_max`; armour and wards do not meet it (reason `fall`). Ruling R71: a drop onto a creature's top and off again is one landing for the whole height.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 23; formula 7; AC-34, AC-59)
**Requirement**: `TR-hits-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010: Hits hears `landed` in `w4_bodies` and charges in `w4_landings`. ADR-0004 D2: `charge_landings` is the step in `w4_landings`. ADR-0018 Decision 5: `HitsRules.fall_cost` (formula 7).
**ADR Version**: ADR-0004 2026-12-12; ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none beyond the step order.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `charge_landings` in w4_landings. (ADR-0004 D2)
- Forbidden: never a command while `_striking`. (ADR-0006 D6)

---

## Acceptance Criteria

*From Hits AC-34 (rule 23, formula 7, with Party movement and camera) and AC-59 (rule 23; ruling R71):*

- [ ] **GIVEN** a landing announced with 8 m fallen, **THEN** Aldith loses 22, Corm 19, Wenna 13 and Tobin 8, each with the reason "fall". **GIVEN** 3.0 m, **THEN** nobody is called. **GIVEN** 3.1 m, **THEN** they lose 6, 5, 4 and 2. **GIVEN** 5.5 m, **THEN** 11, 10, 7 and 4. **GIVEN** 13 m, **THEN** 87, 74, 51 and 29, and all four are still Standing. **GIVEN** 15.5 m, **THEN** all four are Down and the party is down. **GIVEN** 200 m, **THEN** the same, and no fault is reported. **GIVEN** Aldith with `ward_bodily` 50 and `armour` 20 and a fall of 8 m, **THEN** she still loses 22. **GIVEN** `fall_pct_max` set to 90 and a fall of 200 m, **THEN** Aldith loses 98 and is still Standing.
- [ ] **GIVEN** the party dropped from 10.5 m above flat ground onto the top of a creature 3.2 m tall, **WHEN** it slides off and reaches the ground, **THEN** one landing is charged, for 10.5 m: Aldith loses 44, Corm 37, Wenna 26 and Tobin 15 (40%). Nothing is charged at the creature's top.

---

## Implementation Notes

- `fall_cost` unit cases in `tests/unit/hits/hits_fall_cost_test.gd` (formula 7's `ceil(round(x, 3))`); the criteria run with the real party movement's landing.
- AC-59's single landing is Movement's to announce (its ruling R71 behaviour); Hits' part is charging what it is told once.

---

## Out of Scope

- Story 026: returns and the merge. Story 030: a creature's fall.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`
- `tests/unit/hits/hits_fall_cost_test.gd`, `tests/integration/hits/hits_landing_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_landing_test.gd` and `tests/unit/hits/hits_fall_cost_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: party-movement-and-view (no stories yet): the `landed` announcement with a height. Heroes and party (no stories yet).
- Unlocks: `production/epics/hits/story-026-a-return-is-charged-by-formula-8-and-merged.md`
