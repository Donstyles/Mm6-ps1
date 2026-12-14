# Story 104: Harm makes a Still creature Hunting in the frame of the harm, a cry wakes every creature it reaches whatever its tier, and a wake past the ceiling waits its turn

> **Epic**: Creature behaviour
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built by the ai-programmer; tests pass)

## Context

ADR-0020 Decision 7, with the game-designer's reading: rule 10 is kept, so harm to a Still creature makes it Hunting in the frame of the harm and its `cry_delay` counts from that frame; only its entry into the ring waits for the next frame's `w2_creatures`. It enters past `creatures_active_max` up to `creatures_active_ceiling` (32) when every Active slot is held by a creature that is not quiet; else the lowest-ranked quiet Active creature is demoted to make room. `ask_wake(creature, reason)` records only (harm, a cry, a push).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-020, TR-behaviour-004 (harm and the cry as senses)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 7 (harm; a cry on its floor; a wake past the ceiling)
**ADR Decision Summary**: ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: a handler records or defers to the one `Deferrer`. (ADR-0006)

---

## Acceptance Criteria

- [x] **GIVEN** harm to a Still creature in frame n, **THEN** its mind is Hunting in frame n, its `cry_delay` counts from frame n, and it is Active in frame n + 1's `w2_creatures` (ADR-0020 Validation 8).
- [x] **GIVEN** 24 Active creatures all engaged (not quiet), **THEN** the harmed one makes 25 Active; **GIVEN** one of the 24 is quiet, **THEN** the lowest-ranked quiet one is demoted instead and the count stays 24.
- [x] **GIVEN** 32 Active, **THEN** a 33rd wake waits as a request, its harm already on its record, and is served first when a slot frees.
- [x] **GIVEN** an Active creature's cry, **THEN** every creature within `cry_range` on its floor is listed through the piece index whatever its tier, and a Dormant one there is woken on the same terms as harm.
- [x] **GIVEN** a Dormant creature, **THEN** it has no body and nothing can strike it.

---

## Implementation Notes

- A cry across a floor is story 105's.

---

## Out of Scope

- The harm itself: the Hits epic; the cry's rule: this epic's core stories.

---

## Files

