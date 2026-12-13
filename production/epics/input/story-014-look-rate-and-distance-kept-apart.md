# Story 014: look gives a stick rate and a raw mouse distance, kept apart, inverted per device and never smoothed

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A stick turns at a rate; a mouse turns by a distance. Mixing them makes one of them wrong, so `look` carries both apart (formulas 3 and 4), and the mouse is raw: no smoothing, no limit (rule 11).

**GDD**: `design/gdd/input-and-bindings.md` (rule 11; formulas 3, 4; AC-29, AC-30, AC-55)
**Requirement**: `TR-input-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `look` is a `LookValue` with `rate` (stick, formula 3) and `distance` (mouse, formula 4), each with its sensitivity and invert option; mouse raw (Decision 5).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Mouse motion from `InputEventMouseMotion.relative` while Looking (captured, probe B).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number from `InputTuning` or `InputOptions`. (ADR-0009 D5)

---

## Acceptance Criteria

*From Input AC-29, AC-30, AC-55 (ADR-0009 Validation 1, formulas 3 and 4):*

- [x] **GIVEN** direction (0.8, -0.6), stick_shaped 0.289 and sensitivity 1.0, **THEN** look rate is (0.231, -0.173), and (0.231, 0.173) with up and down inverted; a full push right at sensitivity 3.0 gives (3.0, 0) and a centred stick (0, 0); **GIVEN** mouse sensitivity 1.5 with up and down inverted, a move of (24, -3) gives distance (36, 4.5), 5000 sideways in one frame gives 7500, and 1000 units over 10 or 100 frames sum the same; and at sensitivity 1.0 mouse moves of 10, 0, 40, 0 on four frames give distances 10, 0, 40, 0 on those same frames.

---

## Implementation Notes

- `src/input/look_value.gd`; formulas in `input_formulas.gd`.

---

## Out of Scope

- Story 017: the frame that enters Looking discards its motion.

---

## Files

- `src/input/look_value.gd`, `src/input/input_formulas.gd`, `src/input/input_system.gd`
- `tests/unit/input/input_look_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_look_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_look_test.gd`, 10 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: None

## Completion Notes

- Seen failing: `expected 36.0 within 0.001, got 0.0` and `expected 0.231 within 0.001, got 0.0` (`look` gave zeros).
- Built: stick rate (formula 3) from the right stick with `curve_exp_look`, `look_sens_stick`, `invert_*_stick`; mouse distance (formula 4) as the sum of `InputEventMouseMotion.relative` in the step, times `look_sens_mouse` and `invert_*_mouse`, reset every step, no smoothing, no limit. Four buttons bound to `look` give a rate by the same combine as `move`. Mouse motion counts only while `look` fires in the live context and `mouse:motion` is bound to it.
- Not here (story 017): Looking versus Free pointer, and discarding the entering frame's motion. Until then any mouse motion in a context where `look` fires is counted.
- Tests: `tests/unit/input/input_look_test.gd`, 10 pass.

### Lead rulings (2026-12-13)

1. Raw pad axes per axis, last reading wins, until story 015 makes them per pad: stands.
2. A formula 6 tie goes to the keys until story 015 builds device switching: stands.
3. `move` and `look` read zero where their action does not fire: stands.
4. Pad thresholds rounded to a 32-bit float before comparing, with the box held by `InputSystem`: stands.
5. Mouse motion counts as `look` distance wherever `look` fires; story 017 adds Looking versus Free and drops the entering frame's motion.
6. `look` from four buttons stays: `LookValue` documents "sticks or four buttons". Owed: an AC line for it when the GDD next changes.
7. `InputRig` under tests/support/: fine.
- Still owed to App: `ModeRequests.top_changed` to `InputSystem._on_top_changed`, with its catalogue row.
