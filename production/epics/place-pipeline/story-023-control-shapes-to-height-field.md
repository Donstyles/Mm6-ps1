# Story 023: Ground height is made from authored valley, ridge, pass, basin, cliff and crag shapes, and noise alone cannot make a mountain

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

The terrain kit's first step. A layout draws the shapes as `PlaceLine`s and marks, each with its settings as node metadata (`shape`, `width`, `height`, `falloff`); no field is added to `PlaceLine`. The height field is the sum of the shapes' influences over a base height plus seeded slow noise of at most `noise_amp` (data, 0.35 m to start, the art bible's 'ground rolls').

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

- [x] **GIVEN** a ridge line 200 m long, height 30 m, width 40 m, **THEN** the field peaks at 30 m plus or minus 0.5 m along the line and falls to the base at the width's edge; a valley and a basin lower, the basin with a flat floor of its radius.
- [x] **GIVEN** a pass through a ridge, **THEN** the saddle's walkable width is at least 3 m and its cross slope is within `max_slope` (40 degrees); a cliff makes a step steeper than 70 degrees along its line with a lip; a crag adds seeded broken ledges.
- [x] **GIVEN** no shapes at all, **THEN** the field's range is at most `noise_amp`.
- [x] **GIVEN** one seed, **THEN** the field is bit-identical at any query order; moving a ridge mark 28 m changes the field only inside its influence.

---

## Implementation Notes

- A cliff or crag may overhang by data (`overhang`): the mesh story handles it as wall geometry, the field stays a height function.

---

## Out of Scope

- Meshing (024).

---

## Files

- `tools/place/terrain/height_field.gd, shapes.gd`
- `tests/unit/places/terrain_height_field_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_height_field_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: terrain_height_field_test.gd (10 tests); full run 4,209 passed, 0 failed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Unlocks: `story-024-terrain-mesh-cliffs-ground-kinds.md`

## Lead rulings (2026-12-15, at close)

1. **The field.** `PlaceHeightField` is the base height, plus the sum of ridges, valleys, basins, cliffs and crags, then each pass pressed on in list order, then seeded value noise within `noise_amp`. Each shape's profile falls by smoothstep to exactly 0 at half its width, so the field stays local.
   Its API for story 024:
   - `height`, `gradient`, `normal` and `slope_deg`;
   - `sample_grid`, which is bit-identical to `height`;
   - `shapes_from_layout`.
   Settings are read from node metadata through `PlaceLayout.line_meta` and `MarkRow.meta`.
2. **Any line or non-note mark whose metadata has `shape` is a terrain shape.** Keys starting with `_` belong to the editor and are skipped.
3. **A pass must be walkable along its axis as well as across it.** Today a pass only cuts the saddle, so its approaches keep the ridge's flank (about 66 degrees for a 30 m ridge 40 m wide). Story 024 adds an approach grade, a cut and fill along the pass line to `max_slope`, checked by a small path, because 024 is where navigation first walks the ground.
4. **A basin adds depth to the ground under it** and does not set an absolute floor, so a basin on a slope has a tilted floor. An absolute floor waits until a place needs it. The y of line points is ignored, and every height is measured above the one base.
5. **Figures:**
   - ridge peak within 0.111 m over 200 m;
   - basin floor flat (0.0 m without noise);
   - pass floor 6.2 m wide at 0.23 degrees across;
   - cliff face 80 degrees;
   - range with no shapes 0.337 m against 0.35;
   - `sample_grid` 1,002,001 points in 2.69 s.
