# Story 023: A rebind swaps a clash, refuses what rule 7 forbids, and resets per device

> **Epic**: Input and bindings
> **Status**: Complete
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

The player may rebind anything except the reserved inputs, and the game must never be left with an essential action unbound (rule 7). A clash in a shared context swaps; a swap that would make a new clash is refused; contexts that share no context never clash.

**GDD**: `design/gdd/input-and-bindings.md` (rule 7; AC-07, AC-08, AC-09, AC-10, AC-11, AC-46 first clause, AC-59)
**Requirement**: `TR-input-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: `Bindings.set_slot(action, device, index, codes, out: RebindResult)` gives `APPLIED`, `SWAPPED` (naming the action that moved), `TAKEN` or `REFUSED` with a `Why` (`RESERVED`, `ESSENTIAL`, `NEW_CLASH`, `TYPING_KEY`, `NOT_FOR_ACTION`, `OTHER_SLOT`, `FIXED`); `reset_action`, `reset_device`, `reset_all`; a change emits `bindings_changed` from `read_input` (Decision 9).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: R55's typing-key check (Semicolon on `delete`) with `EngineInputHost` headless (probe E) as well as the fake.

**Control Manifest Rules (Input, ADR-0009)**:
- Forbidden: `InputMap`, `action_press`; never touch `ui_*`. (ADR-0009 D1)

---

## Acceptance Criteria

*From ADR-0009 Validation 5 and Input AC-07 to AC-11, AC-46, AC-59:*

- [ ] **GIVEN** defaults, **WHEN** the rebinding cases of AC-07 (use to left mouse: swap, `attack` gets E, result names `attack`), AC-08 (empty `open_map` slot to left mouse refused naming `attack`, nothing changed), AC-09 (Esc and the Menu button refused, still `open_system_menu`/`back`), AC-10 (keyboard `use` to F: pad unchanged, Menu `secondary` keeps F, no clash), AC-11 (reset keyboard and mouse keeps the three pad changes), AC-46 (pad `confirm` to the right face button: `back` moves to the bottom face button in Menu, Conversation and Text entry alike, result names `back`, Exploring `use` keeps it) and AC-59 (`tab_next` to Backspace applied silently, then to Enter refused naming `delete`, nothing else changed) are run, and Semicolon on `delete` is asked, **THEN** each gives exactly the GDD's result and `bindings_changed` is emitted once per applied change, in the next `read_input`.

---

## Implementation Notes

- `src/input/rebind_result.gd`; `InputRequests` methods the kit calls (Key Interfaces) forward to `Bindings`.
- One test function per GDD criterion (`test_ac07_...` style names under the project's `test_<scenario>_<expected>` rule).

---

## Out of Scope

- Story 024: Capture. Story 026: `delete`'s fixed keyboard slots in Text entry.

---

## Files

- `src/input/bindings.gd`, `src/input/rebind_result.gd`, `src/input/input_requests.gd`, `src/input/input_system.gd`
- `tests/unit/input/input_rebinding_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_rebinding_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/unit/input/input_rebinding_test.gd`, 18 tests pass.

---

## Dependencies

- Depends on: `production/epics/input/story-006-saved-binding-rows-are-applied.md`, `production/epics/input/story-009-contexts-and-rule-17-cancel.md`
- Unlocks: `production/epics/input/story-024-capture-takes-the-next-input.md`, `production/epics/input/story-025-a-new-action-is-a-data-row.md`

## Completion Notes

- Seen failing (test written first): `SCRIPT ERROR: Invalid call. Nonexistent function 'set_slot' in base 'RefCounted (InputSystem)'.` (the run exits 3), then after the first build `line 232: expected 5, got 0` (the mouse's movement accepted on `move`).
- Built: `Bindings.set_slot` (checks in ADR order: RESERVED, OTHER_SLOT, NOT_FOR_ACTION, TYPING_KEY, FIXED, REPEATED_DIRECTION, then clash with SWAPPED or TAKEN, NEW_CLASH by ruling R54, ESSENTIAL with reserved inputs counted), applied whole on a trial copy or not at all, a refusal logged on the `input` tag; `reset_action` (each slot through `set_slot`), `reset_device`, `reset_all`, `revision()`. `InputSystem.set_slot`, `reset_action_bindings`, `reset_device_bindings`, `reset_all_bindings` and `bound_slot`; `bindings_changed` is emitted once per applied change (a reset is one change, a reset that changes nothing emits nothing) in the next `read_input`, after `input_arrived_after_loss`.
- Tests: one per GDD criterion (`test_ac07_...` to `test_ac59_...`), Semicolon on `delete` refused `TYPING_KEY` with `EngineInputHost` headless and with the fake, plus other-slot, may-not-hold, repeated direction, TAKEN, the resets and the signal count. `InputDefs.shipped()` (tests/support/factories/input_defs.gd) builds every shipped row in memory.
- Deviations for a lead: (1) `InputSystem.set_slot` and `bound_slot` are public calls not in ADR-0009's Key Interfaces; the kit needs a direct change (AC-61's "asked for directly") and one slot for the bindings screen. (2) `src/input/input_requests.gd` (in this story's Files) is not created: the ADR's `InputRequests` holds only overlay calls, so it comes with story 024 (Capture) and 026 (Text entry). (3) Which actions may hold the mouse's movement (`look`), may not hold a typing key and have fixed keyboard slots (`delete`) are consts in `bindings.gd` naming rulings R55, R56 and R97, not data columns. (4) Decision 9 step 4's "the reader's taken set is rebuilt" is left to story 026, which owns `set_key_passthrough`.
- Swap of a multi-input slot: when the other action's slot holds the whole input, it takes this slot's old inputs; when both are four-input slots it takes the old input at the same position; otherwise it loses the input (its slot is cleared, as a slot of several inputs is no longer whole) and the essential check applies.

### Lead rulings (2026-12-13, after the build)

1. **AC-61 against ADR-0009's order:** the ADR order stands (TYPING_KEY before FIXED). X on `delete` is refused either way; only the reason word differs. A GDD one-liner for the owner aligns AC-61. Recorded in ADR-0009's review record.
2. **`InputSystem.set_slot` and `bound_slot`:** approved, added to ADR-0009 by a dated note.
3. **`input_requests.gd`:** moves to story 024 and 026, where its overlay calls live.
4. **Rule 7's structural limits as constants in `bindings.gd`:** accepted. They are rules of the game's controls, not tuning values.
5. **Decision 9's fourth step (the reader's taken set rebuilt):** owed to story 026, with `set_key_passthrough`.
6. **Swap rule for slots of several inputs** (as built: one-input slot takes the old inputs; two four-input slots swap by position; otherwise the other slot is cleared and the essential check applies): accepted. A GDD one-liner for the owner records it.
