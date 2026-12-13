# Story 004: The voice bus pool is built in code under a prefix, with the limiter on Sound's own out bus, and removes exactly its own buses

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

ADR-0012 Decision 2: `VoiceBusPool` makes `<p>out` (StereoEnhance off in Stereo, then a HardLimiter at `output_ceiling`), `<p>room` (Reverb), `<p>dry`, and one voice bus per voice with a Panner, N = `max_voices` + `fade_spare_voices` + `interface_voices` + `music_voices` (44). `EngineVoiceOutput` holds one `AudioStreamPlayer` per voice bus. This is the device Boot story 014 builds at stage 10.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 18, 23, 24)
**Requirement**: `TR-sound-015`, `TR-sound-019`, `TR-sound-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 2 (the layout, the prefix, `_init` faults if a bus already carries it, `teardown()` removes exactly its names, look-up by name, a missing name one fault); Decision 4 (`EngineVoiceOutput.attach(parent)`, writes only on change, `has_device()` reads the driver name); Decision 12 (the limiter and StereoEnhance on `<p>out`, Master has none); Decision 16 (integration on Dummy, state read back, prefix buses removed in `after_each`).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: 4.7 removes `AudioEffectSpectrumAnalyzer` (`breaking-changes.md`); `AudioEffectHardLimiter`; the engine renames a duplicate bus silently (TD probe), hence the fault.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: voice buses are built in code at Boot, prefix `snd_`, limiter on `<p>out`; tests remove prefix buses in `after_each`. (ADR-0012 D1, D2, D16)
- Forbidden: only `EngineVoiceOutput` and `VoiceBusPool` name `AudioServer`, `AudioStreamPlayer` or an `AudioEffect`; never `set_bus_layout`; never hold a bus index; never `AudioEffectLimiter`. (ADR-0012 G1, D2)

---

## Acceptance Criteria

*From ADR-0012 Validation 11 and 13 (pool and engine state):*

- [x] **GIVEN** the Dummy driver and a test prefix, **WHEN** `VoiceBusPool` and `EngineVoiceOutput` are built under `scene_root` with the shipped knobs, **THEN** the buses are named prefix + `out`, `room`, `dry`, `v00` to `v43` with the sends and effects of Decision 2, the limiter's ceiling is `output_ceiling`, every player's `bus` reads back as set, `_init` faults when a bus with the prefix already exists, there is no `default_bus_layout.tres`, and after `teardown()` `bus_count` equals its value before.

---

## Implementation Notes

- `src/audio/voice_bus_pool.gd` (`RefCounted`), `voice_output.gd` (`@abstract`), `engine_voice_output.gd`, `voice_level.gd`.

---

## Out of Scope

- Story 007: Sound pushing to it each frame. Story 019: the limiter heard.

---

## Files

- `src/audio/voice_bus_pool.gd`, `src/audio/voice_output.gd`, `src/audio/engine_voice_output.gd`, `src/audio/voice_level.gd`
- `tests/integration/sound/sound_bus_pool_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_bus_pool_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] Created, 7 tests passing

---

## Dependencies

- Depends on: `production/epics/sound/story-001-sound-data-is-checked-at-load.md`
- Unlocks: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`

## Completion Notes (2026-12-13)

- `src/audio/voice_bus_pool.gd` (Decision 2's layout; faults and makes nothing on a prefix already in use; `teardown()` removes exactly its names, safe twice), `voice_output.gd` (`@abstract`, Key Interfaces' calls), `engine_voice_output.gd` (one player per voice bus, `max_polyphony` 1, bus read back, writes only on change, every bus looked up by name with one fault for a missing one), `voice_level.gd`.
- `tests/integration/sound/sound_bus_pool_test.gd`: 7 tests on the Dummy driver; `after_each` removes every `snd_test_` bus.
- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "VoiceBusPool" in the current scope.` Broken on purpose after it passed (limiter `ceiling_db` set to 0): `line 86: expected -1.0 within 0.0001, got 0.0`; restored.
- Found on the way: `stream_paused` does not stick on a player that is not playing, so the push test starts a silent in-memory take first. A started playback freed at teardown is dropped by the audio thread on its next mix (about 23 ms on Dummy); left to exit it shows as two leaked objects (`AudioStreamWAV`, `AudioStreamPlaybackWAV`), so that test waits 100 ms of real time after teardown. Story 007 (Sound torn down at the clean end) should allow the same.
- For the lead: `VoiceLevel.state` (`SoundHandle.State`) is left for story 005, which makes `SoundHandle`. `volume_linear`, `AudioEffectHardLimiter` and `AudioEffectStereoEnhance.pan_pullout` are not in `docs/engine-reference/godot/modules/audio.md`; they compile and read back on 4.7.2 here. The Room reverb starts at dry 1, wet 0 (Open air) until `set_room`.
