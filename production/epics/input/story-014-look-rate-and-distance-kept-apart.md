# Story 014: look gives a stick rate and a raw mouse distance, kept apart, inverted per device and never smoothed

> **Epic**: Input and bindings
> **Status**: Ready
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

- [ ] **GIVEN** direction (0.8, -0.6), stick_shaped 0.289 and sensitivity 1.0, **THEN** look rate is (0.231, -0.173), and (0.231, 0.173) with up and down inverted; a full push right at sensitivity 3.0 gives (3.0, 0) and a centred stick (0, 0); **GIVEN** mouse sensitivity 1.5 with up and down inverted, a move of (24, -3) gives distance (36, 4.5), 5000 sideways in one frame gives 7500, and 1000 units over 10 or 100 frames sum the same; and at sensitivity 1.0 mouse moves of 10, 0, 40, 0 on four frames give distances 10, 0, 40, 0 on those same frames.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: None
