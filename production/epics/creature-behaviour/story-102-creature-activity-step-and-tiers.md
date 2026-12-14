# Story 102: `CreatureActivity` runs first in `w2_creatures`, recomputes on its interval and when the party changes piece, and holds every creature in exactly one tier of the ring, the path queue and the registry

> **Epic**: Creature behaviour
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built by the ai-programmer; tests pass)

## Context

The activity step. A recompute runs one reversed Dijkstra a class with a living creature, from the party's piece over open edges, stopping at `route_reach_max` (tens of pieces, not the place); lists candidates by a piece-to-creatures index in the reached pieces and the pieces of the party's row; ranks and cuts by `ActivityRules`; and applies the tiers. A creature promoted from Dormant gets its body in the `MoverRegistry` at its kept place and joins the think ring just behind the cursor (ADR-0010 Decision 13); one demoted leaves the ring, is forgotten by the path queue (`PathQueue.forget`) and, when Dormant, leaves the registry. Play reads `PieceTable` from the party's own piece, never `PieceCuller`.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-020, TR-behaviour-017 (leaving an area stops thinking), TR-behaviour-002 (thinks spread over frames)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5 (the three tiers) and 6 (the activity step); ADR-0010 (amended 2026-12-14: the ring, the path queue)
**ADR Decision Summary**: ADR-0020 Decision 5: every placed creature is in exactly one tier: Active (everything; at most `creatures_active_max` 24 chosen, up to `creatures_active_ceiling` 32 by harm or a cry), Still (a registry body and a posed figure, no time, think, move, probe or path; at most `creatures_still_max` 24), Dormant (nothing; record kept). Only a quiet creature (Unaware, hand Free, on the ground, not in the path queue, no running-clock mark) may leave Active. ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Forbidden: game rules reading `PieceCuller`; play reads `PieceTable` through `CreatureActivity`. Sound is never culled by the table. (ADR-0020 Guidelines)
- Required: `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after their first use; rows are copied into packed arrays made once. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a fixture of two stacked pieces 10 m apart with no edge between them and no sight, the party in the upper one, **THEN** a creature in the lower piece is Dormant; with a grating (sight) it is Still; with an edge of 40 m it is Active (ADR-0020 Validation 4, `tests/unit/creatures/creature_activity_test.gd`).
- [x] **GIVEN** a frame, **THEN** `step_activity` runs before `PathQueue.serve` and every think, recomputes every `activity_interval` (0.25 s) of world time and at once in a frame after the party's piece changed, and otherwise does no recompute.
- [x] **GIVEN** a promotion from Dormant, **THEN** the creature's body is in the `MoverRegistry` at its kept place and it joins the ring just behind the cursor; **GIVEN** a demotion, **THEN** it leaves the ring, `PathQueue.forget` is called for it, and a Dormant creature's body leaves the registry.
- [x] **GIVEN** Still and Dormant creatures over 600 frames, **THEN** none counts time, thinks, moves, probes or asks for a path (counters at 0); **AND** a creature taken Dormant and back has a record (place, facing, mind, meter, hand, health) equal to the one it left with.
- [x] **GIVEN** an Active creature walking into another piece, **THEN** the piece index moves it in that frame; **AND** the Dijkstra visits no piece past `route_reach_max`.
- [x] **GIVEN** the step after its first use, **THEN** it allocates nothing per frame; `tier_of` answers for every placed creature.

---

## Implementation Notes

- Conditions steps only creatures that carry marks: an ask of the Conditions epic's stories, named there.
- Which figure is drawn is Figures' (ADR-0014's ask), from `tier_of` and `is_drawn`.

---

## Out of Scope

- Waking: stories 103 and 104. Across a floor: story 105.

---

## Files

- `src/gameplay/creatures/creature_activity.gd` (`CreatureActivity`: `add_creature`, `remove_creature`, `set_party_shot_range`, `step_activity`, `track_pieces`, `tier_of`, `ring`, `id_at`, `piece_of`, `creatures_in_piece`, `route_cost_of`, `pieces_visited`, `recompute_count`)
- `src/gameplay/creatures/think_ring.gd` (`ThinkRing`, ADR-0010 Decision 13's ring; added, see the rulings)
- `src/gameplay/creatures/creature_frame.gd` (`CreatureFrame`, the `w2_creatures` and `w4_bodies` order; added)
- `src/gameplay/creatures/activity_place.gd`, `activity_creature_view.gd`, `activity_paths.gd`, `creature_work.gd` (narrow `@abstract` bases; added)
- `src/gameplay/creatures/activity_rows.gd`, `activity_rules.gd` (story 101's: `still_only`, and an optional `count` on `rank` and `cut_tiers`)
- `tests/unit/creatures/creature_activity_test.gd`, `think_ring_test.gd`, `creature_frame_test.gd`; `activity_rules_test.gd` (one test added)
- `tests/support/fakes/fake_activity_place.gd`, `fake_activity_creatures.gd`, `recording_activity_paths.gd`, `recording_creature_work.gd`

## Build notes and rulings (2026-12-14)

- None of `PieceTable` (story 068), the route graph and `RouteGates` (069), the visibility rows (021), `PathQueue` (world queries) or the think ring and creature store (this epic's core) exists yet. The step reads them through four narrow bases in this folder, named after the ADR's methods, with fakes under `tests/support/fakes/`; the registry is the real `MoverRegistry`.
- Lead ruling needed: `ActivityPlace` (`piece_at`, `piece_count`, `row_of`, `edges_into`, `gate_open`) is how play reads `PieceTable` and `RouteGates`. When 068, 069 and 021 land, a small adapter in this folder (`PieceTableActivityPlace`, holding a `PieceTable` and a `RouteGates`) implements it: `gate_open(g)` is `gates.is_open(table.gate_part_id(g))`. Two choices to confirm: (a) `edges_into` (edges arriving at a piece, the graph reversed) where the ADR's `PieceTable` has only `edges_from`; the adapter may answer with `edges_from` only if story 069 rules every edge is written both ways at the same cost (its AC 1 says "an edge each way"); otherwise 069 should also write the reversed CSR. (b) The row's bit order, piece `p` at bit `p & 7` of byte `p >> 3`, which story 021 must write.
- Lead ruling needed: `edges_into` returns its count and grows its out arrays only when too short (not `edges_from`'s "resized" form), so the search allocates nothing per frame; story 069's `edges_from` should take the same form.
- Lead ruling needed: `ActivityPaths` (`is_waiting`, `forget`, `serve`) stands for ADR-0010's `PathQueue`; once it exists, a one-line adapter in this folder wraps it (core may not extend a gameplay base).
- Lead ruling needed: `ActivityCreatureView` (`feet_of`, `is_unaware`, `is_hand_free`, `is_on_ground`, `has_running_mark`, `act_reaches_party`) is what the core's creature store must implement. `CreatureWork` (`count_time`, `think`, `move`) is the core's per-creature work; `CreatureFrame` (`step_w2`, `step_w4`) holds the order (activity step, serve, time, thinks; moves, then `track_pieces`) until the core's `step_creatures` absorbs it. `ThinkRing` is ADR-0010 Decision 13's ring (built here because nothing else held it); the core's think story uses it as is.
- Lead ruling needed (reading of ADR-0020 Decision 6 and Validation 4): a quiet candidate by sight alone (no route, no act that reaches the party) takes at best a Still slot. Decision 6's tier cut alone would make a lone sight candidate Active, but Validation 4 and Decision 6's own text ("under a grating ... is Still") say Still. Built as `ActivityRows.still_only`, read by `ActivityRules.cut_tiers`: such a creature passes over the Active slots, which stay for the next in rank. A creature that is not quiet keeps its rank's slot.
- Lead ruling needed: `ActivityRules.rank` and `cut_tiers` take an optional `count` (default: every row, story 101's behaviour unchanged). The step ranks only its working set (Active, Still and candidates), because a heap sort of 256 rows measured 2.3 ms on the container.
- Lead ruling needed: the caps are constructor arguments. App passes `CollisionKnobs.creatures_awake_max` (ADR-0020's `creatures_active_max`, same figure) and a `creatures_still_max`, which no data file holds yet. Ask: add `creatures_still_max` 24 (and `creatures_active_ceiling` 32 for story 104) to `assets/data/world/world_collision_knobs.json` and `CollisionKnobs`, which is world-queries' file, not this story's.
- Lead ruling needed: the party's longest shot reaches the step by `set_party_shot_range(metres)`, called by the party's owner (Hero actions) when the hands change. Until it is called, it is 0 and sight holds within `sense_reach`.
- Lead ruling needed: App wiring, when the services exist (no App change made here): build `CreatureActivity` and `CreatureFrame` at the stage that builds the `MoverRegistry` and `PathQueue`, then `loop.add_step(&"w2_creatures", frame.step_w2)` before any other creature step, and `loop.add_step(&"w4_bodies", frame.step_w4)`. `PathQueue.serve` is then called by `CreatureFrame`, so it must not also be registered in `w2_creatures` on its own (ADR-0010 Key Interfaces say "serve registered first in w2_creatures", which the sixth amendment puts after the activity step).
- Creatures start Dormant when added; the first step recomputes. `remove_creature` (killed or unloaded) takes the body, the ring place, the queue entry and the index entry. The recompute runs on the first step, every `activity_interval` of world time (the time since the last recompute is the cut's `dt`), and in the step the party's piece changed. A gate change and `ask_wake` are stories 103 and 104.
- Measured on the container with the fakes (a probe test, not kept): a recompute over 256 creatures with 61 pieces in reach about 1.0 ms; with 359 pieces (10 m pieces, a worst case) about 2.2 ms; `track_pieces` with 48 bodies about 0.25 ms, most of it the fake's linear `piece_at`. ADR-0020 Decision 8 proposes 0.4 ms for a recompute. Story 106 measures it on a real place.
- The allocation test reads `OBJECT_COUNT` and `MEMORY_STATIC` before and after 120 steps (8 recomputes): it catches growth, not an allocation freed in the same frame.

---

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

- `bash tests/run.sh unit/creatures`: 45 passed, 0 failed, 5 suites (`creature_activity_test.gd` 17, `think_ring_test.gd` 5, `creature_frame_test.gd` 3, `activity_rules_test.gd` 15, `activity_knobs_test.gd` 5). `bash tests/run.sh creature`: 60 passed, 7 suites. `bash tests/run.sh world_query`: 337 passed. `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .`: exit 0.
- Seen failing (2026-12-14, tests and fakes before any source file): `19 passed, 0 failed, 3 suites do not load`, exit 3.
- Deliberate breaks (each restored, 45 passed after): (1) `cut_tiers` ignoring `still_only`: FAIL `activity_rules_test.gd::test_a_quiet_sight_only_candidate_takes_a_still_slot_and_leaves_active_to_the_next` and `creature_activity_test.gd::test_the_floor_below_seen_through_a_grating_is_still`. (2) no `PathQueue.forget` on leaving Active: FAIL `creature_activity_test.gd::test_a_demotion_leaves_the_ring_is_forgotten_and_a_dormant_body_leaves_the_registry`. (3) `ThinkRing.join` appending at the end: FAIL `creature_activity_test.gd::test_a_promotion_from_dormant_sets_the_body_at_the_kept_place_and_joins_behind_the_cursor` and `think_ring_test.gd::test_a_creature_woken_joins_just_behind_the_cursor`. (4) the search not stopping at `route_reach_max`: FAIL `creature_activity_test.gd::test_the_search_visits_no_piece_past_route_reach_max`. (5) `serve` before the activity step: FAIL `creature_frame_test.gd::test_the_activity_step_runs_before_serve_and_every_think`. (6) the working set leaving out Active and Still creatures that are no candidates: FAIL `test_a_creature_taken_dormant_and_back_keeps_its_record`, `test_a_demotion_leaves_the_ring_is_forgotten_and_a_dormant_body_leaves_the_registry`, `test_a_demotion_waits_demote_delay`.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-101-activity-rules.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Depends on: `production/epics/place-pipeline/story-069-route-graph-per-size-class.md`
- Depends on: world-queries-and-navigation's `MoverRegistry` and `PathQueue` stories
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-103-waking-by-gate-and-drop.md`, `story-104-waking-by-harm-and-cry.md`, `story-105-across-a-floor-by-route.md`, `story-106-work-counts-on-a-two-floor-place.md`

