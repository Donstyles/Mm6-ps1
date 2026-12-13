# Story 015: The active device switches on a real press or a deliberate move, by formula 7, and never during Capture

> **Epic**: Input and bindings
> **Status**: In Review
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

**Status**: [x] see Completion Notes

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: `production/epics/input/story-017-pointer-states-and-mouse-mode.md`

## Completion Notes

- Seen failing: `line 188: pad 0 reading zero must not wipe pad 1 expected Vector2(1, 0), got Vector2(0, 0)` and `line 136: expected 3, got -1` (before any code); the Capture test then passed only through a SCRIPT ERROR on the missing `set_capture_live`.
- Built: `_device`, `_pad`; a key, mouse button, wheel notch, pad button or trigger going down switches at once; a stick switches by `InputFormulas.stick_switches` (formula 7, margin 0.10 as a named constant); mouse travel in a fixed ring (sized in `_init` from `switch_window`, 240 frames a second, oldest dropped when full) by `mouse_switches`. `device_changed` is emitted once a step, after the focus signals, only when the kind differs from the step's start. `active_pad()` is -1 unless a pad is active.
- Story 014 rulings closed: raw pad axes are per pad (`_pad_axes`, pull state keyed per pad), the longest stick across pads wins; a formula 6 tie goes to the active device. `input_stick_formulas_test` had `move() == ZERO` at the stick's inner edge: the pad is active there now, so the tie goes to the stick and float32 rounding leaves 7e-9; the assertion became `length() < 0.0001`.
- Capture is not built (story 024): `set_capture_live(bool)` is the seam, tests set it; story 024 must call it.
- Tests: `tests/unit/input/input_active_device_test.gd`, 15 pass.
