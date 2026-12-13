# Story 016: Every shipped data and text file loads clean, every data-named key has English words and every English entry a note

> **Epic**: Data catalogue and text
> **Status**: Complete
> **Layer**: Foundation (Platform `core/data`, `core/text`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Unit tests use `MemoryDataSource`; one integration test reads the real `res://assets/` and proves what ships is clean (ADR-0007 Decision 12). It grows with every module that adds a file, without edits, because it loads with every schema found in `src/`.

**GDD**: `docs/architecture/architecture.md` (§ 8.3)
**Requirement**: `TR-data-013`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 14 (all but `schema.md`).*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: One integration test loads every shipped file; keys named by data (`text_key` fields, `text_keys_from_id`) are collected by the catalog and `Text.check_keys` warns on each with no English words; every English entry has a `note` (Decisions 9, 12).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reads `res://` through `ResDataSource`; the only test folder allowed to (`tests/integration/data/`).

**Control Manifest Rules (Foundation)**:
- Test rule: only `tests/integration/data/` reads `res://assets/`. (ADR-0007 D12)
- Required: every English entry has a note. (ADR-0007 D9)

---

## Acceptance Criteria

*From ADR-0007 Validation 14:*

- [x] **GIVEN** `ResDataSource` over `res://assets/data/` and every `Schema` subclass under `src/` (found by scanning), **WHEN** `load_all` runs and `Text` loads English from `res://assets/text/en/`, **THEN** the report holds no `STOP`, `REFUSED` or `CLAMPED` entry, `Text.check_keys(catalog.named_text_keys(), report)` adds no entry, every English entry in every group file has a non-empty `note`, and the test fails naming the file and key for each breach.

---

## Implementation Notes

- File: `tests/integration/data/shipped_data_test.gd` (the name ADR-0007 gives).
- At Milestone 1 the shipped files are `core_knobs.json`, `sys.json` and each Milestone 1 module's files (settings, input, flow, ui, sound) as their stories land; the test is written once and covers them as they come.

---

## Out of Scope

- Story 017: `schema.md` matching.
- Boot story 019: the same files in an exported build.

---

## Files

- `tests/integration/data/shipped_data_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/data/shipped_data_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/integration/data/shipped_data_test.gd` (4 tests, passing); `tests/support/real_schemas.gd` (shared scan of every Schema under src/)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-011-every-schema-builds-clean.md`, `production/epics/data-and-text/story-012-core-knobs-file-gives-the-deferrer-cap.md`, `production/epics/data-and-text/story-013-text-line-falls-back-and-logs-once.md`
- Unlocks: `production/epics/data-and-text/story-017-schema-docs-match-the-schemas.md`

---

## Completion Notes

Seen failing: `FAIL ...test_every_key_named_by_data_has_english_words`, 5 entries with an empty key. Cause: `DataCatalog._collect_text_keys` appended the empty value of an unset nullable `text_key` (sound `caption_key`, input `name_key`). Fixed test-first: `tests/unit/data/data_named_text_keys_test.gd` failed with `got Array[StringName]([&"", &"sound.a.name", ...])`, then passed after skipping empty values. `_run_across` (frame story 033 debt) is NOT touched: an across check's `refuse_row(key_path, ...)` names no row, so what to drop is a design choice (see report).
