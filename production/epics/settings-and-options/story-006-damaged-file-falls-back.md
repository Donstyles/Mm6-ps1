# Story 006: A damaged or unreadable main file falls back to a good .bak silently, else to defaults and one notice

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A cut, empty or garbled options file must never stop the game. A good older copy costs at most the last change and is only logged; with none, defaults are used and the player is told once (Input AC-36 as ruled by ruling 32).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`; `design/gdd/input-and-bindings.md` AC-36
**Requirement**: `TR-settings-006`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 5.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: A read tries main, then `.bak`, then `.bak.old`, never `.tmp`, `.damaged` or `.from-schema-<N>`, and never writes; damaged or unreadable main: `.bak` if good, else defaults, told if defaults are used; missing main: told only if a `.bak` existed and was not good; trailing NUL bytes after whole JSON read as good (Decision 4).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Trailing NULs after whole JSON read as good (F5, measured).

**Control Manifest Rules (Foundation)**:
- Forbidden: only `src/settings/` touches files, through `SettingsDisk`. (ADR-0015 G1)

---

## Acceptance Criteria

*From ADR-0015 Validation 5:*

- [ ] **GIVEN** a damaged main `settings.json` (cut short, empty, a top-level array, control bytes) or one `MemorySettingsDisk` reports unreadable, **WHEN** `load_files` runs with a good `.bak`, **THEN** the `.bak`'s values are used, the "told" flag is false and one log line names `user://settings.json`; **WHEN** it runs with no `.bak` (or a damaged one), **THEN** every option is at its default and the "told" flag for options is true; the same holds for `bindings.json`; and in every case the disk records no write, rename or remove.

---

## Implementation Notes

- `SettingsRead` carries per-file source (`main`, `bak`, `bak_old`, `defaults`) and the told flags (Key Interfaces); App's notice reads them (story 016).
- Log lines name files only as `user://<name>` (G1).

---

## Out of Scope

- Story 016: the Notice the told flag raises.

---

## Files

- `src/settings/settings.gd` (fallback chain), `settings_read.gd`
- `tests/unit/settings/settings_damaged_file_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Completion Notes

**Seen failing first**: `FAIL settings_damaged_file_test.gd::test_a_damaged_main_with_a_good_bak_uses_the_bak_silently` with `line 54: {"schema": 1, "knobs": {"t.vol expected 8, got 5`; also `test_an_unreadable_main_with_a_good_bak_uses_the_bak` `line 66: expected 9, got 5`.
**Built**: `Settings._resolve` tries main, `.bak`, `.bak.old` (never `.tmp`, `.damaged`), through a loader per file (`_try_options`, `_try_bindings`); `SettingsRead` source and told flags filled; one `warn` line naming `user://<file>` on a fallback; told only when defaults stand and some file existed that was not good. No write, rename or remove.
**Open**: trailing NUL bytes after whole JSON are not tested here: a GDScript `String` cannot carry a NUL, so the case belongs to the real-disk test (story 013/`UserSettingsDisk`); a lead may check it.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_damaged_file_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: tests/unit/settings/settings_damaged_file_test.gd (10 tests)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-005-set-values-read-back-and-reset.md`
- Unlocks: `production/epics/settings-and-options/story-007-newer-file-is-not-read.md`, `production/epics/settings-and-options/story-016-unreadable-files-notice.md`
