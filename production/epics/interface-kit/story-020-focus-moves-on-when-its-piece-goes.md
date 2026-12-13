# Story 020: When the focused piece goes, focus moves to the next, else the one before, else a "nothing here" row

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 15: focus is never lost. When its piece is removed it moves to the next piece of its list, else the one before; when the list is empty, one Unavailable row with the list's "nothing here" words takes focus.

**GDD**: `design/gdd/interface-foundation.md` (rule 15; AC-21)
**Requirement**: `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 4: at the start of each kit step `repair()` checks the focused piece; if not in the tree or not visible, focus moves to the next piece of its list, grid or plate, else the one before, else the layer's first; with none left, focus stays, no hand, one fault.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only writer of focus. (ADR-0011 D4)

---

## Acceptance Criteria

*From Interface foundation AC-21 (ADR-0011 Validation 3, rule 15's successor):*

- [ ] **GIVEN** a list of rows a, b and c with focus on b, **WHEN** b is removed and the kit steps, **THEN** focus is on c; **WHEN** c is removed, **THEN** focus is on a; **WHEN** a is removed, **THEN** one Unavailable row with the list's "nothing here" words has focus.

---

## Implementation Notes

- `Focus.repair()`; the "nothing here" row is a `KitList` feature with a `Text` key per list.

---

## Out of Scope

- Story 022: focus returning after a notice.

---

## Files

- `src/ui/kit/focus.gd`, `src/ui/kit/kit_list.gd`
- `tests/unit/ui/ui_focus_repair_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_focus_repair_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`
- Unlocks: None
