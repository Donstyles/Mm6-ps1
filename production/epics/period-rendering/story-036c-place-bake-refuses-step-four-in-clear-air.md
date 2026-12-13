# Story 036c: The place bake refuses compression step 4 for a place whose haze at 100 m is under 30 percent

> **Epic**: Period rendering
> **Status**: Complete
> **Layer**: Core (`src/render/`), bake-time
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the lead from story 036b ruling 5)

## Context

Story 036b found that step 4 (DXT1 on plain far mass) passes only under at least 30 percent haze at 100 m: with no haze its masked mean is 2.48 in 255, over the 2.0 limit. ADR-0020 assumes every far mass sits in haze, but a clear-air overlook would break that. The art director asked who checks it (036b evidence, note 2). Lead ruling 5 of 036b: the place bake refuses step 4 for such a place.

## Acceptance Criteria

- [x] **GIVEN** a place whose manifest haze gives `HazeFormulas.haze_amount(CompressionSteps.FAR_MASS_NEAREST)` under `CompressionSteps.FAR_MASS_HAZE_LEAST`, **THEN** `CompressionSteps` reports step 4 refused for that place with a reason naming the haze at 100 m, and `plan()` leaves its far mass lossless.
- [x] **GIVEN** a place whose haze at 100 m is exactly 0.30 or more, **THEN** step 4 is taken as before.
- [ ] (moved to place-pipeline story 074) **GIVEN** the bake report, **THEN** a refused step 4 is printed with the place id and the haze figure, so a level designer sees why the place's memory did not drop.

## Files

- `src/render/compression_steps.gd`, its unit tests in `tests/unit/render/`, and the place bake's report call (place pipeline; a "Lead ruling needed:" line if the call sits outside `src/render/`).

## Dependencies

- Story 036b (Complete). Story 035 (`HazeFormulas`).

## Test Evidence

`tests/unit/render/render_compression_steps_test.gd`, 28 of 28 pass (4 new). Seen failing: the suite did not load (`haze_at_nearest()` not found). Breaks: `>=` to `>` failed the exactly-30-percent test; an empty `place_refused_steps` failed both clear-air tests; haze plus 0.5 failed 4 tests.

## Build notes (builder, 2026-12-14)

`CompressionSteps.haze_at_nearest(manifest, knob_view_far)`, `step_4_refusal(place_id, haze_at_100)` and `place_refused_steps(place_id, haze_at_100)`, which feeds `plan()`'s `refused` argument.

## Lead rulings (2026-12-14, after build)

1. Criterion 3 (the bake report prints the refusal) moves to place-pipeline story 074, which builds the place bake; the refusal text is ready for it.
2. "Leaves its far mass lossless" means no DXT1. Step 1's BPTC stands: story 036b judged step 1 passing even with no haze.
