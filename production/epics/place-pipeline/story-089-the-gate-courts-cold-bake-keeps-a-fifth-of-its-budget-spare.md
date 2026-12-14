# Story 089: The gate court's cold bake keeps a fifth of its 60 s budget spare

> **Epic**: Place pipeline
> **Status**: Done (2026-12-14; lead ruling 1)
> **Layer**: Foundation (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead at story 087's close)

## Context

ADR-0001 Amendment 2026-12-14 (d) caps a place's cold bake at 60 s. Story 087 (worn stair and paving) passed at 57.6 s of steps, with one take at 59.4 s, and 60.06 s of wall clock round the whole Godot process. A noisy machine could fail it, and every later place feature adds to it.

Three steps take 33.6 s of the 57.6 s:
- weld: 10.7 s, 1.35 s per 10,000 output triangles;
- collision: 11.4 s;
- world measure: 11.6 s.

The light step is 7.0 s.

The gate court is the pipeline's first place, and later places will be larger. So the cost per 10,000 output triangles is the figure to bring down, not only this court's total.

**ADR Governing Implementation**: ADR-0001 (the bake; Amendment (d)'s time cap), ADR-0020 (D8, collision chunks).

**Engine**: Godot 4.7.2 | **Risk**: LOW. Bake-side only; the baked output must not change.

## Acceptance Criteria

- [x] **Measured first.** **GIVEN** three cold bakes of the gate court on today's code, **THEN** the story records each step's seconds (median of three), and the profile of weld, collision and world measure names where their time goes, before anything is changed.
- [x] **Faster.** **GIVEN** the changes, **THEN** the median cold bake is at most 48 s of steps, and the wall clock round the Godot process at most 50 s, on the same machine.
- [x] **Same output.** **GIVEN** a cold bake before and after, **THEN** `bake_mesh.res`, the cells, the collision and the navigation are byte-identical, or, where an order changes, equal as sets with the same counts, and every bake check (world measure, proxy fit, open edges, light) reads as before.
- [x] **Watched.** **GIVEN** the bake report, **THEN** it names the cold-bake budget and the share used, and warns (not fails) when a cold bake passes 80 % of the cap.
- [x] **Tests.** `bash tests/run.sh place` and `world` pass; spine and render checks exit 0.

## Files

- Change: `tools/place/bake/weld.gd`, the collision step, the world-measure step, `place_bake.gd` (the report line).
- Read: `assets/baked/gate_court/report.txt` (step seconds), story 087's evidence.

## Test Evidence

**Story Type**: Logic
**Status**: [x] `tests/unit/places/place_bake_budget_test.gd` (7 tests; seen failing, exit 3, before the report method and knobs existed)

## Builder notes (2026-12-14, verification and evidence)

All bakes are cold: `light_cache.bin` was deleted, then `godot --headless --path . -s res://tools/bake_all.gd` ran, one bake at a time, on the agents' cloud container (4 cores). The wall clock is `date` round the whole Godot process.

### Criterion 1: three cold bakes on today's code (medians)

| Step | Before (s) | After (s) |
|---|---|---|
| weld | 10.334 | 1.676 |
| collision | 11.050 | 2.363 |
| world_measure | 11.419 | 2.728 |
| light | 7.066 | 6.986 |
| nav | 3.863 | 2.582 |
| cells | 2.517 | 2.337 |
| sun_split_walkable | 2.025 | 1.973 |
| build | 1.438 | 1.497 |
| haze_cuts | 1.339 | 1.344 |
| proxy_fit | 1.209 | 1.238 |
| sun_split_other | 1.077 | 1.070 |
| parts | 1.058 | 0.983 |
| shadow_tones | 0.977 | 1.004 |
| haze_colour | 0.493 | 0.502 |
| the other eight | under 0.25 each | under 0.25 each |
| **Steps in all** | **56.763** (56.809, 56.763, 55.713) | **28.909** (28.837, 28.909, 29.465) |
| **Wall clock** | **59.15** (59.15, 59.33, 58.13) | **31.34** (31.33, 31.34, 31.99) |

Per 10,000 output triangles (78,672), the steps went from 7.22 s to 3.67 s. Weld went from 1.31 s to 0.21 s, collision from 1.40 s to 0.30 s, and world measure from 1.45 s to 0.35 s.

**Profile**, from one instrumented cold bake before any change. Sub-phases were timed with `Time.get_ticks_usec`, and the instrumentation was removed afterwards.
- **weld 10.4 s:** 8.26 s finding the vertices on each of 104,035 edges (`_vertices_on`: a 27-cell neighbourhood of 1 m buckets round each sample, so about 100 vertices read per edge); 1.81 s welding points (`sort_custom` with a GDScript comparator, and `Vector3i` keys with literal `[-1, 0, 1]` arrays); 0.2 s for the rest.
- **collision 10.8 s:** 8.93 s in `PlaceWalkedLight.fill`, where each of 41,622 walked corners read every drawn triangle of its 1 m grid square and worked out its normal again each time; 1.13 s in `_halve` (`sort_custom` with Dictionary lookups); 0.38 s for the chunks; 0.21 s for the outer bound; the bodies and probes under 0.04 s.
- **world measure 11.3 s:** 9.12 s in `PlaceRule25Report.under_solid` over 105,360 samples, which read every colliding triangle in a 4 m square and rebuilt its plan corners and `facing()` each time. The body's shape queries took only 0.18 s, the flood 0.67 s, risers 0.59 s and gaps 0.28 s.

### What changed (the algorithms and their answers are unchanged)

- **weld (`tools/place/bake/weld.gd`):**
  - Points are put in position order by a native sort of `PackedVector4Array` (x, y, z, index). That order is `_before`'s: Vector4's `<` is lexicographic, and -0.0 equals 0.0 as it does in `_before`.
  - The weld buckets use integer keys, the 27 offsets are worked out once, and the positions are held in a local array. The tolerance is only worked out for a pair already nearer than the grid side, which is never less than the pair's own tolerance.
  - The T-junction search reads the vertices of the 0.25 m cells inside the edge's box, grown by twice the largest tolerance (new inner class `EdgeGrid`, with keys no two cells share). Any superset of the qualifying vertices gives the same sorted list.
  - Edges have integer keys. A triangle with no vertex on any edge skips the split stack.
- **collision:**
  - `PlaceCollisionBake._halve` sorts `[middle, lowest id, middle id, highest id, index]` arrays natively: the same order as the old comparator.
  - `_add_chunk` orders faces by taking each ground-kind rank in turn, in the group's mesh order, in place of a sort.
  - `PlaceWalkedLight.fill` works out each triangle's normal once, uses a 0.25 m grid in place of 1 m, and gives `_on_vertical` a grid of walkable triangles only. Each square's list stays in mesh order, so ties fall the same way.
- **world measure:** `PlaceRule25Report.under_solid` keeps each colliding triangle's plan corners, heights and flags in packed arrays, and indexes them in 0.5 m squares (new `SOLID_SQUARE`). Each square still lists triangles in builder order, so the answer is the full search's. The navigation step uses the same lookup through rule 25, which is why nav also fell, from 3.86 s to 2.58 s.
- Untouched: the light step (7.0 s), now the largest step at 24 % of the steps, then world measure and nav (2.7 and 2.6 s), collision and cells (2.4 and 2.3 s) and sun split (2.0 s).

### Criterion 3: same output

The after-bake was compared file by file with `cmp` against a copy of the before-bake (69 files under `assets/baked/gate_court/`):
- 65 files are byte-identical: `bake_mesh.res`, `manifest.res`, `map.png`, `light_cache.bin`, every collision, navigation and material file.
- The two `cell.scn` and `parts/gate__main.scn` are the same length. They differ in 16, 7 and 8 bytes (16, 8 and 8 on the first after-bake), all inside the packed scene's `node_ids`, starting 17 bytes after the tag, as story 087 ruling 60 records.
- `report.txt` differs only in the step times, the two cells' "made in N ms" lines, and the new budget line. Every check line reads as before: world measure (105,360 samples, 98,187 standing, 93,431 reached, 0 breaks), proxy fit, open edges (0 cracks), light, collision (52,571 triangles in 32 chunks), navigation and rule 25.

### Criterion 4: the report watches the budget

- The cap now lives in data: `tools/place/data/place_bake_knobs.json` holds `cold_bake_budget_seconds` 60 and `cold_bake_warn_percent` 80.
- `PlaceBakeKnobs` reads both, as whole numbers of at least 1, and refuses a percent over 100.
- After the step loop, `PlaceBake.run` calls `BakeReport.watch_budget`, skipped when no knobs were read. It notes `cold-bake budget: steps took 28.909 s, 48.2 % of 60 s (warned over 80 %; ...)` and adds a warning, never an error, past the watch line.
- `tests/unit/places/place_weld_cut_test.gd`'s two `from_dict` fixtures carry the new keys. `tests/integration/world/world_knobs_match_bake_test.gd` compares only `cell_size`, so it is unaffected.
- Test: `tests/unit/places/place_bake_budget_test.gd`, 7 tests. It was seen failing (exit 3) before the code existed, and passes now.

### Criterion 5: tests and checks

`bash tests/run.sh place`, `world` and `render` each exit 0. `tools/ci/spine_check.sh .`, `tools/ci/render_check.sh .` and `tools/ci/persistence_call_check.sh .` each exit 0. Every criterion is met.

## Lead rulings

1. **(lead, 2026-12-14) Done.** The cold bake's median falls from 56.8 s to 28.9 s of steps, and from 59.2 s to 31.3 s of wall clock, against targets of 48 s and 50 s. Weld, collision and world measure each fall to 1.7 to 2.7 s. Nav falls too, because it shares the rule 25 lookup. The output is the same: 65 of 69 files are byte-identical, and the three packed scenes differ only in their engine `node_ids` (story 087 ruling 60). The budget and the 80 % warning line are data in `place_bake_knobs.json`, and the new budget test was seen failing first. Light (7.0 s) is now the largest step and is the next lever when places grow.
