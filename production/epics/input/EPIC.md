# Epic: Input and bindings

> **Layer**: Foundation
> **GDD**: design/gdd/input-and-bindings.md
> **Architecture Module**: `src/input/` (`InputReader`, the only `_input`; `InputSystem`; bindings; vibration; `ScriptedInputActions` for tests)
> **Milestone**: 1 (Technical setup): the title is driven by keyboard, mouse and controller. Controller play in a fight is judged at Milestone 3
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories input`

## Overview

Input and bindings turns what the player's hands do on a keyboard, a mouse or a controller into named actions that every other system reads; no other system reads a key, a button or a stick (GDD Overview). That single rule is what lets the player rebind anything, lets every prompt show the right button, and lets controller and keyboard be equals.

ADR-0009 builds it as our own layer over raw events: no `InputMap`, and the engine's `ui_*` actions never act, because `InputReader` buffers every event and marks it handled. The one exception is Text entry, where keys other than confirm and back pass to the kit's single `LineEdit` for IME, caret and paste. Once a frame, first in `f2_input`, `read_input` drains the buffer in arrival order under the live context from Game flow and stamps each press, release and cancel with the interface clock. Device kind is taken from the event's class and the 4.7 device constants, never `device == 0`. Bindings and knobs are ADR-0007 data; Settings holds the saved binding rows and hands them over at Boot stage 6.

Risks: Knowledge risk is HIGH: 4.5 moved gamepads to SDL3, 4.6 split mouse focus from keyboard and gamepad focus, 4.7 added the device-id constants. ADR-0009's validation list (1 to 31) is the test plan; part of TR-input-021 (no temporary made and freed inside a frame) can only be held at code review (traceability, Known Gaps).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0009: Input | Our own action layer over raw events: one `_input` buffers, `read_input` first in `f2_input` stamps on the interface clock; contexts from Game flow; bindings are data | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-input-001 | Keyboard+mouse and controllers read, no touch; device kind taken from the event's class, never `device == 0` (4.7 device ids) | ADR-0009 ✅ |
| TR-input-002 | Systems read named actions, never keys; the action list is data | ADR-0009 ✅ |
| TR-input-003 | Contexts; live context from Game flow's top mode, applied at the next input step; held inputs go Waiting on a change, `navigate` included; only `move`, `look`, `scroll` read held inputs at once | ADR-0004, ADR-0009 ✅ |
| TR-input-004 | Default bindings as data; two slots per action per device kind; reserved inputs outside the slots | ADR-0009 ✅ |
| TR-input-005 | Run-time rebinding with rule 7's checks (clash swap, refused swap, essentials, no typing key on `delete`); Capture with `capture_timeout` on the interface clock, multi-direction capture applied whole | ADR-0009 ✅ |
| TR-input-006 | Active device by formula 7 (`switch_stick_min`, `switch_mouse_min`, `switch_window`); unchanged during Capture | ADR-0009 ✅ |
| TR-input-007 | Pointer position given to the interface in units; hidden or shown by active device and context | ADR-0009, ADR-0011 ✅ |
| TR-input-008 | Stick dead zone and response curve computed by our code from raw axes; mouse raw | ADR-0009 ✅ |
| TR-input-009 | Repeating `navigate` on the interface clock; four directions, vertical on a tie, `repeat` flag | ADR-0009 ✅ |
| TR-input-010 | Hold or toggle per held action (player option) | ADR-0009 ✅ |
| TR-input-011 | Default keyboard bindings by physical key position; prompts show the letter the player's layout prints | ADR-0009 ✅ |
| TR-input-012 | `move` length at most 1, keys and stick compared never added; `look` rate and distance kept apart | ADR-0009 ✅ |
| TR-input-013 | Read every drawn frame; press and release in one frame both delivered; every event stamped on the interface clock and delivered in arrival order; no delay added | ADR-0004, ADR-0009 ✅ |
| TR-input-014 | Focus loss and active-controller loss release held actions as cancelled and are announced to Game flow; on return held keys and buttons are Waiting, sticks count at once; the X11 held-key limit accepted | ADR-0004, ADR-0009 ✅ |
| TR-input-015 | Adding an action is a data row plus a context entry | ADR-0009 ✅ |
| TR-input-016 | Vibration passed on for other systems, gated by pad ability and the player's on/off and strength | ADR-0009 ✅ |
| TR-input-017 | At most 0.2 ms a frame (proposal) | ADR-0013 ✅ |
| TR-input-018 | Tests feed synthetic events and a fixed interface clock; no device needed | ADR-0004, ADR-0009 ✅ |
| TR-input-019 | Bindings stored by Settings with the options, never in a save; a file that cannot be read, with no older copy that can, gives defaults and one notice; an entry naming a missing action is dropped, the rest kept | ADR-0009 ✅ |
| TR-input-020 | In Text entry the field owns every key except those bound to `confirm`/`back` and Tab, Shift+Tab, Up, Down, Page Up, Page Down; `delete`'s keyboard slots fixed to Backspace and Delete and not offered for rebinding; on a pad `delete` is an action | ADR-0009, ADR-0011 ✅ |
| TR-input-021 | Steady state: no new allocation after the first frame, each device read once a frame, no event when nothing changed | ADR-0009, ADR-0013 ✅ |

**Requirements covered by Accepted ADRs**: 21 / 21

### Untraced Requirements

None.

## Blocked Parts

None. The manifest marks nothing in this module Blocked.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/input-and-bindings.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Readers' tests use `ScriptedInputActions`; Input's own tests feed synthetic events with a fixed interface clock and no device
