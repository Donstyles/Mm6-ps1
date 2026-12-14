# Story 103: A door, gate or lift that opens a route wakes the creatures behind it before their first think, and a party dropping into a pit wakes the pit as its feet pass in

> **Epic**: Creature behaviour
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14 (built by the ai-programmer; tests pass)

## Context

ADR-0020 Decision 7. The parts' owner raises `RouteGates.serial()` in the step a gated part's way opens or closes; the parts move in `w4_bodies`, so a door opened in frame n wakes the creatures behind it in frame n + 1's `w2_creatures`, before their first think. A fall, a lift or a stair that takes the party into another piece recomputes in that frame; the party falls for at least a few frames, so a pit's creatures wake before it lands.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 10, 11, 13, 16, 17, 23, 38, 40). **GDD amended 2026-12-14** (commit ad6edbc): rules 3, 6, 7, 11, 40, formula 1, `floor_gap` and AC-90 to AC-96 now carry ADR-0020 (Active creatures think; across a floor). ADR-0020 is Accepted and governs.
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 7 (a route opens; the party drops or climbs)
**ADR Decision Summary**: ADR-0020 Decision 7: a gate's way opening or closing raises `RouteGates.serial()` and the next `w2_creatures` recomputes; a party piece change recomputes that frame; harm makes a Still creature Hunting in the frame of the harm and it joins the ring next frame (past 24 up to 32 when every Active creature is engaged, else the lowest quiet Active one is demoted); a cry wakes those it reaches through the piece index, across a floor only by a route within `cry_range` of path; a wake past the ceiling waits as a request.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14; ADR-0018 amended 2026-12-14; ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 on the owner's explicit confirmation; ADR-0010, ADR-0013 and ADR-0018 amended the same day). Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Feature, Creatures and the roster (ADR-0018, ADR-0010); ADR-0020 Guidelines until the manifest carries them)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks (ADR-0010 amendment 2026-12-14; the manifest's lines on `w2_creatures` predate it and are read with it). (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** the fixture's 40 m edge gated by a part and `FakeRouteGates` closed, **THEN** the lower creature is Dormant; **WHEN** the gate opens in frame n, **THEN** in frame n + 1 it is Active, joined behind the cursor, Unaware at home (ADR-0020 Validation 5).
- [x] **GIVEN** the gate closing again with the creature quiet, **THEN** it moves down only after `demote_delay`; not quiet, it keeps its tier.
- [x] **GIVEN** no gate change, **THEN** the step compares `serial()` once and never asks `is_open` per creature.
- [x] **GIVEN** the party falling into a pit whose piece holds Dormant creatures, **THEN** they are ranked in the frame its feet pass into the pit's piece and are Active before it lands.

---

## Implementation Notes

- `FakeRouteGates` is place pipeline story 069's; the real adapter is system 14's.

---

## Out of Scope

- Waking by harm and cries: story 104.

---

## Files

- `src/gameplay/creatures/creature_activity.gd` (gate and piece triggers: `step_activity` reads `gate_serial()` once a step and recomputes when it changed)
- `src/gameplay/creatures/activity_place.gd` (`gate_serial()` added to the base: `RouteGates.serial()` as play reads it)
- `tests/unit/creatures/creature_activity_wake_route_test.gd`
- `tests/support/fakes/fake_activity_place.gd` (a gate serial that rises on every open or close and never otherwise, as story 069's `FakeRouteGates`; `gate_asks` and `serial_asks` counters)

## Build notes and rulings (2026-12-14)

- `RouteGates` (place pipeline story 069) does not exist yet, so neither does its `FakeRouteGates`. Gates reach the step through `ActivityPlace`, as in story 102: `gate_open(g)` and now `gate_serial()`. `FakeActivityPlace.set_gate` raises the serial by one when a gate's way changes and not when it is set to what it was (story 069's AC for `FakeRouteGates`).
- Lead ruling needed: `ActivityPlace.gate_serial()` is the activity's read of `RouteGates.serial()`; the `PieceTableActivityPlace` adapter of story 102's lead ruling 1 answers it as `gates.serial()`. ADR-0020 Decision 7's text names `RouteGates.changed()` where its Key Interfaces name `serial()`; built on `serial()` (as this story says). Decision 7's line is owed the name `serial()`.
- The step reads the serial once every step (whether or not the world clock runs) and recomputes in the step it differs from the last read; a change in frame n's `w4_bodies` is seen in frame n + 1's `w2_creatures`. A gate change and a party piece change in the same step give one recompute. Reading of "never asks `is_open` per creature": a step that does not recompute reads no gate at all; a recompute reads a gate once per gated edge its search meets, however many creatures stand behind it (ten behind one gate: one read).
- A drop needed no new code: story 102's piece-change recompute already ranks a pit's creatures in the frame the party's feet pass into the pit's piece. The test proves it on a 20 m pit (Dormant on the rim, Active the frame the feet cross, many frames before landing), and break 2 below shows the test fails without it.
- After the wake the creature's record is untouched (Unaware at home): the step never writes a record; the GDD's senses do the rest at its first think.

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_wake_route_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing.

- `bash tests/run.sh creature_activity_wake_route`: 7 passed, 0 failed. `bash tests/run.sh creature`: 67 passed, 8 suites, exit 0. `bash tests/run.sh world_query`: 337 passed, exit 0. `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh .`: exit 0.
- Seen failing (2026-12-14, test and fake before any source change): 2 passed, 4 failed, exit 3 (the three gate-open tests and the serial-count test; the pit test passed already on story 102's piece trigger, and the not-quiet test passes either way).
- Deliberate breaks (each restored, 67 passed after): (1) the gate change left out of the recompute test: FAIL `test_a_gate_opened_in_frame_n_makes_the_creature_behind_it_active_in_frame_n_plus_1`, `test_a_gate_opened_in_w4_is_active_in_the_next_w2_before_its_first_think`, `test_a_gate_closing_on_a_quiet_creature_moves_it_down_only_after_demote_delay`. (2) the party's piece change left out: FAIL `test_a_party_falling_into_a_pit_wakes_it_the_frame_its_feet_pass_in_before_it_lands` and story 102's `test_a_change_of_the_partys_piece_recomputes_in_that_step`, `test_a_creature_taken_dormant_and_back_keeps_its_record`, `test_a_demotion_waits_demote_delay`. (3) the serial never remembered (every step after a change recomputes): at first caught by no test; `test_a_gate_change_recomputes_once_in_the_next_step_and_not_after` added, then FAIL there.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-102-creature-activity-step-and-tiers.md`
- Depends on: `production/epics/place-pipeline/story-069-route-graph-per-size-class.md`
- Unlocks: `story-106-work-counts-on-a-two-floor-place.md`

## Lead rulings (2026-12-14, after build)

1. `ActivityPlace.gate_serial()` is the step's read of `RouteGates.serial()`; the `PieceTable` adapter answers it as `gates.serial()`. ADR-0020 Decision 7's `RouteGates.changed()` is owed a change to `serial()`, to match its Key Interfaces.
2. "Never asks `is_open` per creature" means: a step with no recompute reads no gate, and a recompute reads each gated edge its search meets once, however many creatures stand behind it. The serial is read every step, clock stopped or not (one int read). Confirmed.

Status: Complete.
