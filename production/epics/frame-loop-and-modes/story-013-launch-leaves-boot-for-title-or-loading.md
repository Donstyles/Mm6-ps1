# Story 013: The launch announces Boot on frame 1 and leaves it for Title, or for Loading with the launch tasks

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

This is what Boot story 011 calls as App's last statement: `GameFlow.start(&"boot", launch_tasks, &"exploring")`. On frame 1 Boot is on top "by itself"; in F0 of frame 1 step 1e leaves it, applied on frame 2: to Title when a Title row exists (Milestone 1), otherwise to Loading with the launch tasks (the combat room). It is Milestone 1's "the game starts to a title" as a mode-stack fact.

**GDD**: `design/gdd/game-flow.md` (rules 11, 11a "by itself", 18; States and Transitions)
**Requirement**: `TR-flow-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 4 (Launch): start-up is done when App has called `start` at stage 13; at frame 1's F0 step 1e, with a Title row Boot is left for Title (a base change) and `launch_tasks` are not run; otherwise Loading with `launch_tasks`, no `leave_tasks`, then `then_mode`. Decision 5 (Frame 1): the stack is empty and the level reads Stopped until frame 1's F0 applies Boot and announces it; frame 1's F1 gives world and stage 0 and the interface frame 1's delta. Decision 9: `base_mode_id` is set once Boot is applied and never `&""` after.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. ADR-0008's combat-room launch list rests in part on ADR-0003 (the new-game task); this story uses recording tasks only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Driven by `run_frames` (story 003), not engine frames.

**Control Manifest Rules (Foundation)**:
- Required: F0 runs `apply_pending`, drain, `step_loading`, drain. (ADR-0004 D3)
- Required: use `world_running()` and `level_in_force()` for their distinct questions; F0 sees last frame's clock values. (ADR-0004 D5)
- Forbidden: a draw from a play stream before the new-game task reseeds it (architecture § 5.1; Boot story 011 note).

---

## Acceptance Criteria

*From ADR-0004 Validation 13 and Validation 5e:*

- [x] **GIVEN** Game flow in a `FrameLoop` driven by hand and a listener on `top_changed`, **WHEN** `start(&"boot", [task_a, task_b], &"exploring")` is called with no Title row and frames of 1/60 run, **THEN** frame 1 announces Boot with reasons ["by itself"] and `base_mode_id` Boot (the listener's first `top_changed`), frame 1's world and stage steps are 0 and its interface step 1/60, Loading is on top in frame 2, the two tasks run in order, and Exploring is on top with "by itself" after the last; **AND WHEN** the same start is made with a Title row in the rows, **THEN** Title is on top in frame 2 and no task's `begin` was called.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 4, 5 and 9:*

- Step 1e checks "Boot is on top and start-up is done"; `start` sets the flag. Boot's row allows only `&"launch"`, so nothing else can enter it.
- Leaving Boot is a base change made by Game flow's own token; for Title it is a `swap`-like base replacement announced `BASE_REPLACED`.
- Frame 1 is the first frame `run_frames` or `_process` runs after `start`; `start` itself emits nothing.
- Boot story 011 passes an empty `Array[LoadingTask]` in Milestone 1 (a Title row exists).

---

## Out of Scope

- The Title row and its owner: `production/epics/title-screen/EPIC.md`. The real launch tasks: world-structure-and-loading epic (partly Blocked on ADR-0003).
- Calling `start` from Boot: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`.

---

## Files

- `src/flow/game_flow.gd`
- `tests/integration/flow/flow_launch_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_launch_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-010-milestone-one-mode-rows.md`, `production/epics/frame-loop-and-modes/story-011-announcements-in-rule-20-order.md`, `production/epics/frame-loop-and-modes/story-012-loading-runs-one-slice-a-frame.md`
- Unlocks: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`, `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`

---

## Implementation Notes (as built, 2026-12-13)

- `start` sets a done flag; `apply_pending` applies the accepted change, then, if Boot is on top and nothing is pending, `_leave_boot` asks for Title (a row exists) or Loading with the launch tasks (no leave tasks), by itself; applied next frame. `start` emits nothing.
- Test-first: the Title and Loading cases failed before the code (Boot stayed on top). The frame-1 step test and the start-emits-nothing test passed at once (the formulas and `start` already did it).
- Boot story 011 is not wired here.
