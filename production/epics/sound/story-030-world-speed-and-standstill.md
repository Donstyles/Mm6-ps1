# Story 030: Only definitions with `follows_world_speed` change speed with the world, and at speed 0 they stand still without being held

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 8: Sound ignores world speed except for definitions with `follows_world_speed`, whose pitch follows it and which stand still at 0; importance alone does not make a sound follow; `min_gap` of a world sound counts on the world clock.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 6, 8; AC-11)
**Requirement**: `TR-sound-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 7: `pitch_scale = request pitch x take spread x world_speed()` while speed > 0; at 0, `stream_paused` true with no designed fade and the reckoned place stands still; interface and stage voices ignore the field. ADR-0004: `world_speed()` from Game flow's slow requests.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: The engine refuses `pitch_scale` 0 (Q5), hence the pause.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: standstill is a pause; `pitch_scale` is never 0. (ADR-0012 D7)

---

## Acceptance Criteria

*From Sound AC-11 (ADR-0012 Validation 5):*

- [x] **GIVEN** the scenes of AC-11 on a `RecordingVoiceOutput` and a `ClockWriter`, **THEN** every outcome is as stated: an Action world sound without the field keeps its pitch and moves on 0.8 s through speeds 0.2 and 0; a world sound's `min_gap` of 0.5 s counts world time (not started at 0.6 s real, plays at 2.5 s real); a Tell without the field is unchanged at 0.5; a creature's wind-up and a hero's wind-up with the field move 0.1 s per 0.2 s at speed 0.5 and stand still at 0 without being Held; an Interface Tell plays on at its own speed; and a loop's place wraps at its loop points.

---

## Implementation Notes

- One writer of `stream_paused` (held OR standing still), shared with story 010.

---

## Out of Scope

- Story 034: whether slowed tells land right, by ear.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_world_speed_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_world_speed_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`; `production/epics/frame-loop-and-modes/story-017-slow-requests.md`
- Unlocks: `production/epics/sound/story-034-slowed-tells-land-on-the-release.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 1/1 passing (`tests/unit/sound/sound_world_speed_test.gd`, 6 tests).
**Built**: `Sound._speed_of(handle)` is `world_speed()` for a world-clock voice whose definition states `follows_world_speed`, else 1 (interface and stage voices ignore the field). The place moves by `step x pitch x speed`; `_push_pitch` sends `pitch x speed` on change while speed > 0 (never 0); at 0 the one pause writer takes `held OR standing_still`, so the voice pauses with no designed fade, stays PLAYING (not Held) and is released when speed returns. Starts and wakes take the same pitch and standstill. `SoundHandle._pitch_out` holds the pushed pitch, and `levels()` reports it as `pitch`.
**Seen failing (test first)**: `line 188: 0.2 s moved on in 0.4 s at speed 0.5 expected 0.2 within 0.0001, got 0.4`, `line 189: its speed was 0.5 expected 0.5 within 0.0001, got 1.0`, `line 214: paused once, with no designed fade expected Array[float]([1.0]), got Array[float]([])`, `line 238: 1.2 s on wraps to 0.2 s expected 0.2 within 0.0001, got 0.4`. The no-field Action and Tell tests and the world-time `min_gap` test passed against the old code (they assert what already held); broken on purpose and seen failing: `_speed_of` ignoring the field gave `line 137: its pitch is unchanged expected 1.0, got 0.2` and `line 162: importance alone does not make a sound follow expected 1.0, got 0.5`; rule 16's gap on the interface clock gave `line 149: 0.6 s real is 0.12 s of world time: not started expected &"min_gap", got &""`. Restored.
