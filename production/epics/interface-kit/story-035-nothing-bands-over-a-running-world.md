# Story 035: Over a running world no piece spans the edge frame, and no target is under 16 units, checked from `describe()`

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 10: no band over a running world (the owner's "No full opaque bands"). Rule 9: every focusable or clickable target at least 16 units. Both are checked on `describe()` of every screen at 1280x720, and the HUD's when it exists.

**GDD**: `design/gdd/interface-foundation.md` (rules 9, 10; AC-12)
**Requirement**: `TR-ui-005`, `TR-ui-001` (interface half)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 3: no piece shown over a running world spans the edge frame, checked on `describe()` (Validation 9). Validation 9: on `describe()` of every screen and the HUD at 1280x720, nothing focusable or clickable under 16 units; over a running world nothing spans the edge frame.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-12 and ADR-0011 Validation 9:*

- [ ] **GIVEN** a 16:9 canvas and `edge_margin` 8, **WHEN** over-world test pieces 624 and 640 units wide and one 344 high are checked, **THEN** each is reported, and one 623 wide is not; **AND WHEN** `describe()` of every screen under `src/ui/screens/` is checked at 1280x720, **THEN** nothing focusable or clickable is under 16 units.

---

## Implementation Notes

- One check function in `src/ui/kit/kit_checks.gd`, used by the test and by a debug assert.

---

## Out of Scope

- The HUD's lasting cover (HUD formula 9): HUD epic.

---

## Files

- `src/ui/kit/kit_checks.gd`
- `tests/unit/ui/ui_over_world_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_over_world_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-009-screen-definitions-are-checked.md`
- Unlocks: None
