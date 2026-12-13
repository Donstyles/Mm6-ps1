# Story 030: With a panel over a panel, the one brass hand is on the upper panel and the lower one rests

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; pieces drawn in Presentation)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 23: display stacking. Only the top layer takes input and shows the hand; a covered panel keeps its remembered piece, drawn at Rest.

**GDD**: `design/gdd/interface-foundation.md` (rule 23; AC-31); `design/ux/interaction-patterns.md` (Panel: Covered state)
**Requirement**: `TR-ui-008`, `TR-ui-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 4: a covered layer keeps its focus, drawn at Rest; `Focus` draws the one brass hand only beside the top layer's focused piece.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: Screenshot per `.claude/docs/run-and-observe.md`.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: screenshots kept in `production/qa/evidence/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-31:*

- [ ] **GIVEN** a test panel open over another test panel at 1920x1080, **WHEN** a screenshot is taken and retained in `production/qa/evidence/interface-kit-story-030-stacked-panels/`, **THEN** it shows one brass hand, on the upper panel, and the lower panel's remembered piece drawn at Rest.

---

## Implementation Notes

- Use the test panels of story 010 in a development scene.

---

## Out of Scope

- Story 031: the held world's dim.

---

## Files

- `production/qa/evidence/interface-kit-story-030-stacked-panels/01-stacked.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the retained screenshot in `production/qa/evidence/interface-kit-story-030-stacked-panels/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: None
