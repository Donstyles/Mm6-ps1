# Story 013: `min_gap` and `max_instances` limit each sound by name, on its own clock, and each speaker has one Voices line

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (after volume zero, in Decision 5's order: `_inside_gap` drops a repeat inside `min_gap` on the definition's own clock (`_clock_time`: world, stage or interface time), REFUSED `min_gap`, nothing logged; `_line_of` finds the speaker's live or pending Voices line by `source_key`: a lower line is REFUSED `line_taken` (not logged), the same or higher stops the old one over `steal_fade`; `_limit_instances` stops the oldest of the name while `max_instances` are live (not fading) or pending; `_last_start` per name, recorded only when the start joins the pending list). Schema defaults (`default_min_gap`, `default_max_instances`) were already filled at load (`optional_from_knob`). Test: `tests/unit/sound/sound_limits_test.gd` (6 tests).
- Seen failing first: `line 100: one plays expected 1, got 20`, `line 101: a repeat inside min_gap is dropped expected &"min_gap", got &""`, `line 128: 0.05 s of world time after the first is dropped expected &"min_gap", got &""`, `line 154: a Detail line under an Action line expected 0, got 1`.
- Passed at once, so broken on purpose and restored: rule 17 ignoring the speaker: `line 171: expected 1, got 0` (two speakers).
- Earlier fixtures adjusted for the new limits: `sound_play_outcomes_test.gd` rows `test.bend`, `test.plain`, `test.a`, `test.hum` gain `min_gap` 0; `sound_same_frame_test.gd` asks its ten beds as five `test.bed` and five `test.bed_b` (`max_instances` tops out at 8). Their assertions are unchanged.
- For the lead: (1) `max_instances` replacement runs before rule 18, so the faded oldest frees its place in the share. (2) A line or instance that is a pending start is ended at once with no call, as `stop` does. (3) `_last_start` is cleared on `area_left` by story 026, not yet.

### Lead rulings (2026-12-13)

- `line_taken` and `min_gap` refusals stay unlogged: both are normal play.
- The `max_instances` replacement before rule 18's budget check stands.
- Spreads drawn before later refusals stand: results stay the same for a given seed.
- A held voice showing its last gain in `levels()` stays as story 010 built it.
- Owed to sound story 007 (Boot stage 10 Sound and its wiring): connect `ModeRequests.top_changed` to Sound with a `wiring_catalogue.gd` row, and pass the seeded `sound.takes` presentation stream.
