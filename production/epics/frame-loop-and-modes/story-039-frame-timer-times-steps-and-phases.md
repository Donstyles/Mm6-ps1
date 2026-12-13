# Story 039: FrameTimer, when on, times every step, phase and frame; when off it costs nothing but marks

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`FrameTimer` is the one machine clock for measuring, an optional collaborator of `FrameLoop` (null in play). The measuring-and-budgets epic builds the benchmark and overlays on it; this epic builds the class and FrameLoop's calls (measuring-and-budgets EPIC.md: "`FrameTimer` itself is built in the frame-loop epic").

**GDD**: `design/gdd/game-flow.md` (no rule; Platform)
**Requirement**: `TR-frame-006`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0013 Decision 7 and Key Interfaces: `src/core/frame/frame_timer.gd`, the only caller of `Time.get_ticks_usec()` in `src/`; records each step's and phase's time (drain included), the frame's time (F0 start to F7 end), the physics ticks run (`Engine.get_physics_frames()`) and named marks; a step's label is "Script.method" from its Callable; off by default, every call but `mark` a no-op while off; about 3 µs a frame for 30 steps. ADR-0004: `setup(..., timer: FrameTimer = null)`.
**ADR Version**: ADR-0013 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. ADR-0013's Proposed dependencies cover rendering, save and figures only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Time.get_ticks_usec`, `Engine.get_physics_frames` (P1 of ADR-0013). Frame-loop story 005's check already allows them only in this file.

**Control Manifest Rules (Foundation)**:
- Required: `FrameTimer` is the only caller of `Time.get_ticks_usec`; only `src/benchmark/` and `src/debug/frame_overlay.gd` read it. (ADR-0013 D7)
- Forbidden: branching play on a measured time. (ADR-0013 Guidelines)
- Required: blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From ADR-0013 Decision 7 and Key Interfaces:*

- [ ] **GIVEN** a `FrameLoop` with three recording steps and a `FrameTimer` passed to `setup`, **WHEN** two frames run with the timer off and two with it on, **THEN** while off `last_frame_usec()` stays 0 and `mark(&"boot_done")` still records; while on, `set_step_labels` holds the three "Script.method" labels in run order, `last_frame_steps_usec` fills three non-negative values, `last_frame_phases_usec` fills one per phase, `last_frame_usec` is at least their sum, `last_frame_ticks` is a whole number, and `mark_usec` of an unknown label is -1; the test asserts these facts, never a time limit.

---

## Implementation Notes

*Derived from ADR-0013 Decision 7:*

- FrameLoop calls `phase_started`/`phase_ended` around each phase (drain included), `step_started`/`step_ended` around each step, and `frame_ended` after F7, only when the timer is not null.
- `set_step_labels` is called once after Boot's `add_step` calls (by App in Boot story 011 when a timer is set; by the test here).
- The `out` arrays are resized by the timer, never reallocated per frame by FrameLoop.

---

## Out of Scope

- The benchmark, the overlay and the CI timing watch: `production/epics/measuring-and-budgets/EPIC.md`.

---

## Files

- `src/core/frame/frame_timer.gd`
- `src/core/frame/frame_loop.gd`
- `tests/unit/frame/frame_timer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/frame/frame_timer_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] tests/unit/frame/frame_timer_test.gd (3 tests pass)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`, `production/epics/frame-loop-and-modes/story-005-frame-ban-check-finds-planted-lines.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-040-game-flow-cost-advisory.md`; across epics, `production/epics/measuring-and-budgets/EPIC.md`

---

## Completion Notes

- Seen failing before the code: `SCRIPT ERROR: Invalid call. Nonexistent function 'step_labels' in base 'Node (FrameLoop)'.` (frame_timer_test.gd:65).
- First draft of the on-test passed with zeros; mutation (`_frame_usec = 0` in `frame_ended`) did not fail it, so a floor was added: a step waits 300 us (`OS.delay_usec`) and the test asserts step, phase and frame show at least 300 us (a floor, never a limit; safe on slow CI). Re-mutated: failed; restored.
- Added beyond the ADR list: `FrameLoop.step_labels()`, `FrameTimer.label_of(callable)`, `step_labels()`, `is_enabled()`. Zero allocations per frame (arrays sized in `set_step_labels`). F0's phase time includes the F1 clock call and the drain.
- For Boot (not mine): after the `add_step` calls App must call `timer.set_step_labels(loop.step_labels())` when a timer is set (Boot story 011).
