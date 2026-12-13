# Story 011: A mode change is announced in rule 20's order, each announcement once

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Input, the kit, Sound and the settings notice all learn of a mode change only from Game flow's three announcements, in a fixed order: what changed, the level if it changed, then the top. The launch (story 013) announces Boot with them on frame 1, so they come before it.

**GDD**: `design/gdd/game-flow.md` (rule 20; AC-22)
**Requirement**: `TR-flow-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Decision 9: `apply_pending` changes the stack, works out the level (formula 1), then emits `mode_changed`, `level_changed` (only if changed) and `top_changed`; `top_changed` whenever any `TopState` field changes, `base_mode_id` included; records made per change, never per frame. ADR-0006 Decisions 6 and 11: one burst, state final before it, `_announcing` set around it only, every command refused with one fault while it is set; `asker_told` and `closing_began` are bursts of their own.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Emission is synchronous; listeners run in connection order (ADR-0006 P1a).

**Control Manifest Rules (Foundation)**:
- Required: an owner makes its state final, sets `_announcing`, emits the burst, and refuses every command (one fault) while announcing. (ADR-0006 D6)
- Required: announce with `signal.emit(...)`; an announced record is never changed after the emit. (ADR-0006 D2, G1)
- Forbidden: `emit_signal(`. (ADR-0006 G1)

---

## Acceptance Criteria

*From GDD AC-22 and ADR-0006 Validations 2, 3 and 5 for Game flow:*

- [x] **GIVEN** a recording listener on `mode_changed`, `level_changed` and `top_changed` and Exploring on top, **WHEN** Pause is entered on `open_system_menu`'s request, **THEN** the listener receives, in order and once each, `mode_changed` (ENTERED, Pause), `level_changed(STOPPED)` and `top_changed` (Pause, context Menu, reasons ["asked by the player"], `base_mode_id` Exploring); `is_announcing()` is true inside each handler and false before and after; and a `request` made from inside a handler is refused with one fault and changes nothing.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9 and ADR-0006 Decision 6:*

- `TopState` is built once per change, before the burst; listeners may not change it.
- The reason "asked by the player" is derived from Game flow asking for Pause on `open_system_menu` (Decision 9, "The reason on top"). Build Game flow's handler `_on_system_menu_pressed()` here (it defers a named method that asks, ADR-0006 D5); the test calls the handler directly and drains, as ADR-0006 Validation 6 calls handlers with fixture values. No test-only method is added. Story 034 wires it to Input and adds its other cases.
- The reason strings are rule 11a's data (story 009); compare by key, not text.

---

## Out of Scope

- Story 026: announcing only on a change. Story 025: `PHASE_CHANGED`. The listeners' wires: events epic and each listener's epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_announcement_order_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_announcement_order_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-007-game-flow-applies-requests-next-frame.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-013-launch-leaves-boot-for-title-or-loading.md`

---

## Implementation Notes (as built, 2026-12-13)

- `GameFlow.apply_pending` now builds a `ModeChange` and `TopState` per change (reason by key: `asked by the player`, `asked by its owner`, `by itself`; `plates_wanted` not yet set), makes the state final, then emits `mode_changed`, `level_changed` (only if changed) and `top_changed` as one burst with `_announcing` set around it. Every command (`request`, `request_loading`, `slow`, and the unbuilt stubs through their fault) is refused with one fault while announcing.
- `_on_system_menu_pressed()` defers `_ask_pause_for_player`; story 034 wires it to Input. The test sets the Deferrer's phase to `f2_input` first (F7 refuses deferring).
- Test-first: 3 of 4 tests failed before the code (no handler); the refusal test was seen to fail with the guard disabled. The launch test passed at once because Boot's entry was already applied (written to pin the by-itself reason, not seen failing).
- `closed` of a base replacement is filled, but `closed_from_outside` tells are story 021's.
