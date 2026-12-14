# Story 081: Report lines: the pieces within route reach and the activity job's frames per class, and the floor under cover

> **Epic**: Place pipeline
> **Status**: Done 2026-12-14 (route reach on a baked graph moved to story 069, lead ruling 1)
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built; see Builder notes. Review: the route-reach half waits on stories 068 and 069 for a baked graph)

## Context

Two report lines the technical director's 2026-12-14 rulings give the bake. Both are observations for the level designer: warnings, never failures.

**1. Route reach and job frames** (ADR-0020 amendment 2026-12-14 (b), "Its latency is reported, not assumed"; creature-behaviour story 106 ruling 3). The activity recompute becomes a job that settles at most `activity_settle_max` pieces a frame (creature-behaviour story 107). "For each place and class the bake's report gives the most pieces any piece reaches within `route_reach_max`, and the frames a job takes at `activity_settle_max`; a warning past `activity_job_frames_warn` (6, 0.1 s at 60). An observation for the level designer, never a failure."

**2. The floor under cover** (ADR-0001 amendment 2026-12-14 (d), Decision 7; ADR-0002 amendment 2026-12-14 (fourth)). "The report gives, over walkable ground with `s` 0, the darkest display value a full shade patch can draw there (the corner's light times `shadow_keep` in `to_light()`'s space, times the tile's mean where the triangle names one, else 1), and warns where it is under the art bible's never-black floor of 20 in 255, naming the room. A warning, never a failure." ADR-0002's amendment: the bake's warning lets the level designer meet the floor on paper; no clamp in the shader.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 1 and 6, amendment 2026-12-14 (b); ADR-0001: How places are made, Decision 7 (the report), amendment 2026-12-14 (d); ADR-0002: The rendering path, Decision 7, amendment 2026-12-14 (fourth)
**ADR Decision Summary**: Per place and class: the most pieces any piece reaches within `route_reach_max` and the job's frames at `activity_settle_max`, warned past `activity_job_frames_warn` (6). Over walkable ground with `s` 0: the darkest display value a full shade patch can draw, warned under 20 in 255 naming the room.
**ADR Version**: ADR-0020 2026-12-14 (Accepted), amended 2026-12-14 (b); ADR-0001 accepted 2026-12-14, amended 2026-12-14 (d); ADR-0002 amended 2026-12-14 (fourth)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; no new engine API.

**Control Manifest Rules (Foundation, places; Layered places (ADR-0020))**:
- Required: baked output is build output in `assets/baked/` and never edited by hand; the bake is deterministic. (ADR-0001 D10, Guidelines)
- Required: bake-only data goes in `tools/place/data/`, never in `assets/data/`; a figure the game reads stays in `assets/data/`. (EPIC lead rulings 15 and 21)

---

## Acceptance Criteria

