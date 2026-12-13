# Story 026: Messages wait under a sheet and come back after it, and a base mode change drops them all

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 25: no message is drawn while a sheet is open; a waiting message shows on the frame after it closes; a base mode change drops every message, showing or waiting, for good (ruling R88).

**GDD**: `design/gdd/interface-foundation.md` (rule 25; AC-64, AC-70)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0011 Decision 6: `MessageLine` dropped on a base change, held under a sheet, from the recorded `mode_changed`. ADR-0004: base changes are announced in F0.
**ADR Version**: ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: a handler of the kit writes only its own fields. (ADR-0011 Guidelines)

---

## Acceptance Criteria

*From Interface foundation AC-64 and AC-70:*

- [ ] **GIVEN** `message_lines_max` 3, three messages showing and a fourth waiting, **WHEN** a test sheet opens, stays open 10 s and closes, **THEN** no message is drawn while it is open and the fourth shows on the frame after it closes; **AND GIVEN** the same four, **WHEN** the base mode changes, **THEN** all four are dropped and the fourth is never drawn.

---

## Implementation Notes

- The hold and drop read the kit's recorded mode changes at step 2.

---

## Out of Scope

- Story 025: timing.

---

## Files

- `src/ui/kit/message_line.gd`, `src/ui/kit/kit.gd`
- `tests/integration/ui/ui_message_hold_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_message_hold_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-025-message-line-times-and-lines.md`, `production/epics/interface-kit/story-010-a-screen-shows-the-frame-after-its-mode.md`
- Unlocks: None

### Carried in (2026-12-13)

1. From story 017: move the kit sheet's sample hands under `Sheet` and take a fresh arrival capture into `production/qa/evidence/interface-kit-story-017-hand/` showing the hand settling with its words.
2. From story 025: a duplicate posted while the same message is waiting folds into the waiting one, test first.
3. From story 017: the kit sheet's working mark sits half off the sheet at its top right corner (see `interface-kit-story-017-working-mark/mark-2.png`); place it inside the sheet's margin, in the same fresh capture.
