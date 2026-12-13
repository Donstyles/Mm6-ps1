# Story 014: A Tell or Critical sound lowers what matters less by formula 5, once a frame, above `duck_gain_floor`

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 19 and formula 5: a heard Tell, Critical or Signature lowers less important sounds by its depth (the deepest wins, never summed); Interface sounds are never lowered; a sound heard below `duck_gain_floor` lowers nothing; the sliders do not enter it (ruling R85).

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 19; formula 5; AC-21, AC-21a)
**Requirement**: `TR-sound-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 9: `duck_db` (formula 5) worked out once a frame and moved at a steady rate on the interface clock (`duck_attack`, `duck_release`).
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: loudness is set with `volume_linear`. (ADR-0012 Guidelines)

---

## Acceptance Criteria

*From Sound AC-21 and AC-21a (ADR-0012 Validation 1, formula 5):*

- [x] **GIVEN** the scenes of AC-21 and AC-21a on a `RecordingVoiceOutput`, **THEN** every outcome is as stated: a Tell lowers a Detail loop, an Action sound and a music cue by 4 dB within `duck_attack` and is not lowered itself; with a Critical too they are 10 dB lower, not 14; the lowering is gone within `duck_release`; Interface sounds are never lowered; a Signature music cue is not lowered by a Tell and lowers Detail by 8 dB; an Interface Critical lowers a Detail Effects sound by 10 dB; a placed Tell at 25 m (`ear_gain` 0.032) lowers nothing and at 23 m (0.0625) lowers Detail by 4 dB; and the Effects slider at 1 changes neither answer.

---

## Implementation Notes

- `duck_db` computed once in `step_sound`, before gains are written.

---

## Out of Scope

- Story 009: who gets a voice.

---

## Files

- `src/audio/sound.gd`, `src/audio/sound_formulas.gd`
- `tests/unit/sound/sound_lowering_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_lowering_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/sound/story-009-the-voice-budget.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_step_duck`, `_duck_depth_of`, `_ear_gain`, `_duck_of`; `duck_db` worked out once a frame in `present` before gains are written, moved at the rate that reaches the deepest depth in `duck_attack` going down and lifts in `duck_release`; a pending start of this frame counts as a source). Test: `tests/unit/sound/sound_lowering_test.gd` (7 tests: AC-21, AC-21a).
- Seen failing first: `line 106: Detail loop under a Tell expected -4.0 within 0.05, got 0.0` (also `Critical too: 10 dB, not 14 ... got 0.0`, `23 m, slider 1 expected -4.0 ... got 0.0`).
- Passed at once, so broken on purpose and restored: the floor test removed: `line 195: under the floor expected 0.0 within 0.05, got -4.0`.
- For the lead: the rate uses the deepest configured depth, so a 4 dB Tell lowering is reached in 2 frames at 100 Hz steps (well inside `duck_attack`); a lowering from -10 back to -4 uses the release rate. A Placed source's `ear_gain` is taken from its current position each frame.
