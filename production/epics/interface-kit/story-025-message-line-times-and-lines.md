# Story 025: A message shows for formula 6's time, at most `message_lines_max` at once, and a repeat restarts its time

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Formula 6 gives how long a message shows from its length. Rule 25: at most `message_lines_max` lines; a fourth waits until the first goes; asking for a message already showing shows one line and restarts its time.

**GDD**: `design/gdd/interface-foundation.md` (formula 6; rule 25; AC-36, AC-37)
**Requirement**: `TR-ui-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer
**ADR Decision Summary**: Decision 6: the message line is a model, `MessageLine`: `post(key, args)` from a step or an answer, timed by formula 6 in `Kit.present`, dropped on a base change, held under a sheet; the HUD draws it. `UiFormulas.message_time`.
**ADR Version**: ADR-0011 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic); pure GDScript here
**Engine Notes**: None.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: tests live in `tests/unit/ui/`. (ADR-0011 D10)

---

## Acceptance Criteria

*From Interface foundation AC-36 and AC-37:*

- [ ] **GIVEN** the starting values, **THEN** a message of 39 characters shows for 3.84 s, one of 5 for 2.0 s and one of 120 for 8.0 s; **AND GIVEN** `message_lines_max` 3, **WHEN** four different messages are posted in one frame, **THEN** three show and the fourth shows when the first has gone; **WHEN** a message now showing is posted again, **THEN** one line shows and its time starts again.

---

## Implementation Notes

- `src/ui/kit/message_line.gd`; `message_time` in `ui_formulas.gd`.

---

## Out of Scope

- Story 026: holding and dropping. The HUD's drawing: HUD epic.

---

## Files

- `src/ui/kit/message_line.gd`, `src/ui/kit/ui_formulas.gd`
- `tests/unit/ui/ui_message_line_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/ui/ui_message_line_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-006-kit-node-layers-and-steps-at-boot.md`
- Unlocks: `production/epics/interface-kit/story-026-messages-held-under-a-sheet-dropped-on-a-base-change.md`
