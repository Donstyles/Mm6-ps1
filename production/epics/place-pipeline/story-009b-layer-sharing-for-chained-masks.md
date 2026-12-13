# Story 009b: Two rooms share a light layer only under the chained-mask rule, so no light can reach both

> **Epic**: The place pipeline
> **Status**: Complete
> **Layer**: Tools (`tools/place/bake/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: 2026-12-13

## Context

On 2026-12-14 light masks moved from one step to a chain of openings (`docs/architecture/adr-0002-amendment-2026-12-14-light-mask-chain.md`; period-rendering story 030). The old clause (ii) of the layer-sharing rule assumed the light stands in the room across the opening. With chained masks, any room W within R of an opening o can hold a light that carries X's layer.

New clause (ii): d(o, Z) >= 2R + S, or every room W with d(W, o) <= R has d(W, Z) >= R + S.

## Acceptance Criteria

- [x] `PlaceRoomLayers._clear` applies the new clause (ii). Only the check that tests clause (ii) changes.
- [x] The amendment's counter-example is a unit test. It fails under the old rule and passes under the new one.
- [x] The street example still needs 4 layers, and the region fixture's layer counts are reported again.
- [x] Baking the fixture court twice still gives equal layers.

## Files

- `tools/place/bake/room_layers.gd`
- `tests/unit/places/place_rooms_test.gd`

## Test Evidence

**Status**: [x] Passing, 2026-12-13, Godot 4.7.2 headless

- Test: `tests/unit/places/place_rooms_test.gd::test_a_room_reached_through_a_vestibule_is_too_near_a_room_against_the_far_hall_wall`, with the fixture `_vestibule()` (rooms Z, W, P, X as the amendment draws them: R 10 m, S 0.5 m, W 12 m across, P 1 m deep, Z has no opening).
- Seen failing (old rule, before the change): `FAIL ...::test_a_room_reached_through_a_vestibule_is_too_near_a_room_against_the_far_hall_wall` / `line 171: X and Z too near under the chained-mask rule: [(0, 1), (0, 2), (1, 2), (1, 3), (2, 3)]` / `line 172: Z and X on different layers expected anything but 2`; 12 passed, 1 failed.
- Change: `_clear` keeps the `2.0 * reach + slack` test; its escape is the new `_escape(k, z, ...)`, true when every room w with `from_opening[k][w] <= reach` has `between[w][z] >= reach + slack`. The class doc comment states the new (ii).
- Deliberate break: `_escape`'s `from_opening[k][w] <= reach` changed to `<= 0.0` (only the rooms touching o, which is the old rule's P and X). The counter-example test failed again with the same two lines (12 passed, 1 failed); restored, 13 passed.
- Street example: `test_the_region_of_20_houses_takes_5_layers_at_r_10_...` still passes: 4 layers for the houses plus 1 for the open air.
- Region fixture counts, reported again on the corrected rule (scratch run of `PlaceRoomLayers.colour` on `_region()`): R 10 m: 5 of 18, 75 too-near pairs; R 12 m: 5 of 18, 75 too-near pairs. 75 = 20 house-to-open-air pairs + 55 neighbour pairs (8-neighbour grid of 5 by 4), unchanged from the old rule.
- Fixture court baked twice: `tests/integration/places/bake_process_test.gd` (compares every room's `layer` between two bakes) 10 passed.
- `bash tests/run.sh places`: 155 passed, 0 failed, 13 suites.

## Dependencies

- Story 009 (Complete), and the ADR-0002 amendment of 2026-12-14.

## Lead rulings (2026-12-14)

1. Accepted as built: clause (ii) follows the ADR-0002 amendment of 2026-12-14, and the counter-example is a unit test.
