# Story 002: `look` turns and tilts the facing by exactly this frame's value: a stick as a rate on the interface clock, a mouse as a distance, the tilt held at `pitch_limit`

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-13)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 3 and formulas 1 and 2 as pure static functions in `movement_formulas.gd` (ADR-0018 D1): the turn from a stick's rate (`LookValue.rate`, already shaped, scaled and inverted by Input story 014) times the interface step capped at `max_world_step`; the turn from a mouse's distance (`LookValue.distance`) times `mouse_degrees`; the tilt clamped at `pitch_limit`; the yaw wrapped into [0, 2 pi) with ADR-0017's convention (0 looks along -Z, positive turns left). Nothing smoothed, nothing carried into a later frame.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 3; Formulas 1 and 2; AC-03, AC-28, AC-29.
**Requirement**: `TR-movement-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0009: Input (`LookValue`, rate and distance kept apart); ADR-0004: Frame order, modes and clocks (interface clock, `max_world_step`); ADR-0017 (yaw convention); ADR-0018 (rules as static functions)
**ADR Decision Summary**: Look arrives as `LookValue` (rate from sticks or buttons, distance from the mouse), read by copy each frame; the interface clock always runs; a stalled frame counts no longer than `max_world_step`; yaw in radians [0, 2 pi), no roll.
**ADR Version**: ADR-0009 2026-12-13; ADR-0004 2026-12-12; ADR-0017 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: pure arithmetic; `fposmod` and `wrapf` behave as in 4.3. No engine call in the rule file (ADR-0018 G1).

**Control Manifest Rules (Core, Input; Play module contracts)**:
- Required: rule code is a `static func` taking plain values and sealed rows. (ADR-0018 D1, G1)
- Required: yaw is radians in [0, 2 pi), 0 looks along -Z, positive turns left; there is no roll. (ADR-0017 D2)
- Forbidden: a rule holding a module, `ClockView` or `Log`. (ADR-0018 G1)

---

## Acceptance Criteria

- [x] **GIVEN** tilt 70 deg up, **WHEN** a mouse distance worth 20 deg up arrives, **THEN** the tilt is 75 deg; **WHEN** one worth 5 deg down arrives next, **THEN** it is 70 deg; **GIVEN** turn 350 deg, **WHEN** 20 deg right arrives, **THEN** the turn is 10 deg (yaw stored in [0, 2 pi)). (AC-03)
- [x] **GIVEN** any list of `look` values, **THEN** the facing after each frame is the facing before plus exactly that frame's value, clamped only at the tilt limit: nothing carries into a later frame. (AC-03)
- [x] **GIVEN** a full push right at 60 frames a second, **THEN** the turn is 3.0 deg a frame; **GIVEN** a frame of 2 s, **THEN** it is 18 deg (capped at `max_world_step` 0.10 s); **GIVEN** sensitivity 3.0, **THEN** 540 deg over one second; **GIVEN** a centred stick, **THEN** 0; **GIVEN** a full push up, **THEN** the tilt changes at 110 deg a second. (AC-28)
- [x] **GIVEN** a distance of 36 units, **THEN** the turn is 2.16 deg; **GIVEN** 6,000 units in one frame, **THEN** 360 deg in that frame; **GIVEN** the same 600 units in one frame or in ten, **THEN** the same turn. (AC-29)

---

## Implementation Notes

- Signature sketch: `static func look_step(yaw: float, pitch: float, look: LookValue, interface_dt: float, max_world_step: float, knobs: MovementKnobs, pitch_limit_deg: float, out: Vector2) -> void` (or return a `Vector2` of yaw and pitch). The caller (story 005) passes `interface_dt`, never a `ClockView`.
- Sensitivity is already in `LookValue` (Input story 014); this story does not apply it again. AC-28's "sensitivity 3.0" is set on the Input side in the test's `LookValue`.
- `looked` (ADR-0017 D4) is true when the turn or tilt is non-zero: return it too, for story 013.

---

## Out of Scope

- Reading `look` from `InputActions` and when it fires (story 005). The world-speed case AC-04 (story 014).

---

## Files

- `src/gameplay/movement/movement_formulas.gd`
- `tests/unit/movement/movement_look_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Angles to within 0.1 deg. Edge cases: yaw exactly 0 and just under 2 pi; tilt arriving exactly at the limit; a negative interface step is treated as 0.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_look_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh tests/unit/movement/movement_look_test.gd`: 13 passed, 0 failed (2026-12-13).

- Seen failing: parse error, `MovementFormulas` not declared, 2026-12-13.
- Deliberate break: `clampf(interface_dt, 0.0, max_world_step)` changed to `maxf(interface_dt, 0.0)`: `test_a_two_second_frame_turns_only_eighteen_degrees` failed (expected 18.0, got 360.0); restored, 13 pass.

### Build notes

Files: `src/gameplay/movement/movement_formulas.gd` (`look_change_deg`, `look_step`, `wrap_yaw`); `tests/unit/movement/movement_look_test.gd`.

Reading taken: Input's `look` is screen-shaped (x positive right, y positive down; Input GDD formula 4's example writes "3 up" as -3; `InputFormulas.key_axis` gives up as -1), and ADR-0017's yaw turns left when positive. So a turn to the right lowers the yaw. AC-03's "turn 350 deg, 20 deg right, 10 deg" counts the turn to the right (compass-wise); in yaw it is 10 deg turning right to 350 deg, and the test checks both directions of the wrap. `looked` (ADR-0017 D4) is the caller's comparison of `look_step`'s result with the facing passed in.
Lead ruling needed: confirm the sign reading above (GDD "turn" counts right, ADR-0017 yaw counts left; `look` y positive is down) so story 005 and the GDD's AC-03 wording agree.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`
- Other epics: `production/epics/input/story-014-look-rate-and-distance-kept-apart.md` (Complete).
- Unlocks: story 005, story 013.
