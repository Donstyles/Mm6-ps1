# Story 009b: Two rooms share a light layer only under the chained-mask rule, so no light can reach both

> **Epic**: The place pipeline
> **Status**: Ready
> **Layer**: Tools (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: Not started (set by /dev-story)

## Context

On 2026-12-14 light masks moved from one step to a chain of openings (`docs/architecture/adr-0002-amendment-2026-12-14-light-mask-chain.md`; period-rendering story 030). The old clause (ii) of the layer-sharing rule assumed the light stands in the room across the opening. With chained masks, any room W within R of an opening o can hold a light that carries X's layer.

New clause (ii): d(o, Z) >= 2R + S, or every room W with d(W, o) <= R has d(W, Z) >= R + S.

## Acceptance Criteria

- [ ] `PlaceRoomLayers._clear` applies the new clause (ii). Only the check that tests clause (ii) changes.
- [ ] The amendment's counter-example is a unit test. It fails under the old rule and passes under the new one.
- [ ] The street example still needs 4 layers, and the region fixture's layer counts are reported again.
- [ ] Baking the fixture court twice still gives equal layers.

## Files

- `tools/place/bake/room_layers.gd`
- `tests/unit/places/place_rooms_test.gd`

## Test Evidence

**Status**: [ ] Not yet created

## Dependencies

- Story 009 (Complete), and the ADR-0002 amendment of 2026-12-14.
