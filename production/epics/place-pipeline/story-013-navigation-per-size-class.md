# Story 013: One navigation mesh per cell and size class reaches the cell's edge and joins its neighbour's, and the bake reports rule 25's faults

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Decision 15: classes from `world_nav_classes.json` (world-queries story 029, owed; if it is not built the data file is made from its schema here), `cell_size` and `cell_height` exact binary fractions, the border rule (`filter_baking_aabb` and `border_size` of radius plus one `cell_size`), the floor-has-collision check, and the rule-25 mesh reported only.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation; ADR-0008: Scene management and area loading
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0008 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a flat floor across two cells, **THEN** for every class each mesh reaches its square's edge within one `cell_size`, and a path is found across the border on one map.
- [x] **GIVEN** a slope and a 0.375 m step across a border, **THEN** the path is found; a class figure that is not a whole number of 0.125 steps fails the bake.
- [x] **GIVEN** a polygon with no collision within 0.5 m below, **THEN** the bake fails naming cell, class and map square.
- [x] **GIVEN** a 0.9 m passage, a 0.5 m riser and a 45 degree slope, **THEN** the report lists each; an arrival point on a part, on a `cannot_stand` kind or without room for a 0.4 by 1.8 m cylinder fails the bake.

---

## Implementation Notes

- The border rule across a slope and a step is not measured yet (ADR-0001 Validation); this story measures it and records the figures.

---

## Out of Scope

- Deep water exclusion (027); links between layers (020).

---

## Files

- `tools/place/bake/nav_bake.gd, rule25_report.gd`
- `tests/integration/places/place_nav_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_nav_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Passing, 2026-12-13, Godot 4.7.2 headless (`--fixed-fps 60`, Jolt)

Files: `tools/place/bake/nav_bake.gd` (`PlaceNavBake`), `tools/place/bake/rule25_report.gd` (`PlaceRule25Report`), `tools/place/data/place_nav_knobs.json` (stand-in classes, see ruling 1), `tests/integration/places/place_nav_test.gd` (8 tests).

- Seen failing (test written first): `BROKEN res://tests/integration/places/place_nav_test.gd: the suite does not load` (`PlaceNavBake` and `PlaceRule25Report` not yet declared); exit 3. First run with the code: 5 passed, 3 failed (path ends read 0.25 m above the floor; the floor check failed the 0.375 m step; a false passage on floor sealed under a solid box), each fixed as below.
- Deliberate break 1: `bake_cell`'s `var border: float = nav_class.agent_radius + cell_size` changed to `0.0` (each cell baked alone). The flat-floor test failed for every class: `small: the west mesh reaches x = 16 within one cell_size (to 15.625)`, east from 16.375; medium 15.375 / 16.625; large 15.0 / 17.0; huge 14.5 / 17.5 (each exactly `agent_radius` short), and no path crossed. Restored: 8 passed.
- Deliberate break 2: `PlaceRule25Report._passages` without the `_under_solid` skip. The rule-25 test failed: `line 172: one passage: the floor sealed under the platform is none` (7 passed, 1 failed). Restored: 8 passed.
- `bash tests/run.sh places`: 163 passed, 0 failed, 14 suites. `bash tools/ci/spine_check.sh .`: exit 0. `bash tools/ci/part_id_check.sh`: 0 refused.
- No retained frame: no criterion names one; all four criteria are headless.

Measured (Implementation Notes asked for the border rule across a slope and a step), cell_size = cell_height = 0.125, place cell 16 m:
- Flat floor across x = 16: every class's mesh reaches x = 16 within 0.125 on both sides; at the real edge x = 0 it stops `agent_radius` short (within 0.125). A path from (12, 0, 4) to (20, 0, 4) crosses on one map for all four classes.
- The mesh stands 0.25 m (two `cell_height`) above the floor: path points at y 0.25 on a floor at 0.
- 14 degree slope across x = 16 (y 0 at x 12 to y 2 at x 20): every class's path crosses at (16.0, 1.25, 4.0), the floor there at 1.0.
- 0.375 m step at x = 16: every class's path goes (15.26 to 15.29, 0.25) then (16.0, 0.625) to the goal. The mesh drapes over the step: a corner at x 15.99 stands at y 0.62 over the lower floor at 0, so ADR-0001's "0.5 m below" floor ray misses it (ruling 2).
- Rule-25 fixture report: `slope 45.0 degrees, over 40.0: quad #2`, `riser 0.50 m, over 0.4 m: box #3`, `passage under 1.0 by 2.0 m at (4.12, 0.00, 4.88): 0.90 m wide, 2.00 m high`; the 3 m walls give no riser; the rule-25 mesh has 44 triangles.

