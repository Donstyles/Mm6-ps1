# Story 012: Closing tears down every module in reverse in the last frame, then quits

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Closing the window is never refused and never waits on a mode (Game flow rule 19). The engine makes the safe moment narrow: in `App._exit_tree()` every child is already out of the tree and `get_tree()` is null, so teardown there runs out of the tree and prints engine errors (probe P8). So App tears down inside the last frame instead: Game flow hears the close in F0 and calls `exit_after_frame()`, the rest of the frame runs, and App's `close_if_asked`, the last `f7_between` step, tears down every built module in reverse order with everything still in the tree, then quits. `_exit_tree()` only reports.

**GDD**: `design/gdd/game-flow.md` (rule 19: closing the game; AC-21: "the game begins closing in that frame and no mode refuses")
**Requirement**: `TR-flow-012` (served: "closing never refused"; its Game flow side, AC-21 in each mode, is the frame-loop-and-modes epic's story)
*Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0005 Decision 10 (At quit): App's `AppExit` adapter records `exit_after_frame()` and does not quit at once; `App.close_if_asked(clocks)` is the last step of `f7_between`; if an exit was asked it calls `teardown()` on `Services.built` in reverse order, FrameLoop excepted, then `get_tree().quit()`; nothing runs after that frame; `App._exit_tree()` does no real work and, if `close_if_asked` did not tear down, logs one fault through `Log`. ADR-0004 Decision 8 is changed to match: App records, its last `f7_between` step tears down and quits.
**ADR Version**: ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted; ADR-0005's ADR-0003 dependency covers the save (Save and load's F7 write before this step is not built here). Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probes P7, P8: after `quit()` in `_process` the frame finishes; children get `_exit_tree` last first, still in the tree; then `App._exit_tree`, where children are out of the tree. `teardown` before `quit()` runs with them in the tree. ADR-0004 P5: nothing runs after that frame. FrameLoop is excepted because it is running the step; the engine frees it at quit and its method `Callable`s hold no reference (P4). Verify P8 again on every engine upgrade.

**Control Manifest Rules (Foundation)**:
- Required: in f7_between a module only records; `App.close_if_asked` is last in F7. (ADR-0004 D2, D8)
- Required: `teardown()` is safe to call twice and emits nothing. (ADR-0005 D10)
- Required: `auto_accept_quit = false`; `_notification` only sets the AppExit flag. (ADR-0004 D8)
- Forbidden: real work in `App._exit_tree()`. (ADR-0005 D10)
- Guardrail: one flag test a frame for `close_if_asked` (ADR-0005 Performance Implications), inside FrameLoop's 0.1 ms. (ADR-0013 D4 row 13)

---

## Acceptance Criteria

*From ADR-0005 Decision 10 (At quit) and Game flow rule 19:*

- [ ] **GIVEN** the booted game with Title on top, **WHEN** the window is asked to close, **THEN** in that same frame `close_if_asked`, registered last in `f7_between`, calls `teardown()` on every module in `built` in reverse build order except FrameLoop, with every node still in the tree, then calls `get_tree().quit()`; no later frame runs; `_exit_tree()` logs no fault; and in a run where `close_if_asked` did not tear down, `_exit_tree()` logs exactly one fault and does nothing else.

---

## Implementation Notes

*Derived from ADR-0005 Decision 10 and ADR-0004 Decision 8:*

- `App.close_if_asked(clocks: ClockView) -> void`: a step `func(clocks: ClockView) -> void`, registered at stage 12 as the last `f7_between` step, after Save and load's step when that exists. Per frame it is one flag test.
- Order inside the frame (ADR-0004 D8): Game flow reads the close flag first in F0 (step 1a), emits `closing_began`, calls `AppExit.exit_after_frame()`; F1 to F7 run as normal; then this step.
- `teardown()` emits no signal (a listener may already be torn down), so reverse order is safe.
- `_exit_tree()`: a report only; it checks a private flag set by `close_if_asked` and logs one fault if it is false.
- **Ruled 2026-12-13 (technical director; ADR-0005 review record)**: no quit seam is added to App. The real `quit()` is observed in a child engine process, as probes P7 and P8 ran. `app_closing_test.gd` runs `OS.execute("timeout", ["60", OS.get_executable_path(), "--headless", "--fixed-fps", "60", "--path", <project>, <probe scene>], out, true)`. The probe scene, `tests/integration/app/app_closing_probe.tscn`, is a test-only root that sets up App with a pre-filled `ManualClockSource`, `MemoryDataSource` and a printing `LogSink`, adds it, runs to Title, sends App `NOTIFICATION_WM_CLOSE_REQUEST`, and prints one marker line per fact (each teardown in order, the frame index of the quit, the fault count) from its own `_exit_tree`, which runs after App's. The test asserts the markers, exit code 0, no frame after the closing one, and no "ObjectDB instances were leaked" in the child's output. The child inherits the runner's throwaway `user://` (story 010). The second clause (no `close_if_asked`, one fault from `_exit_tree`) runs in-process: free App without a close and read the `RecordingLogSink`.

---

## Out of Scope

- Story 013: the clean-end proof with `WeakRef`s and the orphan count.
- Story 016: the failure screen's Quit, which runs before any FrameLoop exists.
- Game flow's step 1a, `closing_began` and `quit_game()`: the frame-loop-and-modes epic (its AC-21 story).
- What Save and load writes on the way out: Blocked until ADR-0003 is accepted.

---

## Files

- `src/app/app.gd` (`close_if_asked`, `_exit_tree`)
- `src/app/boot_stages.gd` (stage 12: `close_if_asked` last in `f7_between`)
- `tests/integration/app/app_closing_test.gd`
- `tests/integration/app/app_closing_probe.tscn` and its script (the child process's scene)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_closing_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `app_closing_test.gd` passes under `bash tests/run.sh`.

### Build notes (2026-12-13)

- Seen failing first, before `close_if_asked` existed: `test_the_closing_frame_tears_down_in_reverse_with_the_tree_intact_then_quits` line 35 "expected 0, got 124" (the child never quit; it printed `PROBE top=title`, `PROBE close_sent frame=8` and was killed by `timeout`); `test_exit_tree_logs_exactly_one_fault_when_close_if_asked_did_not_tear_down` line 57 "expected 1, got 0".
- Built: `App.close_if_asked`, `App._exit_tree` (report only), `BootStages.stage_12(services, close_if_asked)` registers it last in `f7_between`; `tests/support/probe_run.gd` (`ProbeRun.run`, `OS.execute` of `timeout 60 <engine> --headless --fixed-fps 60 --path <project> <scene>`, stderr merged); the probe scene and script.
- Game flow's F0 close step (1a: read `close_requested()`, call `exit_after_frame()`) is not built (frame-loop-and-modes epic). The probe stands in for it with an `f0_modes` step. Until that story exists the real window's close request is recorded and nothing acts on it.
- A bare `App` freed without a close now logs the fault; tests that boot App prefill a `RecordingLogSink` so it does not reach the console.

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`; across epics, Game flow's close handling in `production/epics/frame-loop-and-modes/EPIC.md` (no stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`
