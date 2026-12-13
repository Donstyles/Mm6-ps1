# Story 010: options_changed is emitted only by step_settings, once per changed owner, never in a quiet frame

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (system 28, `src/settings/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A change on the options screen reaches its owner one way (ruling 24): `set_option` stores and emits nothing; `step_settings`, in `f2_input` after `Kit.step_interface`, emits `options_changed(owner)` once per changed owner in slug order. That keeps every emission in one known place in the frame (ADR-0006).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md`
**Requirement**: `TR-settings-010`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 11.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: `set_option` emits nothing and returns false with a log line when refused; `Settings.step_settings(clocks)` applies Settings' engine options, then emits `options_changed(owner)` once per changed owner, in slug order; nothing in a frame without a change (ADR-0015 Decision 8).
**ADR Version**: ADR-0015 2026-12-13; ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: only `step_settings` emits `options_changed`. (ADR-0015 D8)
- Required: handlers only mark; `step_settings` is the only emitter. (ADR-0015 G4)

---

## Acceptance Criteria

*From ADR-0015 Validation 11:*

- [ ] **GIVEN** `Settings` loaded and a listener counting `options_changed`, **WHEN** in one frame `set_option` changes two `sound.*` options and one `ui.*` option and is refused once, and `step_settings` runs that frame and the next, **THEN** no signal is emitted during the `set_option` calls, the refused call returns false with one log line, the first `step_settings` emits exactly `options_changed(&"sound")` then `options_changed(&"ui")`, and the next frame's `step_settings` emits nothing.

---

## Implementation Notes

- Settings keeps a set of changed owners filled by `set_option` and the resets, cleared by `step_settings`.
- The step's registration in `f2_input` (after `Kit.step_interface`) is the wiring epic's line; this story tests the method with a manual `ClockView`.

---

## Out of Scope

- Story 012: the `OptionsHandout` that hears it.

---

## Files

- `src/settings/settings.gd` (`step_settings`)
- `tests/unit/settings/settings_options_changed_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/settings/settings_options_changed_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-005-set-values-read-back-and-reset.md`
- Unlocks: `production/epics/settings-and-options/story-011-engine-options-through-display-host.md`, `production/epics/settings-and-options/story-012-options-handout-hands-each-owner.md`


## Implementation Notes (2026-12-13, settings builder)

Built because story 011 depends on it. **Seen failing first**: `line 39: expected Array[StringName]([&"sound", &"ui"]), got Array[StringName]([])`. After the code, 2 pass. A changed-owner set is filled by `set_option` and the resets, cleared by `step_settings`.
