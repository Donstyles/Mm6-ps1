# Story 032: Broadleaf trees and birches are tapered trunk meshes with root ridges and leaf-cluster cards on their branches, at three sizes

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-17

## Context

`tree_broadleaf(height, spread, density)` and `tree_birch(...)`: a tapered `tube_path` trunk and branches, roots that start inside the trunk about a metre up and lie half in the earth (art bible, look-test finding 16), leaf-cluster cards on branch tips, and for the birch a pale trunk with seeded dark marks. Small 4 to 7 m, medium 8 to 13 m, large 14 to 20 m.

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

- [x] **GIVEN** the three sizes, **THEN** each is within its card and triangle budget and the trunk collides (both faces) while cards do not.
- [x] **GIVEN** a root, **THEN** it starts inside the trunk 0.8 to 1.2 m up and ends at least half buried.
- [x] **GIVEN** every card, **THEN** it is within 1 m of a branch (nothing floats); a birch's trunk colour is paler than a broadleaf's by the table.
- [x] **GIVEN** a tree on a slope, **THEN** its base sits on the ground within 0.05 m (snapped by the same rule as marks).

---

## Implementation Notes

- Trees cast no shadow (cells never do); the bake's sun share darkens ground under a canopy.

---

## Out of Scope

- Look (064).

---

## Files

- `tools/place/kit/tree_broadleaf.gd, tree_birch.gd`
- `tests/unit/places/kit_trees_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_trees_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/places/kit_trees_test.gd`, `place_light_cards_test.gd`, `tests/integration/places/terrain_trees_bake_test.gd`; full suite 4407 passed. Frames 01 to 03 in `production/qa/evidence/place-pipeline-story-032-trees/`.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-048-ruin-and-weathering-variants.md`, `story-064-look-vegetation-and-props.md`

## Lead rulings (2026-12-17, at start)

1. **Two kinds on story 031's contract:** `broadleaf` and `birch` in `PlacePlantSpec.plant`'s dispatch, each its own file (`tools/place/kit/tree_broadleaf.gd`, `tree_birch.gd`) with shared trunk, branch and root code in one helper (`tree_parts.gd`) so story 033's trees reuse it. Params: `height`, `spread`, `density`; the size (small 4 to 7 m, medium 8 to 13, large 14 to 20) follows from the height.
2. **Every figure is a knob** in a new `tools/place/data/place_kit_tree_knobs.json` with a validating loader: taper, branch counts and angles by size, root count, root start height (0.8 to 1.2 m) and buried share, leaf card sizes, the 1 m card-to-branch reach, trunk tiles and colours (birch paler than broadleaf: the table is here), birch mark count. Budgets go in `place_kit_budgets.json`: cards per plant by kind and size, triangles per tree by size (proposed: small 250, medium 450, large 700 triangles; cards 12, 24, 40).
3. **Collision:** the trunk and any branch of radius 0.1 m or more collide, both faces; thinner branches, roots' buried halves and all cards do not (story 033's `solid` flag per tube lands here, in the helper).
4. **On the ground:** a tree's base is snapped by the marks' rule (story 015) through a height callable the place script hands in; the trunk starts `sink` below it so no gap shows on a slope. Tests use a sloped stub.
5. **Leaves are cutout cards** on branch tips, two crossed cards a cluster at most, facing varied by seed, never camera-facing sprites (a first-person eye sees them turn). Shader `spatial_env_cutout`; the leaf tile name is a knob and may be a stand-in until the art pass.
6. **Story 031's follow-up lands here:** the test-only place `terrain_proving` gains a small stand of these trees (a few of each size) so the `plants` and `overdraw` steps run for real in a bake; its bake must stay under the cold-bake cap, so keep the stand small and report the new time.
7. **Originality and look:** shapes follow the owner's references for mood only (`design/art/reference/owner-2026-12-14/` and `owner-2026-12-16/` READMEs): broad dark crowns, pale birches in a green wood. Retain one frame of the stand in `production/qa/evidence/place-pipeline-story-032-trees/` and look at it before handing back.

## Lead rulings (2026-12-17, mid-story, after the first builder's hand-back)

8. **A card is not masonry to the light bake's bury test.** `PlaceLightBake.is_buried` / `_crossings` count only solid (non-card, non-sprite) triangles, so a sample inside a leaf cluster is not "buried". Cards still shade (`shades` keeps them): a canopy darkens the ground under it. A unit test builds a branch inside a crossed card cluster and shows it filled; the existing light tests stay unchanged.
9. **Cards and sprites are left out of `PlaceOpenEdges`.** A card is open by nature, and two leaf cards that happen to pass within `CRACK_REACH` are not a crack. Everything else is checked as before; a test shows a card pair that was reported is no longer, and a real crack beside it still is.
10. **Roots never collide**, their exposed halves included (confirmed): they are low, thin and would catch the walker's cylinder.
11. **The sized budget key** (`broadleaf.small`) stands. So do 3-sided branches on large trees, capped tube starts, the birch's 0.55 card scale and the stand of nine spaced by bearing from the arrival.
12. **Check `tri #566`** (the cliff triangle at (29, 0.17, 42.6)) after ruling 8: if the light step still lists it, find what of this story's reaches it (a tree's card or tube near the cliff) and move that tree's mark; it must not be excused.

