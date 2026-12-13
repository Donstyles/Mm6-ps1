# Story 035: Each frame Input lists the pointer's button presses and releases, in order, for the kit

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (the kit's click on release, interface-kit story 018)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Written by the lead, 2026-12-13

## Context

Interface-kit story 018's click half (GDD interface-foundation AC-22, AC-23) needs to see a mouse press and its release in Menu and Conversation, where no action is bound to `mouse:left`. `PointerState` holds only `mode` and `position`. This story adds the one read the kit needs, in the shape of the other per-frame reads.

**ADR**: ADR-0009 (Input; Key Interfaces, per-frame reads, stamps shared within a frame).

## Acceptance Criteria

- [ ] **GIVEN** the pointer is Free in Menu, **WHEN** the left button is pressed at (400, 300) and released at (402, 301) in one frame, **THEN** `InputActions.pointer_buttons(out)` fills `out` with two `PointerButton` records in that order: left, pressed, (400, 300); left, released, (402, 301); each with the frame's stamp and an `order` number rising within the frame.
- [ ] **GIVEN** a press in one frame and the release in the next, **THEN** each frame lists its own event and nothing repeats.
- [ ] **GIVEN** the pointer is Captured (look mode), **THEN** no pointer button event is listed (the buttons are actions there).
- [ ] **GIVEN** a frame with no button event, **THEN** `out` is cleared and allocation stays flat (story 029's steady state holds).
- [ ] `ScriptedInputActions` can queue pointer button events for tests.

## Implementation Notes

- `PointerButton` is a reused record like `ActionEvent`; the list is filled into a caller's array.
- Positions in window pixels, as `pointer().position`.
- Add `pointer_buttons` to ADR-0009's Key Interfaces by a dated note.

## Out of Scope

- What a click does (interface-kit story 018).

## Files

- `src/input/input_system.gd`, `src/input/input_actions.gd` (or wherever the per-frame reads live), a new `src/input/pointer_button.gd`, `tests/support/fakes/scripted_input_actions.gd`, `tests/unit/input/input_pointer_buttons_test.gd`.

## QA Test Cases

As the ACs, driven through the fake input host.

## Test Evidence

**Status**: [ ] Not yet created. `tests/unit/input/input_pointer_buttons_test.gd`.

## Dependencies

- Input stories 015 to 019 (pointer states and modes), 029 (steady state). Enables interface-kit story 018's click half.
