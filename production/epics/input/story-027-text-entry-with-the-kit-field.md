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
