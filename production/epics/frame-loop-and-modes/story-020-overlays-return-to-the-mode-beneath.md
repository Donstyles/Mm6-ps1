# Story 020: Leaving an overlay puts the mode beneath back on top, and one mode is always on top

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The mode stack has a base mode at the bottom and overlays above it; leaving an overlay returns to the one beneath, with the reason "returned to".

**GDD**: `design/gdd/game-flow.md` (rules 1, 3; AC-01)
**Requirement**: `TR-flow-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 9: Game flow keeps `_stack` bottom first; `leave(mode_id, asker)` answered at once, applied at the next F0; the reason on top is derived: "returned to" when the mode above went.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens are compared with `is_same`. (ADR-0004 D9)

---

## Acceptance Criteria

*From GDD AC-01:*

- [ ] **GIVEN** Exploring with a test Conversation on top and a test Service on top of that, **WHEN** Service is left by its owner, **THEN** Conversation is on top next frame with the reason "returned to"; **WHEN** Conversation is left by its owner, **THEN** Exploring is on top; and in every frame of the test exactly one mode is on top.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- `leave` here covers the plain case; the owner check is story 022.

---

## Out of Scope

- Story 021: base changes. Story 022: refusals of a leave by another asker.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_overlay_stack_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_overlay_stack_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-011-announcements-in-rule-20-order.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-021-base-change-closes-overlays.md`, `production/epics/frame-loop-and-modes/story-022-only-the-owner-leaves.md`

## Implementation Notes (built)

`leave` and `_apply_leave` were built in story 022 (a successful leave was needed to close 015/016/018), so this story's tests passed on first run. Tests: `tests/unit/flow/flow_overlay_stack_test.gd` (5). Proof they bite (mutations, restored): reason constant changed to "by itself" gave `FAIL ...::test_leaving_the_service_puts_the_conversation_back_on_top_returned_to` / `line 78: expected Array[StringName]([&"returned to"]), got Array[StringName]([&"by itself"])`; announcement kind changed to REPLACED gave `FAIL ...::test_a_leave_is_announced_as_left_naming_the_mode_that_went` / `line 99: expected 1, got 2`. The "one on top every frame" check is a weak guard (top and base set each frame).
