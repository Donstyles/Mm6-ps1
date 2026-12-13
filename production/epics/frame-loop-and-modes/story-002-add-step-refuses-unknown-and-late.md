# Story 002: add_step refuses an unknown phase and a late add, and run_frames refuses a call inside a frame

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Steps are registered once, at Boot stage 12, in the registration table's order; moving a step is a change to App's registration and to ADR-0004, never to a module. The loop guards that contract: a typo in a phase name, a step added after play began, or a re-entrant `run_frames` is a fault, never silence.

**GDD**: `design/gdd/game-flow.md` (no rule of its own; Platform contract)
**Requirement**: `TR-frame-002`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 2: steps are `Callable`s added with `add_step(phase, step)`, run in the order added; an unknown phase, or a call after the first frame began, records one fault and adds nothing. Decision 10: `run_frames` during a frame records one fault and does nothing.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None beyond story 001's.

**Control Manifest Rules (Foundation)**:
- Required: a step is added with `add_step(phase, step)` by App at Boot stage 12 only. (ADR-0004 D2)
- Required: `Log` is injected; faults go through `logger`. (ADR-0005 D8)
- Forbidden: a step that awaits or calls `run_frames`. (ADR-0004 G2)

---

## Acceptance Criteria

*From ADR-0004 Validation 12 (the FrameLoop cases) and Decision 10:*

- [x] **GIVEN** a `FrameLoop` set up with `driven_by_engine` false and one recording step in `w1_heroes`, **WHEN** `add_step(&"w1_hero", step)` is called before frame 1, then `run_frames(1, 1.0/60.0)` runs with a `w1_heroes` step that calls `run_frames(1, 1.0/60.0)`, then `add_step(&"w1_heroes", step)` is called after that frame, **THEN** exactly three faults are logged, the misspelt and the late step never run, the inner `run_frames` ran no frame (`frame_index()` is 1), and the first recording step ran once.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 2 and 10:*

- Keep a `_started` flag set at the start of the first frame, and an `_in_frame` flag set from F0 to the end of F7.
- The fault text names the phase and the step's method (`step.get_method()`), so a wrong registration in Boot is easy to find.
- `ADR-0004 Validation 12`'s third case (`defer` in `f6_present`) is the Deferrer's: events story 004.

---

## Out of Scope

- Story 003: engine-driven frames. Boot story 011: the real registration list.

---

## Files

- `src/core/frame/frame_loop.gd`
- `tests/unit/frame/frame_add_step_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/frame/frame_add_step_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`
- Unlocks: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`

---

## Implementation Notes (as built, 2026-12-13)

- `add_step` refuses an unknown phase and any call after the first frame began; `run_frames` during a frame is one fault. The faults name the phase and the step's method. `_started` is set at the first frame, `_in_frame` from F0 to the end of F7.
