# Story 014: A part is baked where it stands as its own scene and shape with its id, left out of the cell, in one of two styles

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

Decision 8 and ADR-0010 Decision 6: `part(id, kind, shades, travels)` and `end_part()`; mover style casts the engine's shadow and is left out of the bake's rays, baked style shades the bake and casts none; its collision is a concave shape in its own space with `part_id` metadata, or a simpler shape that passes the 0.02 m check.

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

- [x] **GIVEN** a part between `part` and `end_part`, **THEN** its triangles are in none of the cell's mesh, collision or navigation, and it has `parts/<file>.scn` and `.shape.res` with `<file>` the id with `/` as `__` (two ids giving one name fail).
- [x] **GIVEN** a mover part and a baked part, **THEN** cast shadow is ON and OFF; a travelling part has 0 in `CUSTOM0.gba`, the instance-uniform shader variant and a `start_room` in the manifest.
- [x] **GIVEN** the shape made a server static body, **THEN** rays from six sides hit it in the same call, `rid` gives the id, and after `body_set_state` a ray hits it at its new place; a simpler shape 0.05 m too small fails the bake.
- [x] **GIVEN** a part face of a `cannot_stand` or `wade` kind, **THEN** the bake fails.

---

## Implementation Notes

- The loader's body creation is World structure's; the test builds the body as ADR-0001's snippet does.

---

## Out of Scope

- What moves it: stories 050 to 054.

---

## Files

- `tools/place/bake/part_bake.gd`
- `tests/integration/places/place_parts_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_parts_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-14, Godot 4.7.2 headless. `bash tests/run.sh place_parts`: 10 passed, 0 failed. `bash tests/run.sh places`: 180 passed, 16 suites. `bash tests/run.sh world`: 563 passed, 62 suites. `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0; `part_id_check.sh` 0 refused.

**Files**: `tools/place/bake/part_bake.gd` (new, `PlacePartBake`); `tools/place/bake/place_bake.gd` (`ORDER` and `steps()` gain `part_shapes` after `nav` and `parts` after `cells`; `write_outputs` saves the parts and refuses a part with no files through the new `check_part_files`); `tools/place/bake/place_bake_steps.gd` (`StepPartShapes`, `StepParts`); `src/world/place_data/place_part.gd` (`local_box`; `rest_transform` documented); `src/world/part_job.gd` (`add_part` gets `_part.local_box`); `src/world/load_place_task.gd` (the pathless-part skip and its comment clause removed); stale comments in `cell_writer.gd`, `collision_bake.gd`; `tests/integration/places/place_parts_test.gd` (new, 10 tests); `tests/integration/world/baked_place_load_test.gd` (the pathless test now expects `sys.loading.file_failed`; new `test_the_baked_courts_part_is_entered_with_its_box`); fixtures `tests/fixtures/places/fixture_court/place.gd` (`cage_ground()`, `cage_shades()`, `cage_travels()`), `place_cage_baked.gd`, `place_cage_wade.gd` (new).

**Built**: `part_shapes` runs after `nav` (the story 013b test keeps `nav` right after `collision`). The mesh there is still step 5's, so each part's shape comes from the same triangles as the cells' collision. `parts` runs after `cells`, and its materials go into the cells' `PlaceMaterialsStore`, so a staying part names `materials/<shader>.tres`. The fixture cage stands at (31, 0, -1) with box (-1, 0, -1) to (1, 2.5, 1).

- Seen failing (tests first): with no class, the suite did not load (`Could not find type "PlacePartBake"`). With the class present and the steps not yet wired: 5 passed, 5 failed (`line 83: its scene's path expected ".../parts/lift__east__cage.scn", got ""`; `line 178: both scenes draw`; `line 263: the bake fails expected 1, got 0`; `.scn written`; and the simpler-shape check failing the same box, see below). World structure, before `src/world` was edited: `line 134: ... expected &"sys.loading.file_failed", got &""` and `line 152: entered through add_part with its box expected AABB(-1, 0, -1, 2, 2.5, 2), got AABB(0, 0, 0, 0, 0, 0)`.
- That run also found a fault in the check: the same box failed it, `2 of 2800 rays ... first: a ray from (1.10, 0.25, 0.75): 2.100 against 0.100 m`. The grid's middle points ran down the diagonals of the box call's 0.5 m rows, and Jolt's ray passed between two triangles. Each grid point now sits `GRID_AT` (0.43) of the way into its share.
- The first passing run then failed byte equality across two bakes: `.scn: the same size expected 10994, got 10993`. The files name their own output folder, so two folders give different bytes. The test now compares the shape's faces, the rest transform, the box, the kind runs and every mesh channel.
- Deliberate break 1: the refused-kind check turned off in `_shape`. `test_a_part_face_of_a_wade_or_cannot_stand_kind_fails_naming_the_part_and_the_call` failed (`line 263: wade: one fault: [] expected 1, got 0`), and so did `test_the_bake_fails_a_part_built_on_wade_ground` (`line 274: the bake fails expected 1, got 0`). Restored.
- Deliberate break 2: mover shadow OFF and no travelling variant. `test_a_mover_casts_and_a_baked_travelling_part_does_not_with_0_haze_the_travels_shader_and_its_start_room` failed (`line 191: a mover casts: room_0_spatial_env_baked expected 1, got 0`; `line 201: the variant's material expected ".../parts/materials/spatial_env_baked__travels.tres", got ".../materials/spatial_env_baked.tres"`). Restored: 10 passed.

