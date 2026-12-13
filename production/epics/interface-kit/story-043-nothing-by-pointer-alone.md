# Story 043: Every act on the kit sheet can be done with keys alone and with a controller alone, and a drag starts only past `drag_start`

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (the kit sheet); the menu proof re-runs it with Hero menus
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 17: nothing by pointer alone; every act has a key and a controller way; pick up and put down moves an item between cells with `confirm`, `navigate`, `confirm`. Rule 16: a drag begins only past `drag_start` units. AC-25 names the menu proof (one hero's equipment and spell screen, system 32), not built; this story proves it on the kit sheet and the menu proof re-runs it.

**GDD**: `design/gdd/interface-foundation.md` (rules 16, 17; AC-25, AC-63)
**Requirement**: `TR-ui-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 5: the press focuses and shows Pressed; the act is on release over the same piece; past `drag_start` a drag. Decision 4: every piece reachable by `navigate`. ADR-0009: `ScriptedInputActions` for scripted runs by device.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Forbidden: a kit piece has no `_gui_input`. (ADR-0011 D3)

---

## Acceptance Criteria

*From Interface foundation AC-25 (on the kit sheet) and AC-63:*

- [ ] **GIVEN** the kit sheet, **WHEN** every act in its definition is carried out by a run using controller inputs only and again by a run using keys only, **THEN** every act completes and neither run moved the pointer; **AND GIVEN** two pack cells A and B with an item in A and focus on A, **WHEN** `confirm`, `navigate` to B and `confirm` are pressed, **THEN** the item is in B with no pointer input; with `drag_start` 3 a press on A and 2 units of movement released over A acts as a click, and 3 units begins a drag.

---

## Implementation Notes

- `kit_cell.gd` for pick up and put down; the kit sheet gains two test cells.

---

## Out of Scope

- The menu proof screen: Hero menus (system 32), when designed.

---

## Files

- `src/ui/kit/kit_cell.gd`, `src/ui/screens/kit_sheet/kit_sheet.tscn`
- `tests/integration/ui/ui_no_pointer_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_no_pointer_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-018-pointer-hover-and-click-on-release.md`, `production/epics/interface-kit/story-033-tabs-wheel-and-held-scroll.md`
- Unlocks: None
