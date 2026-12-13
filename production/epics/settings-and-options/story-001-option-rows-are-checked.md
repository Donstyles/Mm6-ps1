# Story 001: An option is a row of its owner's options table, checked by Settings' row spec

> **Epic**: Settings and the options file
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every option is a row of its owner's `<slug>_options.json`, added to Settings' table `settings_options` with ADR-0007's `extra_rows_file`; that line is the registration, and the row holds the option's one default (ruling 25). This story builds `SettingsSchema`, `OptionDef`, `SettingsKnobs` and Settings' own two rows (`settings.window_mode`, `settings.vsync`).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md` (system 28 has no GDD; ADR-0015 stands in, architecture § 3.2)
**Requirement**: `TR-settings-001`
*Registered 2026-12-13 by /create-stories (system 28 has no GDD, so no registered requirement existed); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Decision 2.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0007: Data, configuration and text
**ADR Decision Summary**: `SettingsSchema` (slug `settings`) declares `table_file(&"settings_options", 1, true, rows, OptionDef.from_row)`; fields `id` (`dotted_key`, the key, `key_slug_is_file_slug()`), `kind` (`whole`, `number`, `flag`, `word`, `idents`), `lo`/`hi` (`nullable()`, required for numbers), `words` (two or more, for `word`), one `default_*` per kind (nullable; exactly the one for `kind`, in range or listed, a row check), `max_items` (optional 0) (ADR-0015 Decision 2).
**ADR Version**: ADR-0015 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. ADR-0015 names ADR-0003 (Proposed) for its write method only (Decision 6), not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None (data and records only).

**Control Manifest Rules (Foundation)**:
- Required: an option is a row of its owner's `<slug>_options.json` (via `extra_rows_file`); its default lives only in that row. (ADR-0015 D2)
- Required: records typed and sealed by `from_row`. (ADR-0007 D7)

---

## Acceptance Criteria

*From ADR-0015 Decision 2:*

- [x] **GIVEN** `SettingsSchema` and a test owner schema adding `test_options.json` by `extra_rows_file`, **WHEN** `load_all` runs on rows covering each kind, **THEN** good rows become sealed `OptionDef`s (with `owner` the id's first part); a row is refused, one entry each, when its id's first part is not `test`, a `whole` or `number` lacks `lo` or `hi`, a `word` has fewer than two `words`, it carries no default or a default of another kind, or its default is out of range or not listed; and the shipped `settings_options.json` gives `settings.window_mode` (`windowed`, `fullscreen`) and `settings.vsync` (flag, default on) with no entry.

---

## Implementation Notes

- Files under `src/settings/`: `settings_schema.gd`, `option_def.gd` (fields as Key Interfaces: `id`, `owner`, `kind`, `lo`, `hi`, `words`, `max_items`, `default_value`), `settings_knobs.gd` (`write_delay` 0.5 s, `retry_delay` 5 s; loaded now, used once ADR-0003 unblocks writing).
- `assets/data/settings/settings_options.json` and `settings_knobs.json`. Default window mode: `windowed` (proposal; system 28 has no GDD).
- `OptionDef` has no field named `name` (ADR-0007 D7 shadowing rule).
- `FixedOptions` and an `OptionDefs` factory in `tests/support/` for later stories and owners.

---

## Out of Scope

- Story 015: every shipped owner's file passing.
- Each owner's `<slug>_options.json` and `from_options`: their epics (input story 002 for Input).

---

## Files

- `src/settings/settings_schema.gd`, `src/settings/option_def.gd`, `src/settings/settings_knobs.gd`
- `assets/data/settings/settings_options.json`, `assets/data/settings/settings_knobs.json`
- `tests/support/factories/option_defs.gd`
- `tests/unit/settings/settings_option_rows_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_option_rows_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-007-tables-keys-limits-and-extra-rows.md`, `production/epics/data-and-text/story-010-nullable-fields-carry-a-set-flag.md`
- Unlocks: `production/epics/settings-and-options/story-002-options-reader-checks-each-value.md`, `production/epics/input/story-002-input-data-is-checked-at-load.md`

---

## Implementation Notes (as built, 2026-12-13)

- `OptionDef` names its owner field `owner_slug` (ADR-0015 Key Interfaces; the story text said `owner`).
- ADR table has `default_idents` nullable; `DataCatalog` gives a nullable list no usable zero, so it is a non-nullable `list_of` with `optional([])`; an idents default is the list, empty for every other kind (a non-empty one on another kind is refused). `words` is the same. `max_items` 0 means no limit. `default_word` is an `ident` (a word's list is per row).
- `SettingsSchema` has no `max_rows`. `FixedOptions` and `OptionDefs` live in `tests/support/fakes/` and `factories/`. The inner class of `data_tables_test.gd` was renamed `TableTestSchema` (it hid the new global class).
