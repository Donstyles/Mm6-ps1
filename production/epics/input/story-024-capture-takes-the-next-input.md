# Story 024: Capture takes the next input of the slot's device, times out on the interface clock, and applies a four-way capture whole

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** defaults, **WHEN** the GDD's capture cases are run (AC-12: a pad button at 2 s ignored, Capture ends 5 s after it started with nothing bound, Esc ends another at once; AC-25: Capture asked in Exploring is refused with a log line; AC-52: a base change to Exploring ends Capture as cancelled in that frame; AC-60: I, K, J, L into `move`'s second keyboard slot applied whole, U, O then Esc leaving it unchanged, mouse travel refused with a message while Capture goes on, I, K, J, L on `look` giving rates (1, 0) and (0.707, -0.707); AC-61: `navigate` takes I, K, J, L and refuses the mouse, `delete`'s keyboard slots are not offered and refused `FIXED`, `look` captures the mouse only after one still frame), **THEN** each gives exactly the GDD's result.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-023-rebinding-keeps-rule-7.md`, `production/epics/input/story-016-navigate-repeats-on-the-interface-clock.md`
- Unlocks: None

### Carried in from story 023 (2026-12-13)

Capture applies through `InputSystem.set_slot` (whole at once or refused). `input_requests.gd` is created here (with story 026). AC-61's X on `delete` is refused as TYPING_KEY by ADR-0009's order (lead ruling, story 023).
