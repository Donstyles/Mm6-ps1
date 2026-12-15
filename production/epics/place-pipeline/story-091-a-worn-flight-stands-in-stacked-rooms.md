# Story 091: A worn flight stands in stacked rooms: under a lintel, past its own head, and against tuck masses, without bake faults

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/builder/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-15

## Context

Story 090 tried to build two worn flights inside a three-layer test place and met five rounds of faults. All of them are in how a flight meets stacked rooms, not in the place. Layered places (stories 058, 060, 062) will need flights in exactly these spots, so the builder must handle them:

- A flight climbing to a loft through a hole: the bake reports the flight "passes under" itself. Its least clearance is one riser (0.31 m), because its own lower treads read as lying under its upper ones.
- The flight's far end wanders past its run, so a floor cut at the run leaves a sliver under it. With wander zeroed, the cut and the end meet.
- Battered sides and the back tuck still apply in a zero-wear row, which leaves slits against tuck masses.
- The mouth of a descending flight under a lintel. The lintel left 2.1 m of clear height against the 2.0 m agent height, and erosion closed it. This was fixed in the place by raising the ceiling, but nothing stops an author repeating it.

## Acceptance Criteria

- [x] **GIVEN** a worn flight climbing through a floor hole, **THEN** the clearance check does not read its own treads as lying under each other, and two flights stacked one over the other are still checked.
- [x] **GIVEN** a flight with a floor cut exactly at its run's end, **THEN** the drawn end never passes the run, under any wear row. Wander is clamped at the ends.
- [x] **GIVEN** a flight whose side meets a closed mass, **THEN** rule 25 finds no slit, under the `kept` row and the `unworn` row.
- [x] **GIVEN** a flight whose mouth has less than the agent height plus 0.3 m of clear height above it, **THEN** the builder's check fails, naming the flight and the height, before the navigation bake drops the mouth.
- [x] **GIVEN** story 090's proving place with its ramps swapped back to worn flights, **THEN** it bakes clean.

## Files

- `tools/place/builder/worn_stone.gd`
- `tools/place/bake/` (the clearance check)
- `tests/unit/places/`

## Test Evidence

**Story Type**: Logic
**Required evidence**: unit tests under `tests/unit/places/`, passing under `bash tests/run.sh`.

**Status**: [x] Created: tests/unit/places/place_builder_flight_stack_test.gd (6 tests) and proving_stack_test.gd; full run 4,099 passed, 0 failed

## Dependencies

- Depends on: story 090 (its place, for the last criterion)
- Unlocks: stories 058, 060, 062 (layered places with flights)

## Lead note (2026-12-14, night)

Story 090 ruling 20 fixed an edge-sampling fault in the clearance check. Re-run each fault listed under Context before building for it: some may have been that fault.

## Lead rulings (2026-12-15)

1. **Fault 1 first.** No change to the clearance check until its tests have been run on today's code. If a flight still reads as passing under itself, skip pairs whose lower and upper faces come from the same stair call. Two stacked flights are separate calls, so they stay checked.
2. **The wander fades out at both ends** of every flight, within 2 times `line_wander` of the foot and of the far end. This changes the kept-row flights in gate court. That is accepted if the picture check stays within its thresholds. If a kept picture fails, stop and report; no kept picture is replaced without the lead's written reason.
3. **The open side tucks into a mass by choice.** `stair(..., open_tucked)` gives a plumb side with the treads running `back_tuck` into the mass, and no short cuts or chips on that side. The unit test reads the walked geometry. Criterion 5's bake runs rule 25's own slit check over the same case, and that counts as its proof.
4. **The head-room check** is `PlaceBuilder.check()`: the smallest class's agent height plus 0.3 m (2.30 m today), read from `place_nav_knobs.json`. If it flags an existing place, report that place; do not loosen the check to make it pass.
5. **Criterion 5 goes to a fresh builder** once criteria 1 to 4 pass.

6. **Fault 1 was ruling 20's edge fault (2026-12-15).** It no longer occurs on today's code, so there is no same-call skip. The C1 test now uses a 0.5 m going, which puts every tread joint on the 0.25 m sample grid. With ruling 20's fix undone, it fails.
7. **The fade is replaced by a clamp (supersedes ruling 2).** The fade moved two of story 018's signed stills: 03 by 11 in 255 and 04 by 86 in 255, against a 1 in 255 limit. Signed stills are not re-signed for a builder fix. So the wander is no longer faded. Instead, each point's distance along the run is clamped to the range from 0 to the run, which moves only points that passed an end. If the stills still move, the clamp is applied only when the flight is built with an opt-in argument (a floor cut at its ends), and gate court does not use it.
8. **The clamp is opt-in (2026-12-15).** Applied to every flight, the clamp still moved signed still 03 by 4 in 255. So it now applies only to `stair(..., ends_cut = true)`, and gate court does not pass that, which leaves all 7 signed stills at 0. Corners handed to the builder are held too: a corner worked out from clamped points still ran 0.4 mm past the run. Criteria 1 to 4 are done: the full run gives 4,099 passed and 0 failed, and the pictures, spine and selfcheck pass. The head-room check flags no existing place. Criterion 5 goes to a fresh builder: proving_stack goes back to flights, with `ends_cut` wherever a floor is cut at a flight's end and `open_tucked` wherever a flight's side meets a mass.
9. **Criterion 5 is done (2026-12-15).** proving_stack has two worn flights again, on the `unworn` row:
   - `cellar_flight`: 2.9 m in 10 risers, with `open_tucked` and `ends_cut`.
   - `loft_flight`: 4.0 m in 13 risers, with `ends_cut` only.
   It bakes clean: no rule-25 faults, clearance at least 2.30 m, and no route or head-room faults. The figures hold: 5 pieces, 3 layers, 4 of 10 pairs hidden, and the same route edges. The culling check differs on 0 pixels over 501 eyes, with 208 pieces hidden. The place's bake steps take 19.1 s, against 12.2 s with ramps.
10. **Follow-ups, not blocking:**
    - (a) For an `open_tucked` flight, the head-room points start on the walked open line, inside the mass. Over the cellar flight's top tread, one point reads exactly 2.30 m. Start them at the flight's drawn side when tucked.
    - (b) Rule 25's gap check does not count a wall standing exactly at the far floor's edge as blocking. The place works around this with floor under the masses (story 090 ruling 7). Fix it in the check.
    - (c) In one full run under load, `app_builds_heroes_test` (party driven down enters defeat) and `render_bridge_shader_hold_test` (teardown releases every held shader) failed. Both passed alone and in the next full run. Watch them for flakiness.
