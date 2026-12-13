# Story 012b: Movement drives the eye: the keeper and the eye lift are fed every step, held or not

> **Epic**: Party movement and view
> **Status**: Ready (after world-queries 022)
> **Layer**: Feature (`src/gameplay/movement/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from story 012's rulings)

## Context

Stories 012 and 013 built `PartyViewKeeper`, `EyeLift` and the lease without touching `movement.gd`. Nothing calls the keeper yet. This story wires them in.

## Acceptance Criteria

- [ ] **GIVEN** a Movement, **THEN** it owns one `PartyViewKeeper` and one `EyeLift`, answers `view_keeper()`, and `set_options` hands `view_bob` to the eye lift.
- [ ] **GIVEN** any `step()`, running or held, **THEN** the keeper's `set_eyes` is called once with the feet, facing, tilt and the eye lift's `advance(...)` result; while held the lift advances by 0 and the pose holds.
- [ ] **GIVEN** the walker's `STEPPED_UP` event with its rise (a world-queries change: the walker appends it on each step-up, carrying the rise, not on a slope's climb), **THEN** Movement calls `EyeLift.note_rise(rise)`; a `LANDED` calls `note_landing(speed)`.
- [ ] **GIVEN** a 0.4 m riser walked at 5 m/s at 60 steps a second, **THEN** the eye's height moves no more than story 012's bound in any frame.

## Files

- `src/gameplay/movement/movement.gd`, `src/core/world_query/cylinder_walker.gd` and `walk_event.gd` (the `STEPPED_UP` event, test-first in the walker's suite), `tests/integration/movement/`.

## Dependencies

- Stories 012, 013 (Complete). World-queries 021 and 022 (both edit the walker; build after them).
