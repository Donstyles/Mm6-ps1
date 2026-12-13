# Story 016: Mono centres every sound, mute in background fades the mix while places go on, and a missing device never stops the game

> **Epic**: Sound playback and mix
> **Status**: In Progress
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 23: Stereo or Mono; mute in background over `focus_fade`; with no device every request is accepted and nothing plays; a device that appears brings sound back without a restart, and one removed moves to the default or to No device.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 22, 23; AC-25)
**Requirement**: `TR-sound-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 9 (in Mono every lean is 0 and StereoEnhance sums stereo takes; focus gain and the Room bus fall to 0 over `focus_fade` on `focus_lost` with `mute_in_background` on; places go on; with `has_device()` false every request is answered and announced). Decision 4: whether a real driver that loses its device falls back to Dummy and returns is UNVERIFIED (Validation 23, real machine).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM; HIGH for device loss (unverified)
**Engine Notes**: `AudioEffectStereoEnhance` with `pan_pullout` 0 enabled only in Mono (Q7).

**Control Manifest Rules (Core, ADR-0012)**:
- Required: tests run on the Dummy driver. (ADR-0012 D16)

---

## Acceptance Criteria

*From Sound AC-25 (ADR-0012 Validation 13 Mono, 23 by hand):*

- [ ] **GIVEN** `output_mode` Mono, **THEN** every sound's pan is 0 and StereoEnhance is on; changed from Stereo to Mono while a placed sound plays, its pan is 0 the next frame; **GIVEN** `mute_in_background` on, **WHEN** `focus_lost` is recorded, **THEN** the mix is silent within `focus_fade` and each place goes on moving; **GIVEN** a recording output reporting no device at start, **THEN** every request is accepted and no fault is reported, and when the stand-in device appears the output state is Normal and a loop is heard without a restart; and the real-machine device check (start with none, plug in, unplug, change the default) is recorded in `production/qa/evidence/sound-story-016-devices/real-machine.md`.

---

## Implementation Notes

- `RecordingVoiceOutput` grows a settable `has_device`.

---

## Out of Scope

- Story 033: the whole combat room with and without a device.

---

## Files

- `src/audio/sound.gd`, `src/audio/engine_voice_output.gd`
- `tests/integration/sound/sound_output_modes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_output_modes_test.gd`, passing under `bash tests/run.sh`; the real-machine note.

**Status**: [x] Test created and passing; the real-machine note is open

---

## Dependencies

- Depends on: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `production/epics/sound/story-008-groups-and-player-volumes.md`
- Unlocks: `production/epics/sound/story-033-the-same-run-with-or-without-a-device.md`

## Completion Notes (2026-12-13)

- Status: In Progress. Open: the real-machine device check, `production/qa/evidence/sound-story-016-devices/real-machine.md` (start with none, plug in, unplug, change the default) needs a machine with a device; not done. Also the "output state is Normal / No device" wording has no state in code: Sound is device-agnostic and keeps its voices through a missing device, and `EngineVoiceOutput` behaviour on a device appearing is the unverified part of ADR-0012 Decision 4.
- Files: `src/audio/sound.gd` (`_lean_of`, `_step_focus`, Mono through `set_mono` on change, `mute_in_background` kept, the focus gain in `_mix_gain` and the fade write, `set_room_gain` follows it), `tests/support/fakes/recording_voice_output.gd` (`set_device`). Test: `tests/integration/sound/sound_output_modes_test.gd` (6 tests).
- Placed lean (formula 4, `sin(angle) x pan_width`) is built here as far as Mono needs it; Slot and Party leans stay with story 022.
- Seen failing first: script errors `Out of bounds get index '0' (on base: 'Array[SoundAnnouncement]')` and `line 171: the tell is announced expected 1, got 0`.
- Passed at once, so broken on purpose and restored: mute ignoring the flag: `line 159: expected 1.0 within 0.0001, got 0.0`; Mono not zeroing the lean: `line 131: 0 in the next frame expected 0.0 within 0.0001, got 0.8`.
- Owed to App (not edited): nothing new; `focus_lost` and `focus_regained` were wired in story 007.
