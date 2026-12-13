# Story 005: A sound is asked for by name through `SoundRequests`, and `play` answers at once with the GDD's outcomes in order

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 1: sounds are asked for by name; an unknown name plays nothing and is reported once. Rule 1a: a request may carry `pitch` and `from` where its definition takes them. Sound is one Node holding every rule; it touches no engine audio API and pushes to a `VoiceOutput`. This story makes the base every asker holds (the kit first), its recording fake, and the `ListenerView` base the stage-10 stand-in implements.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 1, 1a, 2; AC-01, AC-18a)
**Requirement**: `TR-sound-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0012 Decision 4 (Sound decides; `RecordingVoiceOutput` in tests); Decision 5 (`play(sound_name, request) -> SoundHandle` answered at once; outcomes in the GDD's order with their log levels; a second loop of one name for one `source_key` returns the first's handle; `SoundRequest` reused with `reset()`); Key Interfaces (`sound_requests.gd`, `sound_request_queue.gd`, `sound_request.gd`, `sound_handle.gd`, `listener_view.gd`, `take_loader.gd` with `ResTakeLoader` and `ToneTakeLoader`). ADR-0005: narrow bases, fakes in `tests/support/fakes/`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Unit tests run Sound with no tree, buses or driver.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: `Sound` decides and touches no engine audio API; `VoiceOutput` is the device. (ADR-0012 D4)
- Required: takes come from `sound.takes`. (ADR-0012 D8)
- Required: every base a module holds has a fake in `tests/support/fakes/`. (ADR-0005 D3)

---

## Acceptance Criteria

*From Sound AC-01 and AC-18a (ADR-0012 Validation 2):*

- [ ] **GIVEN** Sound with a `RecordingVoiceOutput`, `ToneTakeLoader` and `FixedChance`, **WHEN** `test.a` is asked for, **THEN** it is Playing, and `test.missing` asked three times plays nothing with one report; a 1.0 s test sound that takes `pitch` and `from` plays at 0.6 for 1.67 s at `pitch` 0.6, at 0.6 x 2^(s/12) with a fixed spread, at 0.5 or 2.0 with one report for `pitch` 0.4 or 2.5, from 0.4 s with `from` 0.4, and is Refused with a report at `from` 1.0; a sound that does not take them plays at speed 1 from its start with one report for its name, and none the second time.

---

## Implementation Notes

- `RecordingSoundRequests` (for askers' tests) and `RecordingVoiceOutput` (Sound's own tests only) go in `tests/support/fakes/`; `FakeListenerView` too.

---

## Out of Scope

- Story 006: when a start reaches the device. Story 009: the budget.

---

## Files

- `src/audio/sound.gd`, `src/audio/sound_requests.gd`, `src/audio/sound_request_queue.gd`, `src/audio/sound_request.gd`, `src/audio/sound_handle.gd`, `src/audio/listener_view.gd`, `src/audio/take_loader.gd`
- `tests/support/fakes/recording_sound_requests.gd`, `recording_voice_output.gd`, `fake_listener_view.gd`, `tone_take_loader.gd`
- `tests/unit/sound/sound_play_outcomes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_play_outcomes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-001-sound-data-is-checked-at-load.md`, `production/epics/sound/story-003-volume-and-gain-formulas.md`
- Unlocks: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`, `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`
