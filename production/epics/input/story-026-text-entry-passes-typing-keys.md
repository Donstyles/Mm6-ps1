# Story 026: In Text entry typing keys pass to the field, and only confirm, back and the navigation keys are Input's

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The one exception to "every event is handled": in Text entry, keys other than those bound to `confirm`/`back` and Tab, Shift+Tab, Up, Down, Page Up, Page Down pass to the kit's single `LineEdit`, which brings IME, caret and paste. `delete`'s keyboard slots are fixed to Backspace and Delete; on a pad `delete` is an action.

**GDD**: `design/gdd/input-and-bindings.md` (rules 5, 7; States and Transitions 1; AC-26, AC-57, AC-58)
**Requirement**: `TR-input-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0011: The interface layer
**ADR Decision Summary**: `begin_text_entry`/`end_text_entry` (the kit, in its F2 step) set `InputReader.set_key_passthrough(true, taken_keys)`; a key not in `taken_keys` is left unhandled; a `confirm` bound to Space fires nothing in Text entry; pad `confirm` and `delete` fire; a keyboard change to `delete` is refused `FIXED`; a letter board reported open makes the live context Menu (ADR-0009 Decisions 2, 6, 9; ADR-0011).
**ADR Version**: ADR-0009 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: both Accepted (ADR-0011 names ADR-0002 for its world picture only). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Pass-through relies on not marking the event handled in `_input` so the focused `LineEdit` receives it (probe F).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `InputReader` marks every event handled, except Text entry's pass-through. (ADR-0009 D2)

---

## Acceptance Criteria

*From ADR-0009 Validation 11 and Input AC-26, AC-57, AC-58:*

- [ ] **GIVEN** defaults and Text entry begun, **WHEN** W, Space, Backspace and Left are pushed, **THEN** each is left unhandled for the field and fires nothing; Enter, Esc, Tab, Shift+Tab, Up, Down, Page Up and Page Down are handled and only Enter (`confirm` once) and Esc (`back`) fire; a `confirm` bound to Space fires nothing; a pad `confirm` and a pad button given to `delete` each fire once; a key in the first frame after `begin_text_entry` passes and fires nothing; Down in the frame after the Enter that ends Text entry is handled and fires `navigate` once under Menu; a keyboard change to `delete` is refused `FIXED`; `delete` has no default pad binding and one given then cleared is not refused; and with a letter board reported open over Conversation the live context is Menu (left face button `secondary`, right bumper `tab_next`) until it closes.

---

## Implementation Notes

- `taken_keys` is recomputed when bindings change and handed to the reader from `read_input`.

---

## Out of Scope

- Story 027: the real `LineEdit` driven by the engine.

---

## Files

- `src/input/input_system.gd`, `src/input/input_reader.gd`, `src/input/input_requests.gd`
- `tests/unit/input/input_text_entry_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_text_entry_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-023-rebinding-keeps-rule-7.md`, `production/epics/input/story-016-navigate-repeats-on-the-interface-clock.md`
- Unlocks: `production/epics/input/story-027-text-entry-with-the-kit-field.md`

### Carried in from story 023 (2026-12-13)

Decision 9's fourth step, the reader's taken set rebuilt after a binding change, is built here with `set_key_passthrough`. `input_requests.gd` is shared with story 024.
