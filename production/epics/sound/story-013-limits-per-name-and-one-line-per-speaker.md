# Story 013: `min_gap` and `max_instances` limit each sound by name, on its own clock, and each speaker has one Voices line

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 16: per name, `min_gap` drops a repeat (unreported) and `max_instances` fades the oldest; defaults apply when a definition names none; the gap is counted on the sound's clock. Rule 17: one Voices line per speaker; a lower line is dropped, a higher one replaces.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 16, 17; AC-19, AC-20)
**Requirement**: `TR-sound-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 5: inside `min_gap` dropped, not reported; rule 17's higher line; Decision 13: `max_instances` and `min_gap` are `optional_from_knob` (`default_min_gap` 0.05 s, `default_max_instances` 4).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: every number from data. (ADR-0012 D13)

---

## Acceptance Criteria

*From Sound AC-19 and AC-20:*

- [ ] **GIVEN** the scenes of AC-19 (a 1 s sound with `min_gap` 0.1 and `max_instances` 2; a world sound across a 5 s stop; a 2 s sound with no limits) and AC-20 (one and two speakers), **WHEN** they run on a `RecordingVoiceOutput`, **THEN** every outcome is as stated: twenty asks in one frame play one with no report; at 0.30 s the first fades and two play; 0.05 s of world time after the first is dropped; the defaults drop the 0.03 s ask and leave four playing at 0.24 s; a Detail line from a speaker with an Action line is dropped, an Action line replaces it, and two speakers each play a line.

---

## Implementation Notes

- Per-name tables keyed by `StringName`; cleared on `area_left` (story 026).

---

## Out of Scope

- Story 009: the global budget.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_limits_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_limits_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None
