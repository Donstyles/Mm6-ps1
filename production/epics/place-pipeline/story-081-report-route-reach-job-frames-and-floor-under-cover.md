# Story 081: Report lines: the pieces within route reach and the activity job's frames per class, and the floor under cover

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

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

- [ ] **GIVEN** a baked place with a route graph per size class (story 069), **THEN** the report gives, for each class, the most pieces any one piece reaches within `route_reach_max` (150 m, read from the game's `creatures_activity_knobs.json`), the piece that reaches them, and the frames a job from that piece takes at `activity_settle_max` (`ceil(pieces / activity_settle_max)`, read from the same file).
- [ ] **GIVEN** a class whose job frames pass `activity_job_frames_warn` (6), **THEN** the report warns, naming the place, the class, the piece and the frames; the bake's result is still OK. **GIVEN** a fixture place built to reach more pieces than 6 x `activity_settle_max`, **THEN** the warning is seen.
- [ ] **GIVEN** walkable ground with `s` 0 (under cover), **THEN** the report gives, per room, the darkest display value a full shade patch can draw there: per corner, `to_display(to_light(light) x shadow_keep x tile_mean)`, with `tile_mean` the triangle's tile's mean where it names one and 1 where it names none; the lowest channel and the corner's room are named.
- [ ] **GIVEN** a room where that value is under 20 in 255, **THEN** the report warns, naming the room and the value; the bake's result is still OK. **GIVEN** a fixture with a dark covered floor, **THEN** the warning is seen; **GIVEN** open ground in sun only, **THEN** no line is warned.
- [ ] **GIVEN** gate court rebaked, **THEN** both lines appear in its report, and the passage's floor-under-cover figure is recorded in the builder notes (story 082 checks it in a picture).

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-068-pieces-and-piece-at.md`, `story-069-route-graph-per-size-class.md` (both Ready, not built; the route-reach half)
- Depends on: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md` (`activity_settle_max`)
- Depends on: `production/epics/place-pipeline/story-079-shadow-tone-per-corner.md` (Complete; `to_light()`, `shadow_keep`), `story-080-finer-sun-split-at-a-quarter-light-reused-by-hash.md` (the per-step seconds)
- Unlocks: `production/epics/place-pipeline/story-082-a-figure-in-the-passage-patch-under-cover.md` (the paper figure it checks in a picture)

## Lead rulings (2026-12-14, before build)

1. The job-frames warning is per class, as ADR-0020's amendment says; `activity_job_frames_warn` lives in `tools/place/data/` (EPIC lead ruling 21: only the bake reads it).
