# Story 021: Losing the active controller cancels its held actions and is announced; on its return held buttons wait

> **Epic**: Input and bindings
> **Status**: In Progress
> **Layer**: Foundation (`src/input/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A pad that runs out of battery mid-step must stop the party and tell Game flow (which pauses); when it comes back a held button must not fire (rule 18). The device stays the controller.

**GDD**: `design/gdd/input-and-bindings.md` (rule 18; AC-21 first half, AC-50 third clause)
**Requirement**: `TR-input-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input
**ADR Decision Summary**: Pads are polled once a frame through `InputHost.connected_pads`; the active pad's loss releases its held actions as CANCELLED and emits `controller_lost`; its return emits `controller_returned` with held buttons Waiting; `joy_connection_changed` is avoided (timing unknown) (Decision 8).
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Joypads through SDL3 since 4.5; real-pad behaviour not measured (Validation 24 by hand: unplug with `walk_slowly` held, replug with a button held, record the pad index after).

**Control Manifest Rules (Input, ADR-0009)**:
- Required: `Input` and `DisplayServer` input calls only in `EngineInputHost`. (ADR-0009 Guidelines)

---

## Acceptance Criteria

*From Input AC-21 (controller) and AC-50 (third clause):*

- [ ] **GIVEN** the left stick held forward on the active controller (`FakeInputHost`), **WHEN** the fake reports it disconnected, **THEN** in the next frame `move` is (0, 0), `controller_lost` is emitted once and the active device is still the controller; **GIVEN** the bottom face button held at the loss, **WHEN** the pad reconnects with it still held, **THEN** `controller_returned` is emitted once and `use` does not fire until the button is let go and pressed again.

---

## Implementation Notes

- Manual record (Validation 24, 25 for two pads and a pad connected before Boot): `production/qa/evidence/input-pads-evidence.md`.

---

## Out of Scope

- Two-pad `active_pad` switching beyond this case: covered in the manual record.

---

## Files

- `src/input/input_system.gd`, `tests/support/fakes/fake_input_host.gd`
- `tests/unit/input/input_controller_loss_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/input/input_controller_loss_test.gd`, must exist and pass; Validation 24 and 25's manual record.

**Status**: [ ] `tests/unit/input/input_controller_loss_test.gd` written and passing (8); manual record open

---

## Dependencies

- Depends on: `production/epics/input/story-013-move-is-never-longer-than-one.md`, `production/epics/input/story-015-active-device-switches-by-formula-7.md`
- Unlocks: None

## Completion Notes

- Seen failing: none at first sight (the code was written alongside the focus work); broke on purpose: with the `controller_lost` and `controller_returned` emits removed, `line 38: expected 1, got 0` and `line 64: expected 1, got 0`; restored. Removing only the loss-time Waiting loop failed nothing, because the fake host's `buttons_down` makes the return mark the button again; the loop matters for a host that cannot report buttons.
- Built: `_poll_pads` once a step (no allocation while the pad list is unchanged); the active pad lost while a pad is the device cancels every Down action, makes held inputs wait, forgets its sticks, emits `controller_lost` once, keeps the device; another pad lost is forgotten silently; a pad arriving after a loss emits `controller_returned`, becomes `active_pad`, and a button let go meanwhile does not wait; any new pad's buttons reading down wait (a pad there at the first step too). `FakeInputHost` gained `buttons_down`.
- Tests: `tests/unit/input/input_controller_loss_test.gd`, 8 pass. The AC clauses are met.
- Open: Validation 24 and 25 manual record `production/qa/evidence/input-pads-evidence.md` (real pads). Left In Progress for the manual record.
- Follow-up closed (Lead rulings 2026-12-13, item 4): `InputSystem` emits `input_arrived_after_loss` once, on the first meaningful input from any device (rule 9's list: key or button press, wheel notch, stick past `switch_stick_min`, mouse travel past `switch_mouse_min`) after an active-pad loss; a return alone is not input; it counts during Capture and is held back while the window is out of focus. Seen failing first: `tests/unit/input/input_arrival_after_loss_test.gd`, 7 of 8 failed (`line 53: expected 1, got 0`). Integration `tests/integration/input/input_arrival_lifts_pause_test.gd` (real `GameFlow` wired through `Wiring.wire_game_flow`, FlowRig `input_step`): passed at once, so the emit was removed on purpose and both failed (`line 71: expected Array[StringName]([]), got Array[StringName]([&"controller lost"])`); restored. Nothing owed to App (the wire is in `wiring.gd`).

### Lead rulings on the follow-up (2026-12-13)

1. **"First input" is rule 9's list**: a key or button press, a wheel notch, a stick past `switch_stick_min`, mouse travel past `switch_mouse_min`. This is the same test that switches the active device, so one rule decides both. Confirmed as built.
2. **`_on_controller_returned` stays a no-op in Game flow.** The pad coming back is not input: the hold lifts on the player's first input, as built.
