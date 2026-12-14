# Story 017: `gate_court`, a small real place, is baked, loaded through World structure's path and walked from its arrival, through its gate and up its stair, with a creature's path across a cell border

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

**The first playable milestone.** A real, kept place: a walled court about 40 by 30 m on rolling ground that straddles a cell border (x = 64 m), an arch gate with a mover part (`gate_court/gate/main`), a 14-step stair to a rampart walkway with a parapet, an arrival `gate_court/arrival/road`, an open-air room and a gate passage room, one lit window baked into the light. It uses only the builder's calls so far; later kits grow it. The place's working name and role (the first threshold of the sanctuary road) are the level designer's to change before saves exist.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0008: Scene management and area loading; ADR-0010: Collision, bodies and navigation; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0008: A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0008 2026-12-13; ADR-0010 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** `assets/places/gate_court/layout.tscn`, `ids.txt` and `tools/places/gate_court/place.gd`, **WHEN** `bake_place` runs, **THEN** it exits 0 with no warning not listed in the story's notes, and the manifest holds 2 cells, chunks, 4 nav meshes per cell, a probe per cell, 1 part, 2 rooms, 1 opening and the arrival.
- [x] **GIVEN** the baked place and World structure's harness (`PlaceCatalog`, `ThreadedPlaceFiles` or `MemoryPlaceFiles`, `LoadPlaceTask`), **WHEN** it loads, **THEN** every cell is `QUERYABLE`, every probe passes, navigation is ready for all four classes and `place_loaded` is announced.
- [x] **GIVEN** a scripted walker from the arrival (`CylinderWalker` when built, else the harness walker over `WorldQuery` sweep and `ground_at`), **THEN** it is stopped by the shut gate, passes when the test's `PartMover` opens it, climbs the stair, reaches the walkway's end, and reads `stone` and `earth` footfalls from `GroundKinds`.
- [x] **GIVEN** a walk off the walkway edge, **THEN** the fall height measured is the visible height within 0.05 m.
- [x] **GIVEN** a `small`-class path from the court to the stair's foot across x = 64 m, **THEN** the nav query answers `REACHED`.
- [x] **GIVEN** the place drawn at 960 by 540 from the arrival eye, **THEN** a frame is retained in `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/` (a run, not a parse check).

---

## Implementation Notes

- Waits on stories that do not exist yet in other epics: World structure's `PlaceRoot`, `LoadPlaceTask`, `CellStates`, `NavMaps`, `PlaceCatalog` and a files adapter (the epic has no story files; write them with `/create-stories world-structure-and-loading`, they read story 001's classes), and world-queries stories 008 to 013, 029 and `CylinderWalker` (016 owed). Until then the walk runs on this story's own harness over those queries.
- Lead ruling needed: if the loader stories are not written when this one is reached, the technical director names which epic builds the real-file loader; the default is World structure's.

---

## Out of Scope

- The owner walking it with the party view: Party movement's epic (not yet written).

---

## Files

- `assets/places/gate_court/layout.tscn, ids.txt`
- `tools/places/gate_court/place.gd`
- `tests/integration/places/gate_court_walk_test.gd`
- `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/gate_court_walk_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-14, Godot 4.7.2. `bash tests/run.sh gate_court_walk`: 5 passed, 0 failed, exit 0 (about 60 s; the first test bakes the place once in a second engine process, the rest read that bake). `bash tests/run.sh places`: 218 passed, 19 suites, exit 0. `bash tests/run.sh world`: 601 passed, 66 suites, exit 0. `bash tests/run.sh world_query`: 342 passed, 34 suites, exit 0. `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0; `part_id_check.sh` 0 refused. `bash tests/run.sh place_` not run (known exit 3 from story 016 ruling 9; `place_bake.gd` not touched).

