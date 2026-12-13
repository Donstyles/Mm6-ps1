# Story 001: Every input has one code and one text form, and its device kind comes from the event's class

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Bindings in data and in the player's file are text (`"key:W"`, `"pad:trigger_right"`); in play they are plain ints (`InputCode`). The device kind is taken from the event's class and the 4.7 device-id constants, never `device == 0` (rule 1).

**GDD**: `design/gdd/input-and-bindings.md` (rule 1)
**Requirement**: `TR-input-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Inputs are ints built by `InputCode.key`, `mouse_button`, `wheel`, `mouse_motion`, `pad_button`, `pad_pull`, `pad_stick`, with `kind_of`, `device_kind_of`, `from_text`, `to_text`, `all_texts`; the device comes from the event's class (Decision 4).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted; depends on ADR-0004, 0005, 0006, 0007, all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `DEVICE_ID_KEYBOARD`, `DEVICE_ID_MOUSE` are 4.7 (probe A); `KeyLocation` present in 4.7.2 (probe B). Re-probe on every engine upgrade (ADR-0009 Verification Required).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: the device comes from the event's class. (ADR-0009 D4)
- Forbidden: `event.device == 0` to tell keyboard or mouse. (ADR-0009 D4)

---

## Acceptance Criteria

*From ADR-0009 Decision 4 (TR-input-001):*

- [ ] **GIVEN** every code `InputCode` can make, **WHEN** each is turned to text and back, **THEN** `from_text(to_text(c)) == c` for all of them, `all_texts()` lists each text once, an unknown or malformed text gives `NONE`; and for synthetic events, an `InputEventKey` and an `InputEventMouseButton` give `KEYS_MOUSE` and an `InputEventJoypadButton` with `device` 0 gives `PAD`, whatever `device` holds.

---

## Implementation Notes

- `src/input/input_code.gd` (static only; `enum DeviceKind`, `enum Kind`); text forms as Key Interfaces (`key:W`, `key:Shift@left`, `mouse:left`, `wheel:up`, `pad:trigger_right`, `pad:left_stick`).
- Keys are physical keys (`physical_keycode`), with `KeyLocation` for left and right modifiers (rule 14).

---

## Out of Scope

- Story 022: the printed letter for a physical key.

---

## Files

- `src/input/input_code.gd`
- `tests/unit/input/input_codes_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_codes_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/input/story-002-input-data-is-checked-at-load.md`
