# Story 015: Every shipped options file passes the row spec and the slug rule, and each from_options reads only ids that exist

> **Epic**: Settings and the options file
> **Status**: Complete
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

**Status**: see Completion Notes

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-001-option-rows-are-checked.md`, `production/epics/input/story-006-saved-binding-rows-are-applied.md` (`InputOptions.from_options`)
- Unlocks: None

---

## Completion Notes (2026-12-13)

- Built: `tests/support/fakes/recording_options_view.gd`, `tests/integration/settings/settings_shipped_options_test.gd` (4 tests); scans `src/` for `static func from_options` (finds InputOptions, SoundOptions). New row file `assets/data/flow/flow_options.json` (`flow.pause_on_focus_loss`, flag, default on) declared in `FlowSchema` (`extra_rows_file`, required); `src/flow/schema.md` regenerated; `FlowFactory.files()` and `flow_schema_test.gd` `_load` carry the new file.
- Seen failing first: `BROKEN settings_shipped_options_test.gd: the suite does not load` (RecordingOptionsView undefined); after the class existed, the row test failed until the row shipped is NOT recorded (row file was written in the same step).
- Owed (boot 014 ruling 1): the row ships. The handout's flow slot being filled needs one line in `src/app/boot_stages.gd` stage 10 (not mine to edit; my edit was refused): pass `services.game_flow.set_pause_on_focus_loss` as `flow_set` instead of the fifth `Callable()` (the one after `services.sound.set_options, Callable(),`). `app_stage_ten_test.gd` has two tests waiting on it (seen failing: `expected [hud, feedback, movement], got [hud, feedback, flow, movement]`).
