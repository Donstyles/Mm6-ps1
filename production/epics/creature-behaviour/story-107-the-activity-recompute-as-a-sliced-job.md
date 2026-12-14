# Story 107: The activity recompute as a sliced job over its working set: each frame settles at most `activity_settle_max` pieces, a wake needs no search, and the step is re-measured on the real store

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

## Context

Follow-up to story 106 lead ruling 3 (and story 102 ruling 4). With 256 placements on a hand-built two-floor place of 128 pieces, over fake creature views, the activity step measured 0.175 to 0.187 ms mean against 0.1 ms, and its 96 recompute frames 1.83 to 1.97 ms mean, 2.35 to 2.60 ms worst, against 0.4 ms (container). A recompute every `activity_interval` (0.25 s) lands in about one frame in 15, so a 3 to 4 ms frame at x 1.5 sits in the 95th percentile ADR-0013 Decision 2 judges. A named worst frame cannot carry a habit, a higher line would hide the spike, and lowering `route_reach_max` (150 m) trades away the owner's layered places.

The technical director ruled (ADR-0013 amendment 2026-12-14 (b), row 8; ADR-0020 amendment 2026-12-14 (b), "The recompute is sliced and touches only its working set"):
- **A wake needs no search.** A wake (harm, a cry, a push) is served in the next `w2_creatures` against the tiers the last cut left, through step 4 (story 108). Validation 8's timing is unchanged.
- **Every other recompute is a job.** The interval, a change of the party's piece and a gate change start a job, or restart the running one from the party's piece now. Each frame the job settles at most `activity_settle_max` pieces across its classes' searches; in its last frame it lists the candidates, ranks and cuts. The tiers of the last cut hold until then. `route_reach_max` is unchanged.
- **`activity_settle_max`** is a knob in `ActivityKnobs`, set by this story from measurement so that one frame's share stays inside 0.4 ms at x 1.5 on the container.
- **Decision 7's timings read with the job.** A gate opened in frame n wakes the creatures behind it when the job begun in frame n + 1 ends. A drop into a pit wakes its creatures when the job begun the frame the party's feet enter the pit's piece ends, before the party lands for any drop the job's frames cannot cross (a 1 m fall takes about 27 frames at 60).
- **Only the working set is touched.** No pass over every placed creature: rows are stamped as the search's costs already are, and feet and the quiet test are read only for Active and Still creatures and the candidates the job lists. The real `ActivityCreatureView` answers from packed arrays, never a dictionary per read.
- **Row 8, the activity step**: 0.1 ms a frame, mean; **at most 0.4 ms in any one frame**, a job's slice included. Both proposed. Measured again on the real creature store when it exists.

Today `CreatureActivity._recompute` (`src/gameplay/creatures/creature_activity.gd`) runs whole in one frame: it resets every entry's row, reads every living non-Dormant creature's feet and quiet parts, searches every class, lists, ranks, serves wakes and cuts.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 6, 7, 11, 40; AC-90 to AC-96, amended 2026-12-14 for ADR-0020).
**Requirement**: TR-behaviour-020, TR-behaviour-002 (thinks spread over frames)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 6, 7 and 8 with amendment 2026-12-14 (b); ADR-0013 amendment 2026-12-14 (b), row 8
**ADR Decision Summary**: The recompute is a job over frames, settling at most `activity_settle_max` pieces a frame and cutting in its last frame; a wake is served against the last cut with no search; only the working set is read; the activity step is 0.1 ms mean and at most 0.4 ms in any one frame (proposed).
**ADR Version**: ADR-0020 2026-12-14 (Accepted), amended 2026-12-14 (b); ADR-0013 amended 2026-12-14 (b)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; no engine API past `RefCounted` and the world clock. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Layered places: pieces, visibility and activity (ADR-0020); Global, Performance Budgets)**:
- Required: `CreatureActivity.step_activity` runs first in `w2_creatures`, before `PathQueue.serve` and the thinks. (ADR-0020 D6)
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: every knob is data under `assets/data/<slug>/`, read once at Boot against its schema. (ADR-0007)
- Required: `FrameTimer` is the one machine clock; times advise, counts block. (ADR-0013 D3, D7)

---

## Acceptance Criteria