**The place.** `gate_court` (working name): the first threshold of the sanctuary road, an original walled court 40 by 30 m (x 44 to 84, z 16 to 46) on a low rise of rolling ground, straddling x = 64. The earth road climbs from the west, over grass that rolls by `grain` (seeded by `seed_for`) and falls away 5 cm a metre from the walls, to a squat gatehouse (6 by 12 m, 9.5 m high) in the west wall. A 4 m round-arched passage runs through it, closed 1 m in from its outer mouth by a timber portcullis with a stepped head (the mover `gate_court/gate/main`, lifted to open). Inside, a stone-paved court; against the north wall a 14-tread stair (0.3 m risers, 0.5 m treads, 2 m wide) climbs east to the rampart walkway on top of that wall (4.2 m up, 2.5 m wide behind a 1.1 m parapet), which ends at the east wall. The curtain walls stand 5.3 m. One window high on the gatehouse's court face is a glowing pane. Rooms: `outside` (the open air) and `gate_passage`; one opening at the passage's outer mouth, its door the portcullis. Every position is a layout mark (`court_sw`, `court_ne`, `gate`, `stair_foot`, `window`, `ground_sw`, `ground_ne`, the `road` line, the `arrival` placement) and every size a knob (17 knobs, sun yaw 225, pitch 30); the script holds no position.

**Bake** (`godot --headless --path . -s res://tools/bake_all.gd`): exit 0, `'gate_court' baked in 17.9 s`. 28,192 builder triangles; 2 cells (`0_0` 20,458 and `1_0` 23,443 triangles drawn); 41,341 collision triangles in 24 chunks (largest 2,318); 2 probes; 4 nav meshes a cell (small 544, medium 524, large 507, huge 453 triangles); 1 part (574 triangles); 2 rooms, 1 opening, 1 placement (the arrival, snapped 0.27 m down); `fall_out_height` -7.369 m; 1.49 MB of cells. The map is kept beside the frame (story 015 ruling 9).

