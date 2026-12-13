# Story 024: Over 600 frames, wall and distance checks stay within their rates, and voices never exceed the pool

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

TR-sound-023: each playing Placed sound's wall line at most once per `recheck_time`, none for sleeping loops; each sleeping loop's distance at most once per `recheck_time`; the device's voices never pass `max_voices` + `interface_voices` + `music_voices` plus the fading ones held to `fade_spare_voices`.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 18; States; AC-35)
**Requirement**: `TR-sound-023`, `TR-sound-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 8 (shares, fade spare and its overflow halt); Decision 10 (ray budget). Validation 3 and 9.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Guardrail: Sound 0.5 ms a frame, 44 voices. (ADR-0013 D4 row 12)

---

## Acceptance Criteria

*From Sound AC-35:*

- [ ] **GIVEN** `max_voices` Placed sounds Playing, 100 loops Sleeping and `recheck_time` 0.25 s on a `RecordingVoiceOutput` and a counting `FakeWorldQuery`, **WHEN** 600 frames at 60 a second run, **THEN** each Playing Placed sound's wall line is tried at most once in any 0.25 s, no Sleeping loop's is tried, each Sleeping loop's distance is tried at most once in any 0.25 s, and the device never holds more than `max_voices` + `interface_voices` + `music_voices` + `fade_spare_voices` sounds.

---

## Implementation Notes

- Spread rechecks across frames so a burst of starts does not bunch them.

---

## Out of Scope

- Story 029: time taken (advisory).

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_work_bound_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_work_bound_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-009-the-voice-budget.md`, `production/epics/sound/story-023-walls-lower-a-placed-sound.md`
- Unlocks: `production/epics/sound/story-029-sound-cost-advisory.md`


## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`sleeping_checks()` counter read by the test), `tests/unit/sound/sound_work_bound_test.gd` (1 test: 32 Placed loops Playing, 100 Sleeping, 600 frames at 60 a second, plus 40 interface and 12 music asks a second).
- Seen failing first: `SCRIPT ERROR: Invalid call. Nonexistent function 'sleeping_checks' in base 'Node (Sound)'` (the suite exited 3).
- Passed at once after the code of 023, so broken on purpose and restored: the next wall line due now instead of after `recheck_time`: `wall line gap at (3.0, 0.0, 0.0) expected at least 0.2499, got 0.0167`.
- Open: none. Rechecks fall due from the frame they were tried, so a burst of starts spreads over `ceil(32 / wall_rays_max)` frames and stays spread.
- For the lead: the distance bound is read as a count of sleeper tries per 0.25 s window (at most 100), since a sleeper's own try cannot be seen from outside.

### Lead rulings (2026-12-13, after the build)

1. The distance bound is checked as a count of sleeper tries per 0.25 s window (at most 100), read through `Sound.sleeping_checks()`: accepted. The counter is a test port and costs one integer.
