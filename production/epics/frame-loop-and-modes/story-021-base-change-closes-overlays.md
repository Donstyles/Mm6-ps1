# Story 021: A base change closes every overlay from the top down, and the stack refuses a repeat or a mode past its depth

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

When Loading is asked for from Pause, the world underneath is going away; every overlay's owner must learn its mode was closed from outside, top down, so it can drop what it held. The same applies to a crossing that loads (rule 11's notes). The stack also refuses the same mode twice and a stack past `max_stack_depth`.

**GDD**: `design/gdd/game-flow.md` (rules 3, 10, 11 notes; AC-03, AC-39)
**Requirement**: `TR-flow-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time. Also serves TR-flow-002.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0004 Decision 9: `apply_pending` applies a base change in one go, telling each overlay's owner `closed_from_outside` top down through `asker_told`, and dropping a held Defeat; refusal reasons "already on the stack", "stack full" (rule 11a). ADR-0005: the owner token is the asker's `ModeAsker`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a mode request may come from any phase but f6_present. (ADR-0004 D9)
- Required: `asker_told` is a burst of its own. (ADR-0006 D11)

---

## Acceptance Criteria

*From GDD AC-03 and AC-39:*

- [ ] **GIVEN** Exploring, a test overlay T (entered from Exploring, allows the pause menu) and Pause on T, **WHEN** Loading is asked for from Pause, **THEN** next frame the stack holds Loading alone and Pause's owner then T's owner were each told `closed_from_outside` once, in that order; Pause asked for while on the stack is refused "already on the stack"; with `max_stack_depth` 4 and four modes stacked a fifth is refused "stack full"; **AND GIVEN** Exploring with a test Crossing on top, **WHEN** Loading is asked for with one task, **THEN** it is accepted and after the task Exploring alone is on the stack.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- `asker_told(asker, mode_id, &"closed_from_outside")` per overlay, top down, before the stack burst (each overlay's owner filters by `is_same`).

---

## Out of Scope

- Story 023: the held Defeat dropped by a base change.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_base_change_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_base_change_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-020-overlays-return-to-the-mode-beneath.md`, `production/epics/frame-loop-and-modes/story-012-loading-runs-one-slice-a-frame.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-023-priority-displaced-and-held-defeat.md`

## Implementation Notes (built)

`_tell_closed_from_outside` in `GameFlow._apply_accepted` emits `asker_told(owner, mode, &"closed_from_outside")` per overlay, top down, before the stack burst, with `_announcing` held true so a handler cannot ask (choice: ADR-0006 D11 exempts only the `displaced` chain; confirm). "Already on the stack" and "stack full" were already built (story 007-ish) and are re-proved here. Tests: `tests/unit/flow/flow_base_change_test.gd` (6).
Seen failing (before the code): `FAIL ...::test_loading_from_pause_leaves_loading_alone_and_tells_each_owner_top_down` / `line 90: expected 2, got 0`; `FAIL ...::test_each_owner_is_told_once_not_again_in_later_frames` / `line 112: expected 2, got 0`; `FAIL ...::test_loading_from_a_crossing_runs_its_task_then_exploring_stands_alone` / `line 167: expected 1, got 0`.
Mutation (announcing guard removed, restored): `FAIL ...::test_a_handler_told_closed_from_outside_cannot_ask_for_anything` / `line 125: expected 1, got 0`.
