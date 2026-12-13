# Story 010: World sounds are held when their clock stops and go on from the same place, and world requests are refused while it is stopped

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 6: every sound runs on one of three clocks (world, stage, interface); when its clock stops it is held (fade out, keep place) and resumed, never restarted. Rule 7: a request on a stopped clock is refused. A sound fading out finishes on the interface clock.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 6, 7; States; AC-07, AC-10, AC-30)
**Requirement**: `TR-sound-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 6 (held while: world when `world_running()` is false, stage when `level_in_force()` is STOPPED, interface never; hold gain falls over `hold_fade` on the interface clock, then `stream_paused`; resume reverses; a fading voice keeps fading and ends; `stream_paused = held OR standing_still`); Decision 8 (each voice's place reckoned on our clock; a single Ends at its length). ADR-0004: `ClockView`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: The engine's 10.6 ms pause ramp (Q3); `stream_paused` keeps place exactly (Q2).

**Control Manifest Rules (Core, ADR-0012)**:
- Required: standstill is a pause; `pitch_scale` is never 0. (ADR-0012 D7)
- Forbidden: a Tween on audio. (ADR-0012 Alternatives)

---

## Acceptance Criteria

*From Sound AC-07, AC-10 and AC-30 (ADR-0012 Validation 4 and 6):*

- [x] **GIVEN** a `RecordingVoiceOutput` and a `ClockWriter`, **WHEN** a world test sound 1.0 s into a 3.0 s take is Stopped for 5 s and Running again, **THEN** it is Held throughout, its place is 1.0 s (within `hold_fade`) when it goes on and it was not restarted, while an Interface and a Music sound asked for while Stopped play to their end; a world sound asked for while Stopped is Refused "clock stopped" and reported and does not start when Running returns; a hero's voice line on the interface clock plays with no report; a world sound Fading out with `steal_fade` 0.05 Ends within 0.05 s of the world stopping; and a single Ends when its reckoned place reaches its length at pitch 0.5, 1 and 2.

---

## Implementation Notes

- Hold gain and standstill share one writer of `stream_paused`.

---

## Out of Scope

- Story 030: `follows_world_speed`. Story 031: performers.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_holds_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_holds_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`; `production/epics/frame-loop-and-modes/story-016-stopped-and-staged-hold-their-clocks.md`
- Unlocks: `production/epics/sound/story-020-a-hold-fades-without-clicks.md`, `production/epics/sound/story-030-world-speed-and-standstill.md`

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd`, `src/audio/sound_handle.gd` (`_hold_gain`, `_paused`). `_clock_held(clock)`: world while `world_running()` is false, stage while the level in force is Stopped, interface never (definition's clock, else the group's). Rule 7 at the call after the bad-request checks: Refused `clock_stopped`, reported as a `fault` (ADR-0012 Decision 5). Each step a voice not Fading goes HELD or PLAYING by its clock; the hold gain falls or rises over `hold_fade` on the interface clock and multiplies the pushed gain; at 0 the voice is paused and its place stands; on Running it is released and rises. A Fading voice keeps fading on the interface clock and is never held. `_write_paused` is the one writer of the pause (`held OR standing_still`; the standstill term is story 030's), writes on change, and releases a pause when a voice is freed. Test: `tests/unit/sound/sound_holds_test.gd` (4 tests).
- Seen failing first: `line 121: Held throughout the stop`, `line 144: expected &"clock_stopped", got &""`, `line 145: reported expected 1, got 0`.
- Passed at once, so broken on purpose and restored: a Fading voice made holdable: `line 171: never held half faded expected anything but 2`; place reckoned without pitch: `line 189: pitch 0.5 expected 6.0 within 0.01676666666667, got 3.0`.
- For the lead: (1) `VoiceLevel.paused` is not filled: `tools/ci/spine_check.sh`'s "pause or time scale" grep (`\bpaused\s*=`) matches `row.paused = ...`. Suggest renaming the field (for example `is_held`) or exempting it; nothing reads it yet. (2) The place moves on during the hold fade (Decision 6 allows it) and stands once paused. (3) A Held voice stopped or displaced fades from where its gain stood and Ends; it is not resumed first. (4) Performers on the stage clock are story 031's.
