# Story 005: Stored and set option values read back, option_is_set tells chosen from default, and a reset unsets

> **Epic**: Settings and the options file
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`OptionsView` (queries) is what an owner's `from_options` reads; `OptionsEditor` (changes) is held only by the options screens. Settings keeps only set values, so "the player chose Standard" differs from "never chosen" (the kit's text size depends on it).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-005`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 4.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file
**ADR Decision Summary**: `OptionsView`: `option(id)` the stored value if set else the row's default, `option_is_set(id)`, typed reads (a wrong kind is a fault and the kind's zero); `OptionsEditor`: `set_option` (checked by `check_value`; out of range held; unknown or wrong kind refused, `false` and a log line), `reset_option`, `reset_owner`, `reset_all`, `option_row`, `owner_options` (Decision 3; Key Interfaces).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Forbidden: no owner holds Settings or `OptionsView`; `OptionsEditor` and `Settings` only in `src/settings/`, `src/app/` and the options-screen factory. (ADR-0015 D8, G6)

---

## Acceptance Criteria

*From ADR-0015 Validation 4:*

- [x] **GIVEN** a `settings.json` in `MemorySettingsDisk` setting two options, **WHEN** `load_files` runs and then `set_option` sets a third (one in range, one held to range) and `reset_option`, `reset_owner` and `reset_all` are called in turn, **THEN** each set value reads back typed, `option_is_set` is true for exactly the set options, an unknown id or wrong kind returns false with one log line and changes nothing, each reset makes its options read their defaults with `option_is_set` false, and `reset_all` leaves bindings untouched.

---

## Implementation Notes

- `src/settings/options_view.gd` (`signal options_changed(owner: StringName)` is declared here; emitted only by `step_settings`, story 010), `options_editor.gd`.
- `FixedOptions` (`tests/support/fakes/fixed_options.gd`): values set by hand, `announce(owner)` emits; owners' tests use it.

---

## Out of Scope

- Story 010: when `options_changed` is emitted.

---

## Files

- `src/settings/options_view.gd`, `src/settings/options_editor.gd`, `src/settings/settings.gd`
- `tests/support/fakes/fixed_options.gd`
- `tests/unit/settings/settings_set_and_reset_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_set_and_reset_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-004-no-files-gives-every-default.md`
- Unlocks: `production/epics/input/story-006-saved-binding-rows-are-applied.md` (`InputOptions.from_options`), `production/epics/settings-and-options/story-010-options-changed-only-from-the-step.md`

---

## Implementation Notes (as built, 2026-12-13)

- Built in `Settings` plus `FixedOptions`. A refused `set_option` logs one `warn`; a wrong-kind typed read or unknown name logs a `fault`. `set_option` does not yet mark an owner changed: story 010 adds the marking with the emit. `reset_all` leaves `_binding_rows` untouched (empty until story 009).
