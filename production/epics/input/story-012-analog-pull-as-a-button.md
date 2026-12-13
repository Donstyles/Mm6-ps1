# Story 012: A trigger or stick direction is a button with separate press and release points, even inside one frame

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`attack` on the right trigger needs a press point and a lower release point (formula 5), and a quick pull inside one frame must still be one press and one release, ordered with the buttons around it.

**GDD**: `design/gdd/input-and-bindings.md` (formula 5; AC-31, AC-44)
**Requirement**: `TR-input-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Analog input as a button with `trig_press`/`trig_release` and `stick_press`/`stick_release` from `InputTuning`; every value in the batch is applied in arrival order (Decisions 3, 5).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None (synthetic `InputEventJoypadMotion`).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number from `InputTuning` or `InputOptions`. (ADR-0009 D5)

---

## Acceptance Criteria

*From ADR-0009 Validation 9 and 10 and Input AC-31, AC-44:*

- [x] **GIVEN** `trig_press` 0.25 and `trig_release` 0.15, **WHEN** the trigger reads 0.10, 0.25, 0.20, 0.15 in turn (one per frame), **THEN** the button is up, down, down, up with one PRESSED and one RELEASED; **WHEN** one batch holds trigger values 0, 0.9, 0, **THEN** `attack` is PRESSED then RELEASED in that frame; **WHEN** one batch holds a trigger crossing then a face button, **THEN** `attack` has order 0 and the button order 1; and with `trig_press` 0.60 in the data (no code change), 0.55 is up and 0.60 is down.

---

## Implementation Notes

- The AC-44 clause loads a test `input_knobs.json` through the catalog to prove the value is data.

---

## Out of Scope

- Story 002: holding `trig_release` below `trig_press` at load.

---

## Files

- `src/input/input_system.gd`, `src/input/input_formulas.gd`
- `tests/unit/input/input_analog_button_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_analog_button_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_analog_button_test.gd`, 8 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`
- Unlocks: None

## Completion Notes

- Seen failing: `line 23: expected [[], ["attack:0"], [], ["attack:1"]], got [[], [], [], []]` and `line 33: expected ["attack:0:0", "attack:1:1"], got []` (axis events were ignored).
- Built: `InputSystem._handle_axis` follows each trigger and each of a stick's four directions with `InputFormulas.analog_down` (formula 5) and feeds `_change`, so a pull is one more input and keeps arrival order and rule 17. Stick directions use formula 1's result per axis. Thresholds are rounded to a 32-bit float before comparing, since a pad event's `axis_value` is one (a stored 0.15 would otherwise never be reached by a pulled 0.15); the one-element box is kept by `InputSystem`, not a static.
- AC-44: the test loads `input_knobs.json` text with `trig_press` 0.60 through `DataHarness`; 0.55 is up and 0.60 is down with no code change.
- Seen-failing check by breakage: making the 32-bit rounding a no-op failed the trigger test (`got [[], ["attack:0"], [], []]`) and the stick one. Restored.
- Closes story 009's right-trigger clause: tests added in `input_contexts_test.gd` (see 009).
- Tests: `tests/unit/input/input_analog_button_test.gd`, 8 pass. Added `tests/support/input_rig.gd` (`InputRig`) for the analog stories.