- `src/gameplay/creatures/creature_activity.gd` (`ask_wake`, `is_wake_waiting`, `wake_reason_of`, `wakes_waiting`, `creatures_within`, `WAKE_HARM`, `WAKE_CRY`, `WAKE_PUSH`; the constructor's optional `active_ceiling`; the wake trigger in `step_activity`; `_serve_wakes` before the tier cut; `remove_creature` drops a waiting wake and asks a recompute when it frees an Active slot)
- `assets/data/world/world_collision_knobs.json`, `src/core/world_query/collision_schema.gd`, `src/core/world_query/collision_knobs.gd`, `src/core/world_query/schema.md` (`creatures_still_max` 0 to 24, `creatures_active_ceiling` 1 to 32 and never under `creatures_awake_max`; story 102's lead ruling 5; `schema.md` rendered from `CollisionSchema` alone)
- `tests/unit/creatures/creature_activity_wake_harm_test.gd` (12 tests)
- `tests/unit/world_query/world_query_knobs_test.gd` (5 tests added, 1 extended), `tests/support/factories/collision_data.gd` (the two knobs), `tests/integration/data/world_collision_knobs_shipped_test.gd` (header only)
- `tests/support/fakes/fake_activity_creatures.gd` (`harm(id, world_time)`: the core's harm handler's write; `harmed_at` in the record)

## Build notes and rulings (2026-12-14)

- Neither the core's harm handler nor its cry exists. The harm handler's write (Hunting in the frame of the harm, meter full, the harm's world time) is `FakeActivityCreatures.harm`; the step never reads it back nor rewrites it, and the test shows the record kept across the wake.
- `ask_wake(id, reason)` records only: the request in the order asked, its reason, and a recompute asked for the next step (ADR-0020 Decision 6's "or a wake was asked"). Nothing for an Active creature, one never added or one taken out. A second ask keeps the first's place in the order.
- In the recompute, after the rank and before `cut_tiers`, each request in the order asked takes, in turn: a free Active slot under `creatures_active_max`; else the place of the lowest-ranked quiet Active creature, moved down to Still at once (not Dormant: its body stays, it can still be struck; the cut's own `demote_delay` takes it further); else, every Active creature engaged, a slot past the cap up to `creatures_active_ceiling`; else it waits, with every request behind it (first asked, first served). A slot frees when an Active creature is taken out (the next step recomputes) or an Active one turns quiet (seen at the interval's recompute).
- A request waiting ranks as a creature that is not quiet (its working row's `quiet` is 0), so it is never moved down while it waits, and a cry's member stays where it was while Unaware for `cry_delay`. Break 4 below shows this needed its own test.
- Lead ruling needed: `cry_delay` counts from frame n by world time. A Still creature counts no time (ADR-0020 Decision 5), so the core's harm handler must record the world time of the harm (and the cry its time) and the cry fire at that time plus `cry_delay`. A per-creature countdown fed by `count_time` would start in frame n + 1, one frame late. The core's harm and cry stories should be told so.
- Lead ruling needed: `creatures_within(crier, cry_range, out)` is the cry's listing. It walks the piece index's entries (every living creature linked in a piece, any tier, a Dormant one at its kept place) in the order added and tests the flat distance (rule 6's measure; rule 11's "within `cry_range`") from the crier's feet. `ActivityPlace` has no piece bounds, so it cannot visit only the pieces near the crier. At 256 creatures and once a crier per `cry_rest` the scan is small. If a narrower walk is wanted, place pipeline story 068 would give `PieceTable` each piece's box and `ActivityPlace` a `pieces_near(point, radius, out)`. The listing is wider than "on its floor": the cry (the core) keeps its pack members that are not `asleep` and are Unaware or Wary, sends those across a floor (its world ray) to `cry_across_floor`, and calls `ask_wake(id, WAKE_CRY)` for each one reached.
- Lead ruling needed: the ceiling is the constructor's optional ninth argument `active_ceiling` (held at `active_max` or over; -1 is no wake past the cap), so stories 102, 103 and 105's tests and `CreatureFrame` are unchanged. App passes `CollisionKnobs.creatures_active_ceiling`, and `creatures_still_max` now comes from `CollisionKnobs` too. This goes with story 102's lead ruling 7 (the story that builds the creature store into App).
- Lead ruling needed: `creatures_still_max` is 0 to 24 (0 is ADR-0020's rollback plan) and `creatures_active_ceiling` 1 to 32, refused under `creatures_awake_max` (row check `refuse_ceiling_under_cap`). Both are owned by ADR-0013 and stop Boot when out of range, as the file's other counts do. ADR-0020's rename of `creatures_awake_max` to `creatures_active_max` is not made here. It touches the bake (`tools/place/bake/`), which is not this story's.
- AC 5 is proven at the registry: a Dormant creature has no body, and `bodies_near` at its feet finds nobody. Whatever Hits strikes goes through the registry. A wake asked for a Dormant creature (only a cry can reach one) is served like any other.

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_wake_harm_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

- `bash tests/run.sh creature_activity_wake_harm`: 12 passed, 0 failed. `bash tests/run.sh creature`: 92 passed, 10 suites, exit 0. `bash tests/run.sh world_query`: 342 passed, exit 0. `tools/ci/render_check.sh .`: exit 0. `bash tests/run.sh data`: 199 passed, 1 failed, exit 1, and `tools/ci/spine_check.sh .`: exit 1. Both are the spine check's "handler does more than record or defer" on `src/app/app.gd` lines 167 and 172 (`call_deferred`), which another builder is changing in the working tree. Nothing of this story is named. The data suite's `world_collision_knobs_shipped_test.gd` and `schema_docs_test.gd` pass.
- Seen failing (2026-12-14, the tests, factory and fake before any source change): `creature_activity_wake_harm`: 0 passed, 0 failed, 1 suite does not load (exit 3). `world_query_knobs`: 7 passed, 7 failed (the starting-values test, `paths_per_frame_max` 3 and the five new ones; the factory's two new knobs refused as unknown).
- Deliberate breaks (each restored from a copy, all pass after): (1) no make-room demotion: FAIL `test_with_a_quiet_active_one_the_lowest_ranked_quiet_one_is_demoted_and_the_count_stays`, `test_at_the_ceiling_with_a_quiet_active_one_the_wake_takes_its_place`, `test_a_dormant_creature_a_cry_reaches_is_woken_on_the_same_terms_as_harm`. (2) the ceiling never stops a wake: FAIL `test_at_the_ceiling_a_wake_waits_with_its_harm_on_record_and_is_served_first_when_a_slot_frees`, `test_a_waiting_wake_is_dropped_when_its_creature_is_taken_out`. (3) a wake asks no recompute: FAIL 8 of the 11 tests then present, among them `test_harm_to_a_still_creature_is_hunting_in_its_frame_and_active_in_the_next_w2`. (4) a waiting request ranked as quiet: at first caught by no test. `test_a_creature_waiting_for_its_wake_keeps_its_tier_while_it_waits` was added, then FAIL there. (5) the schema's `refuse_ceiling_under_cap` left out: FAIL `world_query_knobs_test.gd::test_a_ceiling_under_creatures_awake_max_refuses_the_file`. (6) `creatures_still_max` up to 25: FAIL `test_creatures_still_max_twenty_five_refuses_the_file`.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: the Hits epic's harm stories (`production/epics/hits/`)
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-105-across-a-floor-by-route.md`, `story-106-work-counts-on-a-two-floor-place.md`

## Lead rulings (2026-12-14, after build)

1. `cry_delay` counts from frame n by world time: the core's harm and cry stories record the world time of the harm or cry and fire at that time plus `cry_delay` (a `count_time` countdown would start a frame late). Those stories carry this line.
2. `creatures_within(crier, cry_range, out)` walks every living creature in the piece index and keeps those within `cry_range` flat. Accepted for now; when story 068 gives `PieceTable` piece boxes, `ActivityPlace` gains `pieces_near` and the walk narrows to nearby pieces. The core's cry filters pack and mind and calls `cry_across_floor` and `ask_wake(id, WAKE_CRY)`.
3. A quiet Active creature making room for a wake drops to Still at once (its body stays and can be struck); `demote_delay` takes it further. Accepted.
4. App passes `collision_knobs.creatures_still_max` and `collision_knobs.creatures_active_ceiling` (9th argument) to `CreatureActivity.new`, with story 102's ruling 7 App lines.
5. `creatures_still_max` 0 to 24 and `creatures_active_ceiling` 1 to 32, never under `creatures_awake_max`, stop Boot when out of range (ADR-0013 owns the figures). Accepted.
6. ADR-0020's rename of `creatures_awake_max` to `creatures_active_max` is owed; it is done in one pass across `src/core/world_query/` and `tools/place/bake/` by the next story that touches both, or as its own small chore.

Status: Complete.
