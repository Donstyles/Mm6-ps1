# Story 106: On a two-floor place with 200 placements, thinks, registry bodies, path requests and the roster's read stay within the Active and Still caps

> **Epic**: Creature behaviour
> **Status**: Done
> **Layer**: Feature (`src/gameplay/creatures/`) and the place harness
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

ADR-0020 Validation 9: the proof, in the place harness, that a layered place's crowd costs only its tiers. ADR-0020 Validation 12 (S2-layers in the benchmark) is the measuring epic's; this story records the activity step's own time on the container as information (Verification Required 5).

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 5, 6 and 8 (the counts)
**ADR Decision Summary**: ADR-0020 Decision 8: counts block (ADR-0013 Decision 3): `creatures_active_max` 24, `creatures_active_ceiling` 32, `creatures_still_max` 24, `creatures_placed_max` 256, `place_pieces_max` 4,096, `far_forms_max` 16, 20,000 triangles a far form, 100,000 primitives and 32 draw calls in the far picture, `view_far` 300 to 4,000 m, `place_collision_triangles_max` 1,000,000, `place_textures_max` 192 MiB; times proposed: the activity step 0.1 ms mean, 0.4 ms in a recompute frame; `PieceCuller` 0.02 ms, 0.3 ms on a piece change.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)

---

## Acceptance Criteria

- [x] **GIVEN** a two-floor place with 200 placements and the party on the upper floor, **THEN** thinks a frame are at most `ceil(active x step / think_interval) + 1` with `active` at most 24, and `MoverRegistry` bodies at most 48.
- [x] **GIVEN** the same run, **THEN** every path request comes from an Active creature, and the roster's read casts at most 48 rays.
- [x] **GIVEN** 256 placements, **THEN** the activity step's mean time and its recompute frame's time are recorded against 0.1 and 0.4 ms (proposed, advisory).

---

## Implementation Notes

- Runs on `FakeRouteGates` and a baked two-floor fixture place.

---

## Out of Scope

- The benchmark's S2-layers: the measuring-and-budgets epic.

---

## Files

- `tests/integration/creatures/creature_activity_counts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/creatures/creature_activity_counts_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/creature-behaviour/story-103-waking-by-gate-and-drop.md`
- Depends on: `production/epics/creature-behaviour/story-104-waking-by-harm-and-cry.md`
- Depends on: `production/epics/creature-behaviour/story-105-across-a-floor-by-route.md`
- Depends on: `production/epics/place-pipeline/story-073-bake-checks-adr-0020-counts.md`
- Unlocks: none

---

## Builder notes (2026-12-14)

**Files**
- `tests/integration/creatures/creature_activity_counts_test.gd` (new, 5 tests).
- `tests/support/factories/two_floor_place.gd` (new, `TwoFloorPlace extends ActivityPlace`): two floors of 8 by 8 rooms of 8 m, 10 m apart (128 pieces), an open stair (40 m, small class only) at (0, 0), a gated stair (40 m, both classes, gate 0 shut until opened, serial as `FakeRouteGates`) at (7, 7), a grating at (3, 4), long-hall rows (each room sees its row and column), a large class barred from the narrow doors between columns 3 and 4 on odd rows. Held in ADR-0020's manifest shapes: `piece_at` by grid arithmetic, rows row-major, each class's reversed graph in CSR arrays. Placements alternate floors, every fifth large, every seventh an archer (`sense_reach` 40).
- `tests/support/fakes/serving_activity_paths.gd` (new, `ServingActivityPaths`): a path queue that serves `paths_per_frame_max` (1) a frame and lists the creatures asked and served each frame; with a `FrameTimer` its `serve` marks the end of the activity step.
- `tests/support/fakes/counting_creature_work.gd` (new, `CountingCreatureWork`): lists time, thinks and moves each frame; a think asks a path within 12 m of the party.
- `src/gameplay/creatures/activity_rules.gd`: `cut_tiers` step 4 (the fix below), doc comment.
- `tests/unit/creatures/activity_rules_test.gd`: `test_a_still_tier_over_its_cap_lets_its_lowest_ranked_creature_ranked_out_go_at_once`.

**The run.** The party walks the upper floor from the grating west, north to the open stair, east along the far side and south to the gated stair at 8 m/s (1,260 frames, then 180 standing); the gate opens as the last leg begins. Each frame the suite reads all 200 tiers and checks the ring's think bound, the Active cap, the registry's bodies (listed with `bodies_in_box` over the whole place, and equal to Active plus Still), the read's candidates, and the tier of every creature given time, a think, a move, a path asked or a path served. The walk is checked to fill both caps (24 Active, 24 Still, 48 bodies at most and at its busiest), to give the full ring its 2 thinks a frame, and to meet the floor below Dormant within its sense distance, Still, Active, and Active by the gated stair after it opened.

**Defect found and fixed (`ActivityRules.cut_tiers`).** The first run held 25 Still and 49 bodies in 29 frames: an Active creature due down to Still moved into a Still tier already full of creatures ranked out but not yet `demote_delay` below. Fix: step 4, after the moves up, while Still holds more than `still_max`, the lowest-ranked Still creature that is quiet and whose target is Dormant goes Dormant at once (its clock cut short), as Decision 7 makes room in Active. The unit test was seen to fail on the old code (`[0, 1, 1]` against `[0, 1, 2]`) and pass on the new. A first fix (the Active creature waits in Active until a Still slot frees) broke the existing swap tests (`test_a_quiet_creature_ranked_below_moves_down_at_demote_delay_and_not_before`, `test_the_clock_counts_only_while_quiet_and_below`) and was withdrawn.

