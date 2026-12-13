# Story 007: Game flow answers a request in its frame and applies it at the start of the next

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

This is Game flow's first behaviour and the one Boot story 010 needs: `GameFlow._init(modes, tuning, clock_writer, clock_view, app_exit, deferrer, logger)` and `clock_source()`. It builds the class with its mode stack, `start`, `request`, `apply_pending` and the clock adapter, enough for rule 8's core promise: a change accepted in frame N is in force for all of N+1, from its first clock step. Later stories add one rule each to the same class.

The clocks are the existing `ClockView` and `ClockWriter` (Boot story 009), handed in by App; Game flow holds the only writer and adds nothing to either class. `AppExit` is the existing base (`src/core/frame/app_exit.gd`); Game flow only holds it here (closing is story 014).

**GDD**: `design/gdd/game-flow.md` (rule 8; AC-09)
**Requirement**: `TR-flow-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 9: requests are answered at once against this frame's stack and return a `RequestAnswer`; `_accepted` holds at most one stack change this frame; `apply_pending`, first step of `f0_modes`, applies it in one go. Decision 3 step 1b: apply the one change accepted last frame. Decision 5: Game flow implements `ClockSource` by an adapter and holds the only `ClockWriter`; `advance` writes the level applied in this frame's F0. Decision 4 (Launch): `start(boot_mode, launch_tasks, then_mode)` makes `boot_mode` the pending entry, applied in frame 1's F0.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `GameFlow extends ModeRequests` (an `@abstract` base, 4.5). The clock adapter holds `Callable`s of Game flow's methods, never Game flow (ADR-0005 Decision 3 rule 4).

**Control Manifest Rules (Foundation)**:
- Required: clocks are written once a frame in F1 by Game flow only, through `ClockWriter`. (ADR-0004 D5)
- Required: F0 runs `apply_pending`, drain, `step_loading`, drain. (ADR-0004 D3)
- Required: an adapter holds Callables, never its owner. (ADR-0005 D3)
- Forbidden: `ClockWriter.new(` outside `src/app/` (spine check). (ADR-0005 G1)
- Guardrail: Game flow 0.05 ms a frame. (ADR-0013 D4 row 2)

---

## Acceptance Criteria

*From GDD AC-09 (rule 8), driven through a `FrameLoop` as ADR-0004 Decision 10 says:*

- [x] **GIVEN** Game flow built from `flow_factory` rows with Exploring entered by `start` and on top, a Stopped test overlay that may be entered from Exploring, and a test Conversation overlay, **WHEN** the overlay is asked for in frame N, **THEN** the answer in frame N is yes, Exploring is still on top for the rest of frame N, the overlay is on top in frame N+1 and the world step is 0 in frame N+1; **AND GIVEN** Conversation on top, **WHEN** an overlay that may be entered only from Exploring is asked for, **THEN** it is refused with the reason "not from this mode" and nothing has changed in frame N+1.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 3, 4, 5, 9 and Key Interfaces:*

- `src/flow/game_flow.gd`: `class_name GameFlow extends ModeRequests`; `const MAX_FRAME_TIME := 1.0`; `_init(modes: Array[ModeRow], tuning: FlowTuning, writer: ClockWriter, clocks: ClockView, app_exit: AppExit, deferrer: Deferrer, logger: Log)`; `start`; `request`; `top`; `clock_source()`; `level_in_force()`; `apply_pending(clocks)`; `step_loading(clocks)` (empty until story 012); `count_stage(clocks)` (empty until story 025).
- State as Decision 9: `_stack` (bottom first; row, owner `ModeAsker`, phase), `_accepted`, `_granted_phases`, `_held_defeat`, `_reasons`. Game flow's own token is private (`ModeAsker.new(&"game_flow")`).
- `start` is test-callable with any row whose `entered_from` holds `&"launch"`; Boot to Title and to Loading is story 013.
- `advance` here does the minimum this criterion needs (level from the stack, world step 0 when Stopped, formula 2 otherwise); story 008 completes formula 2 and the cap. Announcements are story 011: emit nothing yet beyond what a test needs, and do not freeze an order here.
- Rows are handed in as sealed records; Game flow never reads a file, a path or a Dictionary (ADR-0007 D7).
- Add `GameFlow` to `Services` only when Boot story 010 builds it (Guideline 13).

---

## Out of Scope

- Story 008: formula 2 and the cap. Story 011: rule 20's announcements. Stories 015 to 026: the other stack rules.
- Building Game flow in Boot: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_request_next_frame_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_request_next_frame_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-003-loop-driven-by-hand-in-tests.md`, `production/epics/frame-loop-and-modes/story-006-game-flow-records-and-bases.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-008-game-flow-writes-the-world-step.md`, `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md` (its Game flow part)

---

## Implementation Notes (as built, 2026-12-13)

- `src/flow/game_flow.gd`: `GameFlow extends ModeRequests` with `_init`, `start`, `request` (enter only), `apply_pending`, `clock_source`, `level_in_force`, `top`, empty `step_loading` and `count_stage`. `leave`, `swap`, `next_phase` and `request_loading` are abstract on the base so must exist; they log one fault and refuse until their stories (012, 022, 024, 025). Announcements are not emitted (story 011).
- The stack is private inner classes (`_Entry`, `_Change`); the clock adapter is an inner `ClockSource` holding a Callable of `_advance`. Reasons are consts in the rule 11a wording with spaces (`&"not from this mode"`).
- Request check order: unknown mode, already on stack, stack full, not from this mode, then a second request in a frame (refused as lower or same priority; displacement is story 023).
- Tests free the `FrameLoop` in `after_each` (an unfreed Node is a leak the runner fails on). Test-first: the suite did not load before `GameFlow` existed.
