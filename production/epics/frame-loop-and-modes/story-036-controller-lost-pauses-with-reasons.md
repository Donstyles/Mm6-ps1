# Story 036: A lost controller pauses with its reason and notice, and both rule 17 reasons in one frame pause once

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow, `src/flow/`, with Input's announcements)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

When the controller goes, the world must stop and the player must be told; where a menu is already open nothing changes but the reason is still announced, and the pause comes when the menu is left. Two causes in one frame give one Pause with both reasons.

**GDD**: `design/gdd/game-flow.md` (rule 17; AC-17, AC-37)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Decision 3 step 1d: if the top changed, look again at rule 17's held reasons and ask for Pause if they hold and the new top allows it. Decision 8: a lost controller goes the same way as focus. Decision 9: reasons "controller lost" and "window in the background" may be given at once; the `controller_lost` Notice (choice `dismiss`, any input answers it; Pause stays). ADR-0006 catalogue: `controller_lost` and `input_arrived_after_loss` Game flow D; `controller_returned` Game flow R.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Real device loss is the QA lead's on real machines.

**Control Manifest Rules (Foundation)**:
- Forbidden: a handler asking for a mode itself. (ADR-0004 G8)
- Required: `asker_told` and rule 20's announcements are separate bursts. (ADR-0006 D11)

---

## Acceptance Criteria

*From GDD AC-17 and AC-37 (Game flow's part):*

- [ ] **GIVEN** Exploring and a `ScriptedInputActions`, **WHEN** `controller_lost` is emitted, **THEN** within two frames Pause is on top with the reason "controller lost", the world step is 0, and Game flow's `controller_lost` Notice is asked for; **WHEN** `controller_lost` and `focus_lost` come in the same frame, **THEN** Pause is entered once with both reasons; **AND GIVEN** a Menu test overlay that does not allow the pause menu, **WHEN** focus is lost, **THEN** no mode changes and "window in the background" is announced once; when the overlay is left with focus still out, Pause is on top within two frames.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 3 and 8:*

- Add wires and rows for `controller_lost`, `controller_returned`, `input_arrived_after_loss`.
- "Announced once" with no mode change: a `top_changed` with the new reason on the same top (Decision 9: any `TopState` field change).

---

## Out of Scope

- Story 037: the reason remembered through Loading. The kit drawing the notice (AC-41): interface-kit epic.

---

## Files

- `src/flow/game_flow.gd`
- `src/app/wiring.gd`, `src/app/wiring_catalogue.gd`
- `tests/integration/flow/flow_controller_lost_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/flow/flow_controller_lost_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-035-focus-loss-pauses.md`, `production/epics/frame-loop-and-modes/story-032-game-flow-notices-and-the-kit.md`
- Unlocks: `production/epics/frame-loop-and-modes/story-037-lost-controller-remembered-through-loading.md`