## Lead rulings (2026-12-14, after build)

1. `ActivityPlace`, `ActivityCreatureView`, `ActivityPaths` and `CreatureWork` are the four bases play reads through. When place-pipeline 068, 069 and 021 and `PathQueue` land, small adapters in `src/gameplay/creatures/` implement them (`gate_open(g)` = `gates.is_open(table.gate_part_id(g))`). Story 069 writes the reversed graph for `edges_into`, and story 021 fixes the bit order (rulings written into both).
2. A quiet candidate seen only by sight takes at best a Still slot (ADR-0020 Validation 4). Accepted, with the change to story 101's `cut_tiers`. ADR-0020 Decision 6's text is owed a line saying so.
3. The optional `count` on `rank` and `cut_tiers` is accepted.
4. The recompute measured 1.0 ms (61 pieces) to 2.2 ms (359 pieces) over the fakes against ADR-0020's proposed 0.4 ms. Story 106 measures it on a real two-floor place; if it is still over, the technical director rules between a lower `route_reach_max`, spreading the search over frames, or a new budget line.
5. `creatures_still_max` (24) and `creatures_active_ceiling` (32) go into `world_collision_knobs.json` and `CollisionKnobs` with story 104, which may edit those two world-query files for that.
6. `set_party_shot_range` stays 0 until the party's owner calls it; sight holds only within `sense_reach` until then. Accepted.
7. The App lines (build `CreatureActivity` and `CreatureFrame`, `step_w2` first in `w2_creatures`, `step_w4` in `w4_bodies`, `PathQueue.serve` not registered on its own) are carried by the story that builds the creature store into App.

Status: Complete.
