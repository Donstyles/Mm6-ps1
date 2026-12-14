# Story 015: Marks are set on the ground by a stated rule, the manifest is written, and the report lists moved marks, notes, ids, retired ids and the map

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

Decision 3's snapping (ray down from 0.25 m above, 3 m reach, first up-facing surface, report over 0.25 m), Decision 7's manifest and report, the placement checks (more than `creatures_awake_max` fails; `leash_range` over one cell warns) and the map picture from straight above with a lettered grid.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0013: Counts block now (1,000 draw calls, 300,000 primitives, 512 MB held place, 5 s load); times are proposals until the benchmark runs.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a placement 1.5 m above a floor with `snap` on, **THEN** it is set on the floor and the report names it; with `snap` off it stays; a mark sunk 0.1 m into a deck is set on the deck's top; nothing within 3 m fails naming the mark; the layout's bytes are unchanged.
- [x] **GIVEN** a baked fixture, **THEN** `manifest.res` holds snapped placements, `fall_out_height`, `ids_present`, `id_list`, source hashes and every field of ADR-0001's table, and the report lists moved marks, notes, ids, retired ids, triangles before and after cuts, per-cell size and time.
- [x] **GIVEN** 25 creature placements, **THEN** the bake fails; a `leash_range` over one `cell_size` warns.
- [x] **GIVEN** the map, **THEN** it is a PNG with a lettered grid, the marks drawn at their pixel positions (tested), and the place's benchmark route drawn or a warning that none exists.

---

## Implementation Notes

- The bake never writes a layout.

---

## Out of Scope

- Barring and rank 4 or 5 sight checks need the roster's data: Creature roster's stories.

---

## Files

- `tools/place/bake/snap.gd, manifest_writer.gd, map_picture.gd`
- `tests/integration/places/place_manifest_report_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_manifest_report_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [x] Created and passing, 2026-12-14, Godot 4.7.2 headless. `bash tests/run.sh place_manifest_report`: 18 passed, 0 failed, exit 0. `bash tests/run.sh places`: 200 passed, 17 suites, exit 0. `bash tests/run.sh world`: 596 passed, 66 suites, exit 0. `bash tests/run.sh place_`: 281 passed, 28 suites, but exit 3 from objects leaked at exit; the same run with this story's suite moved out also exits 3 (263 passed, 27 suites), so the leak was there before this story (a 029b builder is working on test-side leak holding in `place_bake_nav_step_test.gd`). `tools/ci/spine_check.sh .` and `render_check.sh .` exit 0; `part_id_check.sh` 0 refused.

**Files**: new `tools/place/bake/snap.gd` (`PlaceSnap`), `map_picture.gd` (`PlaceMapPicture`), `manifest_writer.gd` (`PlaceManifestWriter`), `placement_checks.gd` (`PlacePlacementChecks`), `mark_knobs.gd` (`PlaceMarkKnobs`), `tools/place/data/place_mark_knobs.json`; `tools/place/bake/place_bake.gd` (`snap` and `placement_checks` in `ORDER` and `steps()` after `part_shapes`; `manifest_of` now calls `PlaceManifestWriter.manifest_of`; `write_outputs` writes `map.png`); `tools/place/bake/place_bake_steps.gd` (`StepSnap`, `StepPlacementChecks`; `StepIds` lists each id and each retired id; `StepCells` gives each cell's triangles and time); `tests/integration/places/place_manifest_report_test.gd` (new, 18 tests); fixtures `tests/fixtures/places/make_fixture_court_marks.gd` with its output `fixture_court_marks/` (the old well 1.5 m up, two `plodder` creatures with leashes of 80 and 30 m) and `fixture_court_crowd/` (25 `plodder` creatures), each a `layout.tscn` and `ids.txt`, baked with the court's own `place.gd`.

**Built**: the snap uses one two-sided body of every solid, non-sprite triangle of the mesh after step 5 (cells' and parts' at rest, layer `1 << 23`), freed after the step. A hit's `face_index` names its builder triangle; a face with `facing().y <= 0` is passed and the ray cast on from 0.001 m below it, at most 64 times. The manifest gains `placements` (snapped, in the layout's order), `fall_out_height` (-5.0 for the court) and `haze` (the look test's `env_haze` figures as a stand-in until story 037). The report gains the moved marks, every note, every id with its kind, every retired id, each cell's triangles and time, the map's line and each mark's square. Triangles before and after the cell cut and the haze cuts were already reported. The map is drawn from straight above, x right and z down, at 4 px a metre in 8 m squares (columns lettered A, B, ... AA; rows numbered), with a 3 by 5 pixel font. Placements are red, anchors yellow, notes cyan and the route magenta. With no route, NO ROUTE is written on the map and the report warns.

- Seen failing (tests first): the suite did not load (`Could not find type "PlaceSnap"`, exit 3) before any code existed.
- Deliberate break 1: the snap took any face, not only an up-facing one. `test_a_mark_just_under_a_deck_skips_the_decks_underside_and_lands_on_the_floor` failed (`line 83: the down-facing underside at 1.0 is skipped expected 0.0 within 0.001, got 1.00000011920929`). Restored.
- Deliberate break 2: the creature cap taken at `>=`. `test_25_creature_placements_fail_naming_the_cap_and_the_25th_and_24_pass` failed (`line 139: 24 creatures and 3 shrines pass expected PackedStringArray(), got PackedStringArray("placements: 24 creature placements, over creatures_awake_max 24 ...")`). Restored.
- Deliberate break 3: the manifest written without the snapped placements. `test_the_baked_court_holds_snapped_placements_every_manifest_field_and_a_report_of_marks_ids_notes_cells_and_map` failed (`line 271: every placement expected 4, got 0`; `line 273: the well ... <null>`). Restored: 18 passed.
- Report lines seen: `snap: 'old_well' (fixture_court/shrine/old_well) moved 1.50 m down, from (101.00, 1.50, 2.00) to (101.00, -0.00, 2.00), onto quad #164` (the hit is a few 1e-8 m under 0; the test holds it within 0.001 m); `map: mark 'old_well' (placement) at square U9, (101.00, -0.00, 2.00)`; `Warning: placements: 'fixture_court/plodder/far_roamer': its leash_range 80 m is over one cell_size 64 m; ...`; `Error: placements: 25 creature placements, over creatures_awake_max 24 (ADR-0013 Decision 8); past the cap: fixture_court/plodder/p25`.

