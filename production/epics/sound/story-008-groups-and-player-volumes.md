# Story 008: Each of the five groups is a gain on every voice, and a group or Master at step 0 refuses singles and sleeps loops

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rules 3 and 4: five groups (Music, Ambience, Effects, Voices, Interface) and Master, each a player volume on formula 1, applied per voice. At step 0 a single is refused and a loop sleeps, using no voice.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 3, 4; AC-03)
**Requirement**: `TR-sound-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0015: Settings and the options file
**ADR Decision Summary**: ADR-0012 Decision 3 (groups are not buses; gains per voice); Decision 5 (a group or Master at step 0: single refused, loop sleeps); Key Interfaces `SoundOptions` (seven options) and `Sound.set_options` (only stores, for the next step). ADR-0015 Decision 8: options reach Sound only through `OptionsHandout`.
**ADR Version**: ADR-0012 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012; Foundation, ADR-0015)**:
- Required: groups are not buses. (ADR-0012 D3)
- Forbidden: an owner holding Settings or `OptionsView`. (ADR-0015 D8)

---

## Acceptance Criteria

*From Sound AC-03:*

- [x] **GIVEN** Voices at step 0 and Effects at step 10, **WHEN** a Voices and an Effects test sound are asked for, **THEN** the first is Refused and the second Playing; **GIVEN** Effects at 5 and Master at 10, **THEN** an Ambience test sound's gain is multiplied by 0.1; **GIVEN** Master at 0 and a test loop Playing, **THEN** the loop is Sleeping and uses no voice, and an Effects single asked for is Refused.

---

## Implementation Notes

- `src/audio/sound_options.gd`; `set_options` stores, the next `step_sound` applies.

---

## Out of Scope

- Story 016: output mode and mute in background.

---

## Files

- `src/audio/sound_options.gd`, `src/audio/sound.gd`
- `tests/unit/sound/sound_groups_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_groups_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing under `bash tests/run.sh`

---

## Dependencies

- Depends on: `production/epics/sound/story-006-a-sound-starts-in-the-frame-it-is-asked.md`; `production/epics/settings-and-options/story-012-options-handout-hands-each-owner.md`
- Unlocks: None

## Completion Notes (2026-12-13)

- Files: `src/audio/sound_options.gd` (new: the seven options, `OutputMode`, `from_options(view)` reading `sound.*` only, keeping no reference); `src/audio/sound.gd` (`set_options` only stores; the next `present` applies it to `_group_gain`, a PackedFloat32Array per `SoundKinds.Group` of formula 1's group slider x Master, Effects governing Ambience; each live voice's gain is loudness x that, pushed on change; a request in a group at step 0 or with Master at 0: single Refused `volume_zero`, loop Sleeping; a live loop at step 0 is halted and Sleeping with no voice; a single playing on goes on at gain 0). Test: `tests/unit/sound/sound_groups_test.gd` (5 tests).
- Seen failing first: `SCRIPT ERROR: Parse Error: Identifier "SoundOptions" not declared in the current scope.`
- For the lead: (1) before the first `set_options` every slider gain is 1 (as story 005 left it). (2) A loop at step 0 sleeps with a halt and no fade, its gain being 0 already. A sleeping loop wakes through story 009's recheck when its group and Master are above 0.
- **Boot/wiring owed (story 007 or the options-handout story, not built here):** App's `OptionsHandout` calls `sound.set_options(SoundOptions.from_options(view))` once at the end of Boot stage 10 and on each `sound` change (ADR-0015 Decision 8). Nothing calls it yet.

**Lead rulings, 2026-12-13 (stories 008-010):** the builder's choices are accepted. Choice 5:
`VoiceLevel.paused` is renamed `is_held` by the next sound story that fills it, so the spine
check's pause grep stays clean without an exemption. Owed by Boot story 014 or sound story 007:
App's OptionsHandout calls `sound.set_options(SoundOptions.from_options(view))` at the end of
stage 10 and on each `sound` change.
