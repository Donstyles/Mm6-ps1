# Story 017: Every shipped definition and take keeps the period's limits and the no-warning-loop rule

> **Epic**: Sound playback and mix
> **Status**: Complete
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

- [x] **GIVEN** every shipped sound definition and take, **WHEN** the data check runs, **THEN** every take exists and loads, every take of a Party, Slot or Placed definition has one channel, none in Ambience, Effects or Voices is above `period_rate`, no Tell-or-above definition is a loop, every creature-owned definition is in Effects, every name passes the dotted-name rule, and the check lists nothing; a fixture with one planted fault of each kind is listed once each.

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

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-002-shipped-sound-data-and-stand-in-takes.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `tests/support/sound_data_check.gd` (`SoundDataCheck.check(rows, loader, period_rate)`), `tests/fixtures/sound/planted_faults.json`, `tests/integration/sound/sound_shipped_data_test.gd` (2 tests). No shipped file changed; the shipped definitions and the kit's `ui_sounds.json` list nothing.
- Seen failing first: the suite did not load (`SoundDataCheck` not defined) before the class existed.
- Passed at once, so broken on purpose and restored: the mono check disabled: `line 60: not_mono once: [...]` (planted fault no longer listed).
- Rule 3's creature ownership has no field in a definition; the check reads an id starting `creature.` as creature-owned. The lead should rule on that convention.
- Fixture takes are built in memory (no stereo or 44.1 kHz wav files shipped).

### Lead rulings (2026-12-13)

1. **Creature ownership:** an id starting `creature.` is creature-owned until definitions gain an owner field. Owed: that field with the creature epic.
2. **Announcing `line_taken` and `no_voice` refusals:** accepted as built. Owed: a GDD one-liner for the owner listing every rule whose refusal is announced.
3. **Placement scope:** the placed lean and the beyond-far sleep stand here; Slot and Party leans and the sleeping-loop recheck stay with story 022.
4. **Duck rate from the deepest depth:** stands.
5. Story 016 stays In Progress: the real-machine device record needs the owner's machine, and "No device" as an output state waits on ADR-0012 Decision 4's unverified part.
