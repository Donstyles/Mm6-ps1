# Story 069: The bake writes a route graph per size class, pieces joined where navigation polygons meet, and every edge a part's swept box crosses is a gate open only while that part's owner says its way is open

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`, `src/world/route_gates.gd`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Creature activity asks one question of a place: can this creature walk to the party's piece within `route_reach_max`? The route graph answers it without a path query. Nodes are pieces; an edge runs from A to B when a navigation polygon of the class in A shares an edge with one in B (within a cell or across a cell border, as the joined maps do), its cost the shortest walk between the two pieces' shared edges. Doors, portcullises, lifts and drawbridges gate edges by their part id. `RouteGates` is the narrow base the parts' owner (system 14) implements; until system 14 is designed, this epic's stand-in runner (story 054) is its only implementer.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 6 (the route graph, gated edges) and Decision 7 (`RouteGates`); ADR-0010 Decision 12 (size classes); ADR-0001 Decision 15 (navigation meshes)
**ADR Decision Summary**: ADR-0020 Decision 6: a candidate holds its sense distance (straight distance at most `sense_reach` plus `activity_margin`) and either its route (the party's piece within `route_reach_max` of path in its class's route graph) or its sight (its piece in the party's eye row, within the larger of `sense_reach` and the party's longest shot). Across a floor (`floor_gap` 2.5 m, the rule-6 line cut): footsteps never cross; a loud event crosses only by an open route within `hear_range` of path, at noise 1. The activity step runs first in `w2_creatures`, every `activity_interval` and on a piece, gate or wake change: a bounded reversed Dijkstra a class, candidates by a piece index, a fixed ranking (not quiet; route and sight, with sight candidates whose act reaches the party; route cost; distance; placement number), the tier cut with `demote_delay`.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0010 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: the bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** two pieces joined by a 12 m corridor, **WHEN** baked, **THEN** each class that fits the corridor has an edge each way with a cost within 0.1 m of the fixture's measured walk, and a class too large for it has none.
- [ ] **GIVEN** a corridor crossing a cell border, **THEN** its pieces are joined as the joined navigation maps are.
- [ ] **GIVEN** a door, a portcullis, a lift and a drawbridge part whose swept volume (rest box grown over its travel) overlaps a shared edge, **THEN** that edge carries the part's gate index and `gate_part_id(gate)` gives the part's id; an edge no swept volume touches carries none.
- [ ] **GIVEN** a walkable edge the rule-25 report lists as a drop deeper than `step_height`, **THEN** no creature edge crosses it; **AND** a `ladder` join is an edge only while `ladders_traversable` is true (lead ruling 7).
- [ ] **GIVEN** the four ADR-0010 classes and the party's rule-25 class, **THEN** `route_classes` holds five CSR graphs (offsets, to, cost, gate) and `edges_from(class, piece, ...)` fills the three arrays without allocating after the first call.
- [ ] **GIVEN** the same sources baked twice, **THEN** the graph bytes are identical; the report gives edges a class and the bytes, and a 1,000-piece fixture stays under 200 KB.
- [ ] **GIVEN** gate court baked with its graph, **THEN** its report gives story 081's route-reach line per class (most pieces within `route_reach_max`, the piece, the job frames), and the reach search's time at the 1,000-piece fixture is reported (story 081 lead rulings 1 and 5).
- [ ] **GIVEN** `FakeRouteGates`, **THEN** `is_open` answers per part and `serial()` rises by one on every open or close and never otherwise.

---

## Implementation Notes

- Story 020 reports a route graph over layers and joins; once this story exists, 020's report reads this graph rather than keeping its own (Lead ruling needed if the two disagree).
- Navigation links (system 3's, when designed) become gated edges the same way; none exists yet.

---

## Out of Scope

- The activity step's Dijkstra: creature behaviour story 102.
- The real `RouteGates` adapter: system 14 (no epic yet).

---

## Files

- `tools/place/bake/route_graph.gd`
- `src/world/place_data/route_graph.gd`
- `src/world/route_gates.gd`
- `tests/support/fake_route_gates.gd`
- `tests/unit/places/place_route_graph_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_route_graph_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-020-layers-folds-and-joins.md`
- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`
- Unlocks: `story-075-spots-over-the-creature-cap.md`; creature behaviour stories 102, 103

## Lead ruling (2026-12-14, from creature-behaviour story 102)

Creature activity searches from the party outward over reversed edges, through `ActivityPlace.edges_into(piece, out_targets, out_costs) -> int`. This story writes the reversed graph alongside `edges_from` (routes can be one-way, so an edge is not assumed both ways), and both reads take the same form: they return a count and grow their output arrays only when too short, so a search allocates nothing per frame.
