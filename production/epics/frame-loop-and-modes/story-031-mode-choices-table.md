# Story 031: Each choice on a mode Game flow owns does what Decision 9's table says, and anything else is refused

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Screens over Pause, the stand-in Defeat and Game flow's notices cannot hold Game flow's private token, so they answer through `ModeChoices`, a second narrow base App hands only to the interface layer. This story completes the adapter.

**GDD**: `design/gdd/game-flow.md` (rules 11b, 16, 17, 18, 19)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection
**ADR Decision Summary**: ADR-0004 Decision 9: `choose(mode_id, choice)` is accepted only when `mode_id` is on top, Game flow owns it, and the choice is one it offers; else refused with one fault; applied at the next F0. Table: `pause` resume, quit; `defeat` try_again (Loading with the launch tasks), quit; `notice` stall keep_waiting, give_up; failure try_again, quit; quit_only quit; controller_lost dismiss. ADR-0005 Decision 3: the adapter holds only method Callables.
**ADR Version**: ADR-0004 2026-12-12; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: `ModeChoices` go only to the interface layer. (ADR-0004 D9)
- Required: an adapter holds Callables, never its owner. (ADR-0005 D3)

---

## Acceptance Criteria

*From ADR-0004 Validation 5a:*

- [ ] **GIVEN** Game flow's `mode_choices()` adapter, **WHEN** each row of Decision 9's choice table is chosen on its mode on top, **THEN** each does what the table says from the next frame (Pause `resume` puts the mode beneath on top; `quit` begins closing; Defeat `try_again` puts Loading alone with the launch tasks; each notice choice as stories 028 to 030 and 036); **AND WHEN** `choose` names a mode not on top, a mode Game flow does not own (a kit Notice), or a choice not offered, **THEN** each is refused with one fault and nothing is applied.

---

## Implementation Notes

*Derived from ADR-0004 Decision 9:*

- `ModeChoicesAdapter` as a private inner class of `GameFlow` holding Callables (as App's `AppExitAdapter` does, `src/app/app.gd`), returned by `mode_choices()`.
- Defeat's launch tasks are those `start` was given (rule 11b, an attempt starts as the first did).

---

## Out of Scope

- The screens that call it: title-screen, interface-kit and HUD epics.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_mode_choices_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_mode_choices_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-030-leave-failure-give-up-and-overflow-end-play.md`, `production/epics/frame-loop-and-modes/story-025-defeat-phases-and-plates.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-032-game-flow-notices-and-the-kit.md`
