# Story 013: move is never longer than 1, keys and stick compared not added, and the last key pressed wins

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2 (the walk; the title does not read `move`)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Holding W and pushing the stick must not walk twice as fast (formula 6), and pressing D while A is held turns right, returning to left when D is let go (rule 15).

**GDD**: `design/gdd/input-and-bindings.md` (rule 15; formula 6; AC-18, AC-32, AC-37)
**Requirement**: `TR-input-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `move` length at most 1; keys and stick compared, never added; formula 6's 0.001 is the only literal number (Decision 5).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: every number from `InputTuning` or `InputOptions`, except formula 6's 0.001. (ADR-0009 D5)

---

## Acceptance Criteria

*From Input AC-18, AC-32, AC-37 (ADR-0009 Validation 1, formula 6):*

- [ ] **GIVEN** Exploring, **WHEN** W is held and the stick pushed left with length 0.44, **THEN** `move` is (0, -1), and when W is let go it is (-0.44, 0); W and D held with the stick centred give length 1; W held with the stick fully forward gives length 1, not 2; nothing held gives (0, 0); and with A held, D going down makes `move` point right and D going up (A still held) makes it point left.

---

## Implementation Notes

- Formula 6 in `input_formulas.gd`; the opposite-key rule keeps the last pressed of a pair per axis.

---

## Out of Scope

- Movement's use of `move`: party-movement-and-view epic.

---

## Files

- `src/input/input_formulas.gd`, `src/input/input_system.gd`
- `tests/unit/input/input_move_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_move_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: `production/epics/input/story-033-move-turn-and-attack-in-one-frame.md`