**Warnings the bake prints, each accepted here** (criterion 1's list; the test fails on any other):
- `shadow tones: shadow_keep: the ratio's spread over open ground is 0.3930, over 0.02`: the ground's sun share varies over rolling ground and the walls' shade; story 018 (the look) owns the tone.
- `map: no benchmark route for 'gate_court' in res://assets/data/benchmark/benchmark_scenes.json`: no route file exists (see the lead rulings needed).

Report lines that are not warnings: 38 rule-25 risers (the stair's open side and the parapet's and walls' tops over the walkway, all real drops), 9 narrow passages (the wedges where the walls' warped feet meet the paving and the stair's side; none on the walked way), and the portcullis's ridden-top line (its 0.4 m top holds no 1.6 m disc; story 013c ruling 1 makes that advisory).

**Frame**: `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/01-arrival-eye-960x540.png`, drawn by `tests/integration/places/gate_court_first_frame.gd` under `xvfb-run` with `--rendering-driver opengl3` (Compatibility on Mesa llvmpipe), 960 by 540, from the arrival's feet plus 1.6 m, facing up the road to the gate; the baked cells and the part at rest, the manifest's haze, `shadow_keep` and sun. Looked at: the gatehouse and its arch with the portcullis in it, the curtain walls either side, the road rising over the rolling ground. It is pale and flat (no texture yet, strong haze), with small dark notches where the walls' warped feet meet the ground: story 018's to judge. `gate_court_map.png` and `stamp.txt` are beside it.

**Files**: new `assets/places/gate_court/layout.tscn` (written once through the engine's saver by a throwaway maker, not kept: the owner edits the layout from now on), `assets/places/gate_court/ids.txt`, `tools/places/gate_court/place.gd`, `tests/integration/places/gate_court_walk_test.gd` (5 tests), `tests/integration/places/gate_court_first_frame.gd` (the frame, not a suite), `tools/place/bake/flat_index.gd` (`PlaceFlatIndex`); changed `tools/place/bake/rule25_report.gd`, `tools/place/data/place_run_knobs.json` (`bake_limit_seconds` 600 to 180), `.gitignore` (`assets/baked/`), `.github/workflows/tests.yml` (a bake step before the suite).

**Fix the bake needed** (`tools/place/`): the rule-25 passage search took 270 s of a 290 s bake. Each of about 100,000 samples searched every polygon of two navigation meshes (`_polygon_at`, rebuilding each outline) and every builder triangle (`_under_solid`). `PlaceFlatIndex` puts polygons and colliding triangles in 4 m plan squares, read in their own order, so the first match is the same. The rule-25 lines are byte-identical before and after (compared on gate court's report), `place_nav` 14 passed, and the bake now takes 17.9 s (nav step 3.6 s).

**How the criteria are met**:
- The walk uses the party's `CylinderWalker` (`WalkerBodies.walker`) over the harness's `PhysicsWorldQuery`, whose ground kinds are the ledger's `GroundKinds`. The footfall kinds are the walker's ground hits as `GroundKinds` names them: FOOTFALL events are Movement's to emit (`walk_event.gd`), and Movement is not built.
- The walk reads the layout's own marks and knobs, so it follows a moved mark.
- No nav path query is built (no `ServerNavQuery`, no `REACHED` in `src/`). The small-class path is asked of the baked map through `NavigationServer3D.map_get_path`, after World structure has loaded and synced it. REACHED is read as the path ending at the target's nearest mesh point, with that point within 0.5 m of the stair's foot and the path crossing x = 64.
- The loader stories exist and ran: `PlaceCatalog.load_all`, `ThreadedPlaceFiles` (criterion 2), `MemoryPlaceFiles` (the walks), `LoadPlaceTask` in `PlaceHarness`. So story 017's "Lead ruling needed" on who builds the loader is moot.

- Seen failing (tests first): 0 passed, 5 failed, every test at `line 292: the bake failed (1) ... Error: build: no place script at res://tools/places/gate_court/place.gd`.
- First build runs found these faults: a room check on the gatehouse's foot under the passage (room box lowered to 0.3 m under the floor), the portcullis's sides on the room box's edge (box widened 0.25 m), and paving under the gatehouse in the passage's box (paving kept out from under the gatehouse). The arrival had no ground within 1 m below (mark lowered to the road). The walker could not climb 0.4 m treads straight on: with treads no deeper than its 0.4 m radius, its middle never reaches a tread before the next riser stops it. Treads are now 0.5 m, with the knob's least set to 0.45.
- Deliberate break 1: the gate built as a baked part (`builder.part(..., &"gate", true)`). `test_the_gate_court_bakes_with_exit_0_no_unlisted_warning_and_the_manifests_counts` failed: `line 119: the gate is a mover expected 0, got 1`. Restored.
- Deliberate break 2: `stair_tread` 0.4 in the layout. `test_the_walker_from_the_arrival_is_stopped_by_the_shut_gate_passes_it_opened_climbs_to_the_walkways_end` failed: `line 198: the stair is climbed: (69.99988, 0.0, 44.95258)`, `line 199: the stair's head is at the walkway expected 4.2 within 0.05, got 0.0000002682209`, and two more. Restored: 5 passed.
- Measured in passing: the shut gate stops the feet at the leaf's face less the 0.4 m radius within 0.1 m. The fall off the walkway's inner edge matches the visible height (walkway top less the paving below, by ray) within 0.05 m.

Lead rulings needed:
- Lead ruling needed: the export preset. `export_presets.cfg` does not exist and `.gitignore` ignores it, so `assets/baked/*/bake_mesh.res` could not be added to an export exclude filter. Whoever first writes the preset (devops-engineer, release checklist) adds the filter.
- Lead ruling needed: the benchmark route. Story 015 ruling 7 says the first place to get a route writes `assets/data/benchmark/benchmark_scenes.json`, which is outside this builder's folders. Proposed first row: `{"schema": 1, "rows": [{"place": "gate_court", "route": [[15, -1.27, 47.5], [27, 0, 35.5], [37, 0, 31], [46, 0, 31], [69, 0, 45], [76.7, 4.2, 45], [76.7, 4.2, 47.2], [83, 4.2, 47.2]]}]}`: the arrival, the road, the passage, the stair foot, the stair head and the walkway's end. Until then the no-route warning is listed as accepted.
- Lead ruling needed: the lit window is a plain `spatial_fx_glow` pane. The bake has no lamp or point-light call, so no light is baked into the stone around it. A builder `lamp(...)` that the light step bakes would be an ADR-0001 amendment.
- Lead ruling needed: the passage has two mouths but the story counts 1 opening, so only the outer mouth (the portcullis's) is an opening; the inner mouth onto the court has none. Both rooms take the place's haze colour, so no fade is missing today. A passage with its own haze would need the second opening, and the count would become 2.
- Lead ruling needed: CI bakes twice. The new CI step runs `bake_all.gd` (about 20 s) before the suite, and `gate_court_walk_test.gd` bakes its own copy into `user://` (about 20 s more) so it never depends on an earlier step. Reading `assets/baked/` in the test would save one bake but make the suite need a bake first.
- Lead ruling needed: `bake_limit_seconds` is 180 (gate court 17.9 s, ten times over). Larger places will need it raised, or set per place.
- Lead ruling needed: the frame is drawn by a script under `tests/integration/places/` (not a suite), with the manifest's globals written as `RenderBridge._write_manifest_globals` writes them, not through a held place in the bridge. A `tests/picture/` view of gate court with a kept picture is story 018's to add.
- Lead ruling needed: story 016's owner's loop (criterion 3) can now be run on gate court: open `assets/places/gate_court/layout.tscn`, move `stair_foot` or `window`, save, press **Bake this place**.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-001-place-data-classes-round-trip.md`
- Depends on: `production/epics/place-pipeline/story-002-builder-core-rooms-seeds-surfaces.md`
- Depends on: `production/epics/place-pipeline/story-003-builder-shape-calls.md`
- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Depends on: `production/epics/place-pipeline/story-006-weld-and-cut-at-cell-borders.md`
- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-008-light-and-sun-share-in-vertices.md`
- Depends on: `production/epics/place-pipeline/story-009-rooms-openings-and-light-layers.md`
- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-016-bake-commands-button-and-preview.md`
- Unlocks: `story-018-gate-court-look-signed-off.md`, `story-019-apply-marks-and-marking-mode.md`, `story-039-long-sight-budgets-measured.md`, `story-054-puzzle-state-drives-parts.md`, `story-058-hill-town-baked-and-walked.md`

## Lead ruling (2026-12-14, from story 016)

This story, the first to bake into `assets/baked/`, also adds `assets/baked/` to `.gitignore`, `assets/baked/*/bake_mesh.res` to the export exclude filter, and a CI step that runs `tools/bake_all.gd` before the tests (or, if the bake is too slow for CI, a ruling to commit gate court's baked output as a fixture instead). It retunes `bake_limit_seconds` from gate court's measured bake time.

## Lead rulings (2026-12-14, after build)

1. No export preset exists yet; whoever first writes `export_presets.cfg` (boot story 019, the exported Linux build) adds `assets/baked/*/bake_mesh.res` to its exclude filter. Boot 019 carries this.
2. The benchmark route proposed in this story is accepted; writing `assets/data/benchmark/benchmark_scenes.json` belongs to measuring-and-budgets, whose next story takes it. The no-route warning stays accepted until then.
3. The window is a glow pane with no baked light around it. A baked lamp call is an ADR-0001 amendment; story 018 (the look sign-off) decides whether gate court needs it.
4. One opening (the passage's outer mouth) is enough while both rooms share the place's haze. A passage with its own haze adds the second.
5. CI bakes twice (about 20 s each). Accepted: the walk test stays independent of the bake step.
6. `bake_limit_seconds` is 180 for now; a per-place limit comes with the first place that needs more.
7. Treads no deeper than the walker's radius cannot be climbed straight; `stair_tread` minimum 0.45 m is kept, and the level designer's place rules should say so (a note for the place-making guide).
8. The first frame was looked at by the lead: grey, untextured, heavy haze; the gatehouse, arch and walls read clearly. The look is story 018's.

Status: Complete.
