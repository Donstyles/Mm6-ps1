# Story 023: A rebind swaps a clash, refuses what rule 7 forbids, and resets per device

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-006-saved-binding-rows-are-applied.md`, `production/epics/input/story-009-contexts-and-rule-17-cancel.md`
- Unlocks: `production/epics/input/story-024-capture-takes-the-next-input.md`, `production/epics/input/story-025-a-new-action-is-a-data-row.md`
