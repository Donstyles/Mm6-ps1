# Story 032: With real Game flow and Hero actions, a focus loss during a held attack completes no act and pauses next frame

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3 (Hero actions)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The cross-system proof of rule 17 and 18's contract: CANCELLED is no release, so a held attack interrupted by Alt-Tab never fires (ADR-0004 Validation 15).

**GDD**: `design/gdd/input-and-bindings.md` (rules 17, 18); `design/gdd/hero-actions.md`; `design/gdd/game-flow.md`
**Requirement**: `TR-input-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Focus loss gives CANCELLED and `focus_lost`; a reader treats CANCELLED as no release; Game flow requests Pause, applied next frame (ADR-0009 Decision 7, Guideline 6; ADR-0004 Validation 15).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Stepped (`run_frames`), `push_focus`.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: a CANCELLED press is no release. (ADR-0009 D7)

---

## Acceptance Criteria

*From ADR-0009 Validation 13 (ADR-0004 Validation 15):*

- [ ] **GIVEN** a stepped loop with the real Game flow, Hero actions and `InputSystem`, `attack` held in Exploring, **WHEN** `push_focus(false)` arrives, **THEN** that frame gives CANCELLED and `focus_lost`, no act completes, and the next frame's top mode is Pause.

---

## Implementation Notes

- Lives in `tests/integration/input/`; Hero actions' own side is its AC-15.

---

## Out of Scope

- None beyond the above.

---

## Files

- `tests/integration/input/input_cancel_in_play_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_cancel_in_play_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-020-focus-loss-cancels-and-waits.md`; Hero actions (hero-actions epic) and `GameFlow` (frame-loop-and-modes epic)
- Unlocks: None
