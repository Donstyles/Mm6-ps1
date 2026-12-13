# Story 013b: The keeper answers the return fade: 1 on a return, easing to 0 over `return_fade`

> **Epic**: Party movement and view
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/movement/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Last Updated**: 2026-12-14 (written by the lead from the ADR-0017 revision's ruling)

## Context

Story 011 keeps `last_return_frame()` and `return_fade()` on Movement for a haze fade that hides a return to safe ground. ADR-0017's revision (2026-12-14) puts the figure the picture reads on `PartyViewSource`: `return_fade_amount() -> float`. The lead ruled its shape: linear over `return_fade`, on the stage clock as the view return is, 0.0 after it; Movement tells the keeper of a return through a new `returned()` call; `placed()` starts no fade.

## Acceptance Criteria

- [x] **GIVEN** a return to safe ground, **THEN** `return_fade_amount()` is 1.0 in the frame of the return, falls linearly on the stage clock, is 0.5 at half of `return_fade` and 0.0 from `return_fade` on.
- [x] **GIVEN** `returned()`, **THEN** a view return easing back ends at once, as at `placed()` (story 011 lead ruling 4 moves from `placed()` to `returned()` in `_return_to_safe_ground`).
- [x] **GIVEN** a placing (`place_at`) or no return at all, **THEN** `return_fade_amount()` is 0.0.
- [x] **GIVEN** a second return while the fade runs, **THEN** the amount is 1.0 again in that frame.
- [x] **GIVEN** frames where the stage clock is held, **THEN** the amount does not fall.

## Out of Scope

The haze picture that reads the amount (period rendering); a fade on a load.

## Files

- `src/gameplay/movement/party_view_keeper.gd`, `src/gameplay/movement/movement.gd`
- `tests/unit/movement/`

## Lead rulings (2026-12-14, after build)

1. `returned(fade_time: float)`, Movement passing its `return_fade` knob, is accepted; ADR-0017's Key Interfaces line amended by the lead.
2. `return_fade_amount()` is `@abstract` on `PartyViewSource` as ADR-0017 declares; the lead made it so and gave `FixedPartyView` a `fade` field and the method. Movement and render suites pass (229, 11).
3. `reset()` clears the fade; a placing during a running fade leaves it; at `return_fade` 0 the amount is 1.0 in the return's frame only: accepted.

## Dependencies

- Story 011 (Complete), story 013 (Complete). ADR-0017 revision (2026-12-14).

## Completion notes (2026-12-14)

Files: `src/gameplay/movement/party_view_source.gd` (`return_fade_amount()`), `src/gameplay/movement/party_view_keeper.gd` (`returned(fade_time)`, `return_fade_amount()`, the fade stepped in `step_view`, cleared by `reset()`), `src/gameplay/movement/movement.gd` (`_return_to_safe_ground` calls `returned(_knobs.return_fade)` in place of `placed()`), `tests/unit/movement/movement_return_fade_test.gd` (new, 11 tests), `tests/integration/movement/movement_safe_ground_test.gd` (2 tests added).

- The amount: 1.0 from `returned()` through the end of that frame; then `1 - t / return_fade`, `t` summed from `stage_step()` in `step_view` from the next frame on (as the view return counts); cleared to 0.0 at `return_fade` (slack 1e-6). At `return_fade` 0 it is 1.0 in the return's frame only, cleared at the next `step_view` even with the stage clock held. A held stage clock holds it. A second return starts it again at 1.0. `placed()` starts none and leaves a running fade alone. `reset()` clears it (a new game, a load or "Try again" has no fade).
- `returned()` calls `placed()`, so a view return easing back ends at once (story 011 lead ruling 4 moved).
- Kept: Movement's `last_return_frame()` and `return_fade()` (story 011's test reads them); they can go once the render bridge reads the keeper.
- Deviations: `returned` takes `fade_time` (the `return_fade` knob is in `MovementKnobs`, which the keeper does not hold; ADR-0017 fixes its `_init` to `(view_knobs, clocks, logger)`). `PartyViewSource.return_fade_amount()` is a concrete base answering 0.0, not `@abstract`, because `tests/support/fakes/fixed_party_view.gd` (outside this story's files) does not implement it and a missing abstract method is a parse error on 4.7.2 (probed). See the ruling lines below.
- Seen failing before the build: `bash tests/run.sh movement_return_fade` exit 3, 5 FAIL and script errors `Nonexistent function 'returned'` / `'return_fade_amount' in base 'RefCounted (PartyViewKeeper)'` (the 6 "passed" died on the same script errors); `bash tests/run.sh movement_safe_ground` exit 3 on the same errors in the 2 new tests.
- Deliberate breaks, each restored: Movement calling `placed()` again failed `movement_safe_ground_test.gd::test_a_return_starts_the_fade_at_1_and_it_clears_over_return_fade` (25 of 26; `test_a_return_ends_a_view_return_at_once` still passed); the fade counting its own return frame failed 6 of `movement_return_fade_test.gd`, among them `test_a_return_is_1_in_its_frame_and_half_at_half_of_return_fade`; `returned()` not calling `placed()` failed `movement_return_fade_test.gd::test_returned_during_a_view_return_shows_the_eye_pose_at_once` and `movement_safe_ground_test.gd::test_a_return_ends_a_view_return_at_once` (227 of 229).
- After: `bash tests/run.sh movement` 229 passed, 17 suites, exit 0; `movement_return_fade` 11 passed; `movement_safe_ground` 26 passed; `render_world_viewport_size` (the `FixedPartyView` suite) 11 passed; `render_check.sh` exit 0; `spine_check.sh` exit 1 on one finding outside this story (`src/persistence/world_state/world_state.gd:25`, a doc comment example with `.connect(`, another builder's file).

Lead ruling needed: ADR-0017 names `PartyViewKeeper.returned()` with no argument, but `return_fade` is a `MovementKnobs` field the keeper does not hold. Built as `returned(fade_time: float)`, Movement passing `_knobs.return_fade`. Accept and amend the ADR's Key Interfaces line, or move `return_fade` into `ViewKnobs` (schema and data change) and drop the argument.
Lead ruling needed: ADR-0017 declares `@abstract func return_fade_amount() -> float` on `PartyViewSource`. Built as a concrete base answering 0.0, since `tests/support/fakes/fixed_party_view.gd` would not load. To match the ADR: in `src/gameplay/movement/party_view_source.gd` replace the body with `@abstract func return_fade_amount() -> float`, and add to `FixedPartyView` `## What return_fade_amount() answers; 0.0 is no return.` `var fade: float = 0.0` and `## The fixed fade.` `func return_fade_amount() -> float: return fade`.
