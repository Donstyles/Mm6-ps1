# Epic: Input and bindings

> **Layer**: Foundation
> **GDD**: design/gdd/input-and-bindings.md
> **Architecture Module**: `src/input/` (`InputReader`, the only `_input`; `InputSystem`; bindings; vibration; `ScriptedInputActions` for tests)
> **Milestone**: 1 (Technical setup): the title is driven by keyboard, mouse and controller. Controller play in a fight is judged at Milestone 3
> **Status**: Ready
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 34 stories (see Stories below)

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

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [Every input has one code and one text form, and its device kind comes from the event's class](story-001-input-codes-and-device-from-class.md) | Logic | In Review | ADR-0009 |
| 002 | [Input's three data files are checked at load, and bad defaults refuse the actions file](story-002-input-data-is-checked-at-load.md) | Logic | In Review | ADR-0009, ADR-0007, ADR-0015 |
| 003 | [The shipped input files load clean and give every action exactly its default inputs](story-003-shipped-input-data-matches-the-tables.md) | Integration | In Review | ADR-0009, ADR-0007 |
| 004 | [InputReader buffers every event, marks it handled, and hands frame k exactly the events pushed in frame k](story-004-input-reader-buffers-every-event.md) | Integration | In Review | ADR-0009, ADR-0005, ADR-0004 |
| 005 | [read_input delivers a press and a release in one frame, every wheel notch, and same-frame presses in arrival order](story-005-read-input-delivers-every-event-in-order.md) | Logic | In Review | ADR-0009, ADR-0004 |
| 006 | [The player's saved binding rows are checked and applied at construction; a bad row is dropped and the rest kept](story-006-saved-binding-rows-are-applied.md) | Logic | In Review | ADR-0009, ADR-0015, ADR-0007 |
| 007 | [ScriptedInputActions publishes scripted events and signals only at the next read_input](story-007-scripted-input-actions-for-readers.md) | Logic | Complete | ADR-0009, ADR-0004 |
| 008 | [An action with two inputs held reports one press at the first and one release at the last](story-008-two-inputs-one-press.md) | Logic | Complete | ADR-0009 |
| 009 | [The live context follows Game flow's top at the next input step, and a held action is cancelled and waits on a change](story-009-contexts-and-rule-17-cancel.md) | Logic | Complete (all clauses closed; run /story-done) | ADR-0009, ADR-0004 |
| 010 | [Blocked and Watching fire nothing, and nothing pressed there fires afterwards](story-010-blocked-and-watching-discard-presses.md) | Logic | Complete | ADR-0009, ADR-0004 |
| 011 | [The stick dead zone and response curve give the GDD's worked values](story-011-stick-dead-zone-and-curve.md) | Logic | Complete | ADR-0009 |
| 012 | [A trigger or stick direction is a button with separate press and release points, even inside one frame](story-012-analog-pull-as-a-button.md) | Logic | Complete | ADR-0009 |
| 013 | [move is never longer than 1, keys and stick compared not added, and the last key pressed wins](story-013-move-is-never-longer-than-one.md) | Logic | Complete | ADR-0009 |
| 014 | [look gives a stick rate and a raw mouse distance, kept apart, inverted per device and never smoothed](story-014-look-rate-and-distance-kept-apart.md) | Logic | Complete | ADR-0009 |
| 015 | [The active device switches on a real press or a deliberate move, by formula 7, and never during Capture](story-015-active-device-switches-by-formula-7.md) | Logic | In Review | ADR-0009 |
| 016 | [navigate fires in four directions and repeats on the interface clock, at most once a frame](story-016-navigate-repeats-on-the-interface-clock.md) | Logic | In Review | ADR-0009, ADR-0004 |
| 017 | [The pointer is Looking, Free, Hidden or Let go, and Input alone sets the mouse mode through InputHost](story-017-pointer-states-and-mouse-mode.md) | Logic | In Progress (Validation 26 by hand is open) | ADR-0009, ADR-0011 |
| 018 | [When Game flow moves from an Exploring mode to a Menu mode, the pointer frees and Exploring actions stop in that frame](story-018-pointer-follows-game-flow-modes.md) | Integration | In Review | ADR-0009, ADR-0004 |
| 019 | [A held action set to toggle stays down until pressed again, and a context change cancels it](story-019-hold-or-toggle-per-action.md) | Logic | Complete | ADR-0009, ADR-0015 |
| 020 | [Losing focus cancels what is held and lets the pointer go; on return held keys wait and sticks count at once](story-020-focus-loss-cancels-and-waits.md) | Logic | In Progress | ADR-0009, ADR-0004 |
| 021 | [Losing the active controller cancels its held actions and is announced; on its return held buttons wait](story-021-controller-loss-and-return.md) | Logic | In Progress | ADR-0009 |
| 022 | [Default keys are bound by physical position, and prompts show the letter the player's layout prints](story-022-keys-by-position-prompts-by-printed-letter.md) | Logic | In Progress | ADR-0009 |
| 023 | [A rebind swaps a clash, refuses what rule 7 forbids, and resets per device](story-023-rebinding-keeps-rule-7.md) | Logic | Complete | ADR-0009 |
| 024 | [Capture takes the next input of the slot's device, times out on the interface clock, and applies a four-way capture whole](story-024-capture-takes-the-next-input.md) | Logic | Complete | ADR-0009 |
| 025 | [An action added by another system as a data row is listed, rebindable, and swaps on a clash](story-025-a-new-action-is-a-data-row.md) | Logic | Complete | ADR-0009 |
| 026 | [In Text entry typing keys pass to the field, and only confirm, back and the navigation keys are Input's](story-026-text-entry-passes-typing-keys.md) | Logic | Complete | ADR-0009, ADR-0011 |
| 027 | [Driven by the engine, keys type into the kit's field and Enter fires confirm, not the field's own submit](story-027-text-entry-with-the-kit-field.md) | Integration | Ready | ADR-0009, ADR-0011 |
| 028 | [Vibration is passed on only to a pad that can, with the option on, at the option's strength, and stops on time](story-028-vibration-is-gated.md) | Logic | Ready | ADR-0009 |
| 029 | [In steady state Input keeps nothing new, reads each device once a frame, and sends nothing when nothing changed](story-029-steady-state-allocates-nothing.md) | Logic | Complete | ADR-0009, ADR-0013 |
| 030 | [The ban check finds every planted read of a device outside Input and passes a clean tree](story-030-input-ban-checks.md) | Integration | Complete | ADR-0009 |
| 031 | [Input's step averages under 0.2 ms a frame on the reference machine (advisory)](story-031-input-step-within-its-budget.md) | Integration | Ready | ADR-0013, ADR-0009 |
| 032 | [With real Game flow and Hero actions, a focus loss during a held attack completes no act and pauses next frame](story-032-cancelled-is-no-release-in-play.md) | Integration | Ready | ADR-0009, ADR-0004 |
| 033 | [Moving, turning and attacking at once all count in the same frame](story-033-move-turn-and-attack-in-one-frame.md) | Integration | Ready | ADR-0009, ADR-0004 |
| 034 | [Defeat's Watching phase fires only the system menu, and its Menu phase frees the pointer without a held Enter confirming](story-034-defeat-phases-switch-context.md) | Integration | Ready | ADR-0009, ADR-0004 |
| 035 | [Each frame Input lists the pointer's button presses and releases, in order, for the kit](story-035-pointer-button-events-for-the-kit.md) | Logic | Complete | ADR-0009 |

Build order is the numbering; boot story 010 needs 001 to 006 (with settings stories 001 to 005 first). Each story names its milestone: 013, 014, 019 and 031 are Milestone 2; 028 and 032 to 034 are Milestone 3; the rest Milestone 1. Choices made under the owner's standing leave ("You decide. Strong foundation.") by `/create-stories` on 2026-12-13:

- **Granularity.** `story_granularity: fine` read as one behaviour a story with one criterion; where several GDD criteria prove the same code (one formula, rule 7, Capture), the one criterion names them all as its cases, so 56 GDD criteria and 31 ADR Validation items fit 34 stories.
- **Left to other epics.** Input AC-39 (hero-actions; the same test as its AC-15), AC-40 (the kit's prompts) and AC-41 (the bindings screen): interface-kit or title-screen epics. Validation 21's name check and wire check: boot and events-and-wiring.
- **Waiting on the GDD.** AC-17's real-layout case waits on the GDD's first open question; story 022 builds and tests the mechanism, Validation 22 is by hand.
- **Manual items.** Validation 22 to 29 are recorded by hand in `production/qa/evidence/` inside stories 017, 020, 021, 022, 027 and 028, which stay open until run.
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached (the run was a subagent with no Agent tool); each story's QA Test Cases point to `/qa-plan`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/input-and-bindings.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Readers' tests use `ScriptedInputActions`; Input's own tests feed synthetic events with a fixed interface clock and no device
