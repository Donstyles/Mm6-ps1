# Story 006b: The weld keeps a sprite's triangles, whatever their area, so sprites reach their cells

> **Epic**: The place pipeline
> **Status**: Complete
> **Layer**: Tools (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: 2026-12-13

## Context

Story 011 found that `PlaceWeld.weld` drops a sprite's two triangles as collapsed. All of a sprite's corners sit at its centre, and the corner offsets are carried apart, so its area is zero, and no sprite reaches a cell. The cell writer already carries sprite offsets into `UV2` by corner order (story 011, ruling 2).

## Acceptance Criteria

- [x] A triangle the builder marks as a sprite survives the weld and the cell cut, whatever its area, and lands in the cell that holds its centre.
- [x] A truly collapsed triangle that is not a sprite is still dropped, and the report still counts it.
- [x] The fixture court bake (or a fixture with one sprite) writes a cell holding the sprite, with its `UV2` offsets in corner order.

## Files

- `tools/place/bake/weld.gd`, `tools/place/bake/cell_cut.gd` if needed
- `tests/unit/places/place_weld_cut_test.gd`

## Test Evidence

**Status**: [x] Created and passing, 2026-12-13: `tests/unit/places/place_weld_cut_test.gd`, 3 new tests (15 in the file).

- Code: `tools/place/bake/weld.gd` (a sprite passes the collapse test and the T-junction split whole; anything else with two equal corners is still dropped and counted); `tools/place/builder/builder_triangle.gd` gains `is_sprite()` (offsets carried). `cell_cut.gd` needed no change: a sprite never crosses a plane and goes by its middle, its centre.
- Criterion 3 is met with a one-sprite fixture written by `PlaceCellWriter` in memory (the court is left as it is, so story 011's one-material test still holds): the cell (1, 0) holds a `spatial_env_sprite` mesh of 6 indices whose `UV2` at each corner is the builder's offset at that corner.
- Seen failing first: `line 92: nothing collapsed: a sprite is not a collapsed triangle expected 0, got 2`; `line 117: the sprite is kept through the T-junction split expected 2, got 0`; `line 149: the cell holds a sprite mesh` (3 failed).
- Deliberate break: the sprite pass-through in `_split_t_junctions` disabled (`if false and ...`). Caught: the same three tests failed (`line 115: ... expected 1, got 3`). Restored.

## Dependencies

- Stories 006 and 011 (Complete).
