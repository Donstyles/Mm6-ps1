# Story 011: Music is cut under a Stopped level, but not on the title or in other no-world modes

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-010-holds-and-resumes-on-three-clocks.md`
- Unlocks: None
