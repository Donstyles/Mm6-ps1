# Story 022b: The lip carry keeps a mover's speed, and its outward way comes from the motion on a part

> **Epic**: World queries and navigation
> **Status**: Ready (after 023 and 024, which also edit the walker)
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from party-movement story 010 ruling 1)

## Context

Party-movement story 010 found that walking off a sliding platform, for the frames the foot rests on its lip (In the air, no fall speed), the walker's lip carry moves the body at `slide_speed` outward and leaves out the kept `carried` speed (rule 16: the mover's speed is kept while In the air). On a part, `last_ground` is a stale world point, so the outward way is wrong too.

## Acceptance Criteria

- [ ] **GIVEN** a body leaving a part sliding at 3 m/s and resting on its lip, **THEN** each carry step moves it by its outward carry plus `carried`'s flat part over the step's time (in `_carry`, sweep `direction * asked + Vector3(carried.x, 0, carried.z) * (asked / slide_speed)`).
- [ ] **GIVEN** a body on a part's lip with `carried` not zero, **THEN** "outward" is the flat motion, not `at - last_ground`.
- [ ] **GIVEN** a still lip (no `carried`), **THEN** every existing lip test passes unchanged.
- [ ] Party-movement story 010's walk-off test is extended to check the lip frames (x about -0.54, not -0.30).

## Files

- `src/core/world_query/cylinder_walker.gd`, `tests/unit/world_query/`, `tests/integration/movement/movement_riding_test.gd`.

## Dependencies

- Story 022 (Complete); party-movement story 010 (Complete).
