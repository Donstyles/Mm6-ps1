# Story 011: The stick dead zone and response curve give the GDD's worked values

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Sticks are read raw and shaped by our code (formulas 1 and 2), not the engine's dead zone, so the same numbers hold on every pad and are the player's to tune.

**GDD**: `design/gdd/input-and-bindings.md` (rule 11; formulas 1, 2; AC-27, AC-28)
**Requirement**: `TR-input-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Dead zone and response curve computed in our code from raw axes, each number from `InputTuning` or `InputOptions` (Decision 5).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Raw axes from `InputEventJoypadMotion` / the host's pad poll; `Input.get_vector` and `get_axis` are not used.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number comes from `InputTuning` or `InputOptions`, except formula 6's 0.001. (ADR-0009 D5)
- Forbidden: `get_vector`, `get_axis`. (ADR-0009 D1)

---

## Acceptance Criteria

*From Input AC-27 and AC-28 (ADR-0009 Validation 1, formulas 1 and 2):*

- [x] **GIVEN** `dz_inner` 0.15 and `dz_outer` 0.95, **WHEN** stick_raw is 0, 0.15, 0.50, 0.95 and 1.42, **THEN** stick_scaled is 0, 0, 0.4375, 1 and 1; and **GIVEN** an exponent of 1.5, **WHEN** stick_scaled is 0, 0.4375, 0.5 and 1, **THEN** stick_shaped is 0, 0.289, 0.354 and 1 (to 0.001), and with exponent 1.0 each output equals its input.

---

## Implementation Notes

- Pure static functions in `src/input/input_formulas.gd`, called by `InputSystem`; tests call them directly and through a pad event.

---

## Out of Scope

- Stories 013 and 014: `move` and `look` built on these.

---

## Files

- `src/input/input_formulas.gd`
- `tests/unit/input/input_stick_formulas_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_stick_formulas_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_stick_formulas_test.gd`, 5 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-005-read-input-delivers-every-event-in-order.md`
- Unlocks: `production/epics/input/story-013-move-is-never-longer-than-one.md`, `production/epics/input/story-014-look-rate-and-distance-kept-apart.md`

## Completion Notes

- Seen failing: `Identifier "InputFormulas" not declared` (parse error in `input_system.gd` and the suite) and, for `move()` through a pad event, `expected 0.4375 within 0.0001, got 0.0`.
- Built: `src/input/input_formulas.gd` (pure statics: `stick_scaled`, `stick_shaped`, and the later formulas). `InputSystem` stores raw axes and shapes them with `dz_outer` and `curve_exp_*` from `InputTuning` and `dz_inner_left` or `dz_inner_right` from `InputOptions`. The dead zone is measured on the stick's length.
- The direct tests passed at once, so the code was broken on purpose: dividing by `dz_outer` alone failed `test_dead_zone_...` (`raw 0.500000 expected 0.4375, got 0.368`) and the pad-event test; `return scaled` for the curve failed `test_curve_with_exponent_one_and_a_half_...` (`expected 0.289, got 0.4375`). Restored.
- Tests: `tests/unit/input/input_stick_formulas_test.gd`, 5 pass.
