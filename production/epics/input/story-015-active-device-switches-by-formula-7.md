# Story 015: The active device switches on a real press or a deliberate move, by formula 7, and never during Capture

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Prompts and the pointer follow the active device (rule 9). A brushed mouse or a drifting stick must not flip the prompts; a key or button press switches at once (formula 7).

**GDD**: `design/gdd/input-and-bindings.md` (rule 9; formula 7; AC-13, AC-33)
**Requirement**: `TR-input-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Active device by formula 7 (`switch_stick_min`, `switch_mouse_min`, `switch_window` on the interface clock); `device_changed` emitted from `read_input`; unchanged during Capture (Decisions 5, 9).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number from `InputTuning` or `InputOptions`. (ADR-0009 D5)

---

## Acceptance Criteria

*From Input AC-13 and AC-33 (ADR-0009 Validation 1, formula 7):*

- [ ] **GIVEN** the controller active with starting values, **WHEN** the mouse travels 6 units, **THEN** no switch; 90 units inside 0.25 s switch; 90 units spread evenly over 1 s do not; any key going down switches to keyboard and mouse in that same frame; **GIVEN** keyboard and mouse active with `dz_inner` 0.40 and `switch_stick_min` 0.30, stick_raw 0.45 does not switch and 0.50 does, and a controller button switches in that frame; and while Capture is live neither switches.

---

## Implementation Notes

- The mouse window is kept as a ring of (time, distance) pairs sized in `_init` (no allocation per frame).

---

## Out of Scope

- The kit's prompt change (Input AC-40): interface-kit epic.

---

## Files

- `src/input/input_system.gd`, `src/input/input_formulas.gd`
- `tests/unit/input/input_active_device_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_active_device_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`
