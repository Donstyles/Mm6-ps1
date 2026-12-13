# Story 034: Defeat's Watching phase fires only the system menu, and its Menu phase frees the pointer without a held Enter confirming

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3 (Defeat)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Defeat is one Game flow mode in two phases (States and Transitions 1): first the player watches, then a menu. A held Enter from before must not pick the first menu item.

**GDD**: `design/gdd/input-and-bindings.md` (States and Transitions 1; AC-49)
**Requirement**: `TR-input-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: The live context comes from Game flow's top, including a mode's phase; rule 17 makes held inputs wait on the change (ADR-0009 Decision 6; ADR-0004 Decision 5).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Stepped.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: contexts and overlays follow D6; rule 17 cancels. (ADR-0009 D6)

---

## Acceptance Criteria

*From Input AC-49:*

- [ ] **GIVEN** keyboard and mouse active and the real Game flow announcing Defeat's Watching phase, **WHEN** the inputs bound to `attack` and `use` are pressed, **THEN** none fires, and Esc fires `open_system_menu`; **WHEN** Game flow announces Defeat's Menu phase while Enter is held, **THEN** the live context is Menu in that frame, the pointer is Free, and `confirm` does not fire until Enter is let go and pressed again.

---

## Implementation Notes

- Defeat and its phases are Game flow's (frame-loop-and-modes epic, Milestone 3 part).

---

## Out of Scope

- None beyond the above.

---

## Files

- `tests/integration/input/input_defeat_phases_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_defeat_phases_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-010-blocked-and-watching-discard-presses.md`, `production/epics/input/story-018-pointer-follows-game-flow-modes.md`; Defeat mode (frame-loop-and-modes epic)
- Unlocks: None
