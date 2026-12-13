# Story 007: A table refuses a repeated key and rows past its limit, and takes a second owner's rows under its own checks

> **Epic**: Data catalogue and text
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/data`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Tables are keyed, limited, and may take rows from a second owner's file (`extra_rows_file`). Settings rests on this: every owner's `<slug>_options.json` is an extra rows file into `settings_options`, and `key_slug_is_file_slug()` stops `hud_options.json` declaring `sound.master_volume` (ADR-0015 Decision 2, ruling 27).

**GDD**: `docs/architecture/architecture.md` (§ 8.2)
**Requirement**: `TR-data-007`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0007 Validation 9a, the two-field key of Validation 7 and the extra-file count of Validation 11.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text
**ADR Decision Summary**: The second row with a used key is refused, naming both rows; a multi-field key compares the converted tuple; a row limit (literal or knob) counts the owner's rows then each extra file's, refused rows not counted; an extra rows file is checked by the owner's `RowSpec` and reported under its own file; `key_slug_is_file_slug()` refuses a row whose first key part is not its file's slug (Decisions 2, 5).
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None beyond story 004's.

**Control Manifest Rules (Foundation)**:
- Required: another module's rows go in through `extra_rows_file`. (ADR-0007 D2)
- Guardrail: every row limit is a literal or a knob; rows past it are refused. (ADR-0007 D5)

---

## Acceptance Criteria

*From ADR-0007 Validation 9a, 7 and 11:*

- [x] **GIVEN** a `settings_options`-like test table with `key_slug_is_file_slug()`, `max_rows(4)` and two extra rows files, and a second table `keyed_by([&"name", &"bearer"])`, **WHEN** `load_all` runs, **THEN** `hud.aim_mark` in `hud_options.json` passes, `sound.master_volume` in `hud_options.json` is refused with one entry naming `hud_options.json`, the key and `hud`, the extra files' rows follow the owner's in schema order and are reported under their own file, the fifth accepted row is refused by the limit (refused rows not counted), and a key `3` repeated as `3.0` in the two-field table is refused naming both row numbers.

---

## Implementation Notes

- `Schema.extra_rows_file(file_id, version, required, into_table)`; `RowSpec.keyed_by`, `max_rows`, `max_rows_from_knob`, `check_row`, `key_slug_is_file_slug`.
- One id space across the owner's and extra rows. A file's slug is its declaring schema's slug.
- Duplicate checks compare converted values (never `has` on a raw JSON number).

---

## Out of Scope

- Settings story 001: the real `SettingsSchema` and its rows.

---

## Files

- `src/core/data/schema.gd`, `row_spec.gd`, `data_catalog.gd`
- `tests/unit/data/data_tables_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/data/data_tables_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-005-dotted-keys-and-references.md`
- Unlocks: `production/epics/settings-and-options/story-001-option-rows-are-checked.md`

---

## Implementation Notes (as built, 2026-12-13)

- Row numbers in key paths are 1-based (`row 3.field`). Both row numbers of a repeat are in the entry (`row 2` in the key path, `row 1 of <file>` in found).
- A key-slug refusal reports `expected a key beginning "hud."`, `found "sound.master_volume"`, under the extra file's own path.
