# Story 009: The voice budget ranks by importance, then quietness, then age, keeps a reserve for Critical, and never refuses Critical

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 5 and rule 18: importance, the voice budget with `critical_reserve`; a displaced loop fades then sleeps, a displaced single ends; the interface share is separate; the comparison uses levels without the sliders.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 5, 18; States; AC-05, AC-06, AC-06a)
**Requirement**: `TR-sound-003`, `TR-sound-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Decision 8: pool shares (counted `max_voices` with `critical_reserve`; fade spare; interface; music); a displaced voice moves to the fade spare, else the oldest fading voice halts; a free voice chosen least recently ended first; rule 18's comparison covers live voices and pending starts; sleeping loops tried every `recheck_time` for a free voice and wake over `wake_fade`.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: a voice's end is read by Sound, never from `finished`. (ADR-0012 D8)

---

## Acceptance Criteria

*From Sound AC-05, AC-06 and AC-06a (ADR-0012 Validation 3):*

- [ ] **GIVEN** a `RecordingVoiceOutput`, **WHEN** the scenes of AC-05, AC-06 and AC-06a are run (`max_voices` 4 or 2, `critical_reserve` 1, the stated sounds and gains), **THEN** every outcome is as those criteria state: the quietest Detail fades for an Action, a quieter Detail is Refused, Critical is never Refused and among Critical the oldest fades, a beaten loop sleeps and plays within `recheck_time` + `wake_fade` of a voice coming free, a displaced loop fades then sleeps and a single ends, the interface share is untouched by the others, the comparison is -10 dB against -20 dB without sliders; and live voices never exceed the output's voice count.

---

## Implementation Notes

- The budget lives in `sound.gd` (or a `voice_budget.gd` it owns); no engine call.

---

## Out of Scope

- Story 024: work per frame with many sleeping loops.

---

## Files

- `src/audio/sound.gd`, `src/audio/voice_budget.gd`
- `tests/unit/sound/sound_budget_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_budget_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`
- Unlocks: `production/epics/sound/story-024-work-per-frame-is-bounded.md`
