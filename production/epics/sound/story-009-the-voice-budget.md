# Story 009: The voice budget ranks by importance, then quietness, then age, keeps a reserve for Critical, and never refuses Critical

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a `RecordingVoiceOutput`, **WHEN** the scenes of AC-05, AC-06 and AC-06a are run (`max_voices` 4 or 2, `critical_reserve` 1, the stated sounds and gains), **THEN** every outcome is as those criteria state: the quietest Detail fades for an Action, a quieter Detail is Refused, Critical is never Refused and among Critical the oldest fades, a beaten loop sleeps and plays within `recheck_time` + `wake_fade` of a voice coming free, a displaced loop fades then sleeps and a single ends, the interface share is untouched by the others, the comparison is -10 dB against -20 dB without sliders; and live voices never exceed the output's voice count.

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

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`
- Unlocks: `production/epics/sound/story-024-work-per-frame-is-bounded.md`

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (the budget stays in Sound; no `voice_budget.gd`, which the story allowed as an option), `src/audio/sound_handle.gd` (wake fields). Built on story 006's rule 18: the fade spare (`_keep_fade_spare`: while more voices fade than `fade_spare_voices`, the oldest fading is halted at once, after any displacement or stop); sleeping loops tried every `recheck_time` on the interface clock, oldest first, after the step's pending starts, waking when the share has room, a voice is free, the group and Master are above step 0 and the clock runs; a wake starts from `next_float() x length` drawn from the takes stream at gain 0 and rises over `wake_fade`. Test: `tests/unit/sound/sound_budget_test.gd` (7 tests; each frame asserts live voices never exceed the output's count).
- Seen failing first (after a fixture fix: the Critical rows needed `visible_equivalent`, and -40 dB is under the -24 floor): `line 163: within recheck_time + wake_fade expected at most 0.55, got 9.00000000000008` and `line 254: the spare of 1 is full: the oldest fading halts expected 5, got 4`.
- Passed at once (story 006's ranking), so broken on purpose and restored: weakest picks the louder: `line 116: the 0.2 Detail is weakest expected 4, got 1`; sliders put into the comparison: `line 236: -10 dB against -20 dB, not -46 expected 1, got 0`; interface share folded into the counted: `line 220: the counted share is untouched expected 1, got 4`; among Critical the newest is weakest: `line 139: the older of the two expected 4, got 1`; a displaced loop Ends: `line 196: a displaced loop sleeps, not Ended expected 3, got 5`.
- For the lead: (1) The criteria's `max_voices` 4 and 2, `critical_reserve` 1 and `interface_voices` 2 are below the schema's ranges (16 to 64, 2 to 64, 2 to 8), so the test builds `SoundTuning.from_row` past the schema. (2) Every fading voice is counted against the fade spare, including `stop()` fades (Decision 8's table names only rules 16 to 18); "oldest" is the earliest asked. (3) A wake never displaces; it waits for room. (4) Story 024 bounds the recheck's per-frame work; it walks every sleeping loop now (no allocation).
