# Story 014: A close request begins closing in the frame it is read, in any mode, and abandons Loading's tasks

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Closing is never refused and never waits (rule 19). Game flow reads the close request first in F0, emits `closing_began`, records the exit wish through the existing `AppExit` base (`src/core/frame/app_exit.gd`, unchanged) and applies nothing more; App's `close_if_asked`, last in `f7_between` (Boot story 012), tears down and quits. This story is the Game flow half Boot story 012 depends on. Tests use the existing fake `tests/support/fakes/recording_app_exit.gd`.

**GDD**: `design/gdd/game-flow.md` (rules 11b, 18, 19; AC-21)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 3 step 1a: if `AppExit.close_requested()` is newly true, begin closing; b to e are skipped. Decision 8: beginning to close emits `closing_began`, calls `AppExit.exit_after_frame()` once, applies nothing more; `step_loading` calls `abandon()` on each begun task (current first, then newest first) and runs no slice; F1 to F7 run as normal. `quit_game()` from F2 does the same and abandons Loading's begun tasks itself. Requests after closing began get answers and are never applied.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The window notification arrives between `_process` calls (P6); App records it (done, Boot story 009). Validation 19 (Windows, macOS) is the QA lead's on real machines.

**Control Manifest Rules (Foundation)**:
- Required: `auto_accept_quit = false`; `_notification` only sets the AppExit flag. (ADR-0004 D8; built in Boot story 009)
- Required: in f7_between a module only records; `App.close_if_asked` is last in F7. (ADR-0004 D2, D8)
- Forbidden: F7 announcing anything a screen shows. (ADR-0004 G8)

---

## Acceptance Criteria

*From ADR-0004 Validation 14 and GDD AC-21:*

- [x] **GIVEN** Loading running a recording leave task (done) and a task holding a fake threaded load (begun), with a change accepted last frame, **WHEN** the fake `AppExit` reports a close request before the next frame, **THEN** in that frame no slice runs, each begun task gets one `abandon` (current first, then newest first), last frame's accepted change is not applied, `closing_began` is emitted once and `exit_after_frame` called once, and every phase through `f7_between` runs; **AND** `quit_game()` called from an `f2_input` step does the same; **AND GIVEN** each of Boot, Loading, Exploring and Pause on top in turn, closing begins in the frame the request is read.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 3 and 8:*

- "Newly true": keep `_closing` and act once.
- `quit_game()` is public on `GameFlow` (Key Interfaces) and is what `ModeChoices`' `quit` calls (story 031).
- The fake threaded load is a `RecordingLoadingTask` whose `run_slice` returns WORKING; the test checks it was abandoned and never sliced in the closing frame.
- A test may run Game flow with a real `FrameLoop` and a recording `f7_between` step standing in for `close_if_asked`.

---

## Out of Scope

- `App.close_if_asked`, teardown and `quit()`: `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`.
- What Save and load writes in F7 on closing: ADR-0003 (Proposed), Blocked.

---

## Files

- `src/flow/game_flow.gd`
- `tests/integration/flow/flow_closing_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_closing_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh flow_closing`, 8 tests)

**Seen failing first (test-first):** with `begin_closing_if_asked` and `quit_game` as empty stubs, the
suite ran 1 passed, 7 failed. Failing line: `line 89: expected Array[String](["load:abandon",
"leave:abandon"]), got Array[String](["load:run_slice"])`, and `line 91: expected 1, got 0`
(`closing_began`). Then the code was written. Test-side finding: `quit_game()` from F2 follows an F0
that already sliced, so that frame's log is `run_slice, abandon, abandon`.

**Close proof:** `tests/integration/app/app_closing_probe.gd` no longer stands in for Game flow; the
second process sends the window close request and the real Game flow step exits it with code 0, no
ERROR line (`app_closing_test`).

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-013-launch-leaves-boot-for-title-or-loading.md`, `production/epics/frame-loop-and-modes/story-012-loading-runs-one-slice-a-frame.md`
- Unlocks: `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`

**Ruling, 2026-12-13 (lead):** the builder had `quit_game` refuse with a fault during an
announcement. That breaks rule 19 ("never refused"). Now a quit asked by a listener during an
announcement is kept, and the next F0 close step begins closing, the same way as the window's
request. Test `test_quit_game_asked_while_announcing_is_kept_and_begins_closing_at_the_next_f0`
was seen failing first ("line 215: the quit is not refused with a fault expected 0, got 1"),
then passing. 461 tests pass.
