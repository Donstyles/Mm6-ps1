# Story 042: With a controller, the letter board types into the draft, and the keyboard takes over without losing it

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: with the first screen that names a hero (no earlier than 2)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 40: with a controller active, `confirm` on a field opens the letter board (an ordinary grid, the field showing the draft) in the Menu context; `secondary` deletes; a keyboard key closes the board into Text entry with the draft kept; a controller press reopens it; "done" keeps the draft. Ruling R30: a board opened from a conversation returns to the Conversation context.

**GDD**: `design/gdd/interface-foundation.md` (rule 40; AC-53, AC-67)
**Requirement**: `TR-ui-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 9: with a controller active the letter board opens instead (`letter_board_opened()`, `_closed()`): an ordinary `KitGrid`; on a controller Input delivers `delete` and the kit applies it. ADR-0009: contexts from Game flow; Input's overlay requests for the board's context.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic)
**Engine Notes**: None beyond the epic's.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: `Focus` is the only writer of focus. (ADR-0011 D4)

---

## Acceptance Criteria

*From Interface foundation AC-53 and AC-67:*

- [ ] **GIVEN** a controller active and focus on an empty field, **WHEN** `confirm` is pressed, **THEN** the board opens with focus on its first key and the Menu context live; "A", "b" then `secondary` leave the draft "A"; the keyboard key x closes the board with the draft "A" and Text entry live; a controller press reopens it with "A"; "done" keeps "A"; **AND GIVEN** a test Conversation mode with a field, **WHEN** the board is opened, typed on, paged with the right bumper and closed with `back`, **THEN** the draft follows AC-67 and the live context is Conversation again.

---

## Implementation Notes

- `src/ui/kit/letter_board.tscn` built once by the kit.

---

## Out of Scope

- Story 040: the keyboard field.

---

## Files

- `src/ui/kit/letter_board.tscn`, `src/ui/kit/letter_board.gd`, `src/ui/kit/kit.gd`
- `tests/integration/ui/ui_letter_board_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_letter_board_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-040-the-field-keeps-or-drops-a-draft.md`
- Unlocks: None
