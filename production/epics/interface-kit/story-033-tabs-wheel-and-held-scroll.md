# Story 033: Tabs cycle pages, the wheel moves `wheel_rows`, and a held `scroll` moves `scroll_rate` rows a second

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 16 (revised): `tab_next` on the last page goes to the first page with focus on its remembered piece or its first; one wheel notch over a list moves `wheel_rows`; `scroll` held at a full push moves `scroll_rate` rows a second.

**GDD**: `design/gdd/interface-foundation.md` (rule 16; AC-62)
**Requirement**: `TR-ui-018`, `TR-ui-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 6 step 5: this frame's interface actions to the top layer, one act a frame. ADR-0009: `tab_next`, `scroll` and the wheel arrive as actions on the interface clock.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: every number comes from the kit's knobs. (ADR-0007)

---

## Acceptance Criteria

*From Interface foundation AC-62:*

- [ ] **GIVEN** a sheet with three tabs on its third page, **WHEN** `tab_next` is pressed, **THEN** the first page shows with focus on its remembered piece, or its first; **GIVEN** 30 rows, 10 visible, `wheel_rows` 3 and first row 0, **WHEN** the wheel turns one notch down over it, **THEN** the first row shown is 3; **GIVEN** `scroll_rate` 12, **WHEN** `scroll` is held at a full push for 1.0 s, **THEN** the list has moved 12 rows, to within one.

---

## Implementation Notes

- `kit_tabs.gd`; scroll in `kit_list.gd` on the interface clock.

---

## Out of Scope

- Story 032: formula 7.

---

## Files

- `src/ui/kit/kit_tabs.gd`, `src/ui/kit/kit_list.gd`
- `tests/integration/ui/ui_tabs_scroll_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_tabs_scroll_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-032-rows-scroll-into-view.md`
- Unlocks: None
