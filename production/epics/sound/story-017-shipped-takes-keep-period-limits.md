# Story 017: Every shipped definition and take keeps the period's limits and the no-warning-loop rule

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (data checks)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 25: placed, party and slot takes are mono; Ambience, Effects and Voices takes are at most `period_rate`. Rule 20: no definition of importance Tell or above is a loop. Rule 3: every creature's definition is in Effects. A data check over the shipped files catches each as new owners add rows.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 3, 20, 25; AC-04, AC-22 data half, AC-27)
**Requirement**: `TR-sound-016`, `TR-sound-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0012 Validation 12: shipped data, every take exists and loads; Party, Slot and Placed takes mono; Ambience, Effects and Voices takes at most `period_rate`; every name passes ADR-0007's dotted-name rule. Decision 13: load-time `REPORT` for a Tell-or-above loop outside Music and Ambience.
**ADR Version**: ADR-0012 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Read channel count and mix rate from the loaded `AudioStreamWAV`.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: data lives in `assets/data/sound/`. (ADR-0012 D13)

---

## Acceptance Criteria

*From Sound AC-04, AC-22 (data) and AC-27 (ADR-0012 Validation 12):*

- [ ] **GIVEN** every shipped sound definition and take, **WHEN** the data check runs, **THEN** every take exists and loads, every take of a Party, Slot or Placed definition has one channel, none in Ambience, Effects or Voices is above `period_rate`, no Tell-or-above definition is a loop, every creature-owned definition is in Effects, every name passes the dotted-name rule, and the check lists nothing; a fixture with one planted fault of each kind is listed once each.

---

## Implementation Notes

- Fixtures under `tests/fixtures/sound/`.

---

## Out of Scope

- AC-22's combat-room half: story 033.

---

## Files

- `tests/integration/sound/sound_shipped_data_test.gd`, `tests/fixtures/sound/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_shipped_data_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-002-shipped-sound-data-and-stand-in-takes.md`
- Unlocks: None
