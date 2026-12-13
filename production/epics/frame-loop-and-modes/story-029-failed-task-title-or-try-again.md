# Story 029: A failed task goes to Title with a message, or offers try again from the first task, never the leave

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

When a load fails, the player gets a way on: Title with a message, or, with no Title (the combat room), a Notice offering try again or quit. Try again re-runs the same tasks from the first, and never reaches a leave task: an unload must not run twice.

**GDD**: `design/gdd/game-flow.md` (rule 18; AC-20 failure cases, AC-36)
**Requirement**: `TR-flow-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 4: on `FAILED` (same `step_loading`) or "give up" (next F0), Game flow calls `abandon()` once per begun task of the run, current first, then newest first; a failure in `tasks` goes to Title with `failure_text_key()`, or with no Title to the `failure` Notice offering `try_again` and `quit`; "try again" abandons nothing more and restarts at the first of `tasks`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a `LoadingTask` has `begin` (repeatable), `run_slice` and `abandon`; leave tasks are never retried. (ADR-0004 D4)

---

## Acceptance Criteria

*From ADR-0004 Validation 7 and GDD AC-20 (failure) and AC-36:*

- [ ] **GIVEN** a Loading run of one recording leave task and two tasks, the second of which fails once, and no Title row, **WHEN** it fails, **THEN** each begun task gets one `abandon`, newest first, the `failure` Notice (`try_again`, `quit`) is on top next frame over Loading; **WHEN** `try_again` is chosen, **THEN** the Notice is left, Loading is still the base mode with no other stack change, the first of `tasks` begins again, and the leave task began once in all; **AND GIVEN** a Title row, a failure or a `give_up` on the stall notice puts Title on top next frame with the failing task's text key.

---

## Implementation Notes

*Derived from ADR-0004 Decision 4:*

- `quit` here calls `quit_game()` (story 014); story 031 covers every choice row.

---

## Out of Scope

- Story 030: failures in `leave_tasks` and the overflow.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_loading_failure_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_loading_failure_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-028-loading-stall-notice.md`, `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`