Lead rulings needed (each was chosen to keep going):
- Lead ruling needed: 1. `assets/data/world/world_nav_classes.json` does not exist (world-queries story 029 not built), and a file there needs a Schema in `src/app/boot_stages.gd`, which this builder may not edit. Chosen: the bake reads ADR-0010 Decision 12's four classes and the nav `cell_size` and `cell_height` from `tools/place/data/place_nav_knobs.json`. When 029 ships the world file, `PlaceNavBake` should take its classes from it (the cell figures stay bake-only), and `PlaceManifest.nav_classes` is copied from it.
- Lead ruling needed: 2. The floor check's depth. ADR-0001 says a hit within 0.5 m below, from 0.25 m above. Because the mesh stands 0.25 m above the floor and drapes over a step the class may climb, that fails every 0.375 m step (measured). Chosen: within 0.5 m plus the class's `agent_max_climb` (0.875 m for every shipped class). The no-collision test still fails 12 m from any floor.
- Lead ruling needed: 3. Which triangles navigation is baked from. ADR-0001 says "the cell's ground builder triangles". Chosen: every builder triangle that collides (`PlaceCollisionBake.collides`: solid, no sprite, no part), so walls and ceilings bound the mesh and its headroom. Never the haze or `s` cut triangles.
- Lead ruling needed: 4. "Map square" in the floor fault. Chosen: the place square holding the failing point, which in the border band may be the neighbour's. It is named apart from the cell whose mesh it is.
- Lead ruling needed: 5. How rule 25's faults are found (ADR-0001 gives no method). Passages: walkable ground sampled every 0.25 m, kept when on a floor mesh (radius one `cell_size`, height 0.375 m), joined by shared edges to floor the rule-25 mesh covers, not under an up-facing triangle and off the rule-25 mesh, then measured by rays (width over four axes at 0.45, 1.0 and 1.75 m; ceiling up to 2.0 m). Touching samples make one passage. Risers: walkable ground either side of a steep face's top edge, with a drop over 0.4 m and under 2.0 m, one line per builder call. Slopes: collision faces with normal y between 0.5 and cos 40 degrees.
- Lead ruling needed: 6. Arrival kinds. The story names `cannot_stand` and ADR-0001 says `cannot_stand` or `wade`. Chosen: `check_arrivals` takes the refused kinds from its caller, documented as both. The 0.4 by 1.8 m cylinder is tested 0.05 m above the arrival's ground.
- Lead ruling needed: 7. Wiring into the bake. A `StepNav` in `PlaceBake.ORDER` and `steps()`, writing each mesh to `PlaceCell.nav_paths`, `PlaceManifest.nav_classes` and the report lines into `BakeReport`, with arrivals from the layout's placements. None of this is done here: `place_bake.gd`, `place_bake_steps.gd` and `cell_writer.gd` are outside this story's file list. Proposed for story 015, or a 013b.
- Lead ruling needed: 8. ADR-0001's other rule-25 items are out of this story's criteria and are not built: gap candidates, a ridden top holding no 1.6 m disc, and walkable faces with no kind.
- Lead ruling needed: 9. The engine meshes floor sealed inside a closed solid when there is headroom for the class. This was seen under a 0.5 m platform for the floor mesh. The report skips such floor; the class meshes keep it as unreachable islands. Should the bake drop polygons under an up-facing collision triangle from the class meshes?

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Unlocks: `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-021-room-visibility-table.md`, `story-024-terrain-mesh-cliffs-ground-kinds.md`, `story-026-zones-and-readable-boundaries.md`, `story-027-water-ponds-rivers-deep-water.md`, `story-043-stairs-switchbacks-terraces-retaining-walls.md`

## Lead rulings (2026-12-14)

1. Classes come from `tools/place/data/place_nav_knobs.json` until world-queries story 029 ships `assets/data/world/world_nav_classes.json`. Then `PlaceNavBake` takes its classes from that file, the cell figures stay bake-only, and `PlaceManifest.nav_classes` is copied from it.
2. The floor check accepts a hit within 0.5 m plus the class's `agent_max_climb`, because the mesh drapes over a step the class may climb (measured). The technical director brings ADR-0001's wording to this in its next revision.
3. Navigation is baked from every builder triangle that collides (`PlaceCollisionBake.collides`), never from haze or `s` cut triangles. Accepted.
4. The floor fault names the place square holding the failing point, apart from the cell whose mesh it is. Accepted.
5. The method for finding rule-25 faults (passages, risers, slopes) is accepted as built and becomes the documented method.
6. `check_arrivals` refuses both `cannot_stand` and `wade`; the caller passes them. Accepted.
7. Wiring `StepNav` into the bake is story 013b.
8. The other rule-25 items (gap candidates, a ridden top holding no 1.6 m disc, walkable faces with no kind) are story 013c.
9. Yes. The class meshes drop every polygon that lies under an up-facing collision triangle within the class's height. Such floor is sealed in a solid, and a nearest-point query could otherwise put a creature inside it. Story 013b does it.
