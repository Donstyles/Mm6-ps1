# Story 020: A place script stacks layers and joins them by stairs, shafts, lifts, drops, ladders and far-side shortcuts, and the bake reports the route graph, loops and one-way joins

> **Epic**: Place pipeline
> **Status**: Ready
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

- [ ] **GIVEN** three stacked layers joined by a stair and a lift and a drop back to the first, **THEN** the route graph has the joins, counts one loop, lists the drop as one way, and every layer is reachable from the arrival.
- [ ] **GIVEN** a join whose end has no walkable floor within 0.5 m, or a layer with no route from the arrival (unless declared `sealed` with `opens_from`), **THEN** the bake fails naming it.
- [ ] **GIVEN** a `far_side_gate`, **THEN** the route from the near side lacks its edge until its part is open and the route from the far side has it.
- [ ] **GIVEN** a road passing under a bridge, **THEN** the clearance is at least rule 25's 2.0 m or the bake fails naming both; the bridge's underside collides (both faces) and the road's navigation is unbroken.
- [ ] **GIVEN** a `ladder` join, **THEN** it is baked as geometry and a `climb` placement and counts as a route edge only when the `ladders_traversable` knob is true (false until Party movement has a climb rule).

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Unlocks: `story-021-room-visibility-table.md`, `story-053-puzzle-solvable-and-never-stuck.md`, `story-059-vertical-burg-route-generator.md`, `story-061-dungeon-and-temple-room-graph-generator.md`
