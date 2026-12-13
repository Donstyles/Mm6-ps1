# Story 013: One navigation mesh per cell and size class reaches the cell's edge and joins its neighbour's, and the bake reports rule 25's faults

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 15: classes from `world_nav_classes.json` (world-queries story 029, owed; if it is not built the data file is made from its schema here), `cell_size` and `cell_height` exact binary fractions, the border rule (`filter_baking_aabb` and `border_size` of radius plus one `cell_size`), the floor-has-collision check, and the rule-25 mesh reported only.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a flat floor across two cells, **THEN** for every class each mesh reaches its square's edge within one `cell_size`, and a path is found across the border on one map.
- [ ] **GIVEN** a slope and a 0.375 m step across a border, **THEN** the path is found; a class figure that is not a whole number of 0.125 steps fails the bake.
- [ ] **GIVEN** a polygon with no collision within 0.5 m below, **THEN** the bake fails naming cell, class and map square.
- [ ] **GIVEN** a 0.9 m passage, a 0.5 m riser and a 45 degree slope, **THEN** the report lists each; an arrival point on a part, on a `cannot_stand` kind or without room for a 0.4 by 1.8 m cylinder fails the bake.

---

## Implementation Notes

- The border rule across a slope and a step is not measured yet (ADR-0001 Validation); this story measures it and records the figures.

---

## Out of Scope

- Deep water exclusion (027); links between layers (020).

---

## Files

- `tools/place/bake/nav_bake.gd, rule25_report.gd`
- `tests/integration/places/place_nav_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_nav_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Unlocks: `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-021-room-visibility-table.md`, `story-024-terrain-mesh-cliffs-ground-kinds.md`, `story-026-zones-and-readable-boundaries.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-043-stairs-switchbacks-terraces-retaining-walls.md`
