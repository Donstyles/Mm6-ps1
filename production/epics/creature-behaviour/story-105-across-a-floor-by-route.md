# Story 105: Across a floor, footsteps never reach a creature, a loud event and a cry reach it only by an open route within range of path, and an archer with reach ranks with route candidates

> **Epic**: Creature behaviour
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built by the ai-programmer; tests pass)

## Context

The game-designer's reading of ADR-0020 (2026-12-14): senses measured flat were written for one floor. A creature is **across a floor** from the party when the line of rule 6 between them is cut and their feet differ in height by more than `floor_gap` (2.5 m). Across a floor, footsteps never reach it; a loud event (a hero's act released, a landing from more than `loud_landing`) reaches it only when its class's route graph, open edges only, joins its piece to the party's within `hear_range` of path, at noise 1 and without `hear_blocked`. A cry reaches a pack member across a floor only when its route to the crier's piece is within `cry_range` of path: one search bounded by `cry_range`, at most once per crier per `cry_rest`. Sound follows the way, not the stone; a creature that hears across a floor comes by route only (rule 23).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-004 (senses)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 6 ("Across a floor", archers ranked with route candidates) and Decision 7 (a cry across a floor)
**ADR Decision Summary**: ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`. ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready. Before `/story-readiness`, the game-designer's amendment of rules 6, 7, 11 and formula 1 should be in the GDD.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: no chance; ties fall by nearness, then placement number. (ADR-0010, creature-behaviour rule 4)

---

## Acceptance Criteria

- [x] **GIVEN** a creature 10 m below the party with no route, **THEN** it hears neither footsteps nor a loud event (ADR-0020 Validation 8a).
- [x] **GIVEN** a stair route of 30 m between them, **THEN** it hears a loud event at noise 1 (no `hear_blocked`) and never footsteps; at 45 m of path (past `hear_range` 40 m) it hears nothing.
- [x] **GIVEN** feet 2.4 m apart with the line cut, **THEN** the creature is not across a floor and the GDD's flat rules apply; at 2.6 m it is.
- [x] **GIVEN** a cry across a floor, **THEN** a pack member wakes only with a route to the crier's piece within `cry_range` of path; with none it stays in its tier and fills no slot; a crier searches at most once per `cry_rest`.
- [x] **GIVEN** an archer on a wall with sight of the party and an act whose reach covers it, **THEN** it ranks with route candidates and takes an Active slot ahead of a ground creature with a longer route (Validation 8a).

---

## Implementation Notes

- The across-a-floor test reuses the Dijkstra the step already ran (`hear_range` is under `route_reach_max`); only the cry search is new work.

---

## Out of Scope

- Sound playback: ADR-0012, never culled by the table.

---

## Files

- `src/gameplay/creatures/activity_rules.gd` (`is_across_floor`, `heard_across_floor`, `heard`, `cry_reaches_across_floor`)
- `src/gameplay/creatures/creature_activity.gd` (`cry_across_floor`, `cry_search_count`, `cry_pieces_visited`; the step's search and the cry's share one bounded Dijkstra, `_dijkstra`; `route_cost_of` documented as formula 1's `route_cost`)
- `tests/unit/creatures/creature_activity_floor_test.gd` (13 tests)

## Build notes and rulings (2026-12-14)

- Story 104 (`ask_wake`, the ceiling) and the core's senses and cry are not built. Built here: the across-a-floor test, hearing across a floor (formula 1's across branch, reading the step's own route cost), the cry's search across a floor with its `cry_rest` guard, and the archer's rank (already story 101 and 102's `first_band` and `still_only`; this story's tests pin it). Waits on story 104: waking the members `cry_across_floor` reaches, through `ask_wake` on the same terms as harm. Waits on the core stories: the senses calling `ActivityRules.heard` at each think with their own ray (the line of rule 6), noise and `hear_reach`, and the cry rule (rule 11) calling `cry_across_floor`; GDD AC-94 to AC-96 as Integration criteria close there.
- "Wakes only with a route" is tested as: `cry_across_floor` lists only members within `cry_range` of path (B at 11.5 m, not C at 12.5 m, not D with none, not B behind a shut door), and the tiers of all four are unchanged after the cry and two steps. "Fills no slot" past the ceiling is `ask_wake`'s, story 104.
- Lead ruling needed: `ActivityRules.heard(across, loud_event, route_cost, hear_range, flat_distance, hear_reach)` is formula 1's `heard` past its `NOT asleep`: the senses (core) test `asleep` and Returning first and pass `hear_reach` (formula 1's first two lines, `noise` and `hear_reach`), which stay the senses' story's. Six parameters, inside ADR-0018's limit.
- Lead ruling needed: `CreatureActivity.cry_across_floor(clocks, crier, members, cry_range, cry_rest, out_reached)`. The caller passes the pack members it found across a floor (the line between eye points is a world ray, the senses' work; the activity casts none) and `cry_range` (the crier's profile) and `cry_rest` (a whole-system knob of the GDD's Tuning Knobs), which no data record holds yet. The guard: a call within `cry_rest` of world time of the crier's last call makes no search and reaches nobody (rule 11: it does not cry again for `cry_rest`); the time is recorded at every call that is let through, search or not.
- Lead ruling needed: "one search" is one bounded Dijkstra a size class among the members, from the crier's piece over the member's class graph reversed (member to crier), open edges only; a pack of one class (every fixture, every first-pass pack) makes one. A pack of mixed sizes makes one a class.
- Lead ruling needed: hearing across a floor reads `route_cost_of`, the last recompute's (ADR-0020 Decision 6: "no new search"). It is recomputed in the frame the party's piece changes and the frame after a gate changes, before any think; an Active creature that walked into another piece reads a cost up to `activity_interval` (0.25 s) old. Accept, or ask for a recompute on a creature's piece change (more searches).
- The cry's search reuses the step's cost arrays under a new stamp, so it allocates nothing and changes no row the step wrote (`route_cost_of` is unchanged by a cry).

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_floor_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

- `bash tests/run.sh creature_activity_floor`: 13 passed, 0 failed. `bash tests/run.sh creature`: 80 passed, 9 suites, exit 0. `bash tests/run.sh world_query`: 337 passed, exit 0. `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .`: exit 0.
- Seen failing (2026-12-14, the test before any source change): `0 passed, 0 failed, 1 suites do not load`, exit 3 (`Static function "is_across_floor()" not found in base "ActivityRules"`).
- Deliberate breaks (each restored from a copy, 13 passed after): (1) `is_across_floor` with `>=` (exactly `floor_gap` across): FAIL `test_across_a_floor_needs_the_line_cut_and_more_than_floor_gap_of_height`, `test_across_a_floor_footsteps_are_never_heard_and_on_one_floor_they_are`. (2) `heard_across_floor` ignoring `loud_event` (footsteps cross): FAIL `test_across_a_floor_footsteps_are_never_heard_and_on_one_floor_they_are`, `test_across_a_floor_a_loud_event_is_heard_by_route_within_hear_range_at_noise_one`, `test_by_a_thirty_metre_stair_a_loud_event_is_heard_at_noise_one_and_footsteps_never`. (3) no `cry_rest` guard: FAIL `test_a_crier_searches_at_most_once_per_cry_rest`. (4) the cry search bounded by `route_reach_max`: FAIL `test_the_cry_search_is_bounded_by_cry_range`. (5) the cry search through shut gates: FAIL `test_a_cry_across_a_floor_follows_open_ways_only`. (6) `still_only` ignoring an act that reaches (story 102's code; the archer test passed on arrival): FAIL `test_an_archer_on_a_wall_with_reach_takes_an_active_slot_ahead_of_a_ground_creature_with_a_longer_route`.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md`
- Depends on: this epic's core stories (the think ring, the minds, senses, the harm handler, the cry), not yet written: run `/create-stories creature-behaviour`
- Unlocks: `story-106-work-counts-on-a-two-floor-place.md`

## Lead rulings (2026-12-14, after build)

1. `ActivityRules.heard(...)` is formula 1's `heard` past its `NOT asleep`; the senses (core) test asleep and Returning first and own `noise` and `hear_reach`. Accepted.
2. `cry_across_floor` takes the pack members the caller found across a floor (the line between eye points is the caller's world ray). `cry_range` (profile) and `cry_rest` (GDD knob) get data records with the senses and cry stories. A call inside `cry_rest` reaches nobody; the time is recorded on every call that gets through. Accepted.
3. "One search" is one bounded Dijkstra per size class among the members, from the crier's piece over that class's reversed graph, open edges only. Accepted.
4. Hearing across a floor reads `route_cost_of` from the last recompute. An Active creature that walked into another piece reads a cost up to `activity_interval` (0.25 s) old. Accepted: a quarter second of lag on a loud event heard through a route is not noticeable, and a recompute per creature piece change would cost more than it gives. Story 106's work counts confirm it.
5. Waking the reached members (`ask_wake`) and "fills no slot" past the ceiling close with story 104; GDD AC-94 to AC-96 close with the senses and cry stories.

Status: Complete.
