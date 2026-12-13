# Story 037: A controller lost during Loading pauses play when it begins, unless a device has answered since

> **Epic**: Frame loop, clocks and modes
> **Status**: Complete
> **Layer**: Foundation (system 6 Game flow, `src/flow/`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Loading does not allow the pause menu, so a controller lost there is remembered and acted on when Exploring begins; a press from any device before then shows the player is back, and clears it.

**GDD**: `design/gdd/game-flow.md` (rule 17, remembered; AC-19)
**Requirement**: `TR-flow-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 9: `_reasons` (rule 17) are kept; Decision 3 step 1d: when the top changes, the held reasons are looked at again and Pause asked for if they hold and the new top allows it. `input_arrived_after_loss` clears the controller reason.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: a handler only records or defers. (ADR-0006 D5)

---

## Acceptance Criteria

*From GDD AC-19:*

- [ ] **GIVEN** Loading on top and `controller_lost` handled, **WHEN** Loading ends into Exploring and no `input_arrived_after_loss` came, **THEN** Pause is on top within two frames of Exploring beginning with the reason "controller lost"; **AND GIVEN** `input_arrived_after_loss` came before Loading ended, **THEN** Pause is not entered.

---

## Implementation Notes

*Derived from ADR-0004 Decision 3:*

- Unit-level: call the handlers directly and drain, as ADR-0006 Validation 6 does; the wires exist from story 036.

---

## Out of Scope

- Input's detection of the first input after a loss: input epic.

---

## Files

- `src/flow/game_flow.gd`
- `tests/unit/flow/flow_reason_remembered_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/flow/flow_reason_remembered_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-036-controller-lost-pauses-with-reasons.md`
- Unlocks: None

## Notes (built 2026-12-13)

Mostly covered by story 036's look-again. Seen failing with the clear removed (`_on_input_arrived_after_loss` made `pass`): `FAIL tests/unit/flow/flow_reason_remembered_test.gd::test_input_arriving_before_loading_ends_clears_the_reason` / `line 52: expected &"exploring", got &"notice"`. The remembered-through-Loading test passed on first run after 036's code (it was written with 036's code absent from view of its own failing run: not seen failing alone; it follows from the 036 code and is bitten by the same look-again). Tests drive the real wires through the rig's `ScriptedInputActions` rather than calling handlers, since a defer is refused outside a frame.
