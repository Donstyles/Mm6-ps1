# Story 021: A direct strike harms the receivers it names, skips one that is Down, and on the party falls on the hero supplied

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 10: a direct strike names its receivers; distance, angle and sight are not tested, so a wall changes nothing. A named receiver that cannot be harmed (Down) is not called. A direct strike naming the party falls on `one` or `all` by rule 14.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 10, 14; AC-17)
**Requirement**: `TR-hits-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decision 11: a direct strike's shape field is `receivers: Array[BearerId]`; no world question is asked. ADR-0018 Decision 4: `can_be_harmed` is false for a Down hero.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `FakeWorldQuery` counts calls: a direct strike makes none.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-17 (rule 10):*

- [ ] **GIVEN** Aldith Down and a wall between the party and everything else, **WHEN** a direct strike of harm 5 to 5 that ignores armour names Aldith and Tobin, **THEN** Tobin loses 5 and Aldith is not called. **WHEN** the same strike names the party and falls on `one`, with the test supplying Corm, **THEN** Corm alone loses 5.

---

## Implementation Notes

- Real Heroes and party for Down; the wall is in the test place only to show it is never asked about (zero rays counted).

---

## Out of Scope

- Story 030: a creature's fall issued as a direct strike. Story 032: poison ticks.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_direct_strike_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_direct_strike_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: heroes-and-party (no stories yet).
- Unlocks: none
