# Story 012: Loading runs its tasks one at a time, one slice a frame, and ends after the last

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Loading never blocks a frame on a whole place: each task does a bounded slice in F0 while Loading is the base mode. This story builds `request_loading` and `step_loading` as a mechanism; the real place tasks are the world-structure epic's (EPIC.md Risks). The launch to Loading (story 013) and closing during Loading (story 014) both need it.

**GDD**: `design/gdd/game-flow.md` (rule 18; AC-20, the no-tasks case)
**Requirement**: `TR-flow-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 4: `request_loading(leave_tasks, tasks, then_mode, asker)`; the two lists run as one sequence, `leave_tasks` first; when a task becomes current `begin()` is called once, then its first `run_slice(clocks)` the same frame; one slice a frame of the current task only; on `DONE` the next becomes current next frame; after the last, Game flow asks for `then_mode` in that F0; with no tasks it asks in the F0 that entered Loading, so Loading ends next frame. Tasks read `interface_time()`, never a step value. Decision 3 step 3.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A slice never waits on a thread (§ 6.9); fakes only here.

**Control Manifest Rules (Foundation)**:
- Required: a `LoadingTask` has `begin` (repeatable), `run_slice` (bounded, never waits) and `abandon`; leave tasks are never retried. (ADR-0004 D4)
- Required: F0 runs `apply_pending`, drain, `step_loading`, drain. (ADR-0004 D3)
- Forbidden: code in F0 adding a step value to anything. (ADR-0004 G6)

---

## Acceptance Criteria

*From ADR-0004 Validation 6 (first part) and GDD AC-20 (no tasks):*

- [x] **GIVEN** Exploring and two `RecordingLoadingTask`s that return PROGRESSED once then DONE, **WHEN** Loading is asked for with them and then Exploring, **THEN** Loading is on top next frame, in that frame task 1 gets `begin` then one `run_slice`, each later frame exactly one `run_slice` of the current task runs, task 2's `begin` comes the frame after task 1's DONE, `begin` runs once per task, and Exploring is on top the frame after task 2's DONE; **AND GIVEN** Loading asked for with no tasks, **THEN** Loading ends on the next frame.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 3 and 4:*

- `request_loading` takes typed `Array[LoadingTask]`s; Game flow keeps the run as one list plus the index where `tasks` start (so a retry, story 029, restarts there and never reaches a leave task).
- `step_loading`'s `pending()` check is story 027; the stall, failure and abandon paths are stories 028 to 030.
- Progress (PROGRESSED or DONE) sets `last_progress_time = clocks.interface_time()`; story 028 reads it.

---

## Out of Scope

- Stories 027 to 030: the F0 drain order, the stall, failures and abandon. Real tasks: world-structure-and-loading epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_loading_slices_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_loading_slices_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-013-launch-leaves-boot-for-title-or-loading.md`, `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`

---

## Implementation Notes (as built, 2026-12-13)

- `request_loading` accepts as `request(&"loading")` does and carries the lists on the accepted change; `apply_pending` sets up the run (leave tasks then tasks, the index where `tasks` start); `step_loading` begins the current task once, runs one slice, sets `_last_progress_time` on PROGRESSED or DONE, and asks for `then_mode` (reason by itself) in the F0 of the last DONE, or of Loading's entry with no tasks.
- A plain `request(&"loading")` carries no run and ends with one fault (no mode to end into); real callers use `request_loading`.
- Test-first: all three tests failed before the code was written. Not built: stall, failure, abandon (028 to 030), the `pending()` check (027).
