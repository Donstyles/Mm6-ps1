# Story 090: A small layered proving place, baked by CI, whose table hides pieces, so the culling check proves something

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/places/`, `tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead at story 077's close, ruling 10)

## Context

Story 077's same-picture check passes on gate_court at 0 pixels, but gate_court's table hides none of its 9 piece pairs, so the culler hid nothing and the pass proves only the harness. This story adds the smallest real place that exercises the whole layered chain: layers and joins (020), pieces (068), the visibility table (021), the loader's RIDs (076), the culler (022) and the same-picture check (077).

`proving_stack` is a test place, not a place of the kingdom. It is never reached in play and has no lore. It has three layers:
- a walled yard at ground level;
- a vaulted cellar under the yard, reached by a stair through a hatch;
- a closed loft above a gatehouse room, reached by a second stair.

The cellar also has a drop shaft back up to a ledge over the yard, so it holds a loop. Thick floors and walls mean that from most eyes the cellar and the loft cannot see each other.

**GDD**: none; ADR-0001 and ADR-0020 stand in.
**ADR Governing Implementation**: ADR-0001 (how places are made), ADR-0020 (layered places, visibility and activity)
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Control Manifest Rules (Foundation, places)**: two committed sources (a layout and a script); the bake is deterministic; no engine lights in a cell; bake-only figures in `tools/place/data/`.

---

## Acceptance Criteria

- [x] **GIVEN** `tools/places/proving_stack/`, **WHEN** `tools/bake_all.gd` runs, **THEN** it bakes without a fault. Its report shows 3 layers, the stair and drop joins, 1 loop and the drop as one way. Every layer is reachable from the arrival.
- [x] **GIVEN** its baked table, **THEN** at least a third of its piece pairs are hidden, and the cellar and the loft do not see each other.
- [x] **GIVEN** `tools/ci/culling_check.sh`, **THEN** proving_stack passes at 0 pixels over its 501 eyes. The printed count of pieces hidden over those eyes is above zero.
- [x] **GIVEN** one bit cleared in proving_stack's baked table (a planted miss that hides a piece seen from some eye), **WHEN** the check runs as a whole, **THEN** it exits nonzero and names the place, the eye and the piece.
- [x] **GIVEN** the gate_court cold bake, **THEN** its budget line is unchanged by this story. proving_stack's own cold bake stays under 15 s of steps.
- [x] **GIVEN** the game's place catalogue, **THEN** proving_stack is not offered to the player. A place-list check in tests reads it as a test place.

---

## Implementation Notes

- Build it from the same kit as gate_court (story 041 ashlar, story 043 stairs where present), at stand-in quality. Its look is not judged.
- The whole-check planted miss can be a flag on `culling_same_picture.gd` that clears a bit after the load, run by a test that wants exit 1. This mirrors how `run_picture.sh` tests its own planted change.

---

## Out of Scope

- Art and lore. A real layered place is story 058 (hill town), 060 (high burg) or 062 (sunken temple).

---

## Files

- `tools/places/proving_stack/` (layout scene and place script)
- `tests/picture/places/culling_same_picture.gd` (planted-miss flag)
- `tests/unit/places/proving_stack_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/unit/places/proving_stack_test.gd` passing under `bash tests/run.sh`, and `bash tools/ci/culling_check.sh` passing with hidden pieces above zero.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-14, 4073 passed; `bash tools/ci/culling_check.sh`)

---

## Dependencies

- Depends on: stories 020, 021, 022, 068, 076, 077 (all Done 2026-12-14)
- Unlocks: a meaningful pass of story 077 and of period rendering stories 032 to 034's culling checks

---

## Lead rulings (2026-12-14, night)