## Lead rulings (2026-12-17, after the second builder's hand-back)

13. **Leaf cards never drive the sun split.** With the stand in, `terrain_proving` went from about 111.8k to 192.7k output triangles and its cold bake from 49 s to 79 to 89 s (131 percent of the cap) because every card's shadow edge cut the ground. The sun split's edge search uses the solid scene only (ruling 8's); card shade is sampled at the vertices the ground already has, a soft dapple, which is also the look wanted. The bake must come back near the same-day baseline (within 15 percent) and under the cap on a normal day; report triangles and seconds.
14. **The frames must show leaves, not grey squares.** The first frames draw every card as an opaque untextured rectangle. `assets/art/world/foliage/leafcard.png` exists with alpha: find why the baked cutout material draws without it (the material store's tile for the leaf, the cutout shader's texture and threshold, or the shot rig) and fix the cause, so a baked card draws the leaf cluster cut out. Bark: broadleaf dark, birch pale (a pale stand-in tile; if none exists, generate a small original procedural one by script, no outside service). Retake the three frames; this story does not close on grey squares.
15. **A tree on a bank steeper than its roots can follow is refused by name** (the `slope_birch` case): the kit checks the ground at each root's end against the trunk base and refuses over a knob `root_slope_max`, instead of failing later in the light step. `slope_birch`'s new mark at (54, 0, 28.95) stands.
16. **The new "floor under cover" warning under the great oak:** say whether it is there at HEAD; if the trees cause it, it is a level-design warning like gate court's and is listed in the test that reads warnings, with the reason.
17. **Guard `kit_trees_test.gd` near line 109** so a wrong budget line fails an assertion and never indexes an empty array.

## Lead rulings (2026-12-17, at close)

18. **The grey cards were a material fault, now fixed for every card:** `PlaceMaterialsStore` bound every texture to `albedo_tex`, but the cutout and sprite shaders read `card_tex`. `texture_parameter(shader)` now picks the right one. Bark is two original procedural tiles from `tools/art/bark_tiles.py` (`oak_bark.png`, `birch_bark.png`).
19. **Sun split:** edges are searched on `solid_share` (the share solid faces alone give), the baked `s` still reads cards, and a plant's own triangles are never split targets (confirmed). Trunk and branch shadows still cut the ground: that is wanted. `PlaceLightCache.FORMAT` is 5.
20. **Bake time, accepted with a follow-up.** `terrain_proving` is at 136,425 triangles and about 62 s on a day when the same commit's baseline is 47 s (34 s two days earlier), so about 44 s on a normal day: under the cap, but 30 percent over baseline, not the 15 asked. Story 033 moves the stand out to its own small test-only place (`wood_proving`) and adds its trees there, so `terrain_proving` goes back to its baseline.
21. **`root_slope_max` is 1.0** (rise over run), set from the stand's worst root (0.83); a tree on a steeper bank is refused by name.
22. **For the look story (064), from the frames:** leaves read very dark; crowns are sparse (one cluster a branch tip), so an oak reads thin where the references want broad dark crowns; birch crowns are thin tufts; the dapple under a canopy is not readable. More clusters along the branches within the card budget, and a lighter leaf tile, are the first things to try.
