# Story 024: The height field becomes triangles that follow it, cliffs become walls, each face gets its ground kind, and a cell over its triangle budget fails

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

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

- [x] **GIVEN** a field, **THEN** the mesh is within 0.25 m of it at 1,000 seeded sample points.
- [x] **GIVEN** a cell over the budget, **THEN** the bake fails naming the cell and the count.
- [x] **GIVEN** faces steeper than 50 degrees (40 since ruling 9), **THEN** their kind is `rock`; gentle faces take the shape's tag.
- [x] **GIVEN** a pass line, **THEN** a `small` path exists along it across the ridge; the rim passes the outer-bound check.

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

**Status**: [x] Created: terrain_mesh_test.gd, place_world_measure_test.gd (rock exemptions, rising gap, terrain_proving baked with 0 breaks of rule 25), place_terrain_rock_deg_shipped_test.gd; full run 4,226 passed, 0 failed; bake_all 3 of 3; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-023-control-shapes-to-height-field.md`
- Unlocks: `story-025-roads-as-flattened-strips.md`, `story-026-zones-and-readable-boundaries.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-028-rock-masses-and-faceted-cliffs.md`, `story-029-ground-blends-and-photo-textures.md`, `story-031-vegetation-contract-and-budgets.md`, `story-035-fences-and-headstones.md`, `story-045-bridges-on-piers-and-rope-bridges.md`

## Lead ruling (2026-12-15, from story 023)

1. **A pass grades its approaches.** Story 023 ruling 3: along a pass's line, the ground is cut and filled to within `max_slope` on both approaches. A small path crosses the pass from foot to foot. Add this as a criterion when this story starts.

## Lead rulings (2026-12-15, at start)

2. **The budget lives in `tools/place/data/place_kit_budgets.json`**, where every kit budget lives (stories 041 to 047), not `assets/data/world/`. Its row is `terrain_cell`, 8,000 triangles per 64 m cell.
3. **Terrain goes through the builder.** A place script lays ground with a builder call (for example `builder.terrain(field, ...)`) that takes a `PlaceHeightField` (story 023). It is never a mesh written around the builder, so light, collision, navigation and cells treat it like any other walked surface. The ground the party stands on and the picture are the same triangles.
4. **Criterion 5 is the pass's approach grade** (ruling 1): along a pass's line, the ground is cut and filled to within `max_slope`, and a small path crosses from foot to foot. Criterion 4's small path is the same test.
5. **Prove it on a test-only fixture place.** A place marked `builder.test_only()` (story 090), or a test factory, with a ridge, a pass, a cliff rim and a crag, is baked through the real steps so the outer-bound and navigation criteria are measured on real output. It is not offered to players.
6. **`rock` joins the ground kinds** in `assets/data/world/world_ground_kinds.json`. The story names it, and story 013's list lacked it. Anything that reads ground kinds must gain a `rock` row where it needs one: footsteps, sound, hits. A missing row is a fault, not a fallback.
7. **`terrain_tolerance` is 0.2 m.** At 0.1 m the fixture's crag and scarp put cell 1_0 at 10,570 triangles against 8,000. At 0.2 m the cells hold 6,348 and 6,570 (figures as of ruling 8), and the 0.25 m mesh criterion still holds. Coarser crag ledges are not asked for.
8. **The rim stands `RIM_GAP` (0.05 m) outside the terrain area,** joined to the ground's edge by an apron too steep to walk. A rim face on a cell border put its triangles in the wrong cells, and an edge-sample ray grazed it. The convention becomes a builder rule: `builder.terrain` refuses an area whose edge lies within 0.5 m of a cell border, naming the edge and the border. Authors therefore set terrain inside its cells, as the fixture does (`Rect2(1, 1, 126, 62)`).

## Lead ruling (2026-12-15, after the first bake)

9. **Steep terrain rock is a wall on purpose.** The first bake of the fixture failed `world_measure`: one 59.8° slope at the scarp's end and nine narrow "nothing below" gaps on the crag, all faces between `max_slope` (40°) and Decision 6's 60° that touch reached ground. A height field cannot pass from a cliff to open ground without crossing those angles, and Movement already treats such ground as steep (rule 10: the party slides off it). So:
   - `rock_deg` becomes 40 in `place_terrain_knobs.json`, equal to Movement's `max_slope`. Every terrain face the party cannot climb is `rock`. A shipped-data test checks `rock_deg` is at most `max_slope` in `movement_tuning.json`, so the two cannot drift apart.
   - `world_measure` leaves out of its **slope** lines any sample whose face's ground kind is `rock`, and out of its **gap** lines any gap whose two edges are both `rock`-kind faces or whose ground below is `rock` within the fall the check allows. Kit geometry keeps every check: no other kind is excused, and a test proves a 45° kit ramp and a kit gap are still listed.
   - `rock` stays standable (`cannot_stand` false): `cannot_stand` sends the party back to safe ground, which is wrong for a rock face.
   - Movement's GDD rule 25 and AC-27 gain a note naming this exemption (follow-up for the lead, not the builder).
   - As built, a gap is excused when both its edges are `rock`, or when the first face below its middle is `rock` too steep to walk. Each test alone leaves lines on the fixture; together they clear all but one.

10. **The gap's "under" ray starts above the higher side.** The last line on the fixture (cell 1_0, (101.25, 1.91, 52.00), 1.30 m, rock edge to grass edge) was a false candidate. Its far side stands about 0.4 m above the near edge, and `PlaceRule25Report.gaps` began its downward ray 0.25 m above the near edge's height, so on rising ground the ray started under the surface and found nothing. The ray now starts 0.25 m above the higher of the two sides. This holds for kit geometry too; no third exemption is made.

## Lead rulings (2026-12-15, at close)

11. **Done.** The fixture bakes in 19.98 s against 60 s (cells 0_0 43,259 and 1_0 37,149 triangles in the output), with 0 breaks of rule 25 over 88,516 reached samples. Worst mesh error 0.186 m; the pass line peaks at 31 degrees with 1.64 m of fill, under `max_slope`.
12. **Follow-ups.** Movement's GDD rule 25 and AC-27 gain a note on the rock exemption (lead). The pass grade can exceed `pass_grade_deg` by about a degree between grade samples; tighten in story 025 if roads need it. The two extra bake processes in place_world_measure_test add about 20 s to the full run.
