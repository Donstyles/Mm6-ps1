# Story 028: A Loading with no progress for loading_stall_time raises the stall notice while its tasks go on

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A load that reports nothing for 30 s offers the player a way out without stopping the work: the stall notice is a Game flow Notice over Loading, with "keep waiting" and "give up". Slices go on under it.

**GDD**: `design/gdd/game-flow.md` (rule 18; formula 5; AC-20 stall case)
**Requirement**: `TR-flow-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 4 Stall (formula 5): if `clocks.interface_time() - last_progress_time >= loading_stall_time`, Game flow raises the stall notice; "keep waiting" resets the count; slices go on under the notice; if the last task finishes under it, Loading ends when the notice is left. Decision 9: `top()` carries `notice_kind` `stall` and its two choices.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: tasks run in F0 and read `interface_time()`, never a step value. (ADR-0004 D4)

---

## Acceptance Criteria

*From GDD AC-20 (stall) and ADR-0004 Validation 6 (second part):*

- [ ] **GIVEN** Loading with a task that returns WORKING every frame and `loading_stall_time` 30, **THEN** no notice is on top after 29 s of interface time and the stall Notice (`notice_kind` stall, choices `keep_waiting`, `give_up`) is on top the frame after 30 s, while the task keeps getting one slice a frame; **WHEN** `keep_waiting` is chosen, **THEN** the notice is left and appears again 30 s later; **AND GIVEN** the task reports DONE while the notice is on top, **THEN** Loading ends only on the frame after the notice is left.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 4 and 9:*

- Choosing goes through `ModeChoices` (story 031); until that story, the test uses the same adapter, built here with only the `stall` row.

---

## Out of Scope

- `give_up`: stories 029 (in `tasks`) and 030 (on a leave task). The drawn notice: the kit's epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_loading_stall_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_loading_stall_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_loading_stall_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-027-f0-answers-run-before-the-slice.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-029-failed-task-title-or-try-again.md`

## Completion Notes

Seen-failing (before code): `SCRIPT ERROR: Invalid call. Nonexistent function 'mode_choices' in base 'RefCounted (GameFlow)'` and `FAIL ...test_the_stall_notice_comes_after_the_stall_time_with_two_choices_and_slices_go_on  line 35: expected at most 32.0, got 102.5`. Built: `GameFlow.mode_choices()` adapter (`_Choices`, notice rows only; Pause and Defeat choices stay story 031), `_check_stall`. A run finished under the notice ends when the notice is left (`_end_run` waits for Loading on top). Rig: `tests/support/flow_rig.gd`.
