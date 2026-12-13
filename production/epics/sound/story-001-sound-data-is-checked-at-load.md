# Story 001: Sound's data files are checked at load, and faulty definitions are not added

> **Epic**: Sound playback and mix
> **Status**: Complete
> **Layer**: Core (`src/audio/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (stage 10 path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Every sound is a definition in data, asked for by name. Rule 2: a definition with no takes, a level out of range, an unknown group, or importance Tell or above with no visible equivalent is not added, and each is reported. Profiles need `far` at least `near` + 1. Knobs are clamped to the GDD's safe ranges.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rules 1, 2, 11; Tuning Knobs; AC-02; AC-15's last clause)
**Requirement**: `TR-sound-001`, `TR-sound-011`, `TR-sound-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0007: Data, configuration and text; ADR-0015: Settings and the options file
**ADR Decision Summary**: ADR-0012 Decision 13: `SoundSchema` reads `sound_knobs.json` (knobs, `CLAMP`), `sound_profiles.json` (row check `far >= near + 1`), `sound_rooms.json`, `sound_options.json` (`extra_rows_file` into `settings_options`, `check_across` each volume row's `hi` equals `volume_steps`), `sound_defs.json` and other owners' `extra_rows_file` into `sound_defs` (`REFUSE_ROW`); the name is a `dotted_key`; load-time `REPORT`s for a Tell under `duck_gain_floor` and a Tell-or-above loop outside Music and Ambience. Decision 8: `critical_reserve` at or above `max_voices` held to `max_voices - 1` and reported.
**ADR Version**: ADR-0012 2026-12-12; ADR-0007 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (data only)
**Engine Notes**: None.

**Control Manifest Rules (Core, ADR-0012)**:
- Required: data lives in `assets/data/sound/`. (ADR-0012 D13)
- Required: unit tests do no file I/O: `MemoryDataSource`. (ADR-0007 D12)

---

## Acceptance Criteria

*From Sound AC-02, AC-15 (profile clause) and ADR-0012 Decisions 8 and 13:*

- [x] **GIVEN** `SoundSchema` and test data on a `MemoryDataSource`, **WHEN** `load_all` runs, **THEN** good rows become sealed `SoundDef`s, profiles and rooms, and the knobs a sealed `SoundTuning`; four faulty definitions (no takes; level +7 dB; group "Noise"; Tell with no visible equivalent) are each refused and reported with their fault; a profile with `near` 5 and `far` 5.5 is refused; `critical_reserve` 32 with `max_voices` 32 becomes 31 with one report; and a volume option row whose `hi` is not `volume_steps` refuses the options file.

---

## Implementation Notes

- `src/audio/sound_schema.gd`, `sound_def.gd`, `sound_tuning.gd`, `sound_profile.gd`, `sound_room.gd`, `sound_kinds.gd` (enums that travel in `sound_requested`).

---

## Out of Scope

- Story 002: the shipped files. Story 005: a request for a refused name.

---

## Files

- `src/audio/sound_schema.gd`, `src/audio/sound_def.gd`, `src/audio/sound_tuning.gd`, `src/audio/sound_profile.gd`, `src/audio/sound_room.gd`, `src/audio/sound_kinds.gd`
- `tests/support/factories/sound_defs.gd`, `tests/unit/sound/sound_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/sound/sound_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 9 tests passing

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-011-every-schema-builds-clean.md`, `production/epics/data-and-text/story-005-dotted-keys-and-references.md`; `production/epics/settings-and-options/story-001-option-rows-are-checked.md`
- Unlocks: `production/epics/sound/story-002-shipped-sound-data-and-stand-in-takes.md`, `production/epics/sound/story-005-asking-for-a-sound-by-name.md`

---

## Completion Notes (2026-12-13)

- Seen failing first: `SCRIPT ERROR: Parse Error: Could not find type "SoundDef" in the current scope.` (no Sound code yet), then, with the schema written, `row 1.profile: expected a key of table sound_profiles, found ; row refused` (6 of 9 failed): an unset nullable `ref` was checked against its table. Fixed in `src/core/data/data_catalog.gd` `_ref_problem` (an unset nullable field is skipped).
- Files: `src/audio/sound_kinds.gd`, `sound_def.gd`, `sound_profile.gd`, `sound_room.gd`, `sound_tuning.gd`, `sound_schema.gd`; `tests/support/factories/sound_defs.gd`; `tests/unit/sound/sound_data_test.gd`. `tests/unit/data/data_tables_test.gd`: inner class `SoundSchema` renamed `TestSoundSchema` (it hid the new global class).
- For the lead to confirm: (1) class names follow this story's files: `SoundTuning` (ADR Key Interfaces: `SoundKnobs`) and `SoundRoom` (ADR: `RoomSound`). (2) A take is a dotted name, `stand_in.ui_confirm` becomes `res://assets/audio/stand_in/ui_confirm.wav`, as the catalog has no path kind; every take is then under `res://assets/audio/` by construction, and is a `.wav`. (3) `critical_reserve` is declared 2 to 64 (CLAMP) and held to `max_voices - 1` by a knobs row check, so AC's 32 becomes 31 with one report; the GDD's 2 to 8 is not enforced as a clamp. (4) The duck depths are three knobs `duck_depth_tell`, `_signature`, `_critical`. (5) `visible_equivalent` is an `ident` (for example `hud`). (6) `takes_seed` is a whole 0 to 2^53 - 1, the seed of the `sound.takes` presentation stream. (7) Rooms' `decay_s` and `damping` are nullable, required when `wet_db` is set (Open air states none).

**Lead rulings, 2026-12-13:**
- The `data_catalog.gd` guard (an unset nullable ref names nothing) is accepted; it was seen
  failing through this story's tests.
- Class names follow this story (`SoundTuning`, `SoundRoom`); ADR-0012's Key Interfaces say
  `SoundKnobs` and `RoomSound`. Read those as the same classes.
- A take is a dotted name mapped to `res://assets/audio/<group>/<name>.wav`. When music needs
  another format, the format comes from the sound's kind, not from a stored path.
- `critical_reserve` 2 to 64, held below `max_voices`, is accepted.
