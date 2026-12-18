# Story 030: A waterfall is a scrolling sheet from lip to foot with a mist card at its foot, scrolled by `world_time` and never by `TIME`

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-18

## Context

From the gorge reference. `waterfall(line_top, drop, width)` builds a sheet on `spatial_env_fall` following the cliff face and a plain mist card at the foot on the pool. Scroll: the fall shader has no motion yet (its header says any animation comes from `world_time`); this story adds one scroll speed uniform read from the global `world_time` that the render bridge writes. `tools/ci/render_check.sh` bans `TIME`.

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

- [x] **GIVEN** the changed `spatial_env_fall.gdshader`, **THEN** `bash tools/ci/render_check.sh` passes and the shader names `world_time`, not `TIME`.
- [x] **GIVEN** a sheet, **THEN** its top is at the lip and its foot at the pool's surface within 0.1 m, it has no collision, and the pool under it is deep water (story 027).
- [x] **GIVEN** the world clock running, **THEN** frames at `world_time` t and t + 0.5 differ over the sheet; with the world stopped they are identical.
- [x] **GIVEN** the mist card, **THEN** it is wound to face the eye, `solid` false, and drawn with the plain blend shader.

---

## Implementation Notes

- Lead ruling needed: sky, haze and water shaders are period-rendering's. Default: that epic owns the shaders; this story's one-line scroll edit to `spatial_env_fall.gdshader` is made with its owner's sign-off and recorded in both epics.

---

## Out of Scope

- Splash particles, sound.

---

## Files

- `src/render/shaders/spatial_env_fall.gdshader`
- `tools/place/terrain/waterfall.gd`
- `tests/integration/places/terrain_waterfall_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/terrain_waterfall_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Done 2026-12-18. `kit_waterfall_test.gd` (8), `fall_proving_bake_test.gd` (3), `place_waterfall_moves_picture.gd` (5 checks); six frames in `production/qa/evidence/place-pipeline-story-030-waterfall/`.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`

## Lead rulings (2026-12-18, at start)

1. **Shader sign-off given.** The lead signs for period-rendering: `spatial_env_fall.gdshader` gains scroll uniforms (`scroll_speed`, metres a second down the sheet) read against the global `world_time` the render bridge already writes. No `TIME`. The edit is noted in the period-rendering epic's EPIC.md by the lead at closing.
2. **`waterfall(name, line_top, drop, width, params)`** on the builder, built by `tools/place/kit/waterfall.gd` (`PlaceKitWaterfall`). The sheet follows the cliff: it leaves the lip, bows out by `fall_bow` (0.6 m) and drops to the pool's surface, in `fall_rows` (8) rows so it curves, UVs in metres so the tile does not stretch. Two thin side strands and a short lip run-in over the edge so it does not read as a flat card. No collision, never walked, `solid` false.
3. **The pool is checked.** The bake fails naming the fall when the sheet's foot is more than 0.1 m off a water surface, or when the water under the foot is not deep water by story 027's rule.
4. **Mist.** One or two cards at the foot on the plain blend shader, facing the eye by the kit's existing card facing, soft-edged, lit by the bake at the foot (story 034's `foot_lit`), no taller than `mist_height` (a third of the drop, at most 4 m).
5. **Tile.** `tools/art/water_tiles.py` (or the existing water tile script, if one drew `water.png`) draws `assets/art/world/tiles/fall.png`: vertical white streaks on blue-grey, tiling in both axes, alpha stronger in the streaks. Drawn by script, never fetched.
6. **Water must show** (the lesson of story 027's fix): the fall material has its texture, its `tile_metres`, the water render priority, and its corners are lit by the bake. A baked-place test reads the sheet's vertex colour and material and fails on black or untextured.
7. **Knobs** in `tools/place/data/place_kit_fall_knobs.json`: `fall_bow`, `fall_rows`, `fall_scroll_speed` (3.0), `fall_tile_metres`, `fall_alpha`, `mist_height_share`, `mist_height_max`, `fall_triangles_max` (400).
8. **New test-only place `fall_proving`**, one cell, lean (bake under 15 s): a rock cliff about 14 m high with a notch at its lip, a stream above feeding it, a fall about 4 m wide dropping into a deep pool about 10 m across, rocks and a few reeds at the pool. `bake_all` lists seven places. `terrain_proving` and `wood_proving` get nothing.
9. **Motion test.** A picture suite `tests/picture/place_waterfall_moves_picture.gd`: the baked `fall_proving` drawn at `world_time` t and t + 0.5 differs over the sheet's pixels and is identical elsewhere within the suite's usual tolerance; drawn twice at the same t it is identical.
10. **Tests:** `tests/unit/places/kit_waterfall_test.gd` (criteria 2 and 4, budget, refusals), `tests/integration/places/fall_proving_bake_test.gd` (ruling 6, pool check), the picture suite. `render_check.sh` passes.
11. **Evidence:** three retained 960x540 frames read by the builder in `production/qa/evidence/place-pipeline-story-030-waterfall/`: the fall from the pool's far bank, from the side showing the bow off the cliff, and close at the foot with the mist. Under the default haze and under `lilac_valley`. Say plainly what looks wrong.

## Lead rulings (2026-12-18, at closing)

12. **Accepted.** The frames read as a waterfall from the far bank, the side and the foot under both hazes. 4554 tests pass; the fall is 90 triangles of 400; `fall_proving` bakes in about 10 s.
13. **Paths.** The kit paths of rulings 2 and 10 stand over the Files section's `tools/place/terrain/` names. The mist cards are fixed, wound to face down the flow (ruling 4); criterion 4 is met that way.
14. **The moved clock check is accepted.** `render_plain_surfaces_picture.gd` now asserts, for `spatial_env_fall` only, that it reads `world_time` and none of `stage_time`, `interface_time` or `TIME`. The other plain shaders keep the old check.
15. **Both changes beyond the brief are accepted:** the non-finite bed cut at a lip is redone with those corners read as far above the water (places with finite cuts bake to the same bytes), and open-edge drawing leaves out fall faces as it does cards.
16. **`fall_tile_metres_down` is 6.0** so the scroll closes on the 3600 s clock wrap. This fall's `bow` is 2.8 in its layout because deep water starts about 5 m out from the lip.
17. **Follow-ups, not this story:** the sheet's sides are straight and hard and the strands read as flat ribbons; the sheet is lit as shaded ground, so its streaks are dull; the mist is one still blob and reads as a card from the side; the terrain makes a 77 degree dam-like cliff, not a plumb wall, and the lip rocks are blocky; the stream's surface ends in a rounded cap at the lip; `run_picture.sh` does not pass `--stills` to a suite; the sheet-coverage check was not seen failing on its own.
