# Story 027: Ponds and rivers are water planes on shelving banks, deep water is a collision top with edge walls, and a river only runs downhill

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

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

- [x] **GIVEN** a shelving pool, **THEN** deep faces have kind `deep_water`, the edge walls stand on the `wade_depth` line, and navigation has no polygon over the deep part.
- [x] **GIVEN** a deck 0.5 m above the water crossing the edge line, **THEN** the wall ends 0.01 m below the deck's lowest face there and 2 m above the surface beside it.
- [x] **GIVEN** a river line, **THEN** its surface height never rises along the flow and the bank meets it within 0.1 m; a pond's surface is flat.
- [x] **GIVEN** a body wading under a bridge, **THEN** it is stopped at the edge; one on the deck meets nothing.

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

**Status**: [x] Created: terrain_water_test.gd (10 tests: the cut, the running minimum, criteria 1 to 4 on the baked terrain_proving, criterion 4 by the real walker); full run 4,277 passed, 0 failed; bake_all 4 of 4; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-030-waterfall-sheet-and-mist-card.md`, `story-034-bushes-grass-reeds-flowers-lily-pads.md`, `story-036-carts-wells-crates-and-shrines.md`, `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`

## Lead rulings (2026-12-15, at start)

1. **Water is a terrain shape and a builder call.** A pond is a layout polygon with a flat surface height; a river is a layout line with a width and its surface falling along the flow (the line's direction). Both cut their bed into the height field (as a road does, story 025), and `builder.water(...)` (or one call per kind) lays the surface. The surface is drawn on `spatial_env_water` and its look is period-rendering's.
2. **The bake splits by depth, with Movement's own figure.** `wade_depth` is read from `assets/data/movement/movement_tuning.json` (as world_measure reads the body's figures), never copied. Where the bed lies less than `wade_depth` under the surface, the bed's faces are `wade` and the surface has no collision. Where it lies deeper, surface and bed are cut on the `wade_depth` line, the surface there collides as `deep_water`, and navigation has no polygon over it.
3. **Edge walls are ADR-0010 Decision 7's**, as its P9 spike proved: `body_only` (collision layer 3) from the bed to 2 m above the surface along the `wade_depth` line, lowered to 0.01 m under the lowest face of any walkable span crossing it. Use the collision bake's existing `body_only` chunks.
4. **A river never rises downstream.** Its surface height along the line is the running minimum of the bank heights, less a freeboard knob; the bank meets it within 0.1 m. A pond's surface is flat.
5. **Prove it baked.** A test-only fixture with a shelving pool, a river, and a deck 0.5 m over the water crossing the edge line bakes through every step. Prefer adding to `terrain_proving` if its bake time and cell budgets allow; otherwise a new `water_proving`. Criterion 4 drives the real walker (`CylinderWalker`) on the baked collision, as ADR-0010's P9 spike did: wading under the deck is stopped at the edge; walking the deck meets nothing.
6. Knobs (freeboard, river grade, anything new) live in `place_terrain_knobs.json`.

## Lead rulings (2026-12-15, at close)

7. **Edge walls are built at the collision step, not as builder triangles.** The builder records the `wade_depth` line in `water()`; the collision step builds the walls from it once the script is done, so a deck laid later is seen, and adds them as `body_only` chunks of kind `deep_water`. Nothing drawn, lit or navigated sees them.
8. **`left_out` means never walkable, not absent.** Navigation keeps `cannot_stand` faces as solid but wound downward, so they are never walkable and nothing under them with less room than the agent's height is either. Dropping them left a wade-bed polygon under a deep surface where the bed's coarser mesh and the surface's 1 m grid cut the `wade_depth` line apart. Accepted: deep water is out of navigation from above and below.
9. **Measured:** pond deep surface 238.4 m2 and wade 291.6 m2; wall tops 2 m over the surface, 0.01 m under each deck; the river falls 0.030 m over 38.5 m, banks within 0.0097 m; terrain_proving bakes in 19.9 s with 0 breaks of rule 25 and its largest collision chunk 2,270 of 2,500.
10. **Follow-ups.** The decks are 0.1 m thick so the low deck's end is no riser; a real bridge comes from story 045. The bed's line and the walls can be a few centimetres apart (bed on the terrain mesh, walls on the surface grid); harmless today, watch it when water meets kit walls.
