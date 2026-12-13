# Story 004: With no files, Settings loads every option unset at its default, tells nothing and writes nothing

> **Epic**: Settings and the options file
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The first start of a fresh install. This story builds `Settings` itself (constructor and `load_files`), `SettingsDisk` (the read half), `SettingsRead`, and the test doubles `MemorySettingsDisk` and `RecordingDisplayHost`. Boot story 010 builds `Settings` at stage 4 with exactly this constructor.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-004`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 3.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0005: State and dependency injection
**ADR Decision Summary**: `Settings._init(defs, knobs, catalog, disk, display, migrations, bindings_spec, logger)`; `load_files()` once at stage 4 reads both files (main, `.bak`, `.bak.old`) and never writes, renames or removes; a missing main with no copy gives defaults and no notice; nothing here stops Boot (ADR-0015 Decisions 4, 7; Key Interfaces).
**ADR Version**: ADR-0015 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: both Accepted (each names ADR-0003, Proposed, for write or save parts only). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None in this story (all I/O through `SettingsDisk`).

**Control Manifest Rules (Foundation)**:
- Required: two files, `user://settings.json` and `user://bindings.json`. (ADR-0015 D1)
- Forbidden: only `src/settings/` touches files, through `SettingsDisk`. (ADR-0015 G1)
- Forbidden: `ConfigFile`, `ProjectSettings.set_setting`/`save_custom`. (ADR-0015 Alternatives)
- Required: a Node or service takes its dependencies at construction; no autoloads. (ADR-0005 D2)

---

## Acceptance Criteria

*From ADR-0015 Validation 3:*

- [x] **GIVEN** `Settings` built with `MemorySettingsDisk` holding no files, `RecordingDisplayHost`, empty migration chains and a manual clock, **WHEN** `load_files()` runs and 600 frames of `step_settings` follow, **THEN** every option reads its row's default with `option_is_set` false, `SettingsRead` reports both files from defaults with no "told" flag, `saved_binding_rows()` is empty, the disk records no write, rename or remove, and no fault is logged.

---

## Implementation Notes

- `src/settings/settings_disk.gd` (`@abstract`: `exists`, `read_text`; `write_text`, `rename`, `remove` declared but used only once ADR-0003 is accepted), `settings.gd`, `settings_read.gd`, `settings_migrations.gd` (empty chains: version 1 for both).
- `Settings extends OptionsEditor extends OptionsView` (Key Interfaces); `OptionsView` and `OptionsEditor` are written in story 005, so this story may start them.
- `MemorySettingsDisk` (`tests/support/fakes/`) records every call; its fault injection (fail the n-th rename, full disk) is for the write stories, Blocked.
- `load_files` a second time is a fault.

---

## Out of Scope

- Writing (`store_step`, the write method): **Blocked until ADR-0003 is accepted** (ADR-0015 D6, D7); no story written.

---

## Files

- `src/settings/settings.gd`, `settings_disk.gd`, `settings_read.gd`, `settings_migrations.gd`, `display_host.gd`
- `tests/support/fakes/memory_settings_disk.gd`, `tests/support/fakes/recording_display_host.gd`
- `tests/unit/settings/settings_no_files_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_no_files_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-003-options-file-shape-and-version.md`; `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md` (`ClockView`, built)
- Unlocks: `production/epics/settings-and-options/story-005-set-values-read-back-and-reset.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`

---

## Implementation Notes (as built, 2026-12-13)

- Built: `Settings` (constructor of the ADR; `load_files`, `saved_binding_rows`, no-op `step_settings`), `SettingsDisk`, `DisplayHost`, `SettingsRead`, `OptionsView`, `OptionsEditor`, fakes `MemorySettingsDisk`, `RecordingDisplayHost`.
- `load_files` reads only a good main `settings.json` (via `OptionsReader`); an existing but unusable main sets `told_options` and gives defaults. The `.bak`/`.bak.old` chain, migration, and the bindings file are stories 006 to 009; `saved_binding_rows()` is empty until then. Engine options are applied once at load (story 011 tests that further).
- `options_changed` takes `owner_slug`.