- [x] *(Line and search built and tested on hand-made graphs; on a baked graph, moved to story 069 by lead ruling 1.)* **GIVEN** a baked place with a route graph per size class (story 069), **THEN** the report gives, for each class, the most pieces any one piece reaches within `route_reach_max` (150 m, read from the game's `creatures_activity_knobs.json`), the piece that reaches them, and the frames a job from that piece takes at `activity_settle_max` (`ceil(pieces / activity_settle_max)`, read from the same file).
- [x] **GIVEN** a class whose job frames pass `activity_job_frames_warn` (6), **THEN** the report warns, naming the place, the class, the piece and the frames; the bake's result is still OK. **GIVEN** a fixture place built to reach more pieces than 6 x `activity_settle_max`, **THEN** the warning is seen.
- [x] **GIVEN** walkable ground with `s` 0 (under cover), **THEN** the report gives, per room, the darkest display value a full shade patch can draw there: per corner, `to_display(to_light(light) x shadow_keep x tile_mean)`, with `tile_mean` the triangle's tile's mean where it names one and 1 where it names none; the lowest channel and the corner's room are named.
- [x] **GIVEN** a room where that value is under 20 in 255, **THEN** the report warns, naming the room and the value; the bake's result is still OK. **GIVEN** a fixture with a dark covered floor, **THEN** the warning is seen; **GIVEN** open ground in sun only, **THEN** no line is warned.
- [x] *(The floor line with its figure; the route-reach line says no graph is baked yet, lead ruling 1.)* **GIVEN** gate court rebaked, **THEN** both lines appear in its report, and the passage's floor-under-cover figure is recorded in the builder notes (story 082 checks it in a picture).

---

## Implementation Notes

- `activity_settle_max` is a game knob (story 107 adds it to `assets/data/creatures/creatures_activity_knobs.json`); the bake reads that file, never a copy. `activity_job_frames_warn` is read only by the bake, so by EPIC lead ruling 21 it goes in `tools/place/data/` (producer default: `tools/place/data/place_report_knobs.json`, or beside the visibility knobs in `visibility_knobs.json`; the builder records which).
- **Lead ruling needed**: a job searches every class with living creatures in one job (story 107), so the frames a job really takes from a piece are the sum over its classes. The ADR asks for the figure per class. Default: the per-class figures as the ADR says, plus one line with the worst piece's all-class sum, and the warning on the per-class figure only.
- The reach search is the same bounded Dijkstra over the route graph that `CreatureActivity` runs, on the baked graph; run it from every piece. At ADR-0020's `place_pieces_max` (4,096) that is the bake's cost to watch; its seconds appear in the report through story 080's per-step line.
- `to_light()` for the bake exists (story 079, under `tools/place/bake/`); use it, never `tests/support/picture_measure.gd`. `shadow_keep` is the manifest's. A tile's mean is taken once per texture from its image.
- The floor-under-cover half needs neither 068 nor 069 and may be built first.

---

## Out of Scope

- The activity job itself (creature-behaviour story 107).
- Any change to light, tiles or the shader where the floor is under 20 (story 082 for gate court; the art-director's order for any place).
- Lowering `route_reach_max`.

---

## Files

- a report step under `tools/place/bake/` (route reach and job frames), `tools/place/bake/shadow_tones.gd` or a new step beside it (the floor under cover)
- `tools/place/data/` (the warn knob)
- `tests/unit/places/place_report_lines_test.gd` (new)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: a class with no route graph edges; a place with one piece; a covered floor with a tile and one without; `shadow_keep` from `shadow_keep_default`.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_report_lines_test.gd` passing under `bash tests/run.sh place`; gate court's report lines recorded in the builder notes.
**Status**: [x] Created (2026-12-14): `tests/unit/places/place_report_lines_test.gd`, 25 tests; gate court's lines in Builder notes

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`, `story-069-route-graph-per-size-class.md` (both Ready, not built; the route-reach half)
- Depends on: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md` (`activity_settle_max`)
- Depends on: `production/epics/place-pipeline/story-079-shadow-tone-per-corner.md` (Complete; `to_light()`, `shadow_keep`), `story-080-finer-sun-split-at-a-quarter-light-reused-by-hash.md` (the per-step seconds)
- Unlocks: `production/epics/place-pipeline/story-082-a-figure-in-the-passage-patch-under-cover.md` (the paper figure it checks in a picture)

## Lead rulings (2026-12-14, before build)

1. The job-frames warning is per class, as ADR-0020's amendment says; `activity_job_frames_warn` lives in `tools/place/data/` (EPIC lead ruling 21: only the bake reads it).

## Builder notes (2026-12-14)

**Status: Review, not Done.** Criteria 2, 3 and 4 are met with tests. Criterion 1 is met on hand-built route graphs only: no step bakes pieces or a route graph yet (stories 068 and 069 are Ready, not built), so gate court's report carries the route-reach line saying so, not a figure a class. Criterion 5 is half met: the floor-under-cover line and the passage's figure are below; the route-reach figure waits on 069.

**Files**
- `tools/place/bake/route_reach.gd` (new, `PlaceRouteReach`): per class, the most pieces one piece reaches within `route_reach_max`, the first piece that reaches them, `ceil(pieces / activity_settle_max)` frames; a warning past `activity_job_frames_warn` naming the place, the class, the piece and the frames; one more line with the worst piece's sum over every class, never warned (the producer's default for the "lead ruling needed" note; lead ruling 1). The search is `ActivitySearch` itself, run from every piece over an inner `ActivityPlace` (`PlaceRouteReach.Graph`) that reverses each class's CSR graph (`offsets`, `targets`, `costs`, the shape story 069 plans) with every gate open. `report_none` gives the line while no graph is baked.
- `tools/place/bake/floor_under_cover.gd` (new, `PlaceFloorUnderCover`): per room over walkable ground (`PlaceSunSplit.Edges.target`, normal y above 0.5) with `s` 0, the darkest display value a full patch draws, its channel, its corner, the room's median and the corners counted; a warning under `never_black_floor`. Tile means are taken once per texture from its image (`tile_means`, `tile_mean_of`).
- `tools/place/bake/place_report_knobs.gd` (new, `PlaceReportKnobs`) and `tools/place/data/place_report_knobs.json` (new): `activity_job_frames_warn` 6 and `never_black_floor` 20 (bake-only, EPIC lead ruling 21); `route_reach_max` and `activity_settle_max` read from the game's `assets/data/creatures/creatures_activity_knobs.json`, never a copy. The producer's default file name was taken.
- `tools/place/bake/sun_keep.gd`: `to_display()`, `to_light()`'s inverse as `screen.gdshaderinc` has it.
- `tools/place/bake/place_bake.gd`, `place_bake_steps.gd`: a `route_reach` step after `world_measure` (reads no key yet; story 069 adds its graph to `inputs()`); `StepShadowTones` adds the floor line through `Shared.floor_under_cover` once `shadow_keep` is known, reading `light` (already an input) for the buried corners.
- `tools/place/bake/bake_context.gd`, `tools/bake_place.gd`: `report_knobs`, read with the other knobs; a bad file fails the bake as the others do.
- `tests/integration/places/gate_court_walk_test.gd`: the two floor-under-cover warnings are listed (`LISTED_WARNINGS`), since the bake now prints them for gate court.

**Never seen, left out of the floor line.** Over gate court the darkest corner was 0.0 in 255 until two kinds of corner were left out, each counted in the line: a buried corner the light's fill never reached (`fill_round` `NEVER_FILLED`; 36 on gate court), and a corner with no light at all (8,078 on gate court, all in `outside` at y about -0.016: the rolling ground run in under the court's paving, every sky ray blocked). A room whose every covered corner is unlit is warned (a sealed room draws black).

**Gate court, rebaked 2026-12-14** (`godot --headless --path . -s res://tools/bake_all.gd`, exit 0, Result OK, 21.3 s; `assets/baked/` unchanged by git, so the picture run was not needed):
```
Step route_reach: 0.001 s
Line: route reach: no route graph is baked yet (place pipeline stories 068 and 069), so no class's reach is measured; route_reach_max 150 m, activity_settle_max 32, warned past activity_job_frames_warn 6
Line: floor under cover: shadow_keep (0.2588, 0.3137, 0.4314); never-black floor 20 in 255; left out as never seen: 36 buried corners, 8078 corners with no light at all
Line: floor under cover: room outside: a full shade patch draws at darkest 1.3 in 255 (red), at (48.75, -0.02, 49.07); median 34.6; over 12851 walkable corners with s 0 (8078 with no light left out)
Line: floor under cover: room gate_passage: a full shade patch draws at darkest 2.6 in 255 (red), at (40.00, 0.00, 29.00); median 8.5; over 294 walkable corners with s 0 (0 with no light left out)
Warning: floor under cover: room outside: a full shade patch can draw 1.3 in 255 (red) at (48.75, -0.02, 49.07), under the never-black floor of 20 in 255
Warning: floor under cover: room gate_passage: a full shade patch can draw 2.6 in 255 (red) at (40.00, 0.00, 29.00), under the never-black floor of 20 in 255
```
**The passage's figure for story 082: darkest 2.6 in 255 (red) at (40.00, 0.00, 29.00), median 8.5 over 294 corners.** The passage floor's baked light there is the sky part only, 0.1 to about 0.25 of the sky (`(0.04, 0.044, 0.0505)`, a tenth of the sky, at the darkest corner; a red light of about 0.1, a quarter of the sky, at the median), untiled. That is far under the ADR's worked 24 to 28; see question 1.

**Tests.** `tests/unit/places/place_report_lines_test.gd`, 25 tests, written first and seen failing (the suite did not load: `PlaceSunKeep.to_display`, `PlaceReportKnobs`, `PlaceRouteReach`, `PlaceFloorUnderCover` not found). The two never-seen tests were added with the fix after gate court's first bake showed 0.0; each would not have parsed against the code before it. Covered: the knobs from both files and refused faults; a 20-piece chain (15 pieces, piece 7, 4 frames at 4); a fixture reaching more than 6 x `activity_settle_max` (8 frames at 2) warned by place, class, piece and frames with Result OK; exactly 6 frames not warned; one-way routes counted at their end; a class with no edges; one piece; no pieces; a piece past 150 m; the all-class line; no graph; the corner formula with and without a tile; `to_display` against `to_light`; a dark covered floor warned with Result OK; per-room darkest, channel and name; a tiled and an untiled floor; open ground in sun only warns nothing; a wall is not walkable; `shadow_keep_default` reaching the line; a tile's mean; buried and unlit corners left out.

**Runs.** `bash tests/run.sh place`: 397 passed, 0 failed, 38 suites, exit 0 (it covers `place_` too). `bash tools/ci/spine_check.sh .`: exit 0. `bash tools/ci/render_check.sh .`: exit 0. The creature suite was not run: no creature code changed (`ActivitySearch` and `ActivityPlace` are only read). `.godot/global_script_class_cache.cfg` was regenerated by `godot --headless --import` to register the three new classes (it was already modified in the tree before this story).

### Questions for the lead

1. **The tile's mean in the corner formula.** Criterion 3 writes `to_display(to_light(light) x shadow_keep x tile_mean)`. The shader draws `lit = min(tex x light, 1)` as a display value and the patch scales `to_light(lit)` by `shadow_keep`, so the line uses `to_display(to_light(min(light x tile_mean, 1)) x shadow_keep)`. With no tile (mean 1) the two are identical; with a tile the built one is darker (the tile's mean in display space taken through the curve with the light), so it warns sooner, never later. Accept, or take the criterion's form literally?
2. **The passage on paper is 2.6 darkest, 8.5 median, against the ADR's worked 24 to 28.** The bake's light on the passage floor is the sky part only, about 0.1 of the sky (no bounce reaches it as baked). Either the worked figure assumed more light under cover than the bake gives, or the picture draws more (Compatibility's `engine_light` cubic, dynamic lights). Story 082's picture check will say which; this is for the technical director and the art-director before 082.
3. **`outside` is warned too** (1.3 in 255 at ground run in under the paving at its edges, y -0.02, a sliver of sky). Those corners are never seen, but they have some light, so the "no light at all" rule does not catch them. Should open-air ground count at all (the ADR says walkable ground with `s` 0; "under cover" reads as roofed), or should the line take a low percentile in place of the darkest corner? Left as the ADR says, with the median added to each room's line.
4. **The `route_reach` step reads no key yet.** It is in `PlaceBake.ORDER` after `world_measure` so gate court's report carries the line; story 069 adds its graph to `inputs()` and calls `PlaceRouteReach.measure` with its CSR arrays. If 069 writes its graph after `world_measure`, the step moves after it. Every gate is read as open (the most a job settles).
5. **The reach's cost** is one `ActivitySearch` per piece and class: fine on fixtures; at `place_pieces_max` (4,096) and five classes it is about 20,000 searches of up to 4,096 pieces each in GDScript, which may take minutes. Seen through the `route_reach` step's seconds once 069 lands.

## Lead rulings (2026-12-14, at close)

1. **Route reach on a baked graph moves to story 069.** No bake step makes pieces or a route graph yet (068 and 069 are Ready, not built). This story's search, line and warning are built and tested on hand-made graphs in the arrays 069 plans to write, and gate court's report says no graph is baked yet. Story 069 gains a criterion: gate court's report gives the per-class figure once its graph is baked. If 069 writes its graph after `world_measure`, the `route_reach` step moves after it.
2. **The drawn formula stands** (`to_display(to_light(min(light x tile_mean, 1)) x shadow_keep)`): it is what the shader draws, and with a tile it warns sooner, never later.
3. **The passage figure (2.6 darkest, 8.5 median, against the ADR's worked 24 to 28) is story 082's problem, not this story's.** 082 checks a figure in the passage in a picture before anything changes; its builder reads this figure first and brings it to the technical director and art director with the picture.
4. **Only ground a foot can stand on counts.** Corners under another solid walkable surface (the ground under the court's paving) are never seen and are left out, as the no-light corners are. That filter, and with it the `outside` warning at 1.3, goes to story 082 as well, since 082 works on these figures. Until then both warnings are listed in the walk test's `LISTED_WARNINGS` and are warnings only.
5. **Cost:** story 069 measures the reach search at its 1,000-piece fixture and reports the time; if a 4,096-piece place would pass 60 s, 069 says how it samples.
