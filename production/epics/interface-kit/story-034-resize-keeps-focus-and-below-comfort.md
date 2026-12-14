# Story 034: A resize lays out again in the same frame, keeping focus, page and row, and the kit knows a display below comfort

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Edge Cases: a window resized with a sheet open lays out on that frame, focus and the focused row stay, and no arrival replays. Rule 5: below 1280x720 the kit reports that the lettering is below a comfortable size, for the options screen's line (system 35, not built: its screenshot is that screen's story).

**GDD**: `design/gdd/interface-foundation.md` (rule 5; Edge Cases; AC-07; AC-66's mechanism)
**Requirement**: `TR-ui-002`, `TR-ui-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 2: each frame, first in `step_interface`, the kit reads `WindowSize.pixels()`; on a change it refills `UiUnits` and lays out OverWorld, Screens and Notices; focus, page and scroll row kept; no arrival replayed; `UiUnits.below_comfort()` feeds the options screen's line. Validation 11 (combat room resized mid-pause, relayout time logged); Validation 13 (a person on a real machine, a display smaller than 1280x720 or with a task bar).
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: OS scaling and a small display need a real machine (Verification Required).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: position and size are set only in `lay_out`. (ADR-0011 Guidelines)
- Guardrail: relayout about 1.2 ms per 75 nodes (spike); log it. (ADR-0011 D2)

---

## Acceptance Criteria

*From Interface foundation AC-07 and AC-66's mechanism (ADR-0011 Validation 11):*

- [ ] **GIVEN** a test sheet open at 1920x1080 with focus on row 12 of a list, **WHEN** the window becomes 1600x900, **THEN** on that frame ui_scale is 2.5, focus is still on row 12, row 12 is in view, no arrival plays and the relayout time is logged; **AND GIVEN** a `FixedWindowSize` of 1024x600, **THEN** `below_comfort()` is true, and at 1280x720 false.

---

## Implementation Notes

- Validation 13's manual check on the owner's Windows machine is recorded in `production/qa/evidence/interface-kit-story-034-resize/real-machine.md`.

---

## Out of Scope

- The options screen's line itself: system 35.

---

## Files

- `src/ui/kit/kit.gd`, `src/ui/kit/ui_units.gd`
- `tests/integration/ui/ui_resize_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_resize_test.gd`, passing under `bash tests/run.sh`; the real-machine note.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-032-rows-scroll-into-view.md`, `production/epics/interface-kit/story-018-pointer-hover-and-click-on-release.md`, `production/epics/interface-kit/story-045-the-title-ground-fills-the-window-at-any-aspect.md` (the sheet root fills the window after a resize)
- Unlocks: None
