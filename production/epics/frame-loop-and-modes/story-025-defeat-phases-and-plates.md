# Story 025: A mode's next phase changes its context in one announcement, and plates_wanted follows the phase

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Defeat's two phases (Watching, then Menu) are data rows (rule 2a): the input context and the HUD's plates follow the phase, with no change to the stack. The HUD reads only `plates_wanted` and never names a mode.

**GDD**: `design/gdd/game-flow.md` (rules 2a, 20; AC-35)
**Requirement**: `TR-flow-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0004 Decision 9: `next_phase(mode_id, asker)`, owner only, applied at the next F0 when no stack change was applied (Decision 3 step 1c); emits `mode_changed` (PHASE_CHANGED) and `top_changed`; `plates_wanted` set in F0 with the phase from the row's `phase_plates`. Validation 5f. ADR-0011 Decision 7: the HUD reads only `plates_wanted`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0011 2026-12-13
**ADR status check**: both Accepted. ADR-0011 names ADR-0002 (Accepted 2026-12-13) for the world picture only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeAsker` tokens compared with `is_same`. (ADR-0004 D9)

---

## Acceptance Criteria

*From GDD AC-35 and ADR-0004 Validation 5f:*

- [ ] **GIVEN** Exploring, **WHEN** the stand-in Defeat is entered by its owner, **THEN** `top_changed` names phase Watching, context Watching and `plates_wanted` true, and Pause asked for over it is refused; **WHEN** its owner asks for the next phase in frame N, **THEN** in frame N+1 `mode_changed` (PHASE_CHANGED) is emitted once with phase Menu, `top_changed` has context Menu and `plates_wanted` false, the stack is unchanged, and no `level_changed` is emitted.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 3 and 9:*

- Pause is refused over Defeat because Defeat's row has `pause_menu` false ("not from this mode").

---

## Out of Scope

- Story 038: Game flow as Defeat's stand-in owner, moving to Menu after `party_down_hold`.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_phases_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_phases_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/flow/flow_phases_test.gd` (6 tests) passes

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-024-swap-is-one-change-a-frame.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-038-stand-in-defeat-watching-hold.md`

## Implementation Notes (built)

`GameFlow.next_phase` (owner only; "not on top", "not its owner", new reason "no next phase" for a mode with no phase left) records `_granted_phase`; `apply_pending` applies it only when no stack change was applied (Decision 3 step 1c), rebuilding `top()` with the row's `phase_contexts` and `phase_plates` (`_make_top` now sets `plates_wanted`) and emitting PHASE_CHANGED then top_changed, no level_changed. Pause over Defeat is already refused "not from this mode" by Defeat's `pause_menu` false.

Seen failing (before the code): `FAIL ...::test_entering_defeat_announces_watching_with_the_plates_wanted` / `line 75: expected true`; `FAIL ...::test_the_next_phase_applies_next_frame_with_one_announcement_and_no_level_change` / `line 100: expected 4, got 0`; `FAIL ...::test_a_mode_without_phases_has_no_next_phase` / `line 137: expected &"no next phase", got &"unknown mode"`. Mutation (`plates_wanted = false`, restored): `FAIL ...::test_entering_defeat_announces_watching_with_the_plates_wanted` / `line 75: expected true`.

Choice to confirm: the refusal "no next phase" is new (rule 2a lists none), as "base mode" was in 022; a one-line GDD addition is owed. A granted phase change dropped because a stack change applied the same frame is not kept.
