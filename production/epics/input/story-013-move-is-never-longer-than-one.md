# Story 013: move is never longer than 1, keys and stick compared not added, and the last key pressed wins

> **Epic**: Input and bindings
> **Status**: Complete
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

- [x] **GIVEN** Exploring, **WHEN** W is held and the stick pushed left with length 0.44, **THEN** `move` is (0, -1), and when W is let go it is (-0.44, 0); W and D held with the stick centred give length 1; W held with the stick fully forward gives length 1, not 2; nothing held gives (0, 0); and with A held, D going down makes `move` point right and D going up (A still held) makes it point left.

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

**Status**: [x] `tests/unit/input/input_move_test.gd`, 8 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-011-stick-dead-zone-and-curve.md`
- Unlocks: `production/epics/input/story-033-move-turn-and-attack-in-one-frame.md`

## Completion Notes

- Seen failing: `expected (0.0, -1.0), got (0.0, 0.0)` (and the same for each key case; `move()` returned zero).
- Built: `InputSystem._work_out_move_and_look` runs at the end of each `read_input`. Keys: `_held` maps every down input to a press number, kept apart from the Waiting set; per axis the larger number wins (`InputFormulas.key_axis`, rule 15); the key direction is normalised. Stick: formulas 1 and 2 with `curve_exp_move`. `InputFormulas.combine` is formula 6: the longer, never the sum; a tie within 0.001 goes to the stick when the active device is a pad (always keys until story 015 builds the switch). `move` is zero outside contexts where `move` fires.
- Story 009's second open clause, the `move` half: closed (test in `input_contexts_test.gd`). The `navigate` half stays open for 016.
- Tests: `tests/unit/input/input_move_test.gd`, 8 pass.
