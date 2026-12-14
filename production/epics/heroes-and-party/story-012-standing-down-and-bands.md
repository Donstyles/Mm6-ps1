# Story 012: Standing and Down read from health, the four health bands, and one change's announcements in rule 19's order: health, band, then down or raised

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 9: a hero with health above 0 is Standing, with 0 Down; no separate flag. A Down hero keeps everything else; harm to a Down hero applies 0; any heal raises a Down hero to exactly the health applied. Rule 11: four bands (formula 5), a change of band announced. Rule 19's order for one change: health or mana changed, then band changed, then hero down or hero raised; nothing when nothing changed. ADR-0006 Decision 6: one burst, state final before it.

**GDD**: `design/gdd/heroes-and-party.md`, rules 9, 11, 19; Formula 5; States and Transitions (one hero); Edge Cases "Health, mana and falling"; AC-11, AC-13 (announcement half).
**Requirement**: `TR-party-006` (Standing and Down), `TR-party-007`, `TR-party-014` (the order within one change)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3; Key Interfaces `is_down`, `band_of`, `PartyFormulas.health_band`); ADR-0006: Event architecture (Decisions 6 and 11: H&P's burst order)
**ADR Decision Summary**: Down is health 0; `band_of` reads formula 5 with `hurt_pct` and `grave_pct`; one change is one burst in rule 19's order.
**ADR Version**: ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `band_changed` carries two `int`s (the catalogue's row), the `PartyStats.Band` values.

**Control Manifest Rules (Foundation, Events)**:
- Required: an owner makes its state final, sets `_announcing`, emits the burst, and refuses every command (one fault) while announcing. (ADR-0006 D6)
- Required: an announced record is never changed after the emit. (ADR-0006 D2)

---

## Acceptance Criteria

- [ ] **GIVEN** a hero with health 30, 12 mana and two modifiers, **WHEN** health is changed by -45, **THEN** `applied` is -30 with `went_down` true, health is 0, `is_down` is true, and the announcements are `health_changed`, `band_changed`, `hero_down` in that order; mana is 12 and both modifiers remain. (AC-11)
- [ ] **WHEN** health is then changed by -10, **THEN** `applied` is 0, `went_down` false and nothing is announced; **WHEN** mana is changed by -2, **THEN** mana is 10 and only `mana_changed` is announced; **WHEN** health is changed by +1, **THEN** the hero is Standing with health 1 and the announcements are `health_changed`, `band_changed`, `hero_raised`, the last last. (AC-11)
- [ ] **GIVEN** a limit of 108, **WHEN** health goes 108, 55, 54, 28, 27, 0 by changes, **THEN** `band_of` is Whole, Whole, Hurt, Hurt, Grave, Down and `band_changed` is announced only at 54, 27 and 0. (AC-13)
- [ ] **GIVEN** a listener that calls `change_health` from inside its `hero_down` handler (a test listener breaking ADR-0006 D5), **THEN** the call is refused with one fault naming H&P and the command, and the burst completes unchanged (re-entry, ADR-0006 D6).

---

## Implementation Notes

- `is_down` and `band_of` are queries over the current health and the current `max_health`; no stored band or flag. The band before a change is worked out before the change for the comparison.
- `went_down` is true only when the hero was Standing before the call and has 0 after (rule 8).
- `_announcing` is set around each burst only; every command of H&P checks it first.

---

## Out of Scope

- "Party down" at the end of the frame (story 013); answers that heal after `hero_down` (story 014).

---

## Files

- `src/party/heroes_and_party.gd` (`is_down`, `band_of`, the pool burst, the re-entry guard)
- `tests/unit/party/party_down_and_bands_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a limit of 2 or 3 never reports Grave; a heal of exactly the limit on a Down hero announces Down to Whole; `band_of` of a hero after a limit cut is read from the cut health.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_down_and_bands_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-011-pools-change-and-spend.md`
- Unlocks: `story-008-a-list-applied-whole-or-not-at-all.md`, `story-013-party-down-at-the-end-of-the-frame.md`, `story-016-restore-hero-and-restore-party.md`
