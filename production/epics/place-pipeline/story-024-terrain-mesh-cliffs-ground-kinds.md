# Story 024: The height field becomes triangles that follow it, cliffs become walls, each face gets its ground kind, and a cell over its triangle budget fails

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Meshing at `terrain_step` (2 m to start, finer along marked lines), cliffs and overhangs as wall geometry, the place's rim closed by a cliff so story 012's outer bound passes, and ground kinds per face (world-queries story 013's list) from slope and the shape's tag: grass on gentle ground, `rock` over 50 degrees, `earth` where tagged. Per-cell triangle budget is data (`assets/data/world/place_kit_budgets.json`, proposed 8,000 terrain triangles a 64 m cell; counts block, ADR-0013 Decision 3).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a field, **THEN** the mesh is within 0.25 m of it at 1,000 seeded sample points.
- [ ] **GIVEN** a cell over the budget, **THEN** the bake fails naming the cell and the count.
- [ ] **GIVEN** faces steeper than 50 degrees, **THEN** their kind is `rock`; gentle faces take the shape's tag.
- [ ] **GIVEN** a pass line, **THEN** a `small` path exists along it across the ridge; the rim passes the outer-bound check.

---

## Implementation Notes

- The ground the party stands on and the picture are the same triangles.

---

## Out of Scope

- Texture blends (029); water (027).

---

## Files

- `tools/place/terrain/terrain_mesh.gd`
- `assets/data/world/place_kit_budgets.json`
- `tests/integration/places/terrain_mesh_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/terrain_mesh_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-023-control-shapes-to-height-field.md`
- Unlocks: `story-025-roads-as-flattened-strips.md`, `story-026-zones-and-readable-boundaries.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-028-rock-masses-and-faceted-cliffs.md`, `story-029-ground-blends-and-photo-textures.md`, `story-031-vegetation-contract-and-budgets.md`, `story-035-fences-and-headstones.md`, `story-045-bridges-on-piers-and-rope-bridges.md`

## Lead ruling (2026-12-15, from story 023)

1. **A pass grades its approaches.** Story 023 ruling 3: along a pass's line, the ground is cut and filled to within `max_slope` on both approaches. A small path crosses the pass from foot to foot. Add this as a criterion when this story starts.
