# Story 008: The one focus moves by formula 4, wraps only on a fresh press, and steppers take left and right

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1 (title path)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`Focus` owns one focus over the engine's split focus: a stack of layers, only the top takes input. `navigate` fires reach it in the kit's step: a named neighbour wins, then formula 4's score, then a list or grid wraps, only on a fire with `repeat` false (rule 12; ruling R63 for grids). Steppers and sliders take left and right.

**GDD**: `design/gdd/interface-foundation.md` (rules 11, 12; formula 4; AC-14, AC-15, AC-16, AC-17)
**Requirement**: `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 4 (the focus spike's way (b)): `Focus` is the only writer of focus; formula 4 (`nav_score`, `nav_side_weight` from data) over the top layer's focusable pieces; wrap only with `repeat` false; one step a frame. ADR-0009: `navigate` fires with a `repeat` flag on the interface clock (Input formula 8); tests use `ScriptedInputActions`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.6 split focus: the kit never relies on engine focus for movement.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only writer of focus and the only caller of `grab_focus` (plus `KitField.edit()`). (ADR-0011 D4)
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-14 to AC-17 and ADR-0011 Validation 3 (first three parts):*

- [ ] **GIVEN** `Focus` with a layer of test pieces and `ScriptedInputActions`, **WHEN** formula 4's example is run, **THEN** A scores 20 and B 28 and "right" moves to A, and with `nav_side_weight` 1.0 B scores 15 and takes focus; ties go to the upper, then the left; in a five-row list with focus on the last row `navigate` down with `repeat` true stays and with `repeat` false wraps to the first, but with a button below it both move to the button; in a 3x3 grid down from the bottom middle cell wraps to the top middle cell; a stepper on its last value steps to its first with focus unmoved; a slider at its top step does not change; and the focus spike's 27-step session ends where the spike's did.

---

## Implementation Notes

- `src/ui/kit/focus.gd` (`move_to`, layers, `repair` stub for story 020), `kit_stepper.gd`, `kit_slider.gd`, `kit_list.gd`, `kit_grid.gd` as far as navigation needs; `ScriptedInputActions` from the input epic.

---

## Out of Scope

- Story 018: the pointer moving focus. Story 020: repair when a piece goes. Story 037: the reader mirror.

---

## Files

- `src/ui/kit/focus.gd`, `src/ui/kit/kit_list.gd`, `src/ui/kit/kit_grid.gd`, `src/ui/kit/kit_stepper.gd`, `src/ui/kit/kit_slider.gd`
- `tests/unit/ui/ui_focus_navigate_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_focus_navigate_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-007-plates-labels-and-choices-in-five-states.md`; `production/epics/input/story-007-scripted-input-actions-for-readers.md`, `production/epics/input/story-016-navigate-repeats-on-the-interface-clock.md`
- Unlocks: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
