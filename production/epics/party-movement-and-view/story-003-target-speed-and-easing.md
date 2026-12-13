# Story 003: The walk's target speed follows formula 3 with its floor, and the body eases to it by formula 4, starting in `accel_time` and standing in `stop_time`

> **Epic**: Party movement and the party view
> **Status**: Complete (2026-12-13)
> **Layer**: Core (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rules 4, 6 and 7 and formulas 3 and 4 as pure static functions: the direction of `move` taken against the turn only (tilt never enters it), forwards and sideways at the walking speed, backwards at `back_factor`, directions between by formula 3; `walk_slowly` multiplies by `careful_factor`; pressing through a creature by `shove_factor` and wading by `wade_factor`, the factors multiplying, never below `speed_floor` times the stick's length; then formula 4 eases the flat velocity toward that target without passing it.

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 4, 6, 7; Formulas 3 and 4; AC-05, AC-06, AC-08, AC-09, AC-31, AC-44.
**Requirement**: `TR-movement-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (rules as static functions over records); ADR-0010 (the flat velocity handed to `CylinderWalker.step`)
**ADR Decision Summary**: Rule code is pure static functions taking plain values and sealed rows; the step reads the world step once and passes `dt` down; the walker takes a flat velocity and a `dt`.
**ADR Version**: ADR-0018 2026-12-13; ADR-0010 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (project-wide; this story is pure arithmetic)
**Engine Notes**: none beyond typed returns on statics.

**Control Manifest Rules (Core, Play module contracts)**:
- Required: a step reads the world step once and passes `dt` down. (ADR-0018 D1)
- Forbidden: rules call no other module and read no hero state (rule 5: "this system never reads what a hero is doing").

---

## Acceptance Criteria

- [x] **GIVEN** the view tilted 60 deg up, **WHEN** `move` is fully forwards, **THEN** the steady velocity is 5.0 m/s along the turn with no upward part. (AC-05)
- [x] **GIVEN** no modifiers, **THEN** the target speed is 5.0 forwards, 5.0 sideways, 3.75 straight back and 4.12 back and to the side in equal parts; **GIVEN** `move` of no length, **THEN** 0; **GIVEN** the stat at 1.5, straight back, `walk_slowly` held, pressing through a creature in shallow water, **THEN** 0.3 (`speed_floor`), not 0.16 and not 0. (AC-06)
- [x] **GIVEN** `speed_floor` 0.3, the stat 1.5, `back_factor` 0.5, `careful_factor` 0.2, `shove_factor` 0.2, `walk_slowly` and straight back, **THEN** fully over gives 0.3 m/s, not 0.03, and half over gives 0.15; **GIVEN** the starting factors and `move` fully forwards, **THEN** 5.0; **GIVEN** pressing through a creature in shallow water at the starting factors, **THEN** 1.75 m/s, not 1.05. (AC-44, AC-31)
- [x] **GIVEN** the party standing, **WHEN** `move` goes fully forwards at 1/60 s steps, **THEN** the speed after one step is 0.69 m/s and first reaches 5.0 on the eighth step; **WHEN** let go, **THEN** it stands by the fifth step having travelled no more than 0.25 m; **GIVEN** full speed forwards, **WHEN** `move` goes fully back, **THEN** it reaches 3.75 backwards within 0.22 s; **GIVEN** one step of 0.10 s, **THEN** the speed lands on the target and does not pass it. (AC-08)
- [x] **GIVEN** `walk_slowly` held, **THEN** the steady speed forwards is 2.0 m/s, and 1.0 m/s with the stick halfway; **WHEN** released, **THEN** it is 5.0 again within `accel_time`. (AC-09)

---

## Implementation Notes

- AC-31's 1.75 says `wade_factor` does not stack with `shove_factor` the way 0.35 x 0.6 would: check formula 3's text for the exact combination before coding (the criteria are the authority; formula 3 in the GDD is the source).
- The walking speed comes in as a plain float (the final `party_walk_speed`), read by the step in story 005 from `PartyStats`.

---

## Out of Scope

- Pushes (story 004); air and slide steering at `air_control` (the walker's, ADR-0010 D3, D4).

---

## Files

- `src/gameplay/movement/movement_formulas.gd`
- `tests/unit/movement/movement_speed_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Speeds to within 0.05 m/s, distances to 0.02 m. Edge cases: a step of 0; a target reversed in one step; the floor applied to a stick at 0.1 length.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/movement/movement_speed_test.gd`, must pass under `bash tests/run.sh`.
**Status**: [x] Created and passing: `bash tests/run.sh tests/unit/movement/movement_speed_test.gd`: 11 passed, 0 failed (2026-12-13).

- Seen failing: parse error, `target_speed()`, `target_velocity()`, `ease_velocity()` not found in `MovementFormulas`, 2026-12-13.
- Deliberate break: `ground_factor` changed to multiply `shove_factor` in: `test_wading_and_pressing_through_take_the_lowest_factor_not_the_product` failed (expected 1.75, got 1.05); restored, 11 pass.

### Build notes

Files: `src/gameplay/movement/movement_formulas.gd` (`ground_factor`, `target_speed`, `target_velocity`, `ease_velocity`); `tests/unit/movement/movement_speed_test.gd`.

Formula 3's `ground_factor` is the lowest that applies (AC-31's 1.75), never the product. The ease uses the accelerating rate whenever `move` has length, so turning about from 5.0 forwards to 3.75 back takes 0.217 s (AC-08's 0.22). In the air the rate is times `body.air_control`.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`
- Unlocks: story 005.
