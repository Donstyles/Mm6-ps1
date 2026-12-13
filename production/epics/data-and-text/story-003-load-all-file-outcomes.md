# Story 003: load_all gives one STOP or WARNING per file-level problem, in the report's form

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

This story stands up the loader's skeleton: `DataSource` and its two forms (`ResDataSource` over `res://`, `MemoryDataSource` for tests), `Schema` with `knobs_file` and `table_file`, `FileSpec`, `ValidationReport` with `ReportEntry`, and `DataCatalog.load_all` doing Decision 6 step 1 (list, read, parse, scan, report unclaimed and missing files). A refused required file is the one data fault that stops the game before play, so the report must say exactly why.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-003`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 8.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Data is JSON under `res://assets/data/<slug>/<slug>_<name>.json` in two shapes, knobs or table, each with a whole `schema` (Decision 1); a schema in code names its files and which are required (Decision 2); a required file missing, unreadable, not JSON, of an unread version or refused whole stops Boot; an unclaimed file, an unknown key and a trailing comma are warnings (Decisions 2, 3, 6).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `FileAccess.get_file_as_string` (strips a byte order mark) and `DirAccess` only inside `ResDataSource`; `JSON.new().parse` with `get_error_line() + 1` and `get_error_message()`.

**Control Manifest Rules (Foundation)**:
- Required: every tuning value at `res://assets/data/<slug>/<slug>_<name>.json` with a whole `schema`. (ADR-0007 D1)
- Required: one `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D2)
- Required: read through `DataSource`, parse with `JSON.new().parse`, line `get_error_line() + 1`, scan with `JsonScan`. (ADR-0007 D3)
- Forbidden: `JSON.parse_string`, `load()` of a `.json` under `src/`. (ADR-0007 D3)
- Test rule: unit tests use `MemoryDataSource`; only `tests/integration/data/` reads `res://assets/`. (ADR-0007 D12)

---

## Acceptance Criteria

*From ADR-0007 Validation 8:*

- [x] **GIVEN** a `MemoryDataSource` and test schemas, **WHEN** `load_all` runs, **THEN** a missing required file, an unread `schema` version, a repeated key and unparseable text each give exactly one `STOP` entry (the last two naming the line), a missing optional file, a file no schema claims, an unknown key (naming the nearest known key) and a trailing comma each give exactly one `WARNING`, `stops_boot()` is true exactly when a `STOP` is present, and every line of `as_lines()` reads `<file>: <key path>: expected <x>, found <y>; <consequence>`.

---

## Implementation Notes

*From ADR-0007 Decisions 1 to 3, 6 and Key Interfaces:*

- Classes and files as Key Interfaces: `DataSource` (`@abstract`: `list_json`, `has_file`, `read_text`), `ResDataSource`, `Schema` (`enum Bad`, `WHOLE_LIMIT`, `_init(slug)`, `knobs_file`, `table_file`), `FileSpec`, `RowSpec` (empty for now beyond what this needs), `ValidationReport` (`enum Outcome { STOP, REFUSED, CLAMPED, REPORTED, WARNING }`, `add_entry`, `stops_boot`, `count_of`, `entries`, `as_lines`), `ReportEntry` (a sealed record), `DataCatalog._init(source, logger, ship_build)` and `load_all(root, schemas)` (once; a second call is a fault).
- A file id is the name without `.json` and must begin with its schema's slug and `_`; a file claimed by two schemas stops Boot.
- Every entry is also logged as found (`Log.warn`, tag `data`); the report is what App reads.
- `MemoryDataSource` goes in `tests/support/fakes/`, holding `path -> text`; `DataFixtures` (`tests/support/factories/data_fixtures.gd`) starts here with `minimal_files(slug)`.
- No migration for shipped data (Decision 2): an unread version is a STOP, never converted.

---

## Out of Scope

- Story 004 to 010: field kinds, records, tables, bad-value outcomes.
- Boot story 015: App's reaction to `stops_boot()` (the failure screen).

---

## Files

- `src/core/data/data_source.gd`, `res_data_source.gd`, `schema.gd`, `file_spec.gd`, `row_spec.gd`, `validation_report.gd`, `report_entry.gd`, `data_catalog.gd`
- `tests/support/fakes/memory_data_source.gd`
- `tests/support/factories/data_fixtures.gd`
- `tests/unit/data/data_file_outcomes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_file_outcomes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-001-engine-json-facts-hold.md`, `production/epics/data-and-text/story-002-json-scan-finds-repeats-and-commas.md`; `production/epics/boot-and-composition-root/story-001-log-records-levels-and-counts-faults.md` (Log, built)
- Unlocks: `production/epics/data-and-text/story-004-field-kinds-take-good-and-refuse-bad.md`

---

## Implementation Notes (as built, 2026-12-13)

- Beyond the story's file list: `check_sink.gd`, `data_view.gd`, `tests/support/factories/data_harness.gd` (runs `load_all` over a `MemoryDataSource`), and `FieldSpec` and `RowSpec` in full, since the catalog is one piece. Stories 004 to 010 add tests, not new files, to it.
- Entry shape: key path is `line N` for parse and repeat problems, `(file)` for missing or unclaimed files; an optional file that is malformed gives `REFUSED` (not `STOP`) and is read as absent (Decision 5 case a). A file claimed twice, or an extra file naming no table, is a `STOP`.
- `ReportEntry` has `as_line()`; `as_lines()` uses it. Every entry is also logged with `Log.warn`, tag `data`.
- `check_text` is only the file-level half (parse, repeat, version, shape): field conversion for the player's files is left to the Settings epic that first needs it.
- `DataFixtures.minimal_files(slug)` is a table of constants; `core` is its first entry.
