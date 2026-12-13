# Story 035: Losing window focus puts Pause on top within two frames when pause_on_focus_loss is on

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`, with Input's announcement and the player option)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A window in the background is a case where play cannot go on (rule 17). `pause_on_focus_loss` is a player option (Tuning Knobs), handed to Game flow by App's options handout as `set_pause_on_focus_loss(on)`, not read from Settings.

**GDD**: `design/gdd/game-flow.md` (rule 17, focus; AC-18)
**Requirement**: `TR-flow-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture; ADR-0015: Settings and the options file
**ADR Decision Summary**: ADR-0004 Decision 8: InputReader records the window focus notifications; F2 delivers them; Input announces `focus_lost`; Game flow's listener defers its rule-17 check to F2's drain, which asks for Pause ("window in the background") if `pause_on_focus_loss` is on and the top allows it: Pause on top at N+1. ADR-0015 Decision 8: owners get options through the options handout's `set_options`-style call, which only stores. Key Interfaces: `GameFlow.set_pause_on_focus_loss(on)`.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: all Accepted. ADR-0015 names ADR-0003 (Proposed) for its write method only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The application focus notifications arrive 16 frames late (P6) and are not used. Validation 20 (Windows, macOS) is the QA lead's on real machines.

**Control Manifest Rules (Foundation)**:
- Required: InputReader records `WM_WINDOW_FOCUS_OUT` and `_IN`. (ADR-0004 D8)
- Forbidden: an owner holding Settings or `OptionsView`. (ADR-0015 D8, G6)

---

## Acceptance Criteria

*From GDD AC-18 (Game flow's part):*

- [ ] **GIVEN** Game flow wired to a `ScriptedInputActions`, Exploring on top and `set_pause_on_focus_loss(true)`, **WHEN** `focus_lost` is emitted in `f2_input`, **THEN** Pause is on top next frame with the reason "window in the background"; **WHEN** `focus_regained` is emitted, **THEN** Pause stays on top; **AND GIVEN** `set_pause_on_focus_loss(false)`, **THEN** Exploring stays on top and the world clock keeps moving.

---

## Implementation Notes

*Derived from ADR-0004 Decision 8:*

- Handlers `_on_focus_lost`, `_on_focus_regained` record the held reason and defer the check; add their wires and rows (`wire_game_flow`).
- The held reason is rule 17's `_reasons`; story 036 adds the controller and the two-reasons case.

---

## Out of Scope

- Input's release of held actions marked cancelled (ADR-0004 Validation 15): input and hero-actions epics.

---

## Files

- `src/flow/game_flow.gd`
- `src/app/wiring.gd`, `src/app/wiring_catalogue.gd`
- `tests/integration/flow/flow_focus_loss_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_focus_loss_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-034-system-menu-opens-pause.md`; across epics, `OptionsHandout` from `production/epics/settings-and-options/EPIC.md` for the real option (no stories yet; the test calls `set_pause_on_focus_loss` itself)
- Unlocks: `production/epics/frame-loop-and-modes/story-036-controller-lost-pauses-with-reasons.md`

## Notes (built 2026-12-13)

Seen failing first: `SCRIPT ERROR: Invalid call. Nonexistent function 'set_pause_on_focus_loss' in base 'RefCounted (GameFlow)'.` (tests/integration/flow/flow_focus_loss_test.gd:21). Built `set_pause_on_focus_loss`, `_on_focus_lost`, `_on_focus_regained`, the wires, and removed the two Game flow rows from `NOT_YET_WIRED`. The field defaults to on (the GDD default) until the options handout hands the player's value; a lead may want that default read from data when the settings epic lands.
