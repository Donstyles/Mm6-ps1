# Story 029b: A table whose order is its index refuses the whole file on any row fault, and `Resource` records go into a typed array

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Foundation (`src/core/data/`, `src/core/world_query/`, `src/core/nav_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Last Updated**: 2026-12-14 (written by the lead from story 029's rulings)

## Context

Story 029 reads `world_nav_classes.json`, where the file's order is each class's index. ADR-0007 Decision 2 makes an unknown key a warning and a bad row a refused row, so dropping one row would shift every later class. This story adds a per-table option that turns any row fault into a refusal of the whole file, uses it for the nav classes, and fixes the catalog's typed record arrays for `Resource` records.

## Acceptance Criteria

- [ ] **GIVEN** a `RowSpec` made with `whole_file()`, **WHEN** a row has an unknown key, a wrong-kind value, a missing field, a failed row check or a repeated key, **THEN** the whole file is refused with one fault naming the row and the field, and no record of it is kept. **GIVEN** a table without `whole_file()`, **THEN** every existing data test still passes unchanged (ADR-0007 Decision 2 holds for every other table).
- [ ] **GIVEN** the nav classes table with `whole_file()`, **WHEN** a test copy has an unknown field, or a word for a radius, **THEN** the file is refused whole; `collision_schema.gd` drops its `nullable()` workaround and `NavClassRows` drops its repeated-name state.
- [ ] **GIVEN** `DataCatalog.records(&"world_nav_classes")`, **THEN** it assigns to an `Array[NavClass]` (`_sealed_array` types on `script.get_instance_base_type()`), and `NavClasses` takes `Array[NavClass]`; `RefCounted` records behave as before.
- [ ] **GIVEN** `bash tests/run.sh nav`, **THEN** it exits 0: the leak when `tests/integration/places/place_bake_nav_step_test.gd` shares a process with any `DataCatalog.load_all` over `res://assets/data` is found and fixed (or the suite holds the leaking objects as the README's leak traps say), and the trap is added to `tests/README.md`.

## Implementation Notes

Story 029's builder gave an exact diff for `row_spec.gd` (`refuse_file_on_row_fault`, `whole_file()`) and `data_catalog.gd` `_check_rows` (refuse the file on a failed conversion, on an "ignored" note, and on a repeated key when the option is set). Start from it; see story 029's Build Notes.

ADR-0007 gains a short note under Decision 2: "A table may ask `whole_file()`: any row fault then refuses the file. Used where a file's order is an index (`world_nav_classes`)."

## Dependencies

- Depends on: story 029 (Complete).
- Unlocks: stories 031 and 032 reading `NavClasses` from the catalog's typed records.