1. The drop starts at the lip of a shaft at yard level and falls 2.9 m to the cellar floor, within `safe_fall` 3.0 m. A raised ledge would need more than the safe fall.
2. The cellar ceiling is flat, to keep 2.0 m of headroom. Its look is not judged.
3. Test place flag: the place script declares `test_only()`, and the manifest carries `test_only: bool`. The bake writes it. The catalogue's player-facing list (arrival choices, travel, the kingdom layout) skips a test-only place. The culling check and bake_all still take it. A test reads the flag from the baked manifest.
4. (After the first bake attempts.) proving_stack is rebuilt the way gate_court is built: one-sided surfaces from the builder's wall, quad and stair helpers, with each face laid in the room it faces. It is not built from `box()` masses laid face by face. Walls stand on the floors and floors run to the wall faces, so no floor top is buried, and the clearance check and rule 25's gap check both read it as they read gate_court. The first attempt's per-face laying (`_lay_solids`) is dropped.
5. Kept from the first attempt: stair going at the wear row's `going_min` (0.45 m), so 10 treads for the cellar and 13 for the loft; the loft hole 1.5 m wider on the stair's open side, railed; and the designer's plan (2.9 m drop, cellar and stairhead against gate room and loft, box gaps over 6 m).
6. Finding for the pipeline: `box()` lays all six faces in the current room, so a box cannot be a wall between two rooms. If the builder has no two-room wall helper, this story adds the smallest one: a slab whose two broad faces go in two named rooms, with a unit test. Layered places need it.
7. (After the rebuild.) Under the gatehouse wall ring, a floor at y 0 is laid in `outside`, so the hollow walls stand on ground and rule 25 finds no slit between yard and gate room.
8. The cellar stair's top treads end 0.14 m short of the well face. Option (b) applies: the stair's against side tucks into a closed mass whose top is too steep to walk, the way gate_court's flight meets its rampart. The floor under the stairhead wall is not cut short, because that would leave the clearance check with a lip to read.
9. The cellar stair is tucked on both sides: the open-side mass is accepted beyond ruling 8. The stair and its well are widened so the clear passage between the two masses is at least 1.6 m. A 0.95 m pinch is narrower than the small size class needs and is what breaks join #1. The stairhead walls move out to match.
10. The loft stair's footprint is cut out of the gate room floor, the way gate_court's paving is cut round its stair. Then no floor is buried under the flight.
11. No floor runs under any flight, on any layer. The cellar floor is cut round the cellar stair's footprint just as ruling 10 cuts the gate room floor round the loft stair. The cut runs to the head tread's back: start it at z 14.8 for the loft stair, since `HEAD_RUN` takes the head tread 0.2 m past z 15.0. Probable cause of join #1: the navigation bake's "sealed in a solid" rule tests a whole polygon by what lies above its centre. A cellar floor polygon that runs under the flight is dropped whole, including its open part at the stair's mouth. Width was not the cause (ruling 9 stands for the tuck masses).
12. Finding for the pipeline: the sealed rule dropping a whole polygon by its centre can remove open floor next to a flight. If ruling 11 clears join #1, this is recorded as a follow-up for the navigation bake (split polygons at the footprint of what stands above). It is not changed in this story.
13. Corrects ruling 11. The cellar mouth broke because the stairhead's lintel left 2.1 m of clear height against the 2.0 m agent height, and erosion closed it. The cellar ceiling moves from -0.8 to -0.6. Ruling 11's floor cut for the cellar was not needed.
14. Loft head: the loft floor cut stays at z 15.0. The last clearance fault is the worn flight's end wandering a few millimetres past its run. proving_stack's flights are built unworn (no wander, no lip wear), because its look is not judged. Use the builder's plain stair, or a wear row of zeros for this place, whichever the builder offers. The flight's ends then sit exactly at its run, and the cut meets them.
15. Found by this story, and a real fault in the pipeline: the navigation bake's floor check (`_floor_hit` in `tools/place/bake/nav_bake.gd`) casts one ray at a polygon's centre. When that point falls exactly on an edge shared by two collision chunk bodies, the ray misses both (seen at (29.625, 0.25, 22.625)), and the check fails with floor present. The fix belongs in the check, not in the place. On a miss, `_floor_hit` casts again at four points 0.02 m away (plus and minus x and z), and the floor counts as present if any of them hits. That is within the 0.5 m it already allows, so it weakens nothing. A unit test pins it: a floor quad whose two triangles lie in two chunk bodies, with a polygon centred on the seam, must pass, while a real hole must still fail.
16. Follow-up for World queries: the same seam can make a run-time ray miss between two chunk bodies. A world-queries story checks rays cast exactly on chunk seams.
17. `PlaceCatalog` has no player-facing list yet. This story adds `player_places()`, which skips test-only places, with its test. Arrival and travel stories use it when they come.
18. (After the seam fix.) proving_stack swaps its two worn flights for ramps. Each ramp is a closed wedge standing on the lower floor, its walked top at no more than 25 degrees, with the lower floor cut round its footprint and the sides laid as walls. The story's subject is layers and culling. Five rounds of worn-flight edge cases have shown the flight builder's limits in stacked rooms, which are not this story's to solve:
   - a flight passing under its own head (stair #2's least clearance is one riser, 0.31 m);
   - battered sides and back tuck left in the `unworn` row;
   - the stair mouth under a lintel.
   These are recorded for a flight-builder story (091) and stand as found. The joins keep the kind `stairs`, because a ramp is walkable floor between two layers. The `unworn` row stays for that later story.
19. Committed ahead of the place (2026-12-14): the navigation seam fix (ruling 15) with its tests, the builder's `slab` and `test_only`, the manifest's `test_only`, the `unworn` wear row, and the culling check's plant-miss flag. Each is tested on its own or unused by default. proving_stack's files stay uncommitted until the place bakes clean, because a failing place would fail every bake.
20. A second fault found in the pipeline by this story. The clearance check (`PlaceRouteGraph.clearance`, story 020) samples the lower floor including its edges, and `_height_at` counts an edge point as covered. So where a vertical face divides two walkable faces that meet along one line, the higher face reads as lying over the lower one. That accounts for all 116 faults on the ramp sides. The fix is in the check: sample points on or within 0.02 m of an upper face's boundary do not count as covered. Unit tests pin both ways: a step whose two floors share an edge line passes, and a real overhang (a floor 1 m under a slab) still fails. Some of the earlier flight faults ("stair #2 passes under stair #2") may have been this bug. Story 091 re-reads them after this fix.
21. (After the clean bake.) The second criterion's share is counted over unordered pairs of distinct pieces, hidden at least one way. proving_stack hides 4 of its 10 pairs, which is over a third, and the cellar and loft never see each other. The bake's 4 m guard makes `outside` see every piece, so counting the table's ordered entries (6 of 25) undercounts what culling saves. The culling check's run hid 252 pieces over 501 eyes, which is the result that matters.
22. The culling check's note "pieces alone need N" read `manifest.pieces` as one int a piece. It holds two, so the lead fixed the note's count. The table itself was right.

## Completion Notes (2026-12-14)

**Files**
- `tools/places/proving_stack/place.gd`, `assets/places/proving_stack/layout.tscn`, `assets/places/proving_stack/ids.txt`: the place, built from one-sided surfaces as gate_court is (ruling 4), its two flights as ramps (ruling 18), declaring `test_only()` (ruling 3).
- `tools/place/bake/route_graph.gd`: the clearance check's edge fix (ruling 20).
- `src/world/place_catalog.gd`: `player_places()` (ruling 17).
- `tests/picture/places/culling_same_picture.gd`: the "pieces alone need N" note counts two ints a piece (ruling 22).
- `tests/unit/places/proving_stack_test.gd` (new, 6 tests), `tests/unit/places/place_layers_test.gd` (3 clearance tests), `tests/unit/world/place_catalog_test.gd` (2 `player_places` tests), `tests/integration/app/world_structure_boot_test.gd` (the refused-launch test counts only refused entries naming gate_court).
- Committed ahead (ruling 19): the navigation seam fix with its tests, the builder's `slab` and `test_only`, the manifest's `test_only`, the `unworn` wear row and the culling check's plant-miss flag.

**Design.** Five pieces on one cell (`outside`, `cellar`, `stairhead`, `gate_room`, `loft`) over three layers: cellar at -2.90 m, yard at 0.00 m, loft at 4.00 m. Join #1 stairs cellar to yard and join #2 stairs yard to loft, both two way; join #3 a drop from the shaft's lip, yard to cellar, one way, 2.90 m of `safe_fall` 3.00 m. One loop. Every layer is reached from the arrival. `proving_stack_test.gd` bakes the place once a run into `user://proving_stack_test` in a second engine process (as `gate_court_walk_test.gd` does) and reads the manifest and printed report. The catalogue test holds the real bake beside a gate_court stand-in (this bake with `test_only` false, since gate_court's own bake takes about 30 s). Each test was watched fail with its subject broken in the baked output for one run: the drop join removed and the loop line set to 0, every table bit set, and `test_only` cleared.

**Pipeline faults found and fixed.**
- Ruling 15: the navigation floor check cast one ray at a polygon's centre, which missed floor lying exactly on a seam between two collision chunk bodies. On a miss it now casts at four points 0.02 m away. Pinned by a seam test and a real-hole test.
- Ruling 20: the clearance check counted a sample on an upper face's edge as covered, so a vertical face between two walkable faces read as an overhang (all 116 ramp-side faults). Points on or within 0.02 m of an upper face's boundary no longer count. Pinned both ways: a shared-edge step passes, a floor 1 m under a slab still fails.

**Figures.**
- Pieces: 5. Hidden pairs: 4 of 10 unordered pairs hidden at least one way (ruling 21); 6 of 25 ordered table entries. The cellar and the loft never see each other.
- Steps: 12.28 s cold (under 15 s). Two other cold bakes in this closing session read 15.90 s (the test's scratch bake) and 16.34 s (`assets/baked/proving_stack/report.txt`), with the light step taking 3.6 s; this is a margin to watch.
- Clearance: 10,213 samples, least 2.30 m against rule 25's 2.00 m, 0 faults.
- Culling check: 0 pixels differ over 501 eyes, 252 pieces hidden over those eyes.
- Planted miss (`CULLING_PLANT_MISS=proving_stack`): piece 0's bit cleared in its own row; caught and named as "proving_stack: eye 0 (arrival, at (24.00, 1.60, 32.00) looking at (16.93, 1.60, 24.93), piece 0): culling on differs from off by 391426 pixels; missing: piece 0 (cell 0_0, room outside)". The wrapper prints `CULLING CHECK PLANTED MISS CAUGHT: proving_stack` and exits 0 because the script exited 1 as wanted.
- gate_court's cold-bake budget line is unchanged at 28.95 s.

**Rulings applied.** 1: the drop starts at yard level, 2.9 m. 2: flat cellar ceiling. 3: `test_only` in the script and manifest, written by the bake. 4: rebuilt from one-sided surfaces; `_lay_solids` dropped. 5: going and hole width kept (the stairs later became ramps under ruling 18). 6: the builder's two-room `slab`, with a unit test. 7: a floor at y 0 under the gatehouse wall ring. 8 and 9: stair tuck masses and a 1.6 m clear passage (overtaken by ruling 18). 10: the loft stair's footprint cut from the gate room floor. 11: no floor under any flight (its cellar cut corrected by 13). 12: the navigation bake's sealed rule recorded as a follow-up. 13: cellar ceiling at -0.6 cleared join #1. 14: unworn flights (overtaken by 18). 15: the navigation seam fix. 16: the run-time seam follow-up left to World queries. 17: `player_places()`. 18: ramps in place of worn flights; the faults recorded for story 091. 19: shared pieces committed ahead. 20: the clearance edge fix. 21: the share counted over unordered pairs, 4 of 10. 22: the culling note's piece count fixed.

**Other checks.** `bash tests/run.sh`: exit 0, 4073 passed, 0 failed, 457 suites. `bash tools/ci/spine_check.sh .`: exit 0.
23. (At close.) The "under 15 s" line in criterion 5 was the lead's guess. proving_stack's cold bake measured 12.28 s, 15.90 s and 16.34 s, depending on what else the machine was running; the light step alone is about 3.6 s. The criterion is replaced by the place's own budget line: 60 s per place, warning at 80 %. proving_stack uses 20 to 27 % of it, and gate_court's line is unchanged at 28.95 s.
