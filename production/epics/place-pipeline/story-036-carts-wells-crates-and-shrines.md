# Story 036: Carts, wells, crates and shrine niches are built at the kingdom's fixed scale-giver sizes, never scaled to suit a view

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

The art bible fixes the door, stair, fence, cart and well at one size kingdom-wide and says they are set in the first grey-box scene. `assets/data/world/scale_givers.json` holds proposed figures (door 1.2 by 2.3 m, stair riser 0.18 m and tread 0.32 m, fence 1.1 m, cart 3.0 m long, well ring 1.4 m wide) for the level-design lead to confirm with `gate_court`. A well has a shaft with water at the bottom; a shrine is a niche at a placement mark, its figure kept by Figures (ADR-0014).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** the scale-giver table, **THEN** every prop reads its dimensions from it and a script that passes a scale to a scale-giver is refused.
- [x] **GIVEN** a well, **THEN** it has a shaft 3 m deep cut into the ground with water at its foot (deep water kind) and a ring that collides.
- [x] **GIVEN** a stack of crates and a cart, **THEN** they collide on both faces, within budget; a shrine's niche is built at its mark with the id on the mark.

---

## Implementation Notes

- Lead ruling needed: the scale-giver figures above are proposals (level design confirms).

---

## Out of Scope

- The shrine's figure: Figures epic (blocked on ADR-0014).

---

## Files

- `assets/data/world/scale_givers.json`
- `tools/place/kit/cart.gd, well.gd, crate.gd, shrine.gd`
- `tests/unit/places/kit_props_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_props_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (4470 tests, 2026-12-18)

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Depends on: `production/epics/place-pipeline/story-035-fences-and-headstones.md`
- Unlocks: `story-041-kit-contract-and-ashlar-walls.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-064-look-vegetation-and-props.md`

## Lead rulings (2026-12-18, at start)

1. **The table is confirmed** and already exists at `tools/place/data/place_scale_givers.json` with its reader `PlaceScaleGivers` (story 035): door 1.2 by 2.3 m, stair riser 0.18 m and tread 0.32 m, fence 1.1 m, cart 3.0 m long, well ring 1.4 m wide. This replaces `assets/data/world/scale_givers.json` in the story's text and Files list. Add what the props need (crate edge 0.8 m, cart bed width 1.4 m and wheel 1.1 m across, well ring height 0.9 m, shrine niche 0.9 m wide by 1.4 m tall).
2. **Disagreements settled.** The table gains a `notes` object recording two deliberate differences, and nothing in the house, mechanism or stair kits changes in this story: a house door leaf is 1.0 by 2.1 m inside a 1.2 by 2.3 m frame opening (the table's figure is the opening), and the stair kit's 0.5 m going is the walked going of a broad outdoor stair where the table's 0.32 m tread is the indoor stair. A test holds that the house kit's frame opening equals the table's door, if the house kit has such a figure; if it does not, say so and leave it as a follow-up.
3. **No scaling.** A scale-giver piece takes no scale and no size parameter. The kit dispatch refuses a `scale`, `size`, `width`, `height` or `length` parameter on `cart`, `well`, `crate`, `shrine` and `fence` by name ("a scale-giver is built at the kingdom's size"). Crates vary only by count and stacking; carts only by seed (a missing wheel, a tipped shaft) and a `broken` flag.
4. **Well.** A ring of faceted stones 1.4 m across that collides, with a shaft 3 m deep. The shaft is cut into the terrain: the kit asks the builder for a hole in the terrain under the ring and lines it with a faceted wall; water of kind `deep_water` lies at its foot (through `builder.water()` or the same faces it lays, so it is lit and covered as the water fix made it). If the builder has no way to cut a hole in terrain, add the smallest one (drop the terrain triangles wholly inside the ring's inner circle and stitch the lining to the rim); if that proves larger than a day's work, hand back with what is in the way. A walker cannot fall in: the ring is over step height and the opening has a collision lid only if the ring could be climbed.
5. **Cart.** A two-wheeled cart, 3.0 m long with shafts, faceted, timber on the weathered tile, iron tyres on `iron.png`. Collides on both faces of its bed and sides as boxes. **Crates**: 0.8 m boxes in stacks of 1 to 4 by seed, slightly turned, colliding.
6. **Shrine.** A niche (arched recess in a small stone pier, 0.9 by 1.4 m opening) built at a placement mark. The mark carries an id; the niche records that id in the manifest the way other marked pieces record theirs (read how `ids.txt` and marks work in story 012 and the place data). No figure is built.
7. **Figures and budgets** in `place_kit_prop_knobs.json` and `place_kit_budgets.json`; chance through `seed_for`; same seed, same bytes.
8. **Proving ground.** A new small test-only place, `prop_proving` (32 by 32 m of gently uneven grass with a dirt yard, one cell), in the shape of `wood_proving`: a well, a whole cart and a broken one, three crate stacks, a shrine pier, and a short fence for scale. `wood_proving` is not touched. It bakes alone in under 20 s of steps.
9. **Tests:** `tests/unit/places/kit_props_test.gd` for the three criteria, and `tests/integration/places/prop_proving_bake_test.gd` for the baked place (one cell, the well's shaft depth and water kind, the shrine's id in the manifest, collision on the cart and crates). Each seen failing.
10. **Evidence:** three retained 960x540 frames you have read yourself: the well with the cart behind, looking down the well's shaft at the water, the shrine pier with crates beside it.

## Lead rulings (2026-12-18, after the first hand-back)

The first builder wrote the whole story but ran none of it (Godot was held by a verify). A fresh builder parses, tests, bakes and shoots it.

11. **The door note was wrong and is reworded.** The house kit's wall opening is 1.0 by 2.1 m and the mechanism door's is about 1.24 by 2.15 m outside; neither is the table's 1.2 by 2.3 m. The table's `notes.door` now says exactly that: the table's door is the kingdom's figure for new work, the house and mechanism kits predate it, and moving them is a follow-up that will change `gate_court`'s signed stills. No frame-opening test is written.
12. **The terrain hole by clipping is accepted** in principle (triangles are 2 m and the shaft 0.9 m). It must leave no open edge, sliver or T-junction the bake's checks object to; if the open-edge or light step objects, fix the hole, not the check.
13. **Ruling 9 means the baked place.** The integration test reads the baked output for the well's shaft depth and water kind and for the cart's and crates' collision (baked collision shapes or a ray against the baked collision), not the script's triangles alone.
14. **Engine calls** used by `terrain_hole` (`Geometry2D.clip_polygons`, `intersect_polygons`, `triangulate_polygon`, `convex_hull`, `Geometry3D.get_triangle_barycentric_coords`, `point_is_inside_triangle`) are checked by running them; a call that does not exist in 4.7.2 is replaced.

## Lead rulings (2026-12-18, at close)

15. **Accepted.** Rulings 1 to 14 are met. The draft's faults (hole rim not welding, marks with no role, a wrong wheel measure in the test, the test reading the script and not the bake) were fixed by the second builder. The lead read frames 01 and 03.
16. **The well's water is black at its foot and that is accepted.** Three metres down a 0.9 m shaft is dark; the water is there for collision and kind.
17. **Follow-ups:** the shrine placement's transform keeps the mark's height, not the ground's; the well's ring is one plain drum with no separate stones, and the crates are near-black in shade (look story 064); moving the house and mechanism doors to the table's door; the cart's shafts and tyres do not read at distance.
