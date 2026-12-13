# Story 036c: The place bake refuses compression step 4 for a place whose haze at 100 m is under 30 percent

> **Epic**: Period rendering
> **Status**: Ready
> **Layer**: Core (`src/render/`), bake-time
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from story 036b ruling 5)

## Context

Story 036b found that step 4 (DXT1 on plain far mass) passes only under at least 30 percent haze at 100 m: with no haze its masked mean is 2.48 in 255, over the 2.0 limit. ADR-0020 assumes every far mass sits in haze, but a clear-air overlook would break that. The art director asked who checks it (036b evidence, note 2). Lead ruling 5 of 036b: the place bake refuses step 4 for such a place.

## Acceptance Criteria

- [ ] **GIVEN** a place whose manifest haze gives `HazeFormulas.haze_amount(CompressionSteps.FAR_MASS_NEAREST)` under `CompressionSteps.FAR_MASS_HAZE_LEAST`, **THEN** `CompressionSteps` reports step 4 refused for that place with a reason naming the haze at 100 m, and `plan()` leaves its far mass lossless.
- [ ] **GIVEN** a place whose haze at 100 m is exactly 0.30 or more, **THEN** step 4 is taken as before.
- [ ] **GIVEN** the bake report, **THEN** a refused step 4 is printed with the place id and the haze figure, so a level designer sees why the place's memory did not drop.

## Files

- `src/render/compression_steps.gd`, its unit tests in `tests/unit/render/`, and the place bake's report call (place pipeline; a "Lead ruling needed:" line if the call sits outside `src/render/`).

## Dependencies

- Story 036b (Complete). Story 035 (`HazeFormulas`).
