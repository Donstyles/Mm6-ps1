# Story 017: The pointer is Looking, Free, Hidden or Let go, and Input alone sets the mouse mode through InputHost

> **Epic**: Input and bindings
> **Status**: In Progress (Validation 26 by hand is open)
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

In Exploring the mouse looks; holding Left Alt (`free_pointer`) frees a pointer to click the interface (rule 10). The pointer's position goes to the interface in window pixels for ADR-0011 to turn into units. Only Input writes `mouse_mode` (Decision 12).

**GDD**: `design/gdd/input-and-bindings.md` (rule 10; States and Transitions 3; AC-14, AC-51)
**Requirement**: `TR-input-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0011: The interface layer
**ADR Decision Summary**: Looking `MOUSE_MODE_CAPTURED`, the entering frame's motion discarded; Free `MOUSE_MODE_CONFINED_HIDDEN` when `window_fills_screen()`, else `MOUSE_MODE_HIDDEN`, warped to the centre from Looking; Hidden as Free with no pointer drawn; Let go `MOUSE_MODE_VISIBLE`; set through `InputHost.set_pointer_mode` from `read_input` on a change; in Free the mouse buttons fire no `attack` or `quick_spell` (ADR-0009 Decision 12).
**ADR Version**: ADR-0009 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: both Accepted (ADR-0011 names ADR-0002, Accepted 2026-12-13, for its world picture only). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Mode choices are unmeasured under a window manager (Validation 26, manual).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `mouse_mode` is written only from `src/input/`, through `InputHost`. (ADR-0009 D12)
- Required: `Input` and `DisplayServer` input calls appear only in `EngineInputHost`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From Input AC-14, AC-51 and ADR-0009 Validation 20:*

- [ ] **GIVEN** keyboard and mouse active in Exploring with `FakeInputHost`, **WHEN** Left Alt is held, **THEN** the pointer is Free at the window centre (the host records one mode change and one warp), mouse motion changes no `look`, a left click fires no `attack`, and a wheel notch down still fires `hero_next` once; **WHEN** Left Alt is let go, **THEN** the pointer is Looking, the host records one change, the motion of that entering frame turns nothing, and later motion changes `look`; with the controller active the pointer is Hidden.

---

## Implementation Notes

- `src/input/pointer_state.gd`; `InputActions.pointer()` gives mode and position.
- Manual (Validation 26, by hand, recorded in `production/qa/evidence/input-pointer-evidence.md`): Free keeps the pointer in a full-screen game and lets it out of a window; entering Looking does not turn the view.

---

## Out of Scope

- Story 018: the pointer following Game flow's modes. Story 019: `free_pointer` as a toggle. Story 020: Let go on focus loss.

---

## Files

- `src/input/pointer_state.gd`, `src/input/input_system.gd`, `src/input/engine_input_host.gd`
- `tests/unit/input/input_pointer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_pointer_test.gd`, must exist and pass; Validation 26's manual record.

**Status**: [x] see Completion Notes

---

## Dependencies

- Depends on: `production/epics/input/story-015-active-device-switches-by-formula-7.md`, `production/epics/input/story-009-contexts-and-rule-17-cancel.md`
- Unlocks: `production/epics/input/story-018-pointer-follows-game-flow-modes.md`

## Completion Notes

- Seen failing: none before the code (written after, one step). Broken on purpose after: dropping the entering-frame discard gave `line 107: the jump of entering Looking turns nothing expected Vector2(0, 0), got Vector2(300, 0)`; removing the click gate gave `line 79: no attack expected [], got ["attack:0"]`. Restored.
- Built: `PointerState` worked out once a step (`_resolve_pointer`): Hidden for a pad or Watching/Blocked; Menu, Conversation, Text entry Free; Exploring Free while `free_pointer` is down, else Looking. The host gets the mouse mode only on a change (Looking CAPTURED, Free and Hidden CONFINED_HIDDEN when `window_fills_screen()` else HIDDEN, Let go VISIBLE); Looking to Free warps to the window centre once; the Free pointer follows `InputEventMouseMotion.position`, Hidden keeps the last. Mouse distance for `look` counts only in a step that is Looking and was Looking before (the entering step's motion is dropped; this closes story 014 ruling 5). Mouse button presses in Exploring while Free fire nothing (only Exploring: `back` on the right button in Menu still fires); wheel notches still do. The first step always gives the host its mode.
- Not done: Let go on focus loss is story 020. Validation 26 (by hand, `production/qa/evidence/input-pointer-evidence.md`) is not run, so the story stays In Progress.
- Tests: `tests/unit/input/input_pointer_test.gd`, 11 pass. `FakeInputHost` gained `warps` and `fills_screen`.