- [ ] **GIVEN** `assets/data/creatures/creatures_activity_knobs.json`, **THEN** it holds `activity_settle_max` (a whole number of pieces, above 0), read by `ActivityKnobs` against `CreaturesSchema` at Boot; a value of 0, a fraction or a missing field stops Boot naming the field; its value is the one this story's measurement sets (last criterion), with the measurement cited beside it in the schema's notes.
- [ ] **GIVEN** the interval, a change of the party's piece or a gate change, **WHEN** no job runs, **THEN** a job starts; **WHEN** a job runs, **THEN** it restarts from the party's piece now. **GIVEN** a running job, **THEN** in each frame it settles at most `activity_settle_max` pieces across its classes' searches, and only in its last frame lists the candidates, ranks and cuts; until then every creature keeps the tier of the last cut (a test reads every tier on each frame of a job and sees none change before the last).
- [ ] **GIVEN** a job sliced over several frames and the same place, party and creatures recomputed whole (`activity_settle_max` at least the pieces reached), **THEN** the tiers after the job's last frame equal the whole recompute's, on story 106's `TwoFloorPlace` and on story 101's fixtures, the same on every run.
- [ ] **GIVEN** a wake asked (harm, a cry, a push) while no job runs and while one runs, **WHEN** the next `w2_creatures` runs, **THEN** the wake is served against the tiers of the last cut with no search (`pieces_visited` unchanged by the wake), through story 108's step 4; harm to a Still creature in frame n is still Active in frame n + 1 (ADR-0020 Validation 8).
- [ ] **GIVEN** a gate opened in frame n, **THEN** the creatures behind it wake when the job begun in frame n + 1 ends; **GIVEN** the party's feet entering a pit's piece, **THEN** the pit's creatures wake when the job begun that frame ends, and for a 1 m drop (about 27 frames at 60) that is before the party lands. Story 103's tests are updated to these timings, not deleted.
- [ ] **GIVEN** a recompute frame of a job, **THEN** feet and the quiet test are read only for Active and Still creatures and the candidates the job lists, never for a Dormant creature that is no candidate (a counting fake view shows the reads), and no row is reset by a pass over every placed creature (rows are stamped, as the search's costs are).
- [ ] **GIVEN** story 106's 256-placement run, **WHEN** re-run with the job, **THEN** its counts still hold and block (thinks, at most 48 bodies, every path from an Active creature, Still at most `creatures_still_max`), and the PERF line records the mean against 0.1 ms and the worst frame, a slice included, against 0.4 ms, with the container figure and x 1.5 (advisory); `activity_settle_max` is chosen from this run as the largest value whose worst slice frame stays inside 0.4 ms at x 1.5, and the figure is recorded.
- [ ] **GIVEN** the core's creature store, when it exists, **THEN** its `ActivityCreatureView` answers from packed arrays (no dictionary per read), and the 256-placement run is measured again over it in place of `FakeActivityCreatures`; the figure is recorded and `activity_settle_max` revised if the real store moves it (see Implementation Notes).

---

## Implementation Notes

- The job holds its own state: the start piece, the class being searched, the Dijkstra heap as it stands, and the pieces settled so far. A restart drops it and begins from the party's piece now. A frame's slice ends when `activity_settle_max` pieces are settled, across classes in class order.
- The job's searches read the gates (`gate_open`) as they stand in the frame they settle each piece; a gate change restarts the job, so a stale read never reaches a cut.
- The listing, the rank, `_serve_wakes` and `cut_tiers` move to the job's last frame. `_serve_wakes` also runs, with no search, in any frame a wake is asked (story 108).
- `since_last` for `cut_tiers` (the `demote_delay` clock) is the world time since the last cut, not since the job began.
- **The last criterion waits on the core's creature store**, which is not written (`/create-stories creature-behaviour` has not run). Producer default: if the store does not exist when the rest is done, this story closes with the fakes' figure recorded and the last criterion is carried, word for word, by the story that builds the creature store into App (the same story carries story 102 ruling 7's App lines). The lead may rule otherwise.
- Place-pipeline story 081 reports, per place and class, the pieces within route reach and the job's frames at `activity_settle_max`; it reads this story's knob.

---

## Out of Scope

- Lowering `route_reach_max` (the level designer's figure, ADR-0020 Open question 3).
- The bake's report of reach and job frames (place-pipeline story 081).
- Step 4 for wakes (story 108) and the open case (story 109).
- The benchmark on the class (measuring-and-budgets epic).

---

## Files

- `src/gameplay/creatures/creature_activity.gd` (the job; `_recompute` split; `_serve_wakes` callable without a search)
- `src/gameplay/creatures/activity_knobs.gd`, `src/gameplay/creatures/creatures_schema.gd`, `assets/data/creatures/creatures_activity_knobs.json` (`activity_settle_max`)
- `tests/unit/creatures/creature_activity_job_test.gd` (new); `tests/unit/creatures/` tests of stories 102 to 105 as their timings change
- `tests/integration/creatures/creature_activity_counts_test.gd` (the job, the PERF line)
- `tests/support/fakes/fake_activity_creatures.gd` (a read counter)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: a job restarted every frame (the party walking across piece borders) still ends; no party piece; a class with no living creature; a creature removed mid-job; `activity_settle_max` 1.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_job_test.gd` passing under `bash tests/run.sh`; `tests/integration/creatures/creature_activity_counts_test.gd` passing with the PERF line recorded in the builder notes.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-106-work-counts-on-a-two-floor-place.md` (Done)
- Depends on: `production/epics/creature-behaviour/story-108-a-wake-into-a-full-still-tier.md` (a wake served through step 4 with no search)
- Depends on (last criterion only): this epic's core creature store, not yet written
- Unlocks: `production/epics/place-pipeline/story-081-report-route-reach-job-frames-and-floor-under-cover.md` (its job-frames line reads `activity_settle_max`)

## Lead rulings (2026-12-14, before build)

1. The default stands: if the core creature store still does not exist when the rest is done, the re-measure criterion moves word for word to the story that builds the store into App.
