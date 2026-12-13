# Story 007: ScriptedInputActions publishes scripted events and signals only at the next read_input

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`tests/support/fakes/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every reader of input (Hero actions, Movement, the kit, HUD, Game flow's handlers) tests against `ScriptedInputActions`, never a device (TR-input-018). It must behave like the real system's frame: nothing appears until `read_input`, which clears the last frame first.

**GDD**: `design/gdd/input-and-bindings.md` (Dependencies; tests)
**Requirement**: `TR-input-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: `ScriptedInputActions extends InputActions`: `press`, `release`, `cancel`, `fire_navigate`, `set_move`, `set_look`, `set_scroll`, `set_device`, `set_context`, `set_pointer`, `set_bound`, typed `queue_*` per signal; scripted events and signals appear only at the next `read_input`, which clears the last frame's events, publishes the queued ones in queue order, updates `is_down` and `pressed_at`, then emits the queued signals (Key Interfaces; Guideline 9).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: readers' tests use `ScriptedInputActions`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 12:*

- [ ] **GIVEN** a `ScriptedInputActions` with a press of `attack` at stamp 0.0125 and a queued `focus_lost`, **WHEN** a listener watches before and after `read_input`, and `read_input` runs again with nothing queued, **THEN** nothing is visible or emitted before the first `read_input`; after it, `events` holds the press with stamp exactly 0.0125 and order 0, `is_down(&"attack")` is true, and `focus_lost` was emitted once inside `read_input`; the second `read_input` clears `events` and emits nothing; and no signal is emitted by name string.

---

## Implementation Notes

- File `tests/support/fakes/scripted_input_actions.gd`; it lives in tests only and extends the real `InputActions` base so the two cannot drift.

---

## Out of Scope

- `RecordingInputRequests` (the kit's double): story 024 or the kit's epic.

---

## Files

- `tests/support/fakes/scripted_input_actions.gd`
- `tests/unit/input/input_scripted_actions_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_scripted_actions_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_scripted_actions_test.gd`, 7 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`
- Unlocks: readers' first stories in other epics (title screen, interface kit, HUD, Hero actions, Movement)

---

## Completion Notes

- Seen failing before the fake was extended: `SCRIPT ERROR: Invalid call. Nonexistent function 'set_move' in base 'RefCounted (ScriptedInputActions)'.` (input_scripted_actions_test.gd:113).
- `tests/support/fakes/scripted_input_actions.gd` now has press, release, cancel, fire_navigate, set_*, typed queue_* (each holds a typed emit, no emit by string), set_printed_key, set_capture_state, set_any_meaningful_input. `queue(name)` kept as a thin dispatcher to the typed methods for `FlowRig`. A `navigate` fire does not make `is_down(&"navigate")` true.
- Callers (ui_focus_navigate_test, flow tests) pass.