Lead rulings needed:
- Lead ruling needed: which placements are creatures. The roster has no data file, so `tools/place/data/place_mark_knobs.json` lists `creature_kinds` as a stand-in: the roster GDD's first four kinds (`darter`, `slinger`, `plodder`, `loomer`). When the roster's data exists, the check should read it.
- Lead ruling needed: a placement's `leash_range` is read only from its own settings (`settings.leash_range`). The kind's profile figure belongs to the roster and is not checked here.
- Lead ruling needed: the cap is `creatures_awake_max` (24), read from `assets/data/world/world_collision_knobs.json`, as EPIC ruling 20 says until story 073 lands. ADR-0001's amendment and ADR-0013's give 256 (`creatures_placed_max`); story 073 changes `PlacePlacementChecks.COLLISION_KNOBS_PATH` and the key.
- Lead ruling needed: snapping uses every solid triangle, `body_only` chunks included (none are made yet), as one body. It does not use the cells' chunk bodies, because the parts' combined body in `PlaceCollisionBake` keeps no face-to-triangle table.
- Lead ruling needed: every mark with `snap` on is snapped, an anchor or note the owner turned on included, and one with nothing below fails the bake. Only placements' snapped places go into the manifest; anchors stay as the owner left them for the script (Decision 3).
- Lead ruling needed: `manifest.haze` is the look test's `env_haze` figures (reach 125, curve 1.15, most 0.93, tone span 20 to 260, near and far colours) until story 037's presets. Before this story it was null.
- Lead ruling needed: the route format. ADR-0013 names `assets/data/benchmark/benchmark_scenes.json`'s fields but not their form; the bake reads `{"schema": 1, "rows": [{"place": ..., "route": [[x, y, z], ...]}]}` and uses the first row of the place. No such file exists yet, so every place gets the warning.
- Lead ruling needed: the map's figures (`map_pixels_per_metre` 4, `map_pixels_max` 4096, `map_square` 8 m) and the snap figures and `fall_out_margin` (5 m) are bake-only, in `tools/place/data/place_mark_knobs.json` (ruling 15).
- Lead ruling needed: no frame was retained in `production/qa/evidence/`. No criterion asks for one, and the map's pixels are tested. A copy of the fixture's `map.png` could be kept there if the lead wants one (outside this builder's folders).

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-007-the-bake-process.md`
- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-014-parts-moving-and-baked.md`
- Depends on: `production/epics/place-pipeline/story-005-ids-list-and-part-id-check.md`
- Unlocks: `story-016-bake-commands-button-and-preview.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`, `story-031-vegetation-contract-and-budgets.md`, `story-037-painted-sky-and-per-place-haze.md`, `story-038-far-forms-layers-and-landmarks.md`, `story-051-plates-levers-counterweights.md`

## Lead rulings (2026-12-14, after build)

1. `creature_kinds` in `place_mark_knobs.json` (`darter`, `slinger`, `plodder`, `loomer`) stands in for the roster's data until creature-roster ships its file; that story moves the bake to read it.
2. `leash_range` is read from the placement's own settings only. The kind's profile value is checked when the roster's data exists (same story as ruling 1).
3. The cap is `creatures_awake_max` (24) now and moves to `creatures_placed_max` (256) with story 073 (EPIC ruling 20).
4. Snapping uses one two-sided body of every solid triangle after step 5, not the chunk bodies. Accepted.
5. Every mark with `snap` on is snapped, and one with nothing below fails the bake; only placements go into the manifest. Accepted.
6. `manifest.haze` takes the look test's `env_haze` until story 037. Accepted.
7. The route file format `{"schema":1,"rows":[{"place":...,"route":[[x,y,z],...]}]}` is accepted as written; the first place to get a benchmark route (gate court, story 017) writes the file, and until then the no-route warning is expected.
8. The snap, `fall_out_margin` and map settings are bake-only and stay in `tools/place/data/place_mark_knobs.json`.
9. No still is owed: the map is a bake output whose pixels are tested. Story 017 keeps the gate court's `map.png` in its evidence folder.
10. The `-0.00` height in the report is display only; `point_text` may round negative zero to `0.00` in a later tidy-up.

Status: Complete.
