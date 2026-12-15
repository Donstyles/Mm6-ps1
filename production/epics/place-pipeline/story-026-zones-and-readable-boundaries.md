# Story 026: An area's parts are zones with declared boundaries, every boundary has a treatment, and a zone leaks only through its thresholds

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

Large outdoor areas with clear parts: `zone(name, mark_polygon)` and `boundary(zone_a, zone_b, treatment)` with treatments `cliff_lip`, `wall`, `tree_line`, `water` and `threshold` (a gap of at least 3 m, the round arch or the gap in the trees, art bible: the threshold shapes). The bake checks them on the navigation meshes.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a border segment with no treatment, **THEN** the bake fails naming zone and segment.
- [x] **GIVEN** a flood fill on the `small` class from a zone's centre with every threshold counted shut, **THEN** it does not leave the zone; opened, it reaches exactly the zones the thresholds join.
- [x] **GIVEN** a threshold narrower than 3 m, **THEN** the bake fails naming it; the report lists every zone, its area and its thresholds.

---

## Implementation Notes

- The look of each treatment comes from the kit pieces (walls, cliffs, trees); this story is the check.

---

## Out of Scope

- None.

---

## Files

- `tools/place/terrain/zones.gd`
- `tests/unit/places/terrain_zones_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/terrain_zones_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: terrain_zones_test.gd (9 tests), zone_proving_test.gd (3, one a real bake), kit_open_edges_test.gd (13), new gap tests in place_world_measure_test.gd; full run 4,267 passed, 0 failed; bake_all 4 of 4; picture and culling checks passed

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-024-terrain-mesh-cliffs-ground-kinds.md`
- Unlocks: `story-053-puzzle-solvable-and-never-stuck.md`, `story-057-town-layout-generator.md`

## Lead rulings (2026-12-15, at start)

