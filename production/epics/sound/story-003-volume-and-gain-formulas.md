# Story 003: Formula 1 turns a volume step into a gain, and formula 6 gives one sound's gain

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Formula 1: a player volume step (0 to 10) to `slider_gain` over `slider_range_db`. Formula 6: one sound's gain from its level, take, lowering, walls, music cut, distance and the two sliders. Both are pure and every later rule uses them.

**GDD**: `design/gdd/sound-playback-and-mix.md` (formulas 1 and 6; AC-31, AC-32)
**Requirement**: `TR-sound-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound
**ADR Decision Summary**: Key Interfaces: `src/audio/sound_formulas.gd`, pure, static, formulas 1 to 6. Decision 3: groups are not buses; the two `slider_gain` terms are worked into each voice's gain.
**ADR Version**: ADR-0012 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic); pure GDScript here
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: groups are not buses. (ADR-0012 D3)

---

## Acceptance Criteria

*From Sound AC-31 and AC-32 (ADR-0012 Validation 1):*

- [x] **GIVEN** `slider_range_db` 40, **THEN** `slider_gain` at steps 0, 1, 5, 8, 10 is 0, 0.0158, 0.1, 0.398 and 1 (to 0.001), step 12 is treated as 10 and step -1 as 0; **AND GIVEN** a Placed sound at -3 dB with its take fixed at +0.5 dB, 9 m away on the Medium profile, nothing lowering it, Effects and Master at 10, **THEN** its gain is 0.42, at Master step 8 it is 0.17, and with level +6 dB, a +3 dB take and no cuts it is 2.82.

---

## Implementation Notes

- Formula 3's `distance_gain` is needed for the 9 m case; formulas 2 and 4 come with story 022 but live in the same file.

---

## Out of Scope

- Story 022: formulas 2 to 4 in play. Story 014: formula 5.

---

## Files

- `src/audio/sound_formulas.gd`
- `tests/unit/sound/sound_formulas_gain_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_formulas_gain_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 6 tests passing

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/sound/story-005-asking-for-a-sound-by-name.md`

## Completion Notes (2026-12-13)

- `src/audio/sound_formulas.gd`: `slider_gain` (formula 1, step held to 0 to `volume_steps`), `distance_gain` (formula 3), `voice_gain` (formula 6, eight terms as the GDD lists them). Formulas 2, 4, 5 and the angle are left for stories 022 and 014.
- `tests/unit/sound/sound_formulas_gain_test.gd`: 6 tests, values from `SoundDefs.knobs()` and its Medium profile; the criteria's own numbers (0.42, 0.17, 2.82) to 0.005 as the GDD rounds them, the slider steps to 0.001.
- Seen failing first: `SCRIPT ERROR: Parse Error: Identifier "SoundFormulas" not declared in the current scope.` Then 6 of 6 passing.
