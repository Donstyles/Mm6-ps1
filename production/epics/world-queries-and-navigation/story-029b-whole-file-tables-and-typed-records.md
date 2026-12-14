# Story 029b: A table whose order is its index refuses the whole file on any row fault, and `Resource` records go into a typed array

> **Epic**: World queries, bodies and navigation
> **Status**: Complete
> **Layer**: Foundation (`src/core/data/`, `src/core/world_query/`, `src/core/nav_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Last Updated**: 2026-12-14 (written by the lead from story 029's rulings; built by the engine programmer)

## Context

Story 029 reads `world_nav_classes.json`, where the file's order is each class's index. ADR-0007 Decision 2 makes an unknown key a warning and a bad row a refused row, so dropping one row would shift every later class. This story adds a per-table option that turns any row fault into a refusal of the whole file, uses it for the nav classes, and fixes the catalog's typed record arrays for `Resource` records.

## Acceptance Criteria

- [x] **GIVEN** a `RowSpec` made with `whole_file()`, **WHEN** a row has an unknown key, a wrong-kind value, a missing field, a failed row check or a repeated key, **THEN** the whole file is refused with one fault naming the row and the field, and no record of it is kept. **GIVEN** a table without `whole_file()`, **THEN** every existing data test still passes unchanged (ADR-0007 Decision 2 holds for every other table).
- [x] **GIVEN** the nav classes table with `whole_file()`, **WHEN** a test copy has an unknown field, or a word for a radius, **THEN** the file is refused whole; `collision_schema.gd` drops its `nullable()` workaround and `NavClassRows` drops its repeated-name state.
- [x] **GIVEN** `DataCatalog.records(&"world_nav_classes")`, **THEN** it assigns to an `Array[NavClass]` (`_sealed_array` types on `script.get_instance_base_type()`), and `NavClasses` takes `Array[NavClass]`; `RefCounted` records behave as before.
- [x] **GIVEN** `bash tests/run.sh nav`, **THEN** it exits 0: the leak when `tests/integration/places/place_bake_nav_step_test.gd` shares a process with any `DataCatalog.load_all` over `res://assets/data` is found and fixed (or the suite holds the leaking objects as the README's leak traps say), and the trap is added to `tests/README.md`.

## Implementation Notes

Story 029's builder gave an exact diff for `row_spec.gd` (`refuse_file_on_row_fault`, `whole_file()`) and `data_catalog.gd` `_check_rows` (refuse the file on a failed conversion, on an "ignored" note, and on a repeated key when the option is set). Start from it; see story 029's Build Notes.

ADR-0007 gains a short note under Decision 2: "A table may ask `whole_file()`: any row fault then refuses the file. Used where a file's order is an index (`world_nav_classes`)."

## Dependencies

- Depends on: story 029 (Complete).
- Unlocks: stories 031 and 032 reading `NavClasses` from the catalog's typed records.

## Test Evidence

**Story Type**: Logic
**Status**: [x] Created, passing:
- `tests/unit/data/data_whole_file_test.gd` (15, new): each row fault under `whole_file()` (unknown key, wrong kind, missing field, failed row check, repeated key, a row not an object, a reference to no row) refuses the file with one entry naming the row and the field and keeps no row; an optional table refused is read as empty; `DataView.table_refused`; the same faults without `whole_file()` keep ADR-0007 Decision 2; `Resource` records typed on their script, the empty table too.
- `tests/unit/nav_query/nav_query_classes_test.gd` (22, was 18): unknown field and a word for a radius refuse the file; the table is `whole_file()` with no nullable field; the records assign to `Array[NavClass]`; a list with a null holds no class.
- `tests/integration/data/world_nav_classes_shipped_test.gd` (2), unchanged in what it asserts.
- Runs (all exit 0): `bash tests/run.sh data` 200, `nav` 81, `world_query` 337, `places` 200; `tools/ci/spine_check.sh .`, `tools/ci/render_check.sh .`.
- Seen failing before the build: `data_whole_file` all 15 (no `whole_file`); `nav_query_classes` 3 failed plus 2 script errors (exit 3); `bash tests/run.sh nav` exit 3 (59 objects, 39 scripts leaked).
- Deliberate breaks, each restored: `_first_fault` returning null failed `test_an_unknown_key_refuses_the_whole_file_naming_row_and_key`, `test_an_optional_whole_file_table_refused_is_read_as_empty_without_stopping_boot` and `test_an_unknown_field_refuses_the_file_naming_row_and_field`; `_sealed_array` typed on `&"RefCounted"` again failed `test_an_empty_resource_table_is_typed_from_its_record_maker` and the typed assignments died on script errors (exit 3); `_take_back` skipped failed 7 `data_whole_file` tests (rows of a refused file kept).

## Build Notes (2026-12-14)

- Story 029's "exact diff" is not in its file (the Build Notes point to a build report not kept), so `whole_file()` was built from the criteria. `RowSpec.refuse_file_on_row_fault` / `whole_file()`; `DataCatalog._check_rows` refuses the source file on any row fault (one entry, `STOP` for a required file, `REFUSED` otherwise, consequence "file refused") and takes back every row, key and text key the file gave. Faults covered beyond the criteria: a row not an object, a slug mismatch, a row past the limit, a reference to no row (`_resolve_refs`), a refused element of a `rows_of` list. A held (`CLAMP`) or kept (`REPORT`) value is not a fault.
- `CheckSink.refuse_file_for_rows(label)`: under `whole_file()` a check's `refuse_row` refuses the file, its key path prefixed `row N.`.
- `DataView.table_refused(table_id)` (optional third constructor argument; existing callers unchanged) lets a cross-file check stay silent on a file already refused; `NavClassRows` uses it in place of its per-load memory, so it now holds no state at all (the repeated-name state, the sink id and the refused flag are gone).
- A whole-file repeated key names `row N.<key field>` and `"<key>" repeated (first in row M of <file>)`; a missing field names `row N.<field>` (the row's number, not its name, as the name may be the missing field).
- `SchemaDoc` writes "Any row fault refuses the whole file" above a `whole_file()` table and "file refused" in its "On a bad value" column; `src/core/world_query/schema.md` re-rendered for the collision schema alone (the other modules' docs are untouched).
- The nav leak: `PlaceBake.steps()` called by class name after any data script was loaded in the process leaves the loaded data scripts in use at exit; measured with two scratch suites (a data load, then `PlaceBake.steps()`: 7 scripts left; either alone, or reversed: clean; `PlaceBake.ORDER`, `PlaceBake.check_order` and each step class made directly: clean). The engine's mechanism was not found (`tools/place/` is another builder's and was not edited). `place_bake_nav_step_test.gd` now reaches the bake through its loaded script held as `Object`; what it asserts is unchanged. Trap added to `tests/README.md`.

## Lead rulings (2026-12-14, after build)

1. `whole_file()` refuses the file on every row fault the catalog knows, including a slug mismatch, a row past the limit, a reference to no row and a refused `rows_of` element. That scope is confirmed: a table whose order is an index cannot lose any row.
2. A missing field in a whole-file table is named by row number (`row 2.agent_height`). That meets "naming the row": the name itself may be what is missing.
3. The nav leak is held in the test (the bake script held as `Object`), and the trap is in `tests/README.md`. The suspected cause, `PlaceBake` and `PlaceBakeSteps` naming each other, is logged as tech debt for the place pipeline: the next place-pipeline story that touches `place_bake.gd` tries breaking the cycle and drops the test-side hold if the leak goes.

Status: Complete.
