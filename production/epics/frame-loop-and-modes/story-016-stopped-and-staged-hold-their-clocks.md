# Story 016: Staged holds the world clock, Stopped holds world and stage, and stopping is prompt

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The player fantasy of Game flow: when the world clock stops, the whole world holds still at once. This story proves the three clocks move as rule 5 says at each level, and that a Stopped mode accepted in frame N stops the world from N+1 exactly.

**GDD**: `design/gdd/game-flow.md` (rule 5; AC-05, AC-27)
**Requirement**: `TR-flow-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 5 step 6: `world_step = capped * world_speed * (world_running ? 1 : 0)`; `stage_step = capped * (level <= STAGED ? 1 : 0)`; `interface_step = ft`, always. Decision 3: a change accepted in frame N is applied in F0 of N+1, before F1, so N+1's clocks already see it.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: clocks are written once a frame in F1 by Game flow only. (ADR-0004 D5)
- Forbidden: stopping the world by `SceneTree.paused`, `process_mode` or `Engine.time_scale`. (ADR-0004 D7)

---

## Acceptance Criteria

*From GDD AC-05 and AC-27:*

- [ ] **GIVEN** a Staged test overlay on top for 2 s of 1/60 frames, **THEN** the world clock moved 0 and the stage and interface clocks 2 s each; **GIVEN** Pause on top for 2 s, **THEN** world and stage moved 0 and interface 2 s; **AND GIVEN** Exploring, **WHEN** a Stopped overlay is accepted in frame N, **THEN** the world clock moves in frame N and by 0 in every frame from N+1 until the overlay is left (to within 0.0001 s).

---

## Implementation Notes

*Derived from ADR-0004 Decision 5:*

- Already written in story 008's `advance`; this story adds the level paths' tests and fixes anything they show.

---

## Out of Scope

- Story 018: the resume delay after Running returns.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_clocks_by_level_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_clocks_by_level_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-015-level-in-force-from-the-stack.md`, `production/epics/frame-loop-and-modes/story-008-game-flow-writes-the-world-step.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-017-slow-requests.md`

## Implementation Notes (built)

No code change: story 008's `advance` already follows rule 5. Tests added in `flow_clocks_by_level_test.gd` (5 tests), including a request made in F2 of frame N (world moves in N, 0 for 30 frames after).
Seen failing (mutation, since the tests passed on first run): stage condition changed to `< STOPPED`-style break gave `FAIL ...::test_pause_holds_world_and_stage_and_moves_the_interface` / `line 88: expected 0.0 within 0.0001, got 2.0`; `running = level != STOPPED` gave `FAIL ...::test_a_staged_overlay_holds_the_world_and_moves_stage_and_interface` / `line 76: expected 0.0 within 0.0001, got 2.0`. Code restored.
CLOSED (story 022): `test_the_world_stays_held_until_the_overlay_is_left_then_moves` added to `flow_clocks_by_level_test.gd`. Seen failing: mutation (leave does not pop) gave `FAIL ...::test_the_world_stays_held_until_the_overlay_is_left_then_moves` / `line 130: world moves again after the leave expected 1.0 within 0.001, got 0.0`. Code restored.
