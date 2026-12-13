# Story 006b: The weld keeps a sprite's triangles, whatever their area, so sprites reach their cells

> **Epic**: The place pipeline
> **Status**: Ready
> **Layer**: Tools (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 011 found that `PlaceWeld.weld` drops a sprite's two triangles as collapsed. All of a sprite's corners sit at its centre, and the corner offsets are carried apart, so its area is zero, and no sprite reaches a cell. The cell writer already carries sprite offsets into `UV2` by corner order (story 011, ruling 2).

## Acceptance Criteria

- [ ] A triangle the builder marks as a sprite survives the weld and the cell cut, whatever its area, and lands in the cell that holds its centre.
- [ ] A truly collapsed triangle that is not a sprite is still dropped, and the report still counts it.
- [ ] The fixture court bake (or a fixture with one sprite) writes a cell holding the sprite, with its `UV2` offsets in corner order.

## Files

- `tools/place/bake/weld.gd`, `tools/place/bake/cell_cut.gd` if needed
- `tests/unit/places/place_weld_cut_test.gd`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Stories 006 and 011 (Complete).
