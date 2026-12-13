# Story 029: A failed task goes to Title with a message, or offers try again from the first task, never the leave

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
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
**ADR Version**: 2026-12-12, amended 2026-12-13 (Amendment B: `TopState.message_key`)
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a `LoadingTask` has `begin` (repeatable), `run_slice` and `abandon`; leave tasks are never retried. (ADR-0004 D4)
- Required: rule 18's message travels only as `TopState.message_key`: set on the change a Loading failure causes, `&""` on every other `TopState`. (ADR-0004 amendment 2026-12-13)

---

## Acceptance Criteria

*From ADR-0004 Validation 7 and GDD AC-20 (failure) and AC-36:*

- [ ] **GIVEN** a Loading run of one recording leave task and two tasks, the second of which fails once, and no Title row, **WHEN** it fails, **THEN** each begun task gets one `abandon`, newest first, the `failure` Notice (`try_again`, `quit`) is on top next frame over Loading; **WHEN** `try_again` is chosen, **THEN** the Notice is left, Loading is still the base mode with no other stack change, the first of `tasks` begins again, and the leave task began once in all; **AND GIVEN** a Title row, a failure or a `give_up` on the stall notice puts Title on top next frame with the failing task's text key.

---

## Implementation Notes

*Derived from ADR-0004 Decision 4:*

- `quit` here calls `quit_game()` (story 014); story 031 covers every choice row.
- **Technical director note, 2026-12-13.** "With the failing task's text key" in the criterion is observed as `TopState.message_key` (ADR-0004 amendment B; no record named a carrier before): on the `TopState` of the change that puts Title on top, in its `top_changed` and in `top()`; on the `failure` Notice's `TopState` when there is no Title row; `&""` on the next change's `TopState` (after `try_again`, Loading on top carries none). A task key of `&""` gives `sys.flow.load_failed`; `give_up` gives `sys.flow.load_given_up`. This story adds the field to `src/flow/top_state.gd` and those two keys, with a writer's `note`, to `assets/text/en/sys.json`. Assert all of it in the test (amendment Validation 7a).
- What this story does not do: show the message. Game flow's half ends at `message_key`. The title showing it is a title-screen story not yet written (ADR-0004 amendment B: Title's owner reads `top().message_key` when its screen opens); the kit drawing it in the `failure` notice belongs with the kit's notice screen.

---

## Out of Scope

- Story 030: failures in `leave_tasks` and the overflow (the overflow's key, `sys.flow.play_unsound`, is 030's).
- Showing the message on the title or in the notice (see Implementation Notes).

---

## Files

- `src/flow/game_flow.gd`, `src/flow/top_state.gd` (`message_key`)
- `assets/text/en/sys.json` (`sys.flow.load_failed`, `sys.flow.load_given_up`)
- `tests/unit/flow/flow_loading_failure_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_loading_failure_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_loading_failure_test.gd` passes under `bash tests/run.sh`.

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-028-loading-stall-notice.md`, `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`

## Completion Notes

Seen-failing (before code): `SCRIPT ERROR: Invalid access to property or key 'message_key' on a base object of type 'RefCounted (TopState)'` and `FAIL ...test_a_choice_not_offered_is_refused_with_one_fault  line 116: expected true`. Built: `TopState.message_key`, `failure` notice, try again (`_restart_run`), keys in `assets/text/en/sys.json`. Fake: `FailingOnceLoadingTask`. Note: `flow_records_test` field table gained `message_key`.
