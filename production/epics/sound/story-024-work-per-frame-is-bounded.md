# Story 024: Over 600 frames, wall and distance checks stay within their rates, and voices never exceed the pool

> **Epic**: Sound playback and mix
> **Status**: Ready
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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-009-the-voice-budget.md`, `production/epics/sound/story-023-walls-lower-a-placed-sound.md`
- Unlocks: `production/epics/sound/story-029-sound-cost-advisory.md`
