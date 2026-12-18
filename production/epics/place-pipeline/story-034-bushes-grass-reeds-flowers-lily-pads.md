# Story 034: Bushes, grass, reed and flower cards and lily pads are placed by the ground and water under them, within the card and overdraw budgets

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

`bush`, `grass_clump`, `reed_bed`, `flowers` and `lily_pads` take a region and a density. Grass stands only on grass-kind faces under 35 degrees; reeds along a shore where the water is shallower than 0.4 m; lily pads lie on a pond's surface at its height, apart from each other. All are cutout cards or plain discs.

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

- [x] **GIVEN** a road strip through grass, **THEN** no grass card stands on a road or flagstone face or on ground over 35 degrees.
- [x] **GIVEN** a pond, **THEN** reeds stand only where depth is between 0 and 0.4 m, and every lily pad is at the surface height within 0.01 m with no two closer than their radii.
- [x] **GIVEN** a region at the density's maximum, **THEN** the cell's card count and the overdraw estimate pass the budgets, and a denser one fails the bake naming the region.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/ground_cover.gd, lily_pads.gd`
- `tests/unit/places/kit_ground_cover_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_ground_cover_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4443 tests, 2026-12-18)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Depends on: `production/epics/place-pipeline/story-029-ground-blends-and-photo-textures.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-040-composition-rules-for-place-scripts.md`, `story-060-high-burg-baked-and-walked.md`, `story-064-look-vegetation-and-props.md`

## Lead rulings (2026-12-18, at start)

1. **Shape.** `tools/place/kit/ground_cover.gd` builds `bush`, `grass_clump`, `reed_bed` and `flowers`; `lily_pads.gd` builds pads. Each takes a region (a rectangle or polygon mark in the layout), a density (per square metre) and the place seed through `seed_for`. They go through the plant contract of story 031 (`PlacePlantSpec`, `builder.plant`), so the card and overdraw budgets apply as they do to trees. A region counts as one plant by name for the budget's failure message.
2. **Placement reads the ground under each candidate point:** the terrain face's ground kind and slope from the builder's terrain, and water depth from the water of story 027. Grass and flowers stand only on faces of kind `grass` under `grass_slope_max` (35 degrees). Reeds stand only where water depth is over 0 and under `reed_depth_max` (0.4 m). A pad lies on the water surface at its height within 0.01 m, where depth is over `pad_depth_min`, and no two pads are closer than the sum of their radii. A bush stands on `grass` or `earth` under the same slope line. A point that fails is dropped, never moved.
3. **Forms.** Grass clump: two or three crossed cutout cards, 0.3 to 0.6 m tall. Flowers: one or two low cards. Reeds: tall thin crossed cards, 1 to 1.8 m. Bush: a low faceted solid mound with cards on it, like a small crown; it does not collide. Pad: a flat disc of 6 to 8 sides, no card. Nothing here collides or enters navigation.
4. **Textures** are drawn by `tools/art/cover_tiles.py` in the manner of `wood_tiles.py`: grass blades, flower heads (muted: pale yellow, dull violet), reeds, bush leaves, a pad top. A test holds each cover knob to its image's alpha, as story 033 does.
5. **Figures live in data:** a new `tools/place/data/place_kit_cover_knobs.json` (sizes, slope and depth lines, `density_max` per kind) and budget rows in `place_kit_budgets.json` (triangles and cards per item by kind). A region whose density is over `density_max`, or whose cards push the cell over `cards_per_cell_max` or the overdraw over `overdraw_depth_max`, fails the bake naming the region.
6. **Light.** Cards are not masonry to the bury test and never split targets, as story 032 ruled. Bush mounds follow the trunk's `solid_share` path.
7. **Proving ground.** `wood_proving` gains a small pond beside the path (water of story 027) with a reed bed on its shallow rim and pads on it, a grass region either side of the path, one flower patch and three bushes. It must stay one cell and bake alone in under 30 s of steps; report the seconds before and after. If the pond cannot fit, say so and hand back before building a new place.
8. **Tests:** `tests/unit/places/kit_ground_cover_test.gd` for the three criteria on small fixtures, and an addition to `wood_proving_bake_test.gd` for the baked place. Each seen failing.
9. **Evidence:** three retained 960x540 frames you have read yourself: the path with grass and flowers either side, the pond with reeds and pads, and a bush with trees behind.

## Lead rulings (2026-12-18, after the first hand-back)

The kit, the tests and the checks are accepted as built (the extra files `cover_ground.gd` and `kit_cover_knobs.gd` included). The lead read frames 01 and 02: the pond shows no water, and the cover is too sparse and nearly black. Four things before this closes.

10. **The pond must show water.** Find why the water surface does not draw in the shot rig (the bake carries the water material and the edge walls). If the cause is the rig (it does not load or draw the water mesh, or a global the water shader needs is unset), fix the rig, and check whether the game's own place loader has the same gap and say so. If the cause is in the bake or the shader, hand back with the finding before changing either.
11. **A pond's bed takes its own kind's tile.** A bed face of kind `wade` or `deep_water` is drawn with that kind's row in `place_ground_look.json` (the mud tile), blending to the bank's kind as any border does. The pin added to `wood_proving_bake_test.gd` moves to the mud tile.
12. **Cover is lit like the ground it stands on, not darker.** A cover card takes the baked light of the ground at its foot for all its corners (no self-shade, no bury), and the drawn tiles in `cover_tiles.py` are brightened so a clump in open light reads a little lighter than the grass tile, flowers show their colour, and a bush's mound is the leaf colour, not black. Measure it: a test or the shot holds a grass card's mean colour in open light at no less than the ground's beside it.
13. **Low cover counts as one layer a clump for overdraw.** A grass clump or flower item under 0.6 m is one layer to the overdraw estimate, not one per card; reeds and bushes count per card as now. This is written in the knobs (`overdraw_layers` per kind), not in code. Then raise `density_max` for grass and flowers to what the estimate and the card budget allow, aiming for at least 1.5 clumps a square metre, and raise the wood's grass regions to at least 1.0. Report cards in the cell, the deepest ray and the bake seconds; the bake alone stays under 30 s.
14. **Frames 01 to 03 are re-shot** after 10 to 13 and read. `b033_layout.py` is dead; the layout is edited by hand from now on.

## Lead rulings (2026-12-18, at close)

15. **Accepted.** Rulings 11 to 14 are met. Grass `density_max` stands at 1.2 (the overdraw depth of 6 binds); flowers at 1.5.
16. **Water (ruling 10) is a defect of story 027, not of this story.** Baked water has had black, fully clear corners, no tile and no draw priority since story 027, so no pond or river has ever shown. It is fixed next as a bug fix under story 027 with a regression test, and frame 02 of this story is re-shot then.
17. **Cover casts no baked shade.** Accepted as built for cards. A bush's mound is small enough that this is not missed.
18. **Follow-ups:** the hard mud-to-grass edge at a pond's rim; bushes read a little darker than their ground and their mound facets show; an item is known to the overdraw estimate by region and shared foot, not by an id; polygon regions from the layout (rectangles only today); the overdraw step's region line has not been tripped by a real bake.
