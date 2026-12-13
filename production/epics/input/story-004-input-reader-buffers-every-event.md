# Story 004: InputReader buffers every event, marks it handled, and hands frame k exactly the events pushed in frame k

> **Epic**: Input and bindings
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`InputReader` is the only `_input` in the game: it copies every event into a buffer and marks it handled, so the engine's `ui_*` actions never act and no other node sees a key (Decision 2). Focus out and in are noted in the same buffer, in arrival order. App adds it at Boot stage 6 (boot story 010), `setup` before `add_child`.

**GDD**: `design/gdd/input-and-bindings.md` (rule 16)
**Requirement**: `TR-input-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0005: State and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: `InputReader extends Node`: `setup(logger)`, `push_event`, `push_focus`, `take(out: RawBatch)` copies and empties the buffer, `set_key_passthrough`, `_input` marks every event handled except Text entry pass-through, `_notification` for `WM_WINDOW_FOCUS_OUT`/`_IN`; never `flush_buffered_events` or accumulation off (ADR-0009 Decision 2).
**ADR Version**: ADR-0009 2026-12-13; ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Event buffering and focus notes (4.6 split mouse focus from keyboard and pad focus); `APPLICATION_FOCUS_*` avoided (16 frames late). Probe A: `parse_input_event` arrives before the next `_process`.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `InputReader` is the only `_input`; it buffers events and marks them handled. (ADR-0009 D2)
- Forbidden: `flush_buffered_events`, `use_accumulated_input`. (ADR-0009 D2)
- Required: a Node takes its dependencies in `setup(...)` before `add_child`. (ADR-0005 D2)

---

## Acceptance Criteria

*From ADR-0009 Validation 14:*

- [x] **GIVEN** a stepped loop (`run_frames`) with `InputReader` and `InputSystem`, **WHEN** events and a focus note are pushed with `push_event` and `push_focus` in frame k and nothing in frame k + 1, **THEN** frame k's `read_input` receives them all in arrival order with frame k's stamp, frame k + 1 receives none, the buffer is empty after each `take`, and every event `_input` received was marked handled.

---

## Implementation Notes

- `src/input/input_reader.gd`, `src/input/raw_batch.gd` (`enum Note`, `reset`); buffers sized in `setup`, reused (story 029's no-allocation rule).
- The `InputSystem` used here can be the minimal one story 005 completes; build the two together if simpler.

---

## Out of Scope

- Story 026: Text entry pass-through.
- Story 005: what `read_input` makes of the batch.

---

## Files

- `src/input/input_reader.gd`, `src/input/raw_batch.gd`
- `tests/integration/input/input_reader_frames_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_reader_frames_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/input/story-001-input-codes-and-device-from-class.md`; the frame loop's `run_frames` and `f2_input` (frame-loop-and-modes epic)
- Unlocks: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`

---

## Implementation Notes (partial, 2026-12-13)

- Built and tested (`tests/unit/input/input_reader_test.gd`): `RawBatch`, `InputReader` (`setup`, `push_event`, `push_focus`, `take`, `_input` marking handled, focus notifications). Left unticked: the acceptance criterion's frame half (frame k's `read_input` with stamps through `InputSystem`) needs `InputSystem`, `ActionEvent` and `InputActions` (story 005) and the frame loop's `f2_input` hook. `set_key_passthrough` is story 026's.

## Implementation Notes (as built, 2026-12-13)

- Frame half done: `tests/integration/input/input_reader_frames_test.gd` runs `FrameLoop.run_frames` with `InputSystem.read_input` as the `f2_input` step; frame k gets its events in arrival order with its stamp, frame k + 1 none, the buffer is empty after `take`, `_input` marks handled. The focus note is observed as `focus_lost` and `focus_regained` signals (arrival order); held buttons are not yet cancelled on focus loss (story 020). Written with the code, so not watched failing first.
