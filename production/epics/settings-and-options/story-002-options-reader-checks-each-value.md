# Story 002: OptionsReader drops, clamps or unsets each stored option value by its row

> **Epic**: Settings and the options file
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The player's `user://settings.json` is read leniently, value by value (ruling 28): one bad value costs that option, never the file. `OptionsReader` is pure (no engine call, no file), so every case is a unit test.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-002`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 1.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: An unknown name is dropped (`WARNING`); a number out of range is clamped (`CLAMPED`); a wrong kind, `NaN` or infinite, a fraction in a `whole`, an unlisted or wrongly cased word unsets that option (`REFUSED`); an `idents` item that is not an identifier is dropped alone, a repeat kept once at its first place before `max_items` counts, items past `max_items` dropped; `check_value` applies the same rules to one value (Decision 3).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted (ADR-0003 Proposed for the write method only). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Whole numbers by ADR-0007 Decision 4's rule (finite, equal to floor, range as float, then `int()`); `1e400` reads as `inf`.

**Control Manifest Rules (Foundation)**:
- Required: `OptionsReader` parses with `JSON.new().parse` and applies the whole-number rule. (ADR-0015 D3)
- Forbidden: `has`, `in` or a key on an unconverted JSON number. (ADR-0015 G2)

---

## Acceptance Criteria

*From ADR-0015 Validation 1:*

- [x] **GIVEN** `OptionDef`s from the factory, **WHEN** `OptionsReader.read_options` reads a parsed object and `check_value` checks single values, **THEN** an unknown name is dropped with one `WARNING`; a number and a whole number out of range are clamped with one `CLAMPED` each; a fraction in a `whole`, `1e400`, a string for a flag, and an unlisted or wrongly cased word each leave only that option unset with one `REFUSED`; an `idents` list with one bad item keeps the others; a repeated `idents` item is kept once at its first place before `max_items` counts and items past `max_items` are cut; `check_value` accepts `7` and `7.0` for a whole and refuses `NAN`, `INF` and `true` for a number.

---

## Implementation Notes

- `src/settings/options_reader.gd`: `static func read_options(parsed, defs, out_set: Dictionary, report: ValidationReport) -> bool`, `static func check_value(def, value) -> Variant` (null when refused), per Key Interfaces. Values come out converted (`int`, `float`, `bool`, `StringName`, `Array[StringName]`).
- `bool` is never a number; an `int` for a `number` becomes `float`.

---

## Out of Scope

- Story 003: the file's shape and `schema_of`.

---

## Files

- `src/settings/options_reader.gd`
- `tests/unit/settings/settings_options_reader_values_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_options_reader_values_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-001-option-rows-are-checked.md`
- Unlocks: `production/epics/settings-and-options/story-003-options-file-shape-and-version.md`

---

## Implementation Notes (as built, 2026-12-13)

- Followed ADR-0015 Key Interfaces over the story text: `OptionsReader.new(defs)` then instance `read_options(parsed, out_set, report) -> bool` and `check_value(option_name, value, report) -> Variant` (the story sketched statics; `read_options` is the ADR's `read_file` named as in the story).
- A repeated idents item is a WARNING entry, a bad item REFUSED, items cut past `max_items` one CLAMPED. An unknown name in `check_value` is REFUSED.
