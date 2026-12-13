# Story 040: The guarded field keeps a valid draft on `confirm`, drops it on `back`, and refuses what cannot be kept

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: with the first screen that names a hero (no earlier than 2)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 39: typing starts on `confirm` or a click on the field; `back` restores the kept words, `confirm` keeps a valid draft trimmed at its ends; an empty draft in a field that may not be empty, a draft at its longest length, or a character the faces do not cover is refused with the refusal cue; a click on another key keeps the draft, then acts. The one typed text is a hero's name.

**GDD**: `design/gdd/interface-foundation.md` (rule 39; AC-51, AC-52, AC-54)
**Requirement**: `TR-ui-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0009: Input
**ADR Decision Summary**: ADR-0011 Decision 9: `KitField`, a guarded `LineEdit` (`FOCUS_CLICK`, `MOUSE_FILTER_IGNORE`, `max_length`); `begin_text_entry()` then `edit()`; the field never acts on `confirm` or `back`; the kit calls `end_typing(KEEP or DROP)` then `end_text_entry()`; `end_typing` holds the one order. ADR-0009 Decision 2: while Text entry is live Input takes Enter, keypad Enter, Escape and the focus-walk keys; every other key passes to the field. Validation 12 (keys pushed while typing); Validation 16 (dead keys, paste, an input method) by hand.
**ADR Version**: ADR-0011 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `LineEdit.cancel_ime` (P7); `push_input` key events run headless (P5, P7); dead keys and an input method need a real machine.

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: typed text uses the guarded `KitField`. (ADR-0011 D9)
- Required: `Focus` is the only caller of `grab_focus`, plus `KitField.edit()`. (ADR-0011 D4)

---

## Acceptance Criteria

*From Interface foundation AC-51, AC-52 and AC-54 (ADR-0011 Validation 12):*

- [ ] **GIVEN** a field holding "Ann", **WHEN** typing starts, "b" is typed and `back` pressed, **THEN** it holds "Ann", and with `confirm` instead it holds "Annb"; a draft of two spaces, "Cy" and two spaces is kept as "Cy"; an empty draft in a field that may not be empty is not kept, the refusal cue is asked and the reason line says why; at a longest length of 12 a thirteenth character, or a character the faces do not cover, leaves the draft unchanged and asks the refusal cue; a click on another key with a valid draft keeps the draft and that key acts; and the field never submits by itself.

---

## Implementation Notes

- Record Validation 16's real-machine check (dead keys, paste, Enter or Escape during a composition, on Windows) in `production/qa/evidence/interface-kit-story-040-field/real-machine.md`.

---

## Out of Scope

- Story 041: closing or covering while typing. Story 042: the letter board.

---

## Files

- `src/ui/kit/kit_field.gd`, `src/ui/kit/kit.gd`
- `tests/integration/ui/ui_field_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/ui/ui_field_test.gd`, passing under `bash tests/run.sh`; the real-machine note.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interface-kit/story-015-the-kits-cues-one-press-one-cue.md`; `production/epics/input/story-026-text-entry-passes-typing-keys.md`, `production/epics/input/story-027-text-entry-with-the-kit-field.md`
- Unlocks: `production/epics/interface-kit/story-041-closing-or-covering-ends-typing.md`, `production/epics/interface-kit/story-042-the-letter-board.md`