**Tests.** `bash tests/run.sh creature_activity_counts`: 5 passed. `bash tests/run.sh creature`: 123 passed, 12 suites. `bash tests/run.sh activity`: 75 passed. `tools/ci/spine_check.sh .`: exit 0.
- Seen failing: (1) without the `cut_tiers` fix, `..._registry_bodies_and_the_read_stay_at_most_48` (29 frames over 48 bodies, 25 Still). (2) `CreatureFrame` giving two extra thinks a frame: the think-bound test and the 256 run (1,440 frames over the bound). (3) `CreatureActivity` not leaving the ring on a demotion: the ring and path tests (ring over 24 in 1,304 frames; 11 paths asked and served by creatures not Active; 102,808 time, think or move calls to creatures not Active). Each restored.
- A break that did NOT fail: dropping `PathQueue.forget` on leaving Active. In this run it cannot: a creature with a request waiting is not quiet, so it is never moved out of Active (ADR-0020 Decision 5); `forget` only matters for a creature taken out (`remove_creature`), which story 102's unit tests cover.

**AC3, recorded (advisory, `PERF creature_activity:` written through `Log` and `ConsoleLogSink`, no `print`, no time asserted).** On the container (Linux, Xeon 2.30 GHz, 4 cores), 256 placements, 128 pieces, 1,425 frames timed after 15 warm-up: mean 0.175 to 0.187 ms a frame against 0.1 ms (OVER); 96 recompute frames, mean 1.83 to 1.97 ms, worst 2.35 to 2.60 ms against 0.4 ms (OVER). The step is timed from a mark before `step_w2` to the path queue's serve, which `CreatureFrame` calls right after it. The figure includes `FakeActivityCreatures`' dictionary reads (each recompute reads every living creature's feet and quiet parts), so the real store may be cheaper; it confirms story 102's lead ruling 4 (1.0 to 2.2 ms over the fakes).

**Deviations.**
- The place is hand-built, not baked: place pipeline stories 068 (pieces), 069 (route graph) and 021 (the table) are Ready, not built, so the bake writes no pieces, rows or route graph; and story 073 (Ready) has not replaced story 015's placement check against 24, so a 200-placement place cannot pass the bake today. `TwoFloorPlace` holds the same shapes the manifest will.
- The roster's read is not built (`Roster.step_read`, `RosterRules`). The read is bounded through its contract (ADR-0018 Decision 13 and its 2026-12-14 amendment: candidates are the living creatures with a body in the registry, at most one ray a candidate): the suite counts those candidates each frame (at most 48). It does not count rays.

**Lead rulings needed.**
1. Accept `cut_tiers` step 4 (a ranked-out Still creature let go at once when an Active one comes down into a full Still tier) as the reading of ADR-0020 Decision 6 step 4; ADR-0020 is owed a line. Open edge: a Still tier over its cap holding no ranked-out creature (only Still creatures whose move up to Active failed) is not let go by step 4; not seen in this run.
2. `CreatureActivity._serve_wakes` moves the lowest quiet Active creature down to Still at once without a Still slot (Decision 7), so a wake can make 25 Still; inside ADR-0018's named worst frame (g) of 56 bodies, but not `creatures_still_max`. Rule whether a wake's displaced creature should go through step 4 too.
3. The recompute is 4.5 to 6.5 times ADR-0020's proposed 0.4 ms on the container (story 102 ruling 4 asked this story to measure it): the technical director rules between a lower `route_reach_max`, spreading the search over frames, or a new budget line.
4. When 068, 069, 021 and 073 land, swap `TwoFloorPlace` for `PieceTable` over a baked two-floor fixture layout; when `Roster.step_read` lands, count its rays in this run through `FakeWorldQuery`.


## Lead rulings (2026-12-14, after build)

1. Accepted: `cut_tiers` step 4 (a Still tier over `still_max` lets its lowest-ranked quiet creature whose target is Dormant go Dormant at once) is the reading of ADR-0020 Decision 6 step 4. ADR-0020's next revision gains the line. The open case (a Still tier over its cap holding only creatures whose move up failed) goes to a follow-up story.
2. Yes: a wake's demotion of a quiet Active creature to Still goes through the same step-4 rule, so `creatures_still_max` holds on every frame. Follow-up story, with a test that a wake into a full Still tier keeps Still at 24.
3. The recompute frame (1.83 to 2.60 ms against the proposed 0.4 ms; mean 0.18 ms against 0.1 ms, cloud container, fake creature view) goes to the technical director with the party busy frame and the bake cost: a lower `route_reach_max`, the search spread over frames, or a new budget line.
4. Accepted deviations: the place is hand-built (`TwoFloorPlace`) until place-pipeline 068, 069, 021 and 073 land; the roster's read is bounded, not counted, until `Roster.step_read` exists. Both swaps are recorded for those stories.
5. Story 106 is Done.
