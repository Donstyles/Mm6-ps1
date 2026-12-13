# Story 007: A file from a newer build is not read: a good .bak is used, else defaults and one notice

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A player who runs a newer build and comes back must not have this build guess at a format it does not know. It falls back to the `.bak` (usually the last file this build wrote) and keeps the newer file untouched (ADR-0015 Decision 4's departure from ADR-0003).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-007`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 6, read half.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: Newer main (`schema_of` above this build's version): `.bak` if good, else defaults, told if defaults are used; a newer file is not read and is kept (Decisions 4, 5).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. The write half of Validation 6 (the next write keeps the newer text as `.from-schema-<N>`) rests on Decision 6, **Blocked until ADR-0003 is accepted**; it is not in this story. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Forbidden: only `src/settings/` touches files, through `SettingsDisk`. (ADR-0015 G1)

---

## Acceptance Criteria

*From ADR-0015 Validation 6 (read half):*

- [ ] **GIVEN** a main `settings.json` (and, separately, `bindings.json`) whose `schema` is above this build's version, **WHEN** `load_files` runs with a good `.bak`, **THEN** the `.bak`'s values are used and nothing is told; **WHEN** it runs with no good `.bak`, **THEN** defaults are used and that file's told flag is true; and the newer main's text is unchanged byte for byte, with no write, rename or remove recorded.

---

## Implementation Notes

- The version is decided by `schema_of` before migration (story 003); the newer state is remembered in `SettingsRead` for the later write (Blocked).

---

## Out of Scope

- The `.from-schema-<N>` rename at the next write: Blocked (ADR-0003).

---

## Files

- `src/settings/settings.gd`
- `tests/unit/settings/settings_newer_file_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Completion Notes

**Seen failing first**: `FAIL settings_newer_file_test.gd::test_a_newer_options_file_with_a_good_bak_uses_the_bak_and_tells_nothing` with `line 37: expected 6, got 5`.
**Built**: the same chain as story 006; a newer file reads as not good (one REFUSED report entry, `schema`), its text is untouched. The `.from-schema-<N>` rename is the Blocked write half and is not built.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_newer_file_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: tests/unit/settings/settings_newer_file_test.gd (4 tests)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-006-damaged-file-falls-back.md`
- Unlocks: None
