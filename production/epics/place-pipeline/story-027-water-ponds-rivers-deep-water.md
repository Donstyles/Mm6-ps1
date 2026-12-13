# Story 027: Ponds and rivers are water planes on shelving banks, deep water is a collision top with edge walls, and a river only runs downhill

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Decision 14's deep water and ADR-0010 Decision 7: the script builds water under `ground(&"deep_water")` with its surface on `spatial_env_water`; the bake measures depth to the bed, cuts surface and bed at `wade_depth`, adds `body_only` edge walls from the bed to 2 m above the surface on layer 3, lowers the wall under a walkable span to 0.01 m below its lowest face, and leaves deep water out of navigation. Shallow water is `wade` ground with no collision top. Rivers follow a line and never rise downstream.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a shelving pool, **THEN** deep faces have kind `deep_water`, the edge walls stand on the `wade_depth` line, and navigation has no polygon over the deep part.
- [ ] **GIVEN** a deck 0.5 m above the water crossing the edge line, **THEN** the wall ends 0.01 m below the deck's lowest face there and 2 m above the surface beside it.
- [ ] **GIVEN** a river line, **THEN** its surface height never rises along the flow and the bank meets it within 0.1 m; a pond's surface is flat.
- [ ] **GIVEN** a body wading under a bridge, **THEN** it is stopped at the edge; one on the deck meets nothing.

---

## Implementation Notes

- The water shader and its look are period-rendering's; this story builds the geometry and the collision.

---

## Out of Scope

- Waterfall (030).

---

## Files

- `tools/place/terrain/water.gd`
- `tests/integration/places/terrain_water_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/terrain_water_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-030-waterfall-sheet-and-mist-card.md`, `story-034-bushes-grass-reeds-flowers-lily-pads.md`, `story-036-carts-wells-crates-and-shrines.md`, `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`
