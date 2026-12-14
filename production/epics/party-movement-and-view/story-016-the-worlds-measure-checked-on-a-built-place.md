# Story 016: A check over a baked place lists every passage, riser, slope, platform, gap, arrival point and unnamed walkable face that breaks rule 25, and the list for the gate court is empty

> **Epic**: Party movement and the party view
> **Status**: Done (2026-12-14; see Builder notes, second builder)
> **Layer**: Core (`src/gameplay/movement/` owns the measure; the check runs in `tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 25 and AC-27: what the body asks of every place. The epic marked TR-movement-017 Blocked on ADR-0001; ADR-0001 was accepted on 2026-12-14, so the block is lifted. No other epic owns this check (searched 2026-12-14). It reads the bake's output (collision chunks with ground kinds, story 012; navigation per size class, story 013; the manifest's arrival points and parts, stories 014 and 015) and Movement's own knobs (story 001: `body_radius`, `step_height`, `max_slope`), and writes its findings into the bake's report. The figures it checks against come from Movement's data, never typed into the tool.

**GDD**: `design/gdd/party-movement-and-camera.md`, rule 25; AC-27.
**Requirement**: `TR-movement-017`, `TR-movement-022` (the lowest point and cannot-stand places in the area's data)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made (bake steps, manifest, report; Decision 14 kinds; Decision 15 rule-25 navigation mesh); ADR-0010 (Decision 7 ground kinds); ADR-0020 (pieces; `floor_gap` 2.5 m)
**ADR Decision Summary**: A place is two committed sources baked into cells with chunked collision, ground kinds by face, navigation per size class, parts and a manifest with `fall_out_height` and arrival points; the bake fails or reports what it finds; baked output is never edited by hand.
**ADR Version**: ADR-0001 2026-12-12, accepted 2026-12-14; ADR-0010 2026-12-13; ADR-0020 2026-12-14
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly and physics on the main thread (place-pipeline story 007); use the bake's own space for rays.

**Control Manifest Rules (Foundation, places; Core, Layered places)**:
- Required: baked output is build output in `assets/baked/`, never edited by hand. (ADR-0001 D1, D10)
- Forbidden: a bake-only file under `assets/data/`. (ADR-0001 amendment 2026-12-14 (b))

---

## Acceptance Criteria

- [x] **GIVEN** a fixture place with one each of: a passage marked for the party 0.9 m wide, a doorway 1.9 m high, a riser of 0.45 m, a walked slope of 42 deg, a ridden platform 1.4 m wide, an unmarked gap of 3.0 m (and one of 4.0 m whose near side is a mover's edge), an arrival point on a moving part, and a walkable face with no ground kind, **WHEN** the check runs, **THEN** it lists each one once, naming the cell, the position and the rule broken; the same fixture with each fixed lists nothing. (AC-27)
- [x] **GIVEN** a riser of exactly 0.40 m, a slope of exactly 40 deg, a platform of exactly 1.6 m and a gap of exactly 3.5 m, **THEN** none is listed; **GIVEN** `step_height` changed in Movement's data to 0.3, **THEN** the 0.40 m riser is listed (figures read from data).
- [x] **GIVEN** the gate court baked (place-pipeline story 017), **WHEN** the check runs, **THEN** the list is empty, the manifest has a `fall_out_height` below every walkable face, and every walkable face has a kind. (AC-27's first run, on the first built place; the GDD named the combat room, which does not exist yet)

---

## Implementation Notes

- "Marked for the party" passages and ridden platforms come from the layout's marks (place-pipeline story 019, marks and marking mode). If no such mark exists when this story starts, check every opening between rooms and every part the manifest lists as carrying, and log a lead ruling needed.
- The check reports; whether it fails the bake is a level-design call. Default: it fails the bake, as AC-27 says "the list is empty".

---

## Files

- `tools/place/checks/world_measure_check.gd` (a bake step, added to the report)
- `tests/integration/places/place_world_measure_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases at each exact limit; a gap whose far side is more than `step_height` higher (not listed); deep water counted as a cannot-stand place, not a gap.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/place_world_measure_test.gd`, passing under `bash tests/run.sh`.
**Status**: [x] Created and passing, 2026-12-14: `bash tests/run.sh place_world_measure`, 7 passed, 0 failed.
- AC-1: `test_a_fixture_with_one_of_each_break_lists_each_once_naming_cell_position_and_rule` (9 breaks, 9 lines, each `cell 0_0 at (...)`), `test_the_same_fixture_with_each_break_fixed_lists_nothing`.
- AC-2: the fixed fixture is every figure exactly at its limit (riser 0.40 m, slope 40 deg, platform 1.6 m, gap 3.5 m, mover gap 4.5 m, passage 1.0 by 2.0 m) and lists nothing; `test_a_step_height_of_0_3_in_movements_data_lists_the_0_40_m_riser` (through `figures_of`, no file written); `test_figures_of_reads_step_height_from_movements_knobs_and_refuses_a_missing_knob`.
- AC-3: `test_the_gate_court_baked_lists_no_break_its_fall_out_height_is_below_every_face_and_every_walkable_face_has_a_kind` (a second engine process bakes into `user://`; reads the output and the baked chunks).
- QA: `test_a_gap_whose_far_side_is_more_than_step_height_higher_is_not_listed` (with a level control that is listed), `test_deep_water_is_a_place_the_party_cannot_stand_and_not_a_gap`.
- Seen failing first: AC-1 (the 0.45 m riser was missed, the sampling fault below), AC-2 (gaps of exactly 3.5 and 4.5 m were listed), the deep-water count (wrong expected figure, corrected to 128 with its reason), AC-3 (with `riser_top` set back to 2.0 the gate court lists `riser 1.03 m` at (43.62, 5.23, 48.38) and the bake fails). The QA higher-far-side case passed at once; its level control shows the same gap listed.

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-001-movement-knobs-checked-at-load.md`
- Other epics: `production/epics/place-pipeline/story-013-navigation-per-size-class.md` (In Progress), `story-015-snapping-manifest-and-report.md`, `story-017-gate-court-baked-and-walked.md`, `story-019-apply-marks-and-marking-mode.md`.
- Unlocks: story 017.

---

## Builder notes (2026-12-14, first builder; stopped at the context limit)

**Built**
- `tools/place/checks/world_measure_check.gd` (`PlaceWorldMeasureCheck`, new class, `.uid` kept): `read_figures` (Movement's `body_radius`, `body_height`, `step_height`, `max_slope` from `assets/data/movement/movement_tuning.json`; the rest from the new `tools/place/data/place_measure_knobs.json`), `figures_of(body_dict, knobs_dict, problems)` (the AC-2 test changes `step_height` here, no file written), `kinds_with`, `run(builder, collision, placements, cell_size, space, cannot_stand, wade, fall_out_height)` filling `findings` (`world measure: cell <x_z> at (x, y, z): <rule broken>`) and `notes`; inner `Step` (`world_measure`) after `placement_checks`, wired in `PlaceBake.ORDER` and `steps()`.
- `tools/place/bake/rule25_report.gd`: `_gaps` split into a public `gaps(..., step_height, reach, part_reach) -> Array[Dictionary]` (the report's own lines unchanged); `_ground_level` takes the step; `_under_solid_indexed` renamed public `under_solid`.
- Method (see the file's header): a standing grid (`sample_step` 0.25 m) over walkable collision faces; standing = not over `max_slope`, not `cannot_stand`, not sealed, body cylinder fits from `step_height` up; reach flooded from arrival points (level moves within `step_height`, falls within two body radii); parts left out. Risers = unreached standing ground over reached ground by more than `step_height` up to `riser_top`; walked slopes = over-`max_slope` faces touching reached ground; passages = every opening between rooms, measured in its plane; ridden platform = a part whose top holds the body's disc; gaps = story 013c's method with Movement's figures; arrivals, faces with no kind, `fall_out_height` below every walkable face.

**Gate court now** (baked with `tools/bake_all.gd`, 64 s, the check about 10 s): 94,798 samples, 87,867 standing, 83,117 reached; one line: `world measure: cell 1_0 at (77.38, 5.13, 48.87): riser 0.93 m, over step_height 0.4 m: ground the party does not reach`. Near the walkway's east end on the rampart/east wall (likely the parapet or east-wall top meeting the walkway, wide enough to stand). Not looked at yet. The old report's wall-top risers, stair-side drops, wall-corner "passages" and the portcullis's thin top are all gone under this method.

**Left for the next builder**
1. Find the gate court's one line: if it is a top the party is not meant to stand on (wall end over the walkway), either narrow the method (for example, a riser counts only where the upper region holds the body's disc, or by its area) or take a lead ruling; gate court's look must not change (story 018 signed).
2. Set `fail_bake` back to `true` in `tools/place/data/place_measure_knobs.json` (set to `false` by this builder so the gate court still bakes while the line stands), rebake, and run `bash tests/run.sh place_` and `world` to see that the fixture places (`tests/fixtures/places/*`) still bake; any fixture with breaks needs a fix or a ruling.
3. Write `tests/integration/places/place_world_measure_test.gd` (none exists yet): AC-1 fixture (in-memory as `place_nav_test.gd` does: builder, weld, cut, `PlaceCollisionBake`, scratch `World3D`, an arrival `PlacementInfo`), AC-2 exact limits and `step_height` 0.3 through `figures_of`, AC-3 reading the gate court bake's report (or a full in-process bake), QA cases (far side higher than `step_height`, deep water). Watch each fail first.
4. Not yet run: `bash tests/run.sh places`, `place_`, `world` with the new step in the bake.

**Lead rulings needed**
1. Passage, gap and platform figures are not Movement knobs in the GDD; they live in `tools/place/data/place_measure_knobs.json` (platform as `platform_body_widths` x 2 x `body_radius`). Move them into Movement's data if wanted.
2. No marks yet (story 019): passages = every opening between rooms, measured in its own plane at its middle; ridden platforms = parts whose top holds the body's disc (so a door's or portcullis's thin top is not one).
3. "Meant to climb" / "walked" decided by reach from the arrival points with parts left out; ground reached only by riding a part may be listed as a riser.
4. A gap uses the mover figure when a part is either side (story 013c's search), not only the near side; the pair is found from both edges, so the result is the same for the fixture.
5. The check calls `PlaceRule25Report._bary` and `_edge_text` (underscore statics) across classes.

## Lead rulings (2026-12-14, after the first build pass)

1. The passage, gap and platform figures stay in `tools/place/data/place_measure_knobs.json`: they are bake-time measures of a place, not Movement's runtime tuning. The body figures stay read from `movement_tuning.json`.
2. Accepted until marks exist (story 019): a passage is every opening between rooms; a ridden platform is any part whose top holds the body's disc.
3. Accepted, as a known limit: reach is spread from the arrival points with parts left out, so ground reached only by riding a part may list as a riser. Record it in the check's doc comment.
4. Accepted: the gap search uses the mover figure when a part is on either side.
5. `PlaceRule25Report._bary` and `_edge_text` become public (`bary`, `edge_text`) rather than being called as private from another class.
6. Gate court's one line (cell 1_0 at (77.38, 5.13, 48.87), riser 0.93 m): find what it is. If it is a wall or parapet top the party is not meant to stand on, narrow the method (a region counts only if it holds the body's disc or a minimum area, recorded as a knob); do not change gate court's look (story 018 is signed). Then `fail_bake` goes back to true.

## Builder notes (2026-12-14, second builder)

**Done**
- Ruling 5: `PlaceRule25Report._bary` and `_edge_text` are public `bary` and `edge_text`, with doc comments; callers in `rule25_report.gd` and `world_measure_check.gd` updated.
- Ruling 6, the gate court's one line: the riser region was the whole wall-top ring, one region joined level within `step_height`: the parapet top (wall #5, 0.5 m thick, top 0.93 to 1.27 m over the walkway) and the curtain walls' tops (walls #1 to #4, 2 m thick, 1.03 to 1.13 m over the walkway's two ends at x 43.9 and 84.1); only the least rise, on the parapet, was printed. None is ground the party is meant to stand on (the GDD's riser is "a stair riser or kerb the party is meant to climb").
  - Narrowed as the ruling asked: a riser's top must hold a disc of the new knob `riser_hold_widths` (1) body widths (`_holds_disc`: every grid column within the disc holds standing ground level with it). This drops the parapet; the gate court then listed `riser 1.03 m` at (43.62, 5.23, 48.38), the west wall's top over the walkway's west end.
  - The walls' ends still listed, so `riser_top` went from 2.0 to 0.8 m (two step heights: a rise above it reads as a wall or parapet, not a step). Gate court: 0 breaks, least excluded rise 0.93 m. Gate court's sources and look are unchanged. **Needs a lead ruling** (below).
  - The riser search now walks from reached edge samples to unreached ones (the same pairs, cheaper when little is reached).
- Two faults in the first pass, found by the new tests: (1) `_sample` dropped every grid point on a triangle's edge (a 0.5 m quad's diagonal holds every other sample), so a box top was a checkerboard and held no disc; a point within `ON_EDGE` of a face's barycentric range now counts, and `_add` keeps one. (2) Gaps exactly at `gap_width` or `gap_width_mover` were listed; `_gaps` now drops a row at or over its limit, the mover figure when a part's call is either side (ruling 4).
- The check's doc comment records ruling 3's known limit and the two knobs' reasons.
- `fail_bake` is true. Rebaked with `tools/bake_all.gd`: gate court `world measure: 0 breaks of rule 25` (105,344 samples, 98,177 standing, 93,427 reached), Result OK. Runs: `places` 245 passed, `world` 637, `movement` 251, `place_` 318 passed (exit 3 on the leak, ruling 2), `tools/ci/spine_check.sh .` exit 0.
- `tests/integration/places/place_world_measure_test.gd` (7 tests, `.uid` kept), see Test Evidence.

**Lead rulings needed**
1. `riser_top` 0.8 m (two step heights) in `place_measure_knobs.json`: a rise over 0.8 m is not checked as a riser. The disc narrowing alone left the curtain walls' ends (1.03 to 1.13 m over the walkway, 2 m wide tops). Confirm 0.8 m, or rule another test for "meant to climb" (marks, story 019).
2. `bash tests/run.sh place_` ends "135 ObjectDB instances were leaked at exit" with every test passing (318 of 318 with this story's suite; 311 before it). It does the same on a clean copy of HEAD (`git archive HEAD`, imported, same filter), so it predates this story; no single suite outside `places/` leaks alone (`in_place_test`, `app_place_closing`, `render_*place*`, `app_save_and_place_fakes` each run clean). Needs an owner.

## Lead rulings (2026-12-14, after the second pass)

7. Accepted as an interim test of "meant to climb": `riser_top` 0.8 m (two step heights) and `riser_hold_widths` 1. A climb higher than 0.8 m reads as a wall or parapet until layout marks (place-pipeline story 019) say which ledges are meant to be climbed; then the check reads the marks and `riser_top` goes back to the GDD's figure.
8. The `place_` filter's leak at exit (135 ObjectDB instances, every test passing) predates this story and is the long-owed `place_` leak item. It gets its own story.
9. Story 016 is Done.
