# Story 015: Every shipped options file passes the row spec and the slug rule, and each from_options reads only ids that exist

> **Epic**: Settings and the options file
> **Status**: Ready
> **Layer**: Foundation (system 28)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Each owner adds its options as a file and spells its ids only in its `from_options` (Guideline 7). A typo there would read a missing option forever as a fault and a zero. This integration test catches it across every owner, growing as owners land.

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-015`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 15, first two clauses.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: Every option row lives in its owner's `<slug>_options.json` with `key_slug_is_file_slug()`; an owner's `from_options` lives in its folder and is the only code that spells its ids (Decision 2, Guideline 7).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reads `res://assets/data/` through `ResDataSource` (allowed in `tests/integration/`).

**Control Manifest Rules (Foundation)**:
- Required: an option is a row of its owner's `<slug>_options.json`. (ADR-0015 D2)

---

## Acceptance Criteria

*From ADR-0015 Validation 15 (files and `from_options`):*

- [ ] **GIVEN** every shipped `assets/data/*/*_options.json` and every `from_options` found under `src/` (at Milestone 1: Settings' rows and `InputOptions.from_options`), **WHEN** the catalog loads them and each `from_options` runs over a recording `OptionsView` that notes every id read, **THEN** no row is refused or clamped, every id read exists as a row, and every row of an owner is read by that owner's `from_options` (an unread row names the file and id).

---

## Implementation Notes

- Scan for `static func from_options` under `src/` so a new owner is covered without editing the test (skill-authoring rule 5).
- The recording view returns each row's default.
- Validation 15's whole-game clause ("every owner received `set_options` before frame 1") is boot stories 014 and 018; its wiring clause is the events-and-wiring epic's.

---

## Out of Scope

- Boot stories 014 and 018 (the before-frame-1 check); the wiring test.

---

## Files

- `tests/support/fakes/recording_options_view.gd`
- `tests/integration/settings/settings_shipped_options_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/settings/settings_shipped_options_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-001-option-rows-are-checked.md`, `production/epics/input/story-006-saved-binding-rows-are-applied.md` (`InputOptions.from_options`)
- Unlocks: None
