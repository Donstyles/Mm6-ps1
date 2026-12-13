# Story 008: Every older file version migrates step by step and reads clean; a failing step gives defaults and one fault

> **Epic**: Settings and the options file
> **Status**: Ready
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

An option renamed or an action split must not cost the player their settings: each file has a chain of steps, and an older bindings table is migrated, never discarded (ADR-0009 Decision 11's requirement). At version 1 both chains are empty; this story builds the mechanism and its fixture test so the first real step is one file and one fixture.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-008`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 7.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0009: Input (Decision 11: migrated, never discarded)
**ADR Decision Summary**: Steps in `src/settings/migrations/` (`options_steps.gd`, `bindings_steps.gd`), each a `static func` from version n to n + 1 carrying frozen names; this build's version is the number of steps plus 1; a step returning null makes the file damaged, logged as a fault; each step comes with a fixture of the old version in `tests/fixtures/settings/` (Decision 5, Guideline 8).
**ADR Version**: ADR-0015 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: migrations live in `src/settings/migrations/`, each with a fixture in `tests/fixtures/settings/`. (ADR-0015 D5, G8)

---

## Acceptance Criteria

*From ADR-0015 Validation 7:*

- [ ] **GIVEN** every fixture file in `tests/fixtures/settings/` (found by scanning; at version 1, a version-1 options file and bindings file) and a test chain with one step, **WHEN** each is migrated and read, **THEN** every fixture reads with no `REFUSED` entry, a bindings fixture keeps every row whose action exists, the test chain's step turns a version-1 file into version 2 and reads it, and a test step that returns null gives that file's defaults and exactly one fault.

---

## Implementation Notes

- `SettingsMigrations` (`options_steps`, `bindings_steps`, `options_version()`, `bindings_version()`, `migrate(...)`, `static shipped()`), per Key Interfaces; tests pass their own chains.
- A step never reads live rows; it carries frozen copies of the names it needs (ADR-0003 Decision 10's rule).

---

## Out of Scope

- Any real step: none is needed at version 1.

---

## Files

- `src/settings/settings_migrations.gd`, `src/settings/migrations/options_steps.gd`, `src/settings/migrations/bindings_steps.gd`
- `tests/fixtures/settings/options_v1.json`, `tests/fixtures/settings/bindings_v1.json`
- `tests/unit/settings/settings_migrations_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_migrations_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-004-no-files-gives-every-default.md`, `production/epics/settings-and-options/story-009-bindings-file-rows-are-checked.md`
- Unlocks: None
