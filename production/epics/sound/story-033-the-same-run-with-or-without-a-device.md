# Story 033: The combat room's automated run ends the same with a sound device and without one, and asks for no warning loop when idle

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`), across systems
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 22: nothing waits on a sound, so the game plays the same with no device. Rule 20: no warning loops: with a hero in the Grave band, no creature awake and no press for 60 s, nothing of Tell or above is asked for.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 20, 22; AC-22's run half, AC-24)
**Requirement**: `TR-sound-014`, `TR-sound-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Validation 14: AC-24, the combat room's run ends the same with the engine output and with a recording output that reports no device. Decision 9: with no device every request is answered and announced.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Dummy driver for both runs; the recording output's `has_device` false for the second.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: tests are deterministic: fixed seeds, no machine time. (ADR-0004 D10; ADR-0005 D7)

---

## Acceptance Criteria

*From Sound AC-24 and AC-22 (run):*

- [ ] **GIVEN** the combat room's automated run with fixed seeds, **WHEN** it is run once with `EngineVoiceOutput` and once with a recording output that reports no device, **THEN** the logged end state (each hero's health, each creature's state, the world clock) is the same in both; **AND GIVEN** a hero in the Grave band, no creature awake and no press for 60 s, **THEN** no sound of importance Tell or above is asked for.

---

## Implementation Notes

- Keep both logs in the test's output for the evidence.

---

## Out of Scope

- Story 016: device changes in play.

---

## Files

- `tests/integration/sound/sound_device_parity_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_device_parity_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-016-mono-mute-in-background-and-no-device.md`; the Milestone 3 combat-room epics (no stories yet)
- Unlocks: None
