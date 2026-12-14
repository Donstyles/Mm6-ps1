# Story 108: A wake into a full Still tier keeps Still at 24: a wake's demotion goes through step 4, and when step 4 finds nobody to let go the woken creature takes a slot past the cap up to the 32 ceiling

> **Epic**: Creature behaviour
> **Status**: Done
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; written by the producer 2026-12-14 from the technical director's rulings)

## Context

Follow-up to story 106 lead ruling 2. `CreatureActivity._serve_wakes` (story 104) moves the lowest-ranked quiet Active creature down to Still at once to make room for a wake, without a Still slot, so a wake can make 25 Still. That stays inside ADR-0018's named worst frame (g) of 56 bodies, but not `creatures_still_max`.

The lead ruled: "a wake's demotion of a quiet Active creature to Still goes through the same step-4 rule, so `creatures_still_max` holds on every frame. Follow-up story, with a test that a wake into a full Still tier keeps Still at 24."

ADR-0020 amendment 2026-12-14 (b), "Decision 7, a wake's demotion goes through step 4": when a wake finds every Active slot held and demotes the lowest-ranked quiet Active creature to Still, step 4 runs on the Still tier at once. If step 4 finds no Still creature to let go, the quiet Active creature is not demoted; the woken creature takes a slot past `creatures_active_max` up to `creatures_active_ceiling` (ADR-0013's named worst frame (g)), and at the ceiling it waits as Decision 7 says. `creatures_still_max` therefore holds on every frame; only Active may pass its cap, and only within (g).

Step 4 (story 106 ruling 1, now ADR-0020 Decision 6 step 4): while Still holds more than `creatures_still_max`, its lowest-ranked creature that is quiet and whose target is Dormant goes Dormant at once, its `demote_delay` clock cut short.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 10, 11, 40; AC-90 to AC-96).
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 6 (step 4) and 7, amendment 2026-12-14 (b); ADR-0013 Decision 8, named worst frame (g)
**ADR Decision Summary**: A wake's demotion runs step 4 on Still at once; with nobody to let go the quiet Active creature stays and the woken one takes a slot past 24 up to 32; at 32 it waits. Still never passes `creatures_still_max`.
**ADR Version**: ADR-0020 2026-12-14 (Accepted), amended 2026-12-14 (b); ADR-0013 amended 2026-12-14 (b)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock.

