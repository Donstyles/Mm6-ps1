# Story 108: A wake into a full Still tier keeps Still at 24: a wake's demotion goes through step 4, and when step 4 finds nobody to let go the woken creature takes a slot past the cap up to the 32 ceiling

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md` (Complete), `story-106-work-counts-on-a-two-floor-place.md` (Done)
- Unlocks: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md`, `story-109-still-over-its-cap-with-nobody-ranked-out.md`
