# Story 015: The level in force is the most stopped level on the stack, and Stopped when the stack is empty

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Three pause levels (Running, Staged, Stopped), and one level in force: the most stopped of every mode on the stack (formula 1). Every clock and every "while the world is not Running" rule reads from it.

**GDD**: `design/gdd/game-flow.md` (rule 4; formula 1; AC-04, AC-26)
**Requirement**: `TR-flow-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5 step 4: `level` is the one applied in this frame's F0 (formula 1; an empty stack gives Stopped). Decision 9: `apply_pending` works out the level after the stack changes. `ClockView.level_in_force()` from F2 to F7 is this frame's level; in F0 it is last frame's.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: use `world_running()` and `level_in_force()` for their distinct questions; F0 sees last frame's clock values. (ADR-0004 D5)
- Guardrail: Game flow 0.05 ms. (ADR-0013 D4 row 2)

---

## Acceptance Criteria

*From GDD AC-04 and AC-26:*

- [ ] **GIVEN** Exploring alone, **THEN** the level in force read in `f2_input` is Running; **WHEN** a Staged test overlay is entered, **THEN** Staged; **WHEN** Pause is entered over it, **THEN** Stopped; **WHEN** Pause is left, **THEN** Staged; **WHEN** the Staged overlay is left, **THEN** Running; **AND GIVEN** a planted fault that leaves the stack empty, **THEN** the level in force is Stopped and the fault is logged once.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 5 and 9:*

- `ClockView.Level` is ordered (RUNNING 0, STAGED 1, STOPPED 2), so formula 1 is the max over the stack.
- The empty-stack fault is planted through a test fixture of rows that lets the base be left, since no shipped row allows it; it is not a code path a real request reaches.

---

## Out of Scope

- Story 016: what each level does to the clocks.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_level_in_force_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_level_in_force_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-011-announcements-in-rule-20-order.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-016-stopped-and-staged-hold-their-clocks.md`

## Implementation Notes (built)

Built: `_hold_level_for_empty_stack` in `GameFlow._advance` reads Stopped for an empty stack and logs one fault (not at start-up). Level for Running, Staged and Stopped stacks was already right; tests added. Planted fault: the test clears `_flow._stack` (no shipped row lets the base be left, and `leave` is story 022).
Seen failing: `FAIL tests/unit/flow/flow_level_in_force_test.gd::test_an_empty_stack_reads_stopped_and_the_fault_is_logged_once` / `line 90: expected 2, got 0` / `line 92: expected 1, got 0`.
CLOSED (story 022): `test_leaving_pause_over_a_staged_overlay_makes_the_level_staged` and `test_leaving_the_staged_overlay_makes_the_level_running` added to `flow_level_in_force_test.gd`. Seen failing: mutation (`_apply_leave` no longer pops the stack) gave `FAIL ...::test_leaving_pause_over_a_staged_overlay_makes_the_level_staged` / `line 83: expected 1, got 2` and `FAIL ...::test_leaving_the_staged_overlay_makes_the_level_running` / `line 72: staged expected 0, got 1`. Code restored.
