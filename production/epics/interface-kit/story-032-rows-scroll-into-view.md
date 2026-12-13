# Story 032: The focused row is kept in view by formula 7

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Formula 7: the first row shown keeps the focused row in view with `scroll_lead` rows around it.

**GDD**: `design/gdd/interface-foundation.md` (formula 7; AC-24)
**Requirement**: `TR-ui-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: `UiFormulas.first_row` (formula 7); `KitList` and text blocks scroll by it (Decision 9).
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); pure GDScript here
**Engine Notes**: None.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-24:*

- [ ] **GIVEN** 30 rows, 10 visible, `scroll_lead` 1 and first row 0, **WHEN** focus moves to row 9, **THEN** the first row shown is 1; to row 29, 20; to row 0, 0; **GIVEN** 5 rows and 10 visible, **THEN** it is always 0.

---

## Implementation Notes

- `first_row` in `ui_formulas.gd`; `KitList` applies it in `lay_out`.

---

## Out of Scope

- Story 033: wheel and held scroll.

---

## Files

- `src/ui/kit/ui_formulas.gd`, `src/ui/kit/kit_list.gd`
- `tests/unit/ui/ui_scroll_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_scroll_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-008-one-focus-moves-by-formula-4.md`
- Unlocks: `production/epics/interface-kit/story-033-tabs-wheel-and-held-scroll.md`, `production/epics/interface-kit/story-014-words-fit-their-pieces.md`
