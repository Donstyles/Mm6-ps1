# Story 091: A worn flight stands in stacked rooms: under a lintel, past its own head, and against tuck masses, without bake faults

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/builder/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead from story 090 rulings 13 to 18)

## Context

Story 090 tried to build two worn flights inside a three-layer test place and met five rounds of faults. All of them are in how a flight meets stacked rooms, not in the place. Layered places (stories 058, 060, 062) will need flights in exactly these spots, so the builder must handle them:

- A flight climbing to a loft through a hole: the bake reports the flight "passes under" itself. Its least clearance is one riser (0.31 m), because its own lower treads read as lying under its upper ones.
- The flight's far end wanders past its run, so a floor cut at the run leaves a sliver under it. With wander zeroed, the cut and the end meet.
- Battered sides and the back tuck still apply in a zero-wear row, which leaves slits against tuck masses.
- The mouth of a descending flight under a lintel. The lintel left 2.1 m of clear height against the 2.0 m agent height, and erosion closed it. This was fixed in the place by raising the ceiling, but nothing stops an author repeating it.

## Acceptance Criteria

- [ ] **GIVEN** a worn flight climbing through a floor hole, **THEN** the clearance check does not read its own treads as lying under each other, and two flights stacked one over the other are still checked.
- [ ] **GIVEN** a flight with a floor cut exactly at its run's end, **THEN** the drawn end never passes the run, under any wear row. Wander is clamped at the ends.
- [ ] **GIVEN** a flight whose side meets a closed mass, **THEN** rule 25 finds no slit, under the `kept` row and the `unworn` row.
- [ ] **GIVEN** a flight whose mouth has less than the agent height plus 0.3 m of clear height above it, **THEN** the builder's check fails, naming the flight and the height, before the navigation bake drops the mouth.
- [ ] **GIVEN** story 090's proving place with its ramps swapped back to worn flights, **THEN** it bakes clean.

## Files

- `tools/place/builder/worn_stone.gd`
- `tools/place/bake/` (the clearance check)
- `tests/unit/places/`

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit tests under `tests/unit/places/`, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

## Dependencies

- Depends on: story 090 (its place, for the last criterion)
- Unlocks: stories 058, 060, 062 (layered places with flights)

## Lead note (2026-12-14, night)

Story 090 ruling 20 fixed an edge-sampling fault in the clearance check. Re-run each fault listed under Context before building for it: some may have been that fault.