**Control Manifest Rules (Layered places: pieces, visibility and activity (ADR-0020))**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** 24 Active (one of them quiet), 24 Still with at least one quiet Still creature whose target is Dormant, **WHEN** a Still creature is harmed and its wake served, **THEN** the quiet Active creature drops to Still, step 4 lets the lowest-ranked quiet Still creature whose target is Dormant go Dormant at once, and after the frame Active is 24 and Still is 24. (The lead's named test: a wake into a full Still tier keeps Still at 24.)
- [ ] **GIVEN** 24 Active (one quiet) and 24 Still with no Still creature that is quiet and whose target is Dormant, **WHEN** a wake is served, **THEN** the quiet Active creature is not demoted, the woken creature takes a 25th Active slot, and Still stays 24.
- [ ] **GIVEN** the same and Active already at `creatures_active_ceiling` (32), **WHEN** a further wake is asked, **THEN** it waits as a request with its harm on record (story 104's rule), nobody is demoted for it, and it is served first when a slot frees.
- [ ] **GIVEN** any of the runs above and story 104's and 106's suites, **THEN** Still never exceeds `creatures_still_max` on any frame, the registry holds at most `creatures_active_max + creatures_still_max` bodies outside named worst frame (g), and never more than `creatures_active_ceiling + creatures_still_max`; story 104's and 106's tests pass (any test that counted 25 Still after a wake is changed to this rule, and the change is recorded).
- [ ] **GIVEN** the step-4 rule written once in `ActivityRules` (pure), **THEN** both `cut_tiers` and the wake path call it; a unit test over plain arrays shows the same lets-go for the same rows from either caller.

---

## Implementation Notes

- Today `_serve_wakes` writes `_work.tier[quiet_row] = _STILL` and goes on. Change it to: tentatively demote, run step 4 on Still; if step 4 freed a Still slot, keep the demotion; else undo it and take the ceiling branch (`active < _ceiling`) or wait.
- Step 4 is in `ActivityRules.cut_tiers` today (story 106). Lift it into its own pure function (for example `ActivityRules.hold_still(rows, order, still_max, count)`) so the wake path does not copy it.
- Story 107 serves wakes with no search against the last cut; this story's rule is what it calls. Build this story first.
- Seen failing first: the named test against today's `_serve_wakes` (it gives 25 Still).

---

## Out of Scope

- The open case: a Still tier over its cap holding no creature ranked out (story 109).
- The sliced recompute (story 107).

---

## Files

- `src/gameplay/creatures/activity_rules.gd` (step 4 as its own function)
- `src/gameplay/creatures/creature_activity.gd` (`_serve_wakes`)
- `tests/unit/creatures/creature_activity_wake_harm_test.gd`, `tests/unit/creatures/activity_rules_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: two wakes in one frame, the first freeing a Still slot and the second not; `creatures_still_max` 0 (ADR-0020's rollback plan); a cry waking a Dormant creature into a full house.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_wake_harm_test.gd` and `tests/unit/creatures/activity_rules_test.gd` passing under `bash tests/run.sh creature`; `tests/integration/creatures/creature_activity_counts_test.gd` still passing.
**Status**: [x] Created and passing (see Builder notes)

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md` (Complete), `story-106-work-counts-on-a-two-floor-place.md` (Done)
- Unlocks: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md`, `story-109-still-over-its-cap-with-nobody-ranked-out.md`

---

## Builder notes (2026-12-14)

**Files**
- `src/gameplay/creatures/activity_rules.gd`: `cut_tiers` split into its rule parts, behaviour unchanged. New pure functions: `target_tiers` (step 1, reads no tier, so the same rows give the same targets before and after a wake), `hold_still` (step 4, written once; returns the Still count after), `serve_wake` (Decision 7 with amendment (b), one wake) and `lowest_quiet_active` (moved from `CreatureActivity`). `cut_tiers` calls `target_tiers` and `hold_still`.
- `src/gameplay/creatures/creature_activity.gd`: `_serve_wakes` writes the working set's targets once (`target_tiers`) and serves each request through `ActivityRules.serve_wake`; `_lowest_quiet_active` and the unused `_STILL` removed; class comment on waking updated.
- `tests/unit/creatures/activity_rules_test.gd`: 9 tests (hold_still twice, the same lets-go from the cut and from a wake, AC 1 to 3 over plain arrays, a woken Still creature's own slot, two wakes in one frame, `still_max` 0).
- `tests/unit/creatures/creature_activity_wake_harm_test.gd`: 4 tests through `CreatureActivity` (the lead's named test, AC 2, AC 3, a harmed Still creature in a full house), each checking AC 4 on every frame it steps (Still at most 24; bodies equal to Active plus Still, at most 48 while Active is within its cap and at most 56 past it).

**The rule as built (`serve_wake`).** A free Active slot under the cap: the wake takes it. Else the lowest-ranked quiet Active creature moves down to Still only if `hold_still` leaves the Still tier room for it, counting the slot the woken creature gives up when it was Still itself; `hold_still` lets go the lowest-ranked quiet Still creatures whose target is Dormant, never the creature being moved down. Else the wake takes a slot past the cap while Active is under the ceiling, else it waits (story 104's queue, unchanged).

**Decisions**
1. **A woken Still creature gives up its own Still slot to the quiet Active creature.** ADR-0020 amendment (b) reads "demotes Q to Still, step 4 runs on Still at once". Read in sequence (Q into Still before the woken one leaves), a harmed Still creature in a full house would either let a ranked-out Still creature go and leave Still at 23, or leave Q in Active and take the 25th Active slot while Still has a free slot. Built as one move: the woken creature leaves Still as Q enters, so Still does not grow and step 4 has nothing to do. Active stays within its cap and nobody is let go. The two readings differ only when the woken creature is Still; for a wake from Dormant (a cry, the only wake that can grow Still) they are the same. Shown by `test_harm_to_a_still_creature_in_a_full_house_gives_its_still_slot_to_the_quiet_active_one` and `test_a_woken_still_creature_gives_its_own_still_slot_to_the_quiet_active_one` (both fail under the sequential reading, seen).
2. **So AC 1 and AC 3 are built with a cry waking a Dormant creature, not a harm.** As written, AC 1 (a Still creature harmed: Q drops, step 4 lets one go, Still 24) cannot hold under either reading. Under decision 1 nobody is let go. Under the sequential reading Still ends at 23, unless a Dormant candidate fills the slot in step 3. AC 3's "harm on record" needs a harmed Still creature, which decision 1 serves at the ceiling by the same swap (story 104's `test_at_the_ceiling_with_a_quiet_active_one_the_wake_takes_its_place` already asserts that). AC 3 is built with cries, and the wake keeps its reason on record (`wake_reason_of`). AC 2 holds as written for a wake from Dormant.
3. **The creature being moved down is never the one step 4 lets go** (AC 2: "if step 4 finds no Still creature to let go, Q is not demoted"). With `creatures_still_max` 0 a wake into a full Active tier therefore goes past the cap and never makes a Still creature; Q leaves later by its own `demote_delay`.
4. **Targets for the wake path are this recompute's** (`target_tiers` before the wakes), not the last cut's. Step 1 reads no tier, so they equal what `cut_tiers` writes after. Story 107, serving wakes with no search, calls `serve_wake` on the last cut's rows unchanged.

**Seen failing**
- On today's code (before the change): AC 2's and AC 3's `CreatureActivity` tests failed. Q was demoted to Still and then let go to Dormant by the cut's step 4, so it was not kept in Active (AC 2); at the ceiling the further wake was served instead of waiting (AC 3). **The lead's named test passed on today's code, recorded as a finding:** story 106's step 4 in `cut_tiers` already let the ranked-out 48th creature go in the same recompute, so the 25th Still creature lived only between `_serve_wakes` and the cut, never at a frame's end. It would appear once wakes are served without a cut (story 107). With step 4 taken out of both callers, the named test fails (25 Still, 49 bodies, seen).
- Mutations, each restored: (M1) the wake demotes without `hold_still`: 8 tests fail (6 rules, AC 2 and AC 3 through `CreatureActivity`). (M2) the woken Still creature's slot not counted: 2 fail (the two decision-1 tests). (M3) `cut_tiers` without `hold_still`: 3 fail (story 106's unit test and its two-floor run, the same-lets-go test). (M4) `hold_still` letting go creatures that are not quiet: 3 fail.
- Two of my own fixtures were wrong at first (one over by three, not two; one with a quiet Still creature ranked out at the ceiling). They were fixed in the fixtures, not in the code.

**Tests.** `bash tests/run.sh creature`: 136 passed, 12 suites (was 123). `bash tests/run.sh activity`: 88 passed, 7 suites (was 75). Story 104's and 106's tests pass unchanged; none counted 25 Still after a wake, so none was changed. `bash tools/ci/spine_check.sh .`: exit 0. No new files (no `.uid` to add).

**Lead rulings needed**
1. Accept decision 1 (a woken Still creature's slot goes to the demoted one; step 4 runs only on growth) as the reading of ADR-0020 amendment (b), Decision 7. ADR-0020 is owed a line.
2. Accept AC 1 and AC 3 as built with a cry (decision 2). Or rule for the sequential reading instead, which changes `serve_wake`'s `room` by one line and the two decision-1 tests.
3. Note for story 107: `serve_wake` expects `target_tiers` to have run for the order it is given, and a waiting creature marked not quiet.

## Lead rulings (2026-12-14, after build)

1. Accepted: a woken Still creature gives its own Still slot to the demoted creature; the two count as one move, and step 4 runs only if Still would grow. ADR-0020's next revision gains the line as the reading of amendment (b), Decision 7.
2. Accepted: AC 1 and AC 3 are built with a cry waking a Dormant creature, the only wake that can make Still grow; story 104's ceiling test already expects the swap.
3. For story 107: `serve_wake` expects `target_tiers` to have run for the order it is given, and any creature waiting for its wake to be marked not quiet.
4. Story 108 is Done.
