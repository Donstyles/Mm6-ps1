# Story 025: An action added by another system as a data row is listed, rebindable, and swaps on a clash

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Later systems add actions (rule 19). Adding one must be a data row plus a context entry and the code that reads it, never a change in Input.

**GDD**: `design/gdd/input-and-bindings.md` (rule 19; AC-22)
**Requirement**: `TR-input-015`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Adding an action is a row of `input_actions.json` plus the code that reads it (Decision 10).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: data lives in `assets/data/input/`. (ADR-0009 D10)

---

## Acceptance Criteria

*From Input AC-22:*

- [ ] **GIVEN** a test action row (name, context, kind, a default for each device) added to the actions data with no change to `src/input/`, **WHEN** the bindings are listed and the action rebound, **THEN** it is listed with its defaults, it can be rebound, it fires in its context, and binding it to an input already used in its context produces AC-07's swap naming the action that moved.

---

## Implementation Notes

- The test builds the extra row with the `ActionDefs` factory; a grep-free proof that no Input code changed is the test running against the shipped `src/input/` unmodified.

---

## Out of Scope

- Real new actions: their owners' epics.

---

## Files

- `tests/unit/input/input_added_action_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_added_action_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_added_action_test.gd`, 4 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-023-rebinding-keeps-rule-7.md`
- Unlocks: None

## Completion Notes

- Seen failing: the first run gave `SCRIPT ERROR: Invalid access to property or key 'reserved_keys' on a base object of type 'Dictionary'.` at `ActionDef.from_row` (exit 3): `ActionDefs.row` leaves out `reserved_keys` and `reserved_pad`, which the schema defaults; the test now merges those two empty lists into the row. No assertion failed against Input's behaviour, because story 023 had already built `set_slot`; that is the story's point (no change to `src/input/`).
- Built: test only. The extra row `test_wave` (Exploring button, G and the right stick click) is made with the `ActionDefs` factory and appended to `InputDefs.shipped()`; it is listed with its defaults and nothing to save, fires in Exploring and not in Menu, is rebound to H, and set to E swaps with `use`, the result naming `use`.
- `src/input/` was not changed for this story.
