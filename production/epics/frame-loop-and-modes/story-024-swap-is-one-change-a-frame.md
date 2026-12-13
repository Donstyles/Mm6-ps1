# Story 024: A swap replaces the top in one change, and only one change is applied a frame

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A swap lets an owner go from one Stopped screen to another without the world running for a frame between them. It is one change, so it competes by priority with any other request that frame.

**GDD**: `design/gdd/game-flow.md` (rule 8, the swap and one change a frame; AC-32, AC-38)
**Requirement**: `TR-flow-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 9: `swap(mode_left, mode_entered, asker)`, owner only; a swap has the priority of the mode entered; `apply_pending` applies at most one stack change; a swap emits `mode_changed` (REPLACED) and `top_changed`, and `level_changed` only if the level changed.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens compared with `is_same`. (ADR-0004 D9)

---

## Acceptance Criteria

*From GDD AC-32 and AC-38:*

- [ ] **GIVEN** Exploring with a Stopped test overlay A on top and a Stopped test overlay B enterable from Exploring, **WHEN** A's owner swaps A for B, **THEN** next frame the stack is Exploring then B, the level was Stopped every frame, the world clock moved 0, and a listener got one REPLACED naming A left and B entered and no `level_changed`; a swap to a B enterable only from Title is refused and A stays on top; **AND WHEN** in one frame A's owner swaps A for B (priority 40) and another asker asks for C (priority 30), **THEN** C's asker is answered no "lower priority" that frame and next frame the stack is Exploring then B and nothing else changed.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- "May be entered from" for a swap is checked against the mode beneath the one left.

---

## Out of Scope

- Story 025: phase changes.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_swap_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_swap_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-022-only-the-owner-leaves.md`, `production/epics/frame-loop-and-modes/story-023-priority-displaced-and-held-defeat.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-025-defeat-phases-and-plates.md`
