# Story 003: A FrameLoop not driven by the engine runs only the frames a test asks for

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every Game flow test in this epic drives the loop frame by frame with fixed frame times (EPIC.md Definition of Done: "A test drives the loop frame by frame with a fixed `ClockSource`"). Probe P8 found the engine turns processing back on at `_ready`, so the flag must be stored by `setup` and applied in `_ready`, and `_process` must return when it is false.

**GDD**: `design/gdd/game-flow.md` (Acceptance Criteria: "Logic is an automated test with made-up modes, requests and frame times")
**Requirement**: `TR-frame-003`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 10: `FrameLoop.setup(..., driven_by_engine = false)`, add it under `scene_root`, `run_frames(n, frame_time)` with a `ManualClockSource` or the real Game flow. `setup` stores the flag, `_ready` applies it, `_process` returns when it is false (correction to § 13.2, P8). Guideline 10.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P8 (4.7.2): `set_process(false)` before `add_child` is undone at `_ready`. Re-run P8 on every engine upgrade.

**Control Manifest Rules (Foundation)**:
- Required: drive the loop with `ManualClockSource`, `FrameLoop.setup(driven_by_engine = false)` and `run_frames`. (Test Rules; ADR-0004 D10)
- Required: `FrameLoop.setup` stores `driven_by_engine`; `_ready` applies it; `_process` returns when false. (ADR-0004 G10)
- Forbidden: writing another node's `process_mode` (FrameLoop's own is the exception). (ADR-0004 D7)

---

## Acceptance Criteria

*From ADR-0004 Validation 11:*

- [x] **GIVEN** a `FrameLoop` given `setup(..., driven_by_engine = false)` before `add_child` under the test's scene root, with a recording step in `f2_input`, **WHEN** the test waits `await frames(5)` and then calls `run_frames(3, 1.0 / 60.0)`, **THEN** the step ran 0 times during the five engine frames and exactly 3 times after, `frame_index()` is 3, and `process_mode` is `PROCESS_MODE_ALWAYS`.

---

## Implementation Notes

*Derived from ADR-0004 Decision 10 and Guideline 10:*

- `_ready`: check `_set_up` (fault if not), set `process_mode = PROCESS_MODE_ALWAYS`, then `set_process(_driven_by_engine)`; `_process` also returns at once when `_driven_by_engine` is false (belt and braces, P8).
- `await frames(n)` is `tests/support/test_case.gd`'s helper, run under `tests/run.sh` (`--fixed-fps 60`).

---

## Out of Scope

- The whole game driven by the engine: Boot stories 011 and 018.

---

## Files

- `src/core/frame/frame_loop.gd`
- `tests/integration/frame/frame_driven_by_hand_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/frame/frame_driven_by_hand_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`
- Unlocks: every Game flow story from `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md` on

---

## Implementation Notes (as built, 2026-12-13)

- `setup` stores `driven_by_engine`; `_ready` sets `process_mode = ALWAYS` and `set_process`; `_process` returns when not engine-driven or not set up. Watched the hand-driven test fail with the `_ready` line and the guard removed. A node added without `setup` simply never processes (no logger to fault to).
