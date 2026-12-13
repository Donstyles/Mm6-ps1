# Story 027: Driven by the engine, keys type into the kit's field and Enter fires confirm, not the field's own submit

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1 (when the kit's Text entry field lands)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The proof with real engine events that the pass-through works with the kit's one `LineEdit`, and that a focused engine `Button` never acts on Enter by itself (the engine's `ui_*` actions never act).

**GDD**: `design/gdd/input-and-bindings.md` (AC-26)
**Requirement**: `TR-input-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input; ADR-0011: The interface layer
**ADR Decision Summary**: Engine-driven tests may use `Input.parse_input_event`, which arrives before the next `_process` (probe A); the kit owns one `LineEdit`, reads its text on `confirm` (ADR-0009 Guidelines 9, 10).
**ADR Version**: ADR-0009 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe F (Enter gives `confirm` and no `text_submitted`) becomes this test; IME and a screen reader are Validation 28, by hand.

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `Input.parse_input_event` appears only in engine-driven integration tests. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From ADR-0009 Validation 15 and 16:*

- [ ] **GIVEN** an engine-driven test (`await` frames) with `InputReader`, `InputSystem` and the kit's Text entry `LineEdit` focused, **WHEN** key events for "ab" then Enter are sent with `Input.parse_input_event`, and separately Enter is sent with an engine `Button` focused outside Text entry, **THEN** each event arrives in the next F2; the field holds "ab"; Enter fires `confirm` once and the field emits no `text_submitted`; and the focused `Button` emits no `pressed`.

---

## Implementation Notes

- Manual (Validation 28): Japanese IME on Windows and a screen reader; composition reaches the field, Enter commits and Escape cancels the composition without firing `confirm` or `back`; record in `production/qa/evidence/input-ime-evidence.md`.

---

## Out of Scope

- The kit's field itself: interface-kit epic.

---

## Files

- `tests/integration/input/input_text_entry_engine_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/input/input_text_entry_engine_test.gd`, must exist and pass; Validation 28's manual record.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-026-text-entry-passes-typing-keys.md`; the kit's Text entry field (interface-kit epic, no stories yet)
- Unlocks: None

### Carried in from story 024 (2026-12-13)

- Add `InputSystem.capturable(action, device, slot) -> bool` so the bindings screen offers only slots Capture accepts (`delete`'s keyboard slots are not).
- Test that a button action takes a stick direction at `stick_press`.
- Add Kp Enter to `confirm`'s keyboard defaults in `assets/data/input/input_actions.json` (ADR-0009 Decision 2).

#### Carried items: what was done (2026-12-13)

Story 027 stays Ready: its own work waits on the kit's Text entry field.

- Done: `InputSystem.capturable(action, device, slot_index) -> bool`. It is true when the action exists, the slot is 1 or 2, and the slot is not a keyboard slot of a `Bindings.FIXED_KEYS_ACTIONS` action (`delete`). It ignores the live context: it asks about the slot, not the moment. `_ask_capture` now calls it, so the two cannot drift apart. Tests in `tests/unit/input/input_capture_test.gd`: `test_capturable_answers_what_begin_capture_grants_for_every_shipped_slot` (every shipped action, both devices, both slots, checked against `begin_capture` in Menu) and `test_capturable_refuses_deletes_keyboard_slots_and_slots_that_do_not_exist`. Seen failing first: `SCRIPT ERROR: Invalid call. Nonexistent function 'capturable' in base 'RefCounted (InputSystem)'.`
- Done: `test_a_button_action_takes_a_stick_direction_at_stick_press`. `secondary`'s pad slot 2, a left-stick push under `stick_press` stays WAITING, and a push past `stick_press` (still under `capture_stick_min`, which the test checks) is taken as `pad:left_stick_right`. It passed at once. I broke the code on purpose (`_capture_take` skipped every stick pull, not only those on axis actions) and saw `line 338: past stick_press: the direction is taken expected 2, got 1` and `line 339: expected ["pad:left_stick_right"], got []`. Restored, and it passes.
- **Not done: Kp Enter on `confirm`'s keyboard defaults.** The data cannot hold it without a design change:
  - A button slot holds exactly one input (`InputSchema.slot_fault`: "one button").
  - `confirm`'s two keyboard slots are Enter and Space, which is the GDD's defaults table ("Enter (second slot: Space)"). The GDD's Text entry edge case also depends on Space being `confirm`'s second slot.
  - The only other column is `reserved_keys`. A reserved Kp Enter would be locked on the bindings screen, would cancel any Capture when pressed (rule 8), and could never be bound to another action.
  - The ADR-0009 note says "made true in the data". The data has no place for it that keeps the GDD table. A lead or game-designer has to pick one of these:
    - (a) Kp Enter in `confirm.reserved_keys`, accepting the reserved behaviour.
    - (b) Kp Enter replaces Space in `keys_2`, which changes the GDD table and the Space edge case.
    - (c) A schema change for a fixed extra default, such as an `also_keys` column outside the slots.
    - (d) Drop Kp Enter from ADR-0009 Decision 2 and GDD Text entry wording.

### Lead rulings on the carried items (2026-12-13)

1. **Kp Enter goes in `confirm.reserved_keys`** (option a). Confirm keeps Enter and Space in its two slots as the GDD table says; Kp Enter always confirms, is shown locked on the bindings screen, and cancels a Capture like any reserved key. The cost (Kp Enter cannot be bound to another action) is small. Built in this story, test first. A GDD one-liner for the owner records it.
2. `InputSystem.capturable` is approved; dated note in ADR-0009.
