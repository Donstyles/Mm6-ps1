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
---

## Not started: the combat room does not exist yet (2026-12-13)

Searched `tests/`, `src/` and `production/epics/` for a combat room. What exists is only the combat room's six **mode rows** (`FlowFactory.combat_room()` in `tests/support/factories/flow_factory.gd`, frame-loop story 010) and the play modes' unit tests. There is no combat room place, scene or test rig: no creatures, no heroes, no automated run and no logged end state.

**Missing, and who owns it**:
- The combat room's automated run with fixed seeds, and the logged end state it reads (each hero's health, each creature's state, the world clock): **creature-behaviour** (creature states), **heroes-and-party** (hero health) and **combat-presentation** epics, no stories yet. **No epic names the combat room or its automated run as its deliverable**; the place would sit on **world-structure-and-loading**'s `PlaceRoot`. A lead or producer must name the owner.
- A hero in the Grave band: **no epic names the Grave band** (searched every `EPIC.md`); likely heroes-and-party or conditions. A lead must place it.
- "No creature awake": **creature-behaviour** (minds as a state machine, TR-behaviour-005), no stories yet.

Status left at Ready. On Sound's side the code exists: holds on three clocks (`tests/unit/sound/sound_holds_test.gd`), the performer clock (story 031), `RecordingVoiceOutput`'s `has_device` flag, and logged levels and places through `levels()` (Decision 16). The sound EPIC still lists stories 007, 010 and 016 (this story's dependencies) as Ready, not Complete. When the room exists, this story needs only its test file, `tests/integration/sound/sound_device_parity_test.gd`, driven by that room's run.

### Lead note (2026-12-13)

Blocked until the combat room exists (place, creatures, heroes, seeded automated run, logged end state). The producer names its owning epic at the next sprint plan. This is a production item, not an owner choice.
