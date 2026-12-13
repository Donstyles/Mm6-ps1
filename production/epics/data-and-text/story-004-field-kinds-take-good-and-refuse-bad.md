# Story 004: Each field kind takes its good values and refuses its bad ones, whole numbers by value

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The heart of the loader: every field is declared with a kind, and each kind converts and checks a JSON value. Because the engine reads every JSON number as a `float`, the whole-number rule and the `one_of` rule are where a careless check silently accepts 4.5 as 4 or rejects 4.0. `msaa` against `[1, 2, 4]` is the measured case.

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-004`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 7, first part.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: Kinds `whole`, `number`, `flag`, `word`, `one_of`, `ident`, `text_key`, `list_of`, `object` convert JSON to typed values; a whole number is finite, equal to its floor, range-checked as a float before `int()`, and limited to plus or minus `WHOLE_LIMIT` when no limit is given; a whole-number `one_of` converts first and compares as `int` (Decision 4).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Regexes anchored `\A...\z`, never `^...$` (the engine's `$` accepts a final newline, measured).

**Control Manifest Rules (Foundation)**:
- Required: whole-number rule: range-check the float before `int()`. (ADR-0007 D4)
- Required: identifier and dotted-name rules with regexes anchored `\A...\z`. (ADR-0007 D4)
- Forbidden: `has`, `in`, `find` or a dictionary key on an unconverted JSON number. (ADR-0007 D4)

---

## Acceptance Criteria

*From ADR-0007 Validation 7 (kinds):*

- [x] **GIVEN** a test table with one field of each kind, **WHEN** rows are loaded through `load_all`, **THEN** `whole` takes `3` and `3.0` as `int` 3 and refuses `3.5`, `"3"`, `true` and 2^53; `one_of(&"msaa", [1, 2, 4])` takes `4` and `4.0` as `int` 4 and refuses `3`, `4.5`, `"4"` and `true`; `one_of` of `[1024, 2048, 4096]` takes `2048`; `number` takes `0.4` and refuses `"0.4"` and `true`; `flag` takes only `true`/`false`; `word` matches its list in exact case; `ident` takes lower-case letters, digits and `_` with a leading letter up to 32 characters and refuses the rest; `list_of` holds each item to its kind and its count to `min`..`max`; and each refusal is one entry naming the file, the key path, what was expected and what was found.

---

## Implementation Notes

*From ADR-0007 Decision 4 and Key Interfaces (`RowSpec`, `FieldSpec`):*

- `RowSpec` builder calls `whole`, `number`, `flag`, `word`, `one_of`, `ident`, `text_key`, `list_of`, `object` return a `FieldSpec`; `FieldSpec` calls (`on_bad`, `optional`, `means`, `owned_by`, `registry`, `not_in`) return self.
- A mixed `one_of` list is a schema fault (story 011 tests it), not a load-time check.
- `text_key` is rule 32's key form (two to five words of `[a-z0-9_]`, first word a group, at most 64 characters); a key with no English words is a warning raised later by `Text.check_keys` (story 013).
- Never compare an unconverted value with `has`, `in`, `find` or as a key; convert, then compare.
- Each refusal's outcome depends on the field's `on_bad` and whether it is a knobs file or a table (Decision 5); this story uses the defaults (table: refuse the row; knobs: refuse the file). Story 008 covers the other outcomes.

---

## Out of Scope

- Story 005: `dotted_key` and `ref`.
- Story 008: CLAMP, REPORT and the cases a to c.

---

## Files

- `src/core/data/row_spec.gd`, `field_spec.gd`, `data_catalog.gd` (conversion and checks)
- `tests/unit/data/data_field_kinds_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_field_kinds_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-003-load-all-file-outcomes.md`
- Unlocks: `production/epics/data-and-text/story-005-dotted-keys-and-references.md`, `production/epics/data-and-text/story-006-records-are-typed-and-sealed.md`

---

## Implementation Notes (as built, 2026-12-13)

- Tests were written together with the code of stories 003 to 010 (one `DataCatalog`), so only 001's selfcheck case and the 009 and 008 case-c bugs were seen to fail first. The bug the tests found: limits held in a `Vector2` lost 2^53 - 1 (32-bit floats); limits are a `PackedFloat64Array` now.
- `list_of` takes an item `FieldSpec` made on a throwaway `RowSpec` (`RowSpec.new().whole(...)`). `text_key` checks only the key form (not that the first word is a group; that is the text file's rule).
