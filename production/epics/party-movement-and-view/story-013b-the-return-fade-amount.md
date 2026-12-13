# Story 013b: The keeper answers the return fade: 1 on a return, easing to 0 over `return_fade`

> **Epic**: Party movement and view
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from the ADR-0017 revision's ruling)

## Context

Story 011 keeps `last_return_frame()` and `return_fade()` on Movement for a haze fade that hides a return to safe ground. ADR-0017's revision (2026-12-14) puts the figure the picture reads on `PartyViewSource`: `return_fade_amount() -> float`. The lead ruled its shape: linear over `return_fade`, on the stage clock as the view return is, 0.0 after it; Movement tells the keeper of a return through a new `returned()` call; `placed()` starts no fade.

## Acceptance Criteria

- [ ] **GIVEN** a return to safe ground, **THEN** `return_fade_amount()` is 1.0 in the frame of the return, falls linearly on the stage clock, is 0.5 at half of `return_fade` and 0.0 from `return_fade` on.
- [ ] **GIVEN** `returned()`, **THEN** a view return easing back ends at once, as at `placed()` (story 011 lead ruling 4 moves from `placed()` to `returned()` in `_return_to_safe_ground`).
- [ ] **GIVEN** a placing (`place_at`) or no return at all, **THEN** `return_fade_amount()` is 0.0.
- [ ] **GIVEN** a second return while the fade runs, **THEN** the amount is 1.0 again in that frame.
- [ ] **GIVEN** frames where the stage clock is held, **THEN** the amount does not fall.

## Out of Scope

The haze picture that reads the amount (period rendering); a fade on a load.

## Files

- `src/gameplay/movement/party_view_keeper.gd`, `src/gameplay/movement/movement.gd`
- `tests/unit/movement/`

## Dependencies

- Story 011 (Complete), story 013 (Complete). ADR-0017 revision (2026-12-14).
