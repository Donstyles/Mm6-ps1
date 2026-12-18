# Story 029: Ground kinds blend softly into each other on the blend shader with at most three tiles a triangle, from a kind-to-texture table

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

From the references: tiled photo-style grass, dirt road, flagstone path, fallen leaves and mud with soft blends. `assets/data/world/ground_look.json` maps each ground kind to a texture, tile size in metres and a tint; the bake writes per-vertex weights (`UV2`, as `spatial_env_blend` reads them) across `blend_width` (1.5 m to start) at every kind border. The collision kind of a face stays the dominant kind.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a road strip across grass, **THEN** weights sum to 1 at every vertex, no vertex has more than three kinds, and across the border the road's weight falls from 1 to 0 over `blend_width`.
- [x] **GIVEN** a kind with no texture in the table, or a texture file missing, **THEN** the bake fails naming the kind.
- [x] **GIVEN** the blended ground drawn on a fixture, **THEN** the picture test of period-rendering story 013 passes (the bake's light is carried through the blend).

---

## Implementation Notes

- Lead ruling needed: texture sources. The agents have no photograph library; the art bible wants small soft textures from photographs. Default: `technical-artist` makes them (`tools/art/` procedural or from licensed sources the owner approves) and this story consumes files named in the table; until then flat-colour stand-ins are refused for a real place by a bake warning.

---

## Out of Scope

- Making the textures.

---

## Files

- `tools/place/data/place_ground_look.json` (moved by ruling 10)
- `tools/place/terrain/ground_blend.gd`
- `tests/integration/places/terrain_blend_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/terrain_blend_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing (4429 tests, 2026-12-18)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Depends on: `production/epics/place-pipeline/story-025-roads-as-flattened-strips.md`
- Unlocks: `story-034-bushes-grass-reeds-flowers-lily-pads.md`, `story-063-look-terrain-rock-ground-water.md`

## Lead rulings (2026-12-17, at start)

1. **Texture sources.** The textures are original images drawn by a script, `tools/art/ground_tiles.py`, in the manner of `bark_tiles.py` and `wood_tiles.py`: small (64 px), soft, tiling, muted. One per ground kind in `assets/data/world/world_ground_kinds.json` that a place uses today: grass, dirt road, flagstone, fallen leaves, mud, rock, and whatever other kinds the table lists. Nothing is fetched and no photograph is used. `dirt_path.png` from story 033 is replaced by the road kind's tile. Making them is in scope after all.
2. **The table** is `assets/data/world/ground_look.json`: per kind a texture path, a tile size in metres and a tint. Read through a knobs class beside the other place data readers. A kind a place uses with no row, or a row whose file is missing, fails the bake naming the kind. No flat-colour stand-in.
3. **The builder's `terrain` takes its tile from the table by ground kind.** This closes story 033's follow-up; the retile lines in `wood_proving`'s place script are removed. A place script's explicit `tile()` still wins for non-terrain geometry.
4. **Weights.** A bake step after the terrain is built writes up to three kinds a vertex with weights summing to 1, across `blend_width` (1.5 m, a knob in `place_bake_knobs.json`) at every kind border. Where a vertex would have more than three, the three heaviest are kept and renormalised. Read `src/render/shaders/spatial_env_blend.gdshader` and period-rendering story 020 for exactly how the shader reads weights and tiles, and write what it reads; do not change the shader unless it cannot carry three tiles a triangle, and if so hand back first.
5. **Collision kind** of a face stays its dominant kind; nothing in collision, navigation or the route steps changes.
6. **Blend only where the mesh has vertices to carry it.** If the terrain mesh is too coarse at a border for the fall from 1 to 0 over `blend_width` to show, the terrain step may add vertices along kind borders, counted against the existing triangle budgets. Report the triangle cost per place.
7. **Signed stills will change** on every place with terrain. That is expected. List each changed still with the count of changed pixels; the lead re-signs.
8. **Evidence:** three retained 960x540 frames you have read yourself: a road across grass in `wood_proving` or `terrain_proving` showing the soft edge, a close view of one border, and one wider view with at least three kinds.
9. **Bake time** of each place is reported before and after from the same `bake_all` run pair.

## Lead rulings (2026-12-17, after the first hand-back)

10. **The table moves** to `tools/place/data/place_ground_look.json`. Only the bake reads it, so it does not belong in the folder the Boot data catalog scans. This replaces the path in ruling 2 and in the Files list. The two failing catalog tests must pass again untouched.
11. **Tint is dropped** from the table and its reader; the tiles carry their own colour.
12. **Rows match kinds.** A row whose kind is not in `world_ground_kinds.json` is removed (`mud`, `fallen_leaves`); a test holds the two lists equal. Tiles no row uses are deleted with their drawing code, `dirt_path.png` included.
13. **Ruling 6 is settled without extra vertices.** The fall is exact at corners and the drawn edge is soft; that is enough here. The narrow visible fade and the overlay-slot step are follow-ups for look story 063 or 064.
14. **Tests still owed:** one that reads a baked cell of `wood_proving` and holds its `UV2` shares and the blend material's three textures and tile sizes; a clean mutation for the four-kinds test (it must fail on its assertion); and criterion 3 as a picture test of baked blended ground under the bake's light, whose new still the lead will read and sign. Each seen failing.
15. **Say why no signed still changed**: name which places the signed stills show and whether any of them draws terrain.
16. **Frame 03 is re-shot** in open light where three kinds meet (`terrain_proving` if `wood_proving` has no such place), and one frame of `terrain_proving` is added.
17. **Bake seconds:** run `bake_all` twice after the last change and report both runs per place.

## Lead rulings (2026-12-18, at close)

18. **Accepted.** Rulings 1 to 17 are met as amended. The picture test sits in `tests/picture/place_ground_blend_picture.gd` with measured checks (12 rows of fall, worst step 1.10 in 255, shade at 0.47 of the open). The lead read the border still and frames 03 and 04 and signs them.
19. **The rock tile was redrawn by the lead.** Its first form had cell joints and read as paving on the cliffs. It now has soft seams and a little lichen, no regular joint. Frames 03 and 04 were re-shot from a fresh bake of `terrain_proving`.
20. **Criterion 3's wording** names period-rendering story 013's picture test; the new measured suite and the unchanged `render_grounded_variants` suite stand for it.
21. **Follow-ups:** the visible fade is narrower than `blend_width`; the road spills in ragged blotches where it meets steep rock at the pass, and both tiles show at once in the blend zone; a kind can change overlay slot across an edge; the road shows a paler centre strip in `terrain_proving`; the tight-threshold form of the rounding mutation was not re-run; the shade check does not separate baked light from the rig's sun; the bake does not prune stale materials; two suites (`app_builds_heroes_test`, `render_bridge_shader_hold_test`) failed once under load after a container restart.
