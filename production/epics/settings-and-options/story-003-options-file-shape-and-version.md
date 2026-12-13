# Story 003: A file's version is decided first, and a wrong shape makes it damaged

> **Epic**: Settings and the options file
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Before any value is read or migrated, each file's version decides its state: good, newer or damaged (ADR-0015 Decision 4). The options file tolerates a repeated key (a warning); the bindings file, read strictly, does not.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-003`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 2.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0007: Data, configuration and text (`JsonScan`, `check_text`)
**ADR Decision Summary**: `schema_of` gives a finite whole `schema` of 1 or more, else -1 (damaged), for both files; above this build's version is newer; the options top level must be an object with a `knobs` object; a repeated key in the options file reads the last value with a `WARNING` and its line; in `bindings.json` it refuses the file (damaged); a trailing comma is a warning in both (Decisions 3, 4).
**ADR Version**: ADR-0015 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: The parser keeps the last of a repeated key (F11); `JsonScan` finds it.

**Control Manifest Rules (Foundation)**:
- Required: `OptionsReader` parses with `JSON.new().parse`. (ADR-0015 D3)

---

## Acceptance Criteria

*From ADR-0015 Validation 2:*

- [x] **GIVEN** options and bindings texts, **WHEN** they are parsed and read, **THEN** `schema_of` gives -1 for `"1"`, `1.5`, `0`, `-1`, `1e400` and a missing `schema`, and gives newer for `2` when the chain has one step, for both files; an options file with a repeated key reads the last value with one `WARNING` naming its line; a top-level array and a missing `knobs` make the options file damaged; a repeated key in `bindings.json` makes it damaged; and a trailing comma in either file is one `WARNING`.

---

## Implementation Notes

- `OptionsReader.schema_of(parsed) -> int`; "this build's version" is `SettingsMigrations.options_version()` / `bindings_version()` (steps + 1; story 008), injected so tests pass their own chains.
- The bindings strictness comes from `DataCatalog.check_text` with the bindings spec (story 009); this story checks only that a repeated key there is damage.

---

## Out of Scope

- Stories 006 and 007: what a damaged or newer file leads to.

---

## Files

- `src/settings/options_reader.gd` (`schema_of`, shape)
- `tests/unit/settings/settings_file_shape_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_file_shape_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-002-options-reader-checks-each-value.md`, `production/epics/data-and-text/story-002-json-scan-finds-repeats-and-commas.md`
- Unlocks: `production/epics/settings-and-options/story-004-no-files-gives-every-default.md`

---

## Implementation Notes (as built, 2026-12-13)

- `OptionsReader.parse_text(text, file, repeat_is_damage, report)`, `schema_of`, `state_of(parsed, this_version) -> FileState`. `SettingsMigrations` (constructor, versions, migrate_*) was started here because the test needs a one-step chain; story 004 uses `shipped()`.
- The bindings file's strictness through `DataCatalog.check_text` is story 009's; here `parse_text(..., true)` covers the repeated key. Test written together with the code for this story (not watched failing separately).
