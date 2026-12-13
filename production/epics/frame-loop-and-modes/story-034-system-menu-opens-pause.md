# Story 034: open_system_menu puts Pause on top next frame, only where the mode allows it

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`, with Input's announcement)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game flow reads `open_system_menu` itself (rule 16), as Input's `system_menu_pressed` announcement in F2; its handler only defers a named method, which asks for Pause in F2's drain. This story wires that signal (`wire_game_flow`) and proves the Game flow side with `ScriptedInputActions`.

**GDD**: `design/gdd/game-flow.md` (rule 16; AC-16)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture; ADR-0009: Input
**ADR Decision Summary**: ADR-0004 Decision 2: Game flow has no `f2_input` step; Input's announcements reach it in F2; its handlers record and defer a named method, which asks for Pause in F2's drain (rule 16). ADR-0006 catalogue: `InputActions.system_menu_pressed()` in `f2_input`, Game flow D. ADR-0009: readers' tests use `ScriptedInputActions`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0009 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None beyond the wire check's.

**Control Manifest Rules (Foundation)**:
- Forbidden: a handler asking for a mode itself; it defers a named method that asks. (ADR-0004 G8)
- Required: only `src/app/wiring.gd` connects. (ADR-0006 D3)

---

## Acceptance Criteria

*From GDD AC-16 (Game flow's part):*

- [ ] **GIVEN** Game flow wired to a `ScriptedInputActions` by `Wiring.wire_game_flow` and Exploring on top, **WHEN** `system_menu_pressed` is emitted in an `f2_input` step, **THEN** the handler queued one answer and asked nothing, Pause is on top next frame with context Menu, level Stopped and the reason "asked by the player"; **AND GIVEN** a Menu-context test overlay that does not allow the pause menu, **WHEN** it is emitted, **THEN** Pause is not entered.

---

## Implementation Notes

*Derived from ADR-0004 Decision 2 and ADR-0006 Decision 5:*

- `_on_system_menu_pressed()` was built in story 011; this story adds its wire and catalogue row, and removes the pair from `NOT_YET_WIRED`.
- The real Input firing it from Esc is the input epic's (AC-16's input context part is Input's).

---

## Out of Scope

- Input's reading of the key: `production/epics/input/EPIC.md`.

---

## Files

- `src/flow/game_flow.gd`
- `src/app/wiring.gd` (`wire_game_flow` grows)
- `src/app/wiring_catalogue.gd` (`NOT_YET_WIRED` shrinks)
- `tests/integration/flow/flow_system_menu_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_system_menu_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-011-announcements-in-rule-20-order.md`, `production/epics/events-and-wiring/story-008-wires-match-the-catalogue-in-order.md`; across epics, `InputActions` and `ScriptedInputActions` from `production/epics/input/EPIC.md` (no stories yet)
- Unlocks: `production/epics/frame-loop-and-modes/story-035-focus-loss-pauses.md`

## Notes (built 2026-12-13)

Test first. The handler and its wire already existed, so the test passed at once; broken on purpose by commenting out the `system_menu_pressed.connect` line in `Wiring.wire_game_flow`, it failed with `FAIL tests/integration/flow/flow_system_menu_test.gd::test_system_menu_puts_pause_on_top_next_frame_stopped_for_the_player` / `line 32: expected &"pause", got &"exploring"`; restored. Built `tests/support/fakes/scripted_input_actions.gd` (`ScriptedInputActions`, queue then emit in an `f2_input` step) and grew `FlowRig` (`build(..., with_input)`, `extra_rows`, `emit`). No Boot/App/catalogue change was needed for this story. The "overlay that forbids the pause menu" case uses a Menu-context test row built from `conversation`.
