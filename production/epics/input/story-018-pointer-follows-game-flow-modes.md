# Story 018: When Game flow moves from an Exploring mode to a Menu mode, the pointer frees and Exploring actions stop in that frame

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The proof with the real Game flow that the context comes from its top mode and the pointer follows (AC-42): opening a menu frees the pointer for a mouse user and keeps it hidden for a pad user.

**GDD**: `design/gdd/input-and-bindings.md` (AC-42); `design/gdd/game-flow.md`
**Requirement**: `TR-input-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Contexts from Game flow's top mode via `top_changed`, applied at the next input step; pointer by active device and context (ADR-0009 Decisions 6, 12; ADR-0004 Decision 5).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Stepped (`run_frames`) with `FakeInputHost`.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `read_input` first in f2_input. (ADR-0009 D3)

---

## Acceptance Criteria

*From Input AC-42:*

- [ ] **GIVEN** a stepped loop with the real `GameFlow` and `InputSystem` and keyboard and mouse active in a mode mapped to Exploring, **WHEN** Game flow changes to a mode mapped to Menu, **THEN** in the frame the change applies the pointer is Free and no Exploring action fires; **GIVEN** the controller active, **WHEN** the same happens, **THEN** the pointer stays Hidden and Exploring actions stop firing.

---

## Implementation Notes

- The mode table used is Game flow's shipped one, or its factory; which frame "applies" is ADR-0004's (accepted in frame N, applied in F0 of N + 1, read by Input in that frame's F2).

---

## Out of Scope

- Story 034: Defeat's phases.

---

## Files

- `tests/integration/input/input_follows_game_flow_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_follows_game_flow_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`; `GameFlow` and its modes (frame-loop-and-modes epic)
- Unlocks: None
