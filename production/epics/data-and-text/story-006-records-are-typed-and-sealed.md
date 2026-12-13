# Story 006: records() gives typed read-only arrays of sealed records, and a sealed record refuses a write

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Play code never reads a dictionary: each table's rows become one record class, each knobs file one record, all sealed after Boot (Decision 7). The catalog builds the typed array with the record's own script, so App assigns it to `Array[ActDef]` as it is; converting would make a writable copy.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-006`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 11 (records part) and Decision 7.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Records are `RefCounted` with public typed `var`s whose setters refuse a write once sealed; `_sealed` cannot be set back to false; `from_row` builds from a checked row and seals; `records()` returns `Array([], TYPE_OBJECT, &"RefCounted", script)` filled and read-only; `knobs()` returns a `RefCounted` App casts with `as` (Decision 7).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; ADR-0005 (A1 to A3: App holds one catalog, hands modules records only) Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Typed `Array` constructor and `make_read_only` (measured, `typed_probe.gd`); `assign` or the typed constructor on a typed array makes a writable copy.

**Control Manifest Rules (Foundation)**:
- Required: records typed and sealed by `from_row`; setters refuse after seal; lists typed read-only `Array`s. (ADR-0007 D7)
- Forbidden: packed arrays in a sealed record; a public field that shadows an `Object`, `RefCounted`, `Node` or `Resource` member (no `name`). (ADR-0007 D7)
- Forbidden: touching `_sealed` outside the record's own file; App converting `records()`. (ADR-0007 D7)

---

## Acceptance Criteria

*From ADR-0007 Validation 11 (records) and Decision 7:*

- [x] **GIVEN** a test table and a test knobs file loaded by `load_all`, **WHEN** `records(table_id)` and `knobs(file_id)` are read, **THEN** `records()` is typed with the record's script and read-only, assigning it to a typed `Array[T]` keeps the same read-only array, each record's script properties (skipping `_` names and the script entry) match its schema's fields in name and type, a list field is a typed read-only `Array`, `knobs()` of an unknown id returns null and logs one fault, and the parsed dictionaries are dropped once the catalog closes.

---

## Implementation Notes

- The record form is ADR-0007's `ActDef` example: one setter per field calling `_write_ok`, `_sealed` with a setter that refuses `false` once true, `static func from_row(row) -> T` that sets every field then `_sealed = true`; `from_row` checks nothing (the catalog already did).
- The refused-write and reopened-seal errors are engine errors (`push_error`), so their tests are story 001's expected-failure selfcheck cases, not this suite.
- Nested `object` and `rows_of` values become nested sealed records; never a dictionary in a record.
- Add a `records()`-shape assertion helper to `tests/support/` for every module's schema test to reuse.

---

## Out of Scope

- Story 010: `nullable()` fields and their `_set` flag.
- Story 015: the CI grep for `_sealed` outside record files.

---

## Files

- `src/core/data/data_catalog.gd` (`records`, `knobs`, close)
- `tests/support/fixtures/data_test_records.gd` (records for test schemas)
- `tests/unit/data/data_records_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_records_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-004-field-kinds-take-good-and-refuse-bad.md`
- Unlocks: `production/epics/data-and-text/story-012-core-knobs-file-gives-the-deferrer-cap.md`

---

## Implementation Notes (as built, 2026-12-13)

- Test records are inner classes of `tests/support/fixtures/data_test_records.gd` (`DataTestRecords.RowDef` and others). The shape helper is `tests/support/data_asserts.gd` (`DataAsserts.record_shape_problems`).
- The typed array takes its script from the first record (`get_script()`), or from a static `from_row` Callable when the table is empty; a lambda maker gives an untyped read-only array when empty.
- `DataCatalog.is_closed()` and `holds_parsed_data()` were added so a test can see the parsed dictionaries are dropped.
