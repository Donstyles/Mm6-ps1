# Story 035: Each frame Input lists the pointer's button presses and releases, in order, for the kit

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1 (the kit's click on release, interface-kit story 018)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13 (built)

## Context

Interface-kit story 018's click half (GDD interface-foundation AC-22, AC-23) needs to see a mouse press and its release in Menu and Conversation, where no action is bound to `mouse:left`. `PointerState` holds only `mode` and `position`. This story adds the one read the kit needs, in the shape of the other per-frame reads.

**ADR**: ADR-0009 (Input; Key Interfaces, per-frame reads, stamps shared within a frame).

## Acceptance Criteria

- [x] **GIVEN** the pointer is Free in Menu, **WHEN** the left button is pressed at (400, 300) and released at (402, 301) in one frame, **THEN** `InputActions.pointer_buttons(out)` fills `out` with two `PointerButton` records in that order: left, pressed, (400, 300); left, released, (402, 301); each with the frame's stamp and an `order` number rising within the frame.
- [x] **GIVEN** a press in one frame and the release in the next, **THEN** each frame lists its own event and nothing repeats.
- [x] **GIVEN** the pointer is Captured (look mode), **THEN** no pointer button event is listed (the buttons are actions there).
- [x] **GIVEN** a frame with no button event, **THEN** `out` is cleared and allocation stays flat (story 029's steady state holds).
- [x] `ScriptedInputActions` can queue pointer button events for tests.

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

**Status**: [x] Created and passing: `tests/unit/input/input_pointer_buttons_test.gd` (10 tests).

## Dependencies

- Input stories 015 to 019 (pointer states and modes), 029 (steady state). Enables interface-kit story 018's click half.

## Completion Notes (2026-12-13)

- Built: `PointerButton` (`src/input/pointer_button.gd`: `button`, `kind` PRESSED or RELEASED, `position` in window pixels, `stamp`, `order`), `@abstract InputActions.pointer_buttons(out: Array[PointerButton])`, and in `InputSystem` a reused pool filled from `_handle_mouse_button` (the wheel is never listed). `ScriptedInputActions.pointer_press(button, position, stamp)` and `pointer_release(...)`. `InputRig.mouse_button` takes an optional `position`.
- Listed while `_wanted_pointer()` is Free at the event, so a click in Menu after the pad was active (the click makes the mouse active) is listed, and Exploring with `free_pointer` held lists the click and fires no `attack`, as before. Looking, Hidden and Let go list nothing.
- **`order` is one counter per frame across `ActionEvent`s and `PointerButton`s** (both in `InputSystem` and the fake), so the kit can apply interface-kit story 018's ruling 2 (one act a frame by order). A frame with no pointer button numbers its `ActionEvent`s 0, 1, ... exactly as before; a frame with one leaves gaps. `ActionEvent.order`'s doc comment says so.
- The click that brings focus back (the click guard) lists no press; its release is listed (the kit acts only on a release over the piece the press was on, so a lone release acts nothing).
- Seen failing: with `pointer_buttons` a stub that only cleared `out`, 7 of 10 failed (for example `test_ac1_...: line 47: expected 2, got 0`; `test_order_is_counted_with_the_frames_action_events: line 147: expected ["confirm:0:0", "confirm:1:2"], got ["confirm:0:0", "confirm:1:1"]`; `test_ac5_scripted_...: line 194: expected [...], got []`). AC3 and AC4 passed at once, so I broke the code on purpose (listing in every pointer mode; `pointer_buttons` not clearing `out` and adding a record each call), saw `test_ac3_while_looking_no_button_is_listed: line 86: expected 0, got 3` and `test_ac4_...: line 109: expected 0, got 2`, `line 124: steps whose object count differs from the first expected 0, got 299`, then restored the code and saw 10 of 10 pass.
- Runs: tests/unit/input 252 passed (steady state flat); tests/integration/input 10; tests/unit/ui 95; tests/integration/ui 69; tests/integration/app 83; tests/unit/flow 177 of 178: `flow_shipped_modes_test.gd::test_the_files_load_with_no_entry` fails with 2 report entries, not from this story (its schema list lacks the Hits schema while `assets/data/hits/` ships; it touches no Input code). `tests/support/selfcheck.sh` passed; `tools/ci/spine_check.sh .` exit 0.
- For the lead: right-click in Menu and Conversation is both a listed pointer button and the `back` action (`mouse:right` is bound there); the pointer record is listed first, `back` gets the next order. The kit should act on the left button only. A press listed before a focus loss gets no release or cancel record; the kit should drop a held press when `focus_lost` fires.

### Lead rulings (2026-12-13, after the build)

1. One `order` counter per frame shared by `ActionEvent`s and `PointerButton`s: accepted (it lets the kit apply "one act a frame, by order").
2. A right click in Menu lists a pointer button and fires `back`; the kit acts on the left button only (carried to interface-kit story 018).
3. A press listed before a focus loss gets no release: the kit drops a held press on `focus_lost` (carried to interface-kit story 018). No CANCELLED kind for now.