1. **Zones and boundaries are builder calls on layout marks.** `builder.zone(name, polygon)` takes a polygon from the layout (a closed line); `builder.boundary(zone_a, zone_b, treatment, line)` takes a layout line lying along the two zones' shared border (within a knob's tolerance) and gives that stretch its treatment. Every stretch of every border two zones share must be covered by exactly one boundary; a zone's edge on nothing (the area's own edge) needs none, since the rim (story 024) or the cell's walls close it.
2. **Treatments are checked, not drawn.** `cliff_lip`, `wall`, `tree_line` and `water` must stop the `small` class: the check is the flood fill, not the treatment's name. A `threshold`'s width is its line's length, at least `threshold_width` (3 m, a knob).
3. **The check is a bake step after navigation.** It floods the `small` navigation mesh from the point nearest each zone's centre, with every navigation polygon a threshold crosses counted shut, and fails naming the zone if any reached polygon's middle lies outside the zone beyond the tolerance. Opened, the flood must reach exactly the zones the thresholds join. The step's logic takes the navigation graph as an argument, so the unit tests run on a small fake graph without a bake.
4. **The report** lists every zone with its area in square metres and its thresholds (name, width, the zone across).
5. **A baked proof.** At least one test-only place declares zones and bakes through the real steps: prefer adding zones to `terrain_proving` (its scarp can be a `cliff_lip`) if its ground fits, else a small new test-only fixture built from kit walls and an arched gap. Keep the extra bake time small.
6. Knobs (border tolerance, `threshold_width`) live in `tools/place/data/`, in a new or the nearest existing knob file.
7. **The baked proof is a new test-only fixture, `zone_proving`.** `terrain_proving` does not fit: its scarp's ends are open, so a zone behind it leaks around them, and its ridge crest straddles any border along it. The fixture is one cell: a flat floor, kit outer walls, and a cross wall with a round arch at least 3 m wide. Zones west and east; boundaries `wall`, `threshold`, `wall` along the cross wall.
8. **The kit cracks, and that is fixed first.** The first bake of `zone_proving` stopped at the open-edge check with 176 cracks. They are all in `PlaceKitAshlarWall`'s (`AshlarWall`) own stones: 108 on the cross wall's face along the course lines beside the arch, with a neighbour's vertex 0.0000 to 0.0004 m off the edge, and 68 on the outer walls at 0.0200 m. No baked place had used a kit wall before, and the kit's tests never ran `PlaceOpenEdges`. Ruling 7 stands; the fixture stays on kit walls. The fix belongs to the kit (stories 041 to 047): every kit piece is built alone, and the kit's walls are built in the joins a place uses (corner, abutting end, arched opening), and each runs through weld and `PlaceOpenEdges` in a test, with no crack. It is committed on its own as a fix before this story closes.
9. **A gap is listed only where a body could stand at it.** After the crack fix, `zone_proving` failed `world_measure` with 5 narrow gaps, 1.4 to 3.0 m up, between the beds of stones in their joint slots where two kit walls meet (an L corner, a T, the arch ring beside dressed courses) and one broken wall top. No body fits on any of them, and none is reached. `PlaceRule25Report.gaps` took every walkable open edge with no test that a body could stand there. From now on `world_measure` lists a gap only when at least one of its two sides is standing ground: a standing sample (the check's own, with the body fitting) lies within one `sample_step` across and `step_height` up or down of that side's edge. Story 024's kit gap between stone floors, and every gap beside a walkway or a floor, is still listed; a test proves a gap between two ledges too narrow for the body is not.
   - **Narrowed (A2):** the side the search starts from must be standing ground. A gap matters to a body standing at its edge and looking across, and every such gap is found from that side. The last line on `zone_proving` (a face stone's top in its joint slot on the south wall, 0.45 m from the east wall's top) started from the joint slot, where no body stands; from the east wall's top no gap is found.
   - **And the way must be clear:** the standing sample counts only if the way from it to the edge is open (across, over the higher of the two, then down to the edge). Without it a wall top standing 0.33 m straight over a joint-slot face stone made the slot's gap count.
10. **The light faults at kit joins are the kit's, fixed in the kit.** With world_measure clear, the fixture's light step listed 18 faces whose corners are all buried but whose middle is not: the cross wall's end faces against the north and south walls' inner faces (seen through the 25 mm joint slots between those walls' stones), and mortar-core tops that reach into a joint slot under a course (y 2.705 on the south wall, y 5.23 in the cross wall). Each would draw a black patch in a joint. The fix is geometry, never the light check: a wall laid against another's face runs its end into that wall far enough that no joint slot shows it (the kit's join, used by the fixture), and core blocks stop short of the joint slots of the courses round them. `kit_open_edges_test`'s joins gain the light check too, if it runs without a full bake.
11. **Joins, as built and still to build.**
   - **Accepted:** `AshlarWall` takes `abut_start` / `abut_end` (with `abut_thick`): an abutting end runs to the met wall's centreline, its length and openings still measured from the face it meets. L corners stay flush, since running one in laid two faces in one plane and cracked.
   - **Accepted in place of "stop short":** the core seals the bottom of a through joint, so it cannot stop short; instead it is cut at the middle of every top-course joint, so the mortar seen down a joint has open, lit corners of its own.
   - **To build: a bonded T.** A wall met by another's end takes the meeting positions (`abutted: [{at, thick}]`) and lays no vertical joint within the abutting wall's width plus a margin in any course, as masonry bonds a T. This clears the last light faults of `kit_open_edges_test`'s end-to-face join (a field stone's face or a joint's side inside the abutting wall's footprint). The fixture's cross wall passes its `abutted` positions to the north and south walls.
12. **A gap is listed only from reached ground.** Ruling 9's "standing" still let a 0.17 m gap between two broken wall tops at a corner (2.71 and 2.55 m up, wide enough for a body, reached by nothing) count. A gap matters where the party can be, and with `both_ways` every gap beside reached ground is found from that side. So the near side must be reached ground, by the same within-a-sample-step, clear-way test. Known limit, as story 016 ruling 3 already says for risers: ground reached only by riding a part is not reached here.

## Lead rulings (2026-12-15, at close)

13. **Done.** `zone_proving` bakes OK in 20.9 s: two zones of 96 m2 joined by the 3.2 m arch, the small flood over 16 polygons, 0 breaks of rule 25, no light or open-edge fault. The zones step takes 0.001 s.
14. **What the story found beyond zones.** It was the first bake of kit masonry. The kit cracked (fixed, d246664), the gap check listed ground no one could reach (rulings 9 and 12), and kit joins showed buried faces through joints (ruling 11: abutting ends, core cuts, a bonded T). The kit's joins now have their own crack and light tests.
15. **Follow-ups.** An abutted span inside a corner stone's or pier's narrow joint range is not refused (every use today is mid-wall). A terrace on seeds 23 and 99 has 2 cracks where its stair meets a wall foot. The kit_arch refusal assertion was fixed and passes, but was not seen failing again after the fix.
