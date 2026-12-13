# Story 024: Capture takes the next input of the slot's device, times out on the interface clock, and applies a four-way capture whole

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

On the bindings screen the player presses the new input (rule 8). Capture is an overlay asked for by the kit over Menu only; it ignores the other device, ends after `capture_timeout` on the interface clock, cancels on Esc, and for `move`, `navigate` and `look` takes four directions applied at once.

**GDD**: `design/gdd/input-and-bindings.md` (rules 7, 8; AC-12, AC-25, AC-52, AC-60, AC-61)
**Requirement**: `TR-input-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `InputRequests.begin_capture` (refused, false and a log line, outside Menu); `CaptureState` phases `WAITING`, `DONE`, `CANCELLED`, `TIMED_OUT`; the timeout counts from Capture's start; the other device sets `wrong_device` without restarting the count; multi-direction capture applied whole, given up and nothing changed on Esc; a base context change ends Capture as cancelled; `capture_ended` from `read_input` (Decisions 6, 9).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: contexts and overlays follow D6. (ADR-0009 D6)
- Required: `read_input` reads time only from its `ClockView`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 6 and Input AC-12, AC-25, AC-52, AC-60, AC-61:*

- [x] **GIVEN** defaults, **WHEN** the GDD's capture cases are run (AC-12: a pad button at 2 s ignored, Capture ends 5 s after it started with nothing bound, Esc ends another at once; AC-25: Capture asked in Exploring is refused with a log line; AC-52: a base change to Exploring ends Capture as cancelled in that frame; AC-60: I, K, J, L into `move`'s second keyboard slot applied whole, U, O then Esc leaving it unchanged, mouse travel refused with a message while Capture goes on, I, K, J, L on `look` giving rates (1, 0) and (0.707, -0.707); AC-61: `navigate` takes I, K, J, L and refuses the mouse, `delete`'s keyboard slots are not offered and refused `FIXED`, `look` captures the mouse only after one still frame), **THEN** each gives exactly the GDD's result.

---

## Implementation Notes

- `src/input/capture_state.gd`; `RecordingInputRequests` (`tests/support/fakes/`) for the kit's tests is written here.

---

## Out of Scope

- Text entry's overlay: story 026. The bindings screen: interface-kit or title-screen epic (Input AC-41).

---

## Files

- `src/input/capture_state.gd`, `src/input/input_system.gd`, `src/input/bindings.gd`
- `tests/support/fakes/recording_input_requests.gd`
- `tests/unit/input/input_capture_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_capture_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_capture_test.gd`, 16 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-023-rebinding-keeps-rule-7.md`, `production/epics/input/story-016-navigate-repeats-on-the-interface-clock.md`
- Unlocks: None

### Carried in from story 023 (2026-12-13)

Capture applies through `InputSystem.set_slot` (whole at once or refused). `input_requests.gd` is created here (with story 026). AC-61's X on `delete` is refused as TYPING_KEY by ADR-0009's order (lead ruling, story 023).

## Completion Notes

- Seen failing (test written first): `SCRIPT ERROR: Invalid call. Nonexistent function 'requests' in base 'RefCounted (InputSystem)'.` (the run exits 3). After the build all 16 passed at once.
- Built: `src/input/input_requests.gd` (abstract, all six overlay calls); `InputSystem.requests()` (a fresh adapter each call, so no reference cycle); Capture as an overlay granted over Menu only, live from the next `read_input`, which calls `set_capture_live(true)` and `(false)` at its end. A reserved input of either device cancels; the other device sets `wrong_device` without restarting the count; a button action takes one input; `move`, `look`, `navigate` take four buttons in turn (two for `scroll`; a wheel notch on `scroll` takes the whole wheel), each restarting `capture_timeout`; a stick past `capture_stick_min` (formula 1's length) takes the whole stick; mouse travel past `switch_mouse_min` within `switch_window` counts only from the first still step (the start step counts when still) and is taken for `look`, refused `NOT_FOR_ACTION` with a log line elsewhere (the mouse must be still again before a second refusal). An input given to an earlier direction is refused `REPEATED_DIRECTION`. Every part goes through `InputSystem.set_slot` at once (whole or refused); then `capture_ended(state)` from that `read_input`, back to Menu by rule 17 so the captured input is Waiting. A base change ends Capture as CANCELLED in that frame. `capture_state(out)` copies the live record. `Bindings` gains `input_fault` (shared with `set_slot`'s checks), `is_reserved`, `has_action`, `buttons_per_slot`.
- `tests/support/fakes/recording_input_requests.gd` (RecordingInputRequests) for the kit's tests. `InputRig` gains `log_sink` and `logged(part)`.
- Choices for a lead: (1) a `set_slot` refused at the end of a four-button capture ends Capture as DONE with `result` REFUSED (old slot whole), not as a refusal that waits on. (2) A reserved input from either device cancels, not only the slot's device. (3) `direction` is 1 at the start of a capture on an axis action (a stick may still be taken whole), 0 for a button action. (4) `begin_capture` refuses `delete`'s keyboard slots (AC-61 "not offered"); the kit has no query to grey them out other than `Bindings.FIXED_KEYS_ACTIONS`. (5) For a button action a stick direction is taken at `stick_press` (formula 5's pull), not `capture_stick_min`; untested.
- Manual record (open): on a real machine, Capture of `look` from a mouse click on the slot does not capture the clicking hand's travel; a real pad's button during a keyboard Capture shows the expected-device message (the kit's screen, interface-kit epic).

### Lead rulings (2026-12-13, after the build)

1. A four-button capture whose final `set_slot` is refused ends DONE with a REFUSED result and the old slot whole: accepted.
2. A reserved input from either device cancels Capture: accepted (a reserved input is the player's way out, whatever the device).
3. `direction` starts at 1 for axis actions and 0 for button actions: accepted.
4. The kit needs a query for which slots it may offer: a small public `InputSystem.capturable(action, device, slot) -> bool` is owed to the next input story that touches the bindings screen (carried to story 027).
5. A button action takes a stick direction at `stick_press`: accepted; its test is owed (carried to story 027).
6. `InputReader.takes(event)` is approved; dated note in ADR-0009.
7. Kp Enter: the data follows the ADR. `assets/data/input/input_actions.json` gains Kp Enter on `confirm`'s keyboard defaults (carried to story 027).
