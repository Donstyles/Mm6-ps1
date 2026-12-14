# Story 020: A place script stacks layers and joins them by stairs, shafts, lifts, drops, ladders and far-side shortcuts, and the bake reports the route graph, loops and one-way joins

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner: environments are multi layer, fold in on themselves, with verticality and interconnection (a crypt under a town under a keep; a road passing under its own bridge). The script declares `layer(name, floor_y)` and `join(kind, mark_a, mark_b)`; kinds `stairs`, `shaft`, `lift` (a part id), `drop` (one way, within the safe fall of the data), `ladder`, `far_side_gate` (a part barred from the near side) and `shortcut`. The bake builds the route graph from the navigation meshes and reports.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** three stacked layers joined by a stair and a lift and a drop back to the first, **THEN** the route graph has the joins, counts one loop, lists the drop as one way, and every layer is reachable from the arrival.
- [x] **GIVEN** a join whose end has no walkable floor within 0.5 m, or a layer with no route from the arrival (unless declared `sealed` with `opens_from`), **THEN** the bake fails naming it.
- [x] **GIVEN** a `far_side_gate`, **THEN** the route from the near side lacks its edge until its part is open and the route from the far side has it.
- [x] **GIVEN** a road passing under a bridge, **THEN** the clearance is at least rule 25's 2.0 m or the bake fails naming both; the bridge's underside collides (both faces) and the road's navigation is unbroken.
- [x] **GIVEN** a `ladder` join, **THEN** it is baked as geometry and a `climb` placement and counts as a route edge only when the `ladders_traversable` knob is true (false until Party movement has a climb rule).

---

## Implementation Notes

- Lead ruling needed: ladders. Party movement's rules have no climbing (step height 0.4 m, slope 40 degrees); default as above.
- The joins go in the manifest as `joins: Array[JoinInfo]`: an addition to ADR-0001's field table, one of the technical director's amendment items (see EPIC).

---

## Out of Scope

- Which joins a place has: its design.

---

## Files

- `tools/place/builder/layers.gd`
- `tools/place/bake/route_graph.gd`
- `src/world/place_data/join_info.gd`
- `tests/unit/places/place_layers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_layers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-14, 3982 passed)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Unlocks: `story-021-room-visibility-table.md`, `story-053-puzzle-solvable-and-never-stuck.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`

---

## Lead rulings (2026-12-14, night)

1. Ladders: a `ladder` join is drawn as geometry and leaves a `climb` placement (id `climb:<a>:<b>`). It is a route edge only when the bake knob `ladders_traversable` is true, which defaults to false. It is drawn without collision until Party movement has a climb rule.
2. far_side_gate: `mark_a` is the far side. The route from the near side gains the edge only when the part is open, an input to the reach query, not baked state.
3. Withdrawn; ruling 5 replaces it.
4. The bake stays deterministic. The new step reports its own lines and stays well under 1 s on gate_court, inside the 60 s cold-bake budget.
5. Loops: count the cycles of the graph with every join taken as an undirected edge (edges less areas plus components). This is what the first criterion counts: a stair, a lift and a drop back make one loop. One-way joins (drop, shaft, far_side_gate) are listed separately as one way. The report line may also give the two-way-only count.
6. Shaft: one way, downward, within the data's safe fall, like a drop.
7. Lifts count as usable in the reach check. Whether a lift is called is the part's business, not the route's.
8. Join ends are found on the rule-25 walked mesh, which stops short of edges. A mark must stand at least a body's radius in from an edge, and the fault message says so.

---

## Completion Notes

**Completed**: 2026-12-14 (builder; awaiting the lead's review and commit)
**Criteria**: 5/5 covered by `tests/unit/places/place_layers_test.gd` (30 tests, all pass).

**Files**
- New: `src/world/place_data/join_info.gd` (`JoinInfo`), `tools/place/builder/layers.gd` (`PlaceLayers`), `tools/place/bake/route_graph.gd` (`PlaceRouteGraph`), `tests/unit/places/place_layers_test.gd`.
- Changed: `src/world/place_data/place_manifest.gd` (`joins: Array[JoinInfo]`); `tools/place/builder/place_builder.gd` (`set_mark_reader`, `layer`, `join`, `layers`, `joins`, `climbs`, and `check` faults for a part a join or sealed layer names that is never built); `tools/place/bake/place_bake_knobs.gd` and `tools/place/data/place_bake_knobs.json` (required bool `ladders_traversable`, false); `tools/place/bake/place_bake_steps.gd` (`StepBuild` hands `layout.anchor` as the mark reader; new `StepRoutes`); `tools/place/bake/place_bake.gd` (`routes` in `ORDER` and `steps()` between `world_measure` and `route_reach`); `tools/place/bake/manifest_writer.gd` (writes the joins, appends the climbs to a copy of the placements); knob fixtures in `place_bake_budget_test.gd` and `place_weld_cut_test.gd`.

**Rulings applied**: 5 (loops = edges less areas plus components with every join undirected, `PlaceRouteGraph.loops`; `two_way_loops` kept and reported beside it; one-way joins listed apart); 8 (the join-end fault says to stand the mark a body's radius in from an edge). 1, 2, 6 and 7 as the previous builder wrote them.

**`safe_fall`**: read through the data catalog (`DataCatalog` with `HitsSchema`, `NullLog`, `ResDataSource`; `StepRoutes.read_safe_fall`), so it is held to Hits' schema range; any non-warning entry on `hits_tuning.json` fails the bake. Read only when the place declares a layer or a join.

**Evidence**: every test in the file was seen failing against a deliberate break (34 mutants, each restored), the determinism test included. `bash tests/run.sh places/` 386 passed; `world/` 124 passed; `bash tools/ci/spine_check.sh .` clean (class-loop check included); full `bash tests/run.sh` 3982 passed, 0 failed (365 s). gate_court cold bake: steps 28.2 to 29.9 s (base 29.0 s), `routes` 0.000 s. Against a bake of HEAD into the same folder, every output is byte-equal but the `.scn` scenes (which differ between two runs of the same code) and the report (the new step and its line); the manifest's stored properties are equal by value (`joins` empty).

**Open for the lead**: a `climb:<a>:<b>` placement id is not in `ids.txt` and is not checked by Decision 9; no shipped place declares layers, so the graph and clearance have not run inside a real bake.

## Lead rulings after the build (2026-12-14, night)

9. Climb placement ids (`climb:<a>:<b>`) come from the two marks and are stable by construction, so they stay out of `ids.txt`. If a later story needs them in the id check, that story adds them.
10. Route-step cost on a layered place is measured by the first story that bakes a place declaring layers (021, or the first generated place). On gate_court the step measures 0.000 s.
11. The `routes` step reads `safe_fall` through Hits' schema. That is the right owner for that number and makes no class loop, so it is accepted.