Lead rulings needed:
- Lead ruling needed: a part with no triangle that collides (a glow card alone) now fails the bake ("a part needs its own body"), since the loader makes a body for every part. The other choice is a body-less part, which `PartJob` does not support.
- Lead ruling needed: a simpler shape is one `Shape3D` in the part's frame (`PartJob` takes one shape), and only a part with one ground kind may have one. Its `ground_face_ends` is `[1 << 30]`, one run over every face. How `GroundKinds` reads `face_index` on a convex shape under Jolt has not been measured.
- Lead ruling needed: a travelling part's surfaces also put the base shader's material into the shared store (unused by that part); harmless, one file per shader at most.
- Lead ruling needed: ADR-0001's Key Interfaces `PlacePart` row should gain `local_box: AABB`, and Decision 8 should say what `rest_transform` is (the box's bottom centre, no turn), for the owed ADR-0001 amendment.

---

## Lead rulings (2026-12-14, before build)

Every default the first builder proposed is ruled as written:
1. A part's `rest_transform` is a pure translation to the bottom centre of its box (identity basis); scene and shape are written relative to it.
2. `PlacePart` gains `local_box: AABB`, the part's box in its own frame.
3. This story also edits World structure: `part_job.gd`'s `MOVE_AND_PROBE` passes `_part.local_box` to `registrar.add_part`; `load_place_task.gd` drops the pathless-part skip and its class-comment clause; `baked_place_load_test.gd`'s pathless-part test becomes a check that such a part fails the load with `sys.loading.file_failed`.
4. The travelling-part shader: the part bake derives it from period rendering's shader with `HAZE_FROM_VERTEX` replaced by `HAZE_FROM_INSTANCE`, saved as `<out>/parts/materials/<shader>__travels.gdshader` with its `.tres`.
5. A simpler shape: `PlacePartBake` runs the six-side check (0.1 m rays, a 0.4 by 1.8 m cylinder cast on a 0.5 m grid) whenever one is given; a test hands one in; until a builder call exists every part keeps its full concave shape.
6. `PART_SHAPE_TOLERANCE` (0.02 m) is a constant in `part_bake.gd` citing ADR-0001 Decision 8, for now.
7. Files edited beyond the story's list: `place_bake.gd`, `place_bake_steps.gd` (steps `part_shapes` after `collision`, `parts` after `cells`), `place_part.gd`, and the stale comments in `cell_writer.gd` and `collision_bake.gd`.
8. The kind check reuses `PlaceNavBake.refused_kinds(...)` and fails naming the part id and the builder call.

## Dependencies

- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-011-cells-written-and-packed.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Unlocks: `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-020-layers-folds-and-joins.md`, `story-046-gates-portcullis-drawbridge-geometry.md`, `story-050-lifts-doors-rotating-bridges.md`, `story-052-puzzle-declaration-in-the-place-script.md`

## Lead rulings (2026-12-14)

1. This story also finishes story 013c's ridden-top criterion: the rule-25 report names a carrying part whose top holds no 1.6 m disc. It also adds the gap reach of 4.5 m from a part. Story 013c then moves to Complete.

## Lead ruling (2026-12-14, from world-structure story 012)

Until this story, the bake writes parts with empty `shape_path` and `scene_path`, and `LoadPlaceTask.begin()` leaves such a part out with a warning. This story writes every part's files, makes the bake refuse a part with no paths, and removes that skip (with its test in `tests/integration/world/baked_place_load_test.gd` turned to expect the refusal at bake time).

## Lead rulings (2026-12-14, after build)

1. A part with no colliding triangle fails the bake ("a part needs its own body"). Accepted: `PartJob` makes a body for every part, and a glow card alone belongs in the cells.
2. A simpler shape is one `Shape3D` in the part's frame, allowed only on a part with one ground kind, with `ground_face_ends = [1 << 30]`. Accepted. How `GroundKinds` reads `face_index` on a convex shape under Jolt is owed as a measurement in ADR-0010's next revision; until it is measured, no shipped place uses a simpler shape on a part the party stands on.
3. The unused base-shader material a travelling part leaves in the shared store is accepted (one file per shader at most).
4. ADR-0001's Key Interfaces `PlacePart` row gains `local_box: AABB`, and Decision 8 says `rest_transform` is the box's bottom centre with no turn. Both go in the owed ADR-0001 amendment.
5. The midpoint-diagonal ray slip found by the simpler-shape check (fixed with `GRID_AT` 0.43) is a Jolt behaviour worth keeping: it is noted for the same ADR-0010 revision.

Status: Complete.
