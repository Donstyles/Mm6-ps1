# Story 027: In F0 the answers to a change run before Loading's slice, which sees Loading in force

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow with `FrameLoop` and the `Deferrer`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A slice (an unload among them) must see this frame's level with Loading in force and the world stopped, and no answer to an announcement may run against a world a slice has just refilled. The drain between `apply_pending` and `step_loading` guarantees both.

**GDD**: `design/gdd/game-flow.md` (rules 8, 18)
**Requirement**: `TR-flow-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Decision 3: `apply_pending`, drain, `step_loading` (one fault if the Deferrer's `pending()` is not 0), drain. ADR-0006 Decision 7 (F0) and Validation 16.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: F0 runs `apply_pending`, drain, `step_loading`, drain. (ADR-0004 D3)
- Forbidden: code in F0 adding a step value to anything. (ADR-0004 G6)

---

## Acceptance Criteria

*From ADR-0004 Validation 9 and ADR-0006 Validation 16:*

- [ ] **GIVEN** a real `FrameLoop` and `Deferrer`, Exploring on top, a recording listener on `mode_changed` that defers an answer, and a recording task, **WHEN** Loading is asked for with that task, **THEN** in the F0 that applies Loading the deferred answer runs before the task's `begin` and first slice, the slice reads Loading on top, and that frame's world step is 0; **AND WHEN** a test step defers one call into the queue just before `step_loading` (bypassing the drain), **THEN** one fault is logged.

---

## Implementation Notes

*Derived from ADR-0004 Decision 3:*

- The planted pending call uses a test-only `f0_modes` step registered between Game flow's two steps; registration order is the test's, not Boot's.

---

## Out of Scope

- Story 028 to 030: stall, failure and abandon.

---

## Files

- `src/flow/game_flow.gd`
- `tests/integration/flow/flow_f0_order_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_f0_order_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/integration/flow/flow_f0_order_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-012-loading-runs-one-slice-a-frame.md`, `production/epics/frame-loop-and-modes/story-011-announcements-in-rule-20-order.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-028-loading-stall-notice.md`

## Completion Notes

Seen-failing (before code; the drain already existed, so only the fault half failed): `FAIL flow_f0_order_test.gd::test_a_call_pending_when_the_slice_begins_is_one_fault  line 121: expected 1, got 0`. The order test passed at once, so the F0 drain in `src/core/frame/frame_loop.gd` was removed on purpose: `FAIL ...test_the_answer_runs_before_the_first_slice_which_sees_loading_in_force  line 114: expected ["answer:exploring", "answer:loading", "begin", "slice:loading:2"], got ["answer:exploring", "begin", "slice:loading:2", "answer:loading"]`; the drain was restored (git diff of that file is empty). Code: `GameFlow.step_loading` logs one fault when `Deferrer.pending()` is not 0.
