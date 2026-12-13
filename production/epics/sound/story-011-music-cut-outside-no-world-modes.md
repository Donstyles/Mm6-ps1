# Story 011: Music is cut under a Stopped level, but not on the title or in other no-world modes

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 9: while the level in force is Stopped, music is lowered by `held_music_cut`, except in the "no world" modes (a data list: Boot, Loading, Title), where nothing is held.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 9; AC-12)
**Requirement**: `TR-sound-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0012 Decision 9: `Sound._on_top_changed(top)` records `top.base_mode_id`; the cut applies while `level_in_force()` is STOPPED and the base mode is not in `no_world_modes`; an empty base mode counts as no-world; `held_music_db` moves at `duck_attack` and `duck_release`. ADR-0004: `TopState.base_mode_id`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: Sound keeps no copy of the mode stack and is not handed `ModeRequests`. (ADR-0012 D9)

---

## Acceptance Criteria

*From Sound AC-12 (ADR-0012 Validation 7):*

- [ ] **GIVEN** `held_music_cut` -6 dB and music Playing in Exploring, **WHEN** Pause is entered (recorded `TopState`s), **THEN** the Music group is 6 dB lower within `duck_attack` and back within `duck_release` after Pause is left; **GIVEN** Title with the level Stopped, **THEN** the cut is 0; and an empty `base_mode_id` is treated as a no-world mode.

---

## Implementation Notes

- Driven by recorded `TopState`s and a `ClockWriter`; no Game flow needed.

---

## Out of Scope

- Title music itself: system 37.

---

## Files

- `src/audio/sound.gd`
- `tests/unit/sound/sound_music_cut_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_music_cut_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound.gd` (`_on_top_changed(top)` records `top.base_mode_id` only; `_step_music_cut(step)` at the head of `present` moves `_held_music_db` toward `held_music_cut` at `|cut| / duck_attack` dB per second while `level_in_force()` is STOPPED and the base mode is neither `&""` nor in `no_world_modes`, else back to 0 at `|cut| / duck_release`; `_mix_gain(group)` multiplies Music by the cut, used by the per-frame gain and at start); `src/audio/voice_level.gd` (`paused` renamed `is_held` and now filled: true while the voice's sound is HELD, per the 008-010 lead ruling). Test: `tests/unit/sound/sound_music_cut_test.gd` (4 tests).
- Seen failing first: `SCRIPT ERROR: Invalid call. Nonexistent function '_on_top_changed' in base 'Node (Sound)'.`
- For the lead: (1) a voice paused by a hold keeps its last pushed gain in `levels()` (story 010's behaviour, unchanged); the test reads an Interface sound to show only Music is cut. (2) Before the first `top_changed` the base mode is `&""`, so nothing is cut (Decision 9).
- **Wiring owed (App, not built here):** App connects `ModeRequests.top_changed` to `sound._on_top_changed` when it wires Sound (Decision 15; `src/app/wiring_catalogue.gd` lists `top_changed` listeners and should gain a `Sound` row).
