# Story 020: Losing focus cancels what is held and lets the pointer go; on return held keys wait and sticks count at once

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Alt-Tab must not leave the party walking, and the click that brings the window back must not attack (rule 18). Game flow hears `focus_lost` and pauses.

**GDD**: `design/gdd/input-and-bindings.md` (rule 18; AC-21 second half, AC-50 first two clauses, AC-53)
**Requirement**: `TR-input-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Focus out (from `InputReader`'s `WM_WINDOW_FOCUS_OUT` note) releases every held action as CANCELLED and emits `focus_lost`; the pointer is Let go and no mouse input is read; on focus in, held keys and buttons are Waiting until released, sticks count at once, `focus_regained` is emitted; the X11 held-key limit is accepted (ADR-0009 Decision 7; ADR-0004 focus notes).
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: 4.6 split mouse focus from keyboard and pad focus; `APPLICATION_FOCUS_*` avoided. Real window managers by hand (Validation 26).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: a CANCELLED press is no release. (ADR-0009 D7)

---

## Acceptance Criteria

*From Input AC-21 (focus), AC-50 (first two clauses), AC-53, with `push_focus`:*

- [ ] **GIVEN** W held in Exploring with the pointer Looking, **WHEN** `push_focus(false)` arrives, **THEN** that frame gives CANCELLED for `move`'s keys, `move` is (0, 0), `focus_lost` is emitted once, the pointer is Let go (host records `MOUSE_MODE_VISIBLE`) and mouse motion changes no `look`; **WHEN** `push_focus(true)` arrives with W still down and a left click, **THEN** `move` stays (0, 0) until W is let go and pressed again, the click fires no `attack`, and the pointer is Looking again; and a left stick held forward across the same loss gives `move` forward in the frame focus returns.

---

## Implementation Notes

- Manual (Validation 26): hold W, Alt-Tab, click back on Windows, macOS and Linux; record whether W fires; `production/qa/evidence/input-focus-evidence.md`.

---

## Out of Scope

- Story 032: Game flow's Pause and Hero actions' acts on the cancel.

---

## Files

- `src/input/input_system.gd`
- `tests/unit/input/input_focus_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_focus_test.gd`, must exist and pass; Validation 26's manual record.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`, `production/epics/input/story-013-move-is-never-longer-than-one.md`
- Unlocks: `production/epics/input/story-032-cancelled-is-no-release-in-play.md`
