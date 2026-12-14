# Story 089: The gate court's cold bake keeps a fifth of its 60 s budget spare

> **Epic**: Place pipeline
> **Status**: Ready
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

- [ ] **Measured first.** **GIVEN** three cold bakes of the gate court on today's code, **THEN** the story records each step's seconds (median of three), and the profile of weld, collision and world measure names where their time goes, before anything is changed.
- [ ] **Faster.** **GIVEN** the changes, **THEN** the median cold bake is at most 48 s of steps, and the wall clock round the Godot process at most 50 s, on the same machine.
- [ ] **Same output.** **GIVEN** a cold bake before and after, **THEN** `bake_mesh.res`, the cells, the collision and the navigation are byte-identical, or, where an order changes, equal as sets with the same counts, and every bake check (world measure, proxy fit, open edges, light) reads as before.
- [ ] **Watched.** **GIVEN** the bake report, **THEN** it names the cold-bake budget and the share used, and warns (not fails) when a cold bake passes 80 % of the cap.
- [ ] **Tests.** `bash tests/run.sh place` and `world` pass; spine and render checks exit 0.

## Files

- Change: `tools/place/bake/weld.gd`, the collision step, the world-measure step, `place_bake.gd` (the report line).
- Read: `assets/baked/gate_court/report.txt` (step seconds), story 087's evidence.

## Test Evidence

**Story Type**: Logic
**Status**: [ ] Not yet created
