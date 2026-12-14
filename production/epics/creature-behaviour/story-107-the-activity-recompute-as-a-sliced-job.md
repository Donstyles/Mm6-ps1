# Story 107: The activity recompute as a sliced job over its working set: each frame settles at most `activity_settle_max` pieces, a wake needs no search, and the step is re-measured on the real store

> **Epic**: Creature behaviour
> **Status**: Done (AC7's time half carried to story 110; AC8 to the creature store story)
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (closed by the AI programmer on the lead's rulings 5 to 8; built by the AI programmer; written by the producer 2026-12-14 from the technical director's rulings)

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

- [x] **GIVEN** `assets/data/creatures/creatures_activity_knobs.json`, **THEN** it holds `activity_settle_max` (a whole number of pieces, above 0), read by `ActivityKnobs` against `CreaturesSchema` at Boot; a value of 0, a fraction or a missing field stops Boot naming the field; its value is the one this story's measurement sets (last criterion), with the measurement cited beside it in the schema's notes.
- [x] **GIVEN** the interval, a change of the party's piece or a gate change, **WHEN** no job runs, **THEN** a job starts; **WHEN** a job runs, **THEN** it restarts from the party's piece now. **GIVEN** a running job, **THEN** in each frame it settles at most `activity_settle_max` pieces across its classes' searches, and only in its last frame lists the candidates, ranks and cuts; until then every creature keeps the tier of the last cut (a test reads every tier on each frame of a job and sees none change before the last).
- [x] **GIVEN** a job sliced over several frames and the same place, party and creatures recomputed whole (`activity_settle_max` at least the pieces reached), **THEN** the tiers after the job's last frame equal the whole recompute's, on story 106's `TwoFloorPlace` and on story 101's fixtures, the same on every run.
- [x] **GIVEN** a wake asked (harm, a cry, a push) while no job runs and while one runs, **WHEN** the next `w2_creatures` runs, **THEN** the wake is served against the tiers of the last cut with no search (`pieces_visited` unchanged by the wake), through story 108's step 4; harm to a Still creature in frame n is still Active in frame n + 1 (ADR-0020 Validation 8).
- [x] **GIVEN** a gate opened in frame n, **THEN** the creatures behind it wake when the job begun in frame n + 1 ends; **GIVEN** the party's feet entering a pit's piece, **THEN** the pit's creatures wake when the job begun that frame ends, and for a 1 m drop (about 27 frames at 60) that is before the party lands. Story 103's tests are updated to these timings, not deleted.
- [x] **GIVEN** a recompute frame of a job, **THEN** feet and the quiet test are read only for Active and Still creatures and the candidates the job lists, never for a Dormant creature that is no candidate (a counting fake view shows the reads), and no row is reset by a pass over every placed creature (rows are stamped, as the search's costs are).
- [x] **GIVEN** story 106's 256-placement run, **WHEN** re-run with the job, **THEN** its counts still hold and block (thinks, at most 48 bodies, every path from an Active creature, Still at most `creatures_still_max`), and the PERF line records the mean against 0.1 ms and the worst frame, a slice included, against 0.4 ms, with the container figure and x 1.5 (advisory); `activity_settle_max` is chosen from this run as the largest value whose worst slice frame stays inside 0.4 ms at x 1.5, and the figure is recorded. *(Closed: time half moved to story 110 (lead ruling 5).)*
- [ ] **GIVEN** the core's creature store, when it exists, **THEN** its `ActivityCreatureView` answers from packed arrays (no dictionary per read), and the 256-placement run is measured again over it in place of `FakeActivityCreatures`; the figure is recorded and `activity_settle_max` revised if the real store moves it (see Implementation Notes). *(Not ticked: moved to the creature store story (lead ruling 8).)*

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
- `src/gameplay/creatures/activity_search.gd` (`ActivitySearch`, new: the pausable Dijkstra with its own heap and stamped costs; the job's and the cry's are separate instances; lead ruling 3)
- `src/gameplay/creatures/schema.md` (regenerated by `tools/data/write_schema_docs.gd`)
- `src/gameplay/creatures/activity_knobs.gd`, `src/gameplay/creatures/creatures_schema.gd`, `assets/data/creatures/creatures_activity_knobs.json` (`activity_settle_max`)
- `tests/unit/creatures/creature_activity_job_test.gd` (new); `tests/unit/creatures/` tests of stories 102 to 105 as their timings change (`creature_activity_wake_route_test.gd`: sliced gate and 1 m drop; the knob dictionaries of the others); `tests/unit/creatures/activity_knobs_test.gd` (the shipped value; 0, 1.5 and missing stop Boot)
- `tests/integration/creatures/creature_activity_counts_test.gd` (the job, the PERF line; `timed_walk`, shared with the sweep tool)
- `tools/perf/creature_settle_sweep.gd` (new: the settle sweep as a measuring tool, lead ruling 7)
- `tests/support/fakes/fake_activity_creatures.gd` (a read counter)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: a job restarted every frame (the party walking across piece borders) still ends; no party piece; a class with no living creature; a creature removed mid-job; `activity_settle_max` 1.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/creature_activity_job_test.gd` passing under `bash tests/run.sh`; `tests/integration/creatures/creature_activity_counts_test.gd` passing with the PERF line recorded in the builder notes.
**Status**: [x] Created and passing (2026-12-14): at close, `bash tests/run.sh creature` 162 passed, 0 failed (13 suites; the sweep test left the suite by lead ruling 7), and `bash tools/ci/spine_check.sh .` exit 0. Before close: `bash tests/run.sh boot` 26 passed; `bash tests/run.sh schema_docs` 4 passed; `bash tools/ci/spine_check.sh` exit 0. The PERF lines are in the Builder notes. Not run: the whole suite (the brief's rule).

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-106-work-counts-on-a-two-floor-place.md` (Done)
- Depends on: `production/epics/creature-behaviour/story-108-a-wake-into-a-full-still-tier.md` (a wake served through step 4 with no search)
- Depends on (last criterion only): this epic's core creature store, not yet written
- Unlocks: `production/epics/place-pipeline/story-081-report-route-reach-job-frames-and-floor-under-cover.md` (its job-frames line reads `activity_settle_max`)

## Lead rulings (2026-12-14, before build)

1. The default stands: if the core creature store still does not exist when the rest is done, the re-measure criterion moves word for word to the story that builds the store into App.

## Lead rulings (2026-12-14, lead programmer, mid-build)

1. **Restart rule accepted.** A job restarts on a trigger until it has run for `activity_interval` since it first started; after that the next job is owed and starts the step after the cut. Always restarting is turned down: a party that moves every frame would starve the cut.
2. **`recompute_count` counts cuts plus wake-only serves.** Accepted, since story 104's test reads a wake as a recompute. `cut_count` is the figure for cuts alone; tests about slicing read `cut_count` and `job_count`.
3. **`activity_search.gd` (`ActivitySearch`) is accepted** outside the Files list: a cry search in the middle of a job must not share the job's heap or costs. Add it to the story's Files list.
4. **Kept feet for Dormant creatures are accepted** on one condition, tested: a creature's kept feet are written when it is placed and on the frame it goes Dormant, so a Dormant creature's distance is where it stopped, and a creature that never had a body reads its placed feet.

## Builder notes (2026-12-14)

**State.** Criteria 1 to 6 hold and are tested. Criterion 7's counts hold and block, and the PERF line is recorded, but no value of `activity_settle_max` keeps the worst frame inside 0.4 ms at x 1.5: the job's cut frame alone measures about 1.4 to 1.5 ms mean on the container at every value (below). As the brief directed, the listing was not restructured; the best value found (48) is set and the cut frame is named for a lead ruling. Criterion 8 waits on the core's creature store, which is not written: by lead ruling 1 (before build) it moves word for word to the story that builds the store into App. That story does not exist yet, so the producer must carry the criterion when writing it. Status is In Review, not Done, and the EPIC.md row matches.

**Built (both builders).**
- `CreatureActivity` runs the recompute as a job. It starts on the first step, the interval, a change of the party's piece, and the step after a gate-serial change. While a job runs, any of these restarts it from the party's piece now, until the job has run for `activity_interval` (lead ruling 1); after that the next job is owed and starts the step after the cut. `_run_slice` settles at most `activity_settle_max` pieces across the classes, in class order, skipping a class with no living creature. `_finish_job` lists, ranks, serves the wakes and cuts, and the demote clock reads the world time since the last cut. `_serve_alone` serves a wake with no search in a step with no cut. `recompute_count` counts cuts plus wake-only serves (lead ruling 2); `cut_count`, `job_count`, `is_job_running`, `last_job_frames` and `job_pieces_settled` are new.
- `ActivitySearch` (lead ruling 3) is the pausable Dijkstra: its own heap, costs stamped by round (no clearing pass), settled pieces kept in order with their class. The job and the cry across a floor each hold one.
- Working set only: feet are read each step for Active and Still creatures (`track_pieces`), and a Dormant creature keeps its feet. The quiet test is read only in `_add_work` for creatures with a body. The act's reach is read only for a candidate by sight. Rows are stamped by listing (`_listed`), never reset in a pass. This builder also changed `_ensure_index` (the index build when the place's piece count changes) to relist creatures at their kept feet rather than reading every creature's feet from the view again. Before the change, the first step read every placed creature once; the change also keeps lead ruling 4 true across a re-index.
- Lead ruling 4: kept feet are written by `add_creature` (placed feet) and by `track_pieces` in the step a creature goes Dormant, so the body is set again where it stopped. Two tests cover this: a creature that never had a body wakes at its placed feet even when the view's feet moved; a creature gone Dormant wakes where it was on its last frame with a body.

**Tests.** `creature_activity_job_test.gd` has 18 tests: the triggers and restarts, a job restarted every frame still ending (15 restarts, then cut, then the owed job the next step), no tier change before the cut on any frame (settle 1 and 3 on a 760-frame two-floor walk with a gate opening), no frame settling more than the knob, sliced against whole (settle 1, 3, 7) on `TwoFloorPlace` at five party spots with the gate shut and open, each run twice, and on story 102's 40-creature crowd, wakes with and without a job running against a twin with no wake, per-id reads, kept feet, no party piece, a class with no living creature, and creatures removed mid-job. "Story 101's fixtures" in criterion 3 has no place fixture of its own (story 101 is the pure rules), so story 102's crowd stands in. Each guarding test was watched failing against code broken on purpose, then restored:
- a wake that starts a job: both wake tests fail;
- the listing reading feet from the view: both read tests fail;
- `_ensure_index` reading every creature: both read tests fail;
- the body set at the view's feet: both kept-feet tests fail;
- a cut on every slice frame: the no-change-before-cut test fails at settle 1 and 3.

`creature_activity_wake_route_test.gd` gains two sliced variants (settle 1 and 3) and keeps story 103's tests as they were:
- a gate opened in frame n wakes the creature when the job begun in frame n + 1 ends (3 frames at settle 1);
- a 1 m drop under 9.8 m/s/s (28 frames to land) into a pit whose piece opens on an 8-piece tunnel wakes the pit when the job begun the frame the feet pass in ends (9 frames at settle 1), before the party lands.

`activity_knobs_test.gd` checks the shipped 48, and that 0, 1.5 and a missing field each stop Boot naming the field. `FakeActivityCreatures` gains `reads_of(id)`, counted only while `count_by_id` is set, so timed runs do not pay for it.

**Measurement (container: Linux, Intel Xeon Processor @ 2.30GHz, 4 cores; 256 placements, 128 pieces, the story-106 walk, 1425 timed frames; ADVISORY).** The shipped run, `activity_settle_max` 48:

`PERF creature_activity: 256 placements, 128 pieces, activity_settle_max 48; frames 1425, mean 0.1758 ms (x 1.5 0.2638) against 0.1 ms: OVER (advisory); worst frame 2.2770 ms (x 1.5 3.4155) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.4821, worst 2.2770 ms; slice frames 352, mean 0.1757, 99th percentile 0.2680, worst 0.2810 ms; last job 6 frames`

The sweep (`PERF creature_activity_settle:`) was run four times. Figures in ms; ranges cover the four runs.

| settle | cut frame mean | slice mean | slice 99th pct | slice worst | job frames |
|---|---|---|---|---|---|
| 4 | 1.57 to 1.74 | 0.064 to 0.069 | 0.100 to 0.178 | 0.116 to 0.741 | 64 |
| 8 | 1.48 to 1.59 | 0.075 to 0.079 | 0.116 to 0.156 | 0.192 to 1.051 | 32 |
| 16 | 1.39 to 1.49 | 0.095 to 0.099 | 0.135 to 0.186 | 0.171 to 0.478 | 16 |
| 24 | 1.40 to 1.53 | 0.115 to 0.124 | 0.156 to 0.329 | 0.166 to 1.645 | 11 |
| 32 | 1.39 to 1.47 | 0.134 to 0.139 | 0.181 to 0.199 | 0.204 to 0.492 | 8 |
| 48 | 1.44 to 1.48 | 0.176 to 0.185 | 0.219 to 0.255 | 0.240 to 0.260 (one run 2.835) | 6 |
| 64 | 1.47 to 1.57 | 0.211 to 0.231 | 0.260 to 0.294 | 0.267 to 0.366 | 4 |
| whole (4096) | 1.88 to 1.98 | none | none | none | 1 |

Reading the table:
- **The cut frame is over 0.4 ms (and 0.267 ms) at every value.** A scratch breakdown, instrumented and removed, of the cut at settle 32 to 64 gave about 0.39 ms for the listing (`_list_piece` and `_list_row` over the settled pieces' creatures), 0.28 ms for copying the working set (about 91 rows, the quiet reads), 0.53 ms for `ActivityRules.rank` over those 91 rows, and 0.08 ms for `cut_tiers`. Slicing the search took the whole recompute from 1.9 ms to 1.45 ms, and the rest is the cut. The mean also stays over 0.1 ms, because 95 cut frames at about 1.45 ms alone make about 0.097 ms a frame.
- **The value chosen is 48:** the largest whose slice frames stayed inside 0.4 ms at x 1.5. Its 99th-percentile slice was 0.219 to 0.255 ms in all four runs, and its worst slice 0.240 to 0.260 ms in three. The fourth run had one 2.8 ms frame. Spikes like it hit settle 8 and 24 too, so they are the shared container's scheduler, not the slice's work. At 64 the 99th percentile passed 0.267 ms in two runs. The sweep names the largest by worst slice (one run gave 24, others 48) and by 99th percentile (48 or 64); the worst frame is noise-led on this machine.
- At 48 a job on this place runs 6 frames, inside story 081's `activity_job_frames_warn` (6) and well inside a 1 m drop's 27 frames.

**For a lead ruling.**
1. The cut frame: about 1.45 ms mean on the container against 0.4 ms for any one frame. Options seen, none built (the brief barred restructuring the listing):
   - list each piece's creatures in the slice that settles it, so the last frame only ranks and cuts;
   - a cheaper rank (about 0.53 ms for about 91 rows in GDScript, perhaps a key packed into one int and a plain `sort`, or a partial selection to the caps);
   - spread the cut itself over frames.
   Until a ruling, row 8's 0.4 ms is not met by the cut frame, and criterion 7 stays open.
2. Whether the knob is chosen by the worst slice or by a high percentile, given scheduler spikes of 0.7 to 2.8 ms on the shared container at any value.
3. The sweep test adds about 12 s to `bash tests/run.sh creature`. Keep it in the suite, or move it behind a perf filter?

**Not touched (other work in the tree):** `tools/place/`, `tests/picture/`, `tests/integration/places/`, `src/party/`. No git command that changes state was run.

## Lead rulings (2026-12-14, lead programmer, at close)

5. **The cut frame over 0.4 ms is carried to a new story, 110, and this story closes.** The job is sliced, correct and tested; slice frames sit inside the budget at 48. The last frame (listing about 0.39 ms, working-set copy about 0.28, rank about 0.53, cut about 0.08; about 1.45 ms mean) is its own piece of work: story 110 lists each piece's creatures in the slice that settles it and makes the rank cheaper (one packed int key and a plain sort), then re-measures. Spreading the cut itself over frames is not taken: a cut must see one moment's rows. AC7 is closed by this ruling with its time half moved to story 110.
6. **The knob is chosen by the 99th-percentile slice, not the worst single frame.** The shared container throws 0.7 to 2.8 ms scheduler spikes at any value; a percentile reads the work, not the machine. 48 stands.
7. **The settle sweep leaves the suite.** It asserts nothing and adds about 12 s; it becomes a measuring tool, `tools/perf/creature_settle_sweep.gd`, run by hand with `godot --headless --path . -s`, printing the same lines. The PERF test at the shipped 48 stays in the suite.
8. **AC8 (the re-measure on the real creature store) moves to the story that builds the creature store into App**, word for word, per ruling 1 of the earlier block. The producer carries it when that story is written.

## Builder notes (2026-12-14, at close)

- **Ruling 7.** The sweep test (`test_with_256_placements_a_sweep_of_settle_max_records_each_worst_frame_as_advisory`) left `creature_activity_counts_test.gd`. The suite gains one public method, `timed_walk(settle_max)`: it builds the 256-placement place, walks it with every activity step timed, and returns the timing with the PERF figures and the count of frames that broke a count. The PERF test at the shipped 48 calls it and stays in the suite, asserting the same counts. `tools/perf/creature_settle_sweep.gd` (extends `SceneTree`) loads the suite by path, calls `timed_walk` on a fresh suite for each value, prints the same `PERF creature_activity_settle:` lines with `print` (as `tools/bake_all.gd` and `tests/perf/movement_step_perf.gd` do), and quits: 0 whatever the times, 1 when a value was not timed or its walk broke a count. Run by hand: `godot --headless --path . -s res://tools/perf/creature_settle_sweep.gd` (about 9 s).
- **Rulings 5 and 8.** AC7 ticked with its time half moved to story 110; AC8 left open and moved to the creature store story. Story 110 is written beside this one.
- **The shipped PERF line at close** (`bash tests/run.sh creature`): `PERF creature_activity: 256 placements, 128 pieces, activity_settle_max 48; frames 1425, mean 0.1763 ms (x 1.5 0.2645) against 0.1 ms: OVER (advisory); worst frame 2.2170 ms (x 1.5 3.3255) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.4664, worst 2.2170 ms; slice frames 352, mean 0.1803, 99th percentile 0.2570, worst 0.3470 ms; last job 6 frames`
- **The sweep tool, one run at close** (container: Linux, Intel Xeon Processor @ 2.30GHz, 4 cores; ADVISORY; exit 0):

```text
PERF creature_activity_settle: settle 4: frames 1425, mean 0.0942 ms (x 1.5 0.1413) against 0.1 ms: OVER (advisory); worst frame 2.0840 ms (x 1.5 3.1260) against 0.4 ms: OVER (advisory); cut frames 26, mean 1.5680, worst 2.0840 ms; slice frames 1399, mean 0.0668, 99th percentile 0.1670, worst 0.3880 ms; last job 64 frames
PERF creature_activity_settle: settle 8: frames 1425, mean 0.1221 ms (x 1.5 0.1831) against 0.1 ms: OVER (advisory); worst frame 2.4200 ms (x 1.5 3.6300) against 0.4 ms: OVER (advisory); cut frames 49, mean 1.4712, worst 2.4200 ms; slice frames 1376, mean 0.0740, 99th percentile 0.1210, worst 0.2920 ms; last job 32 frames
PERF creature_activity_settle: settle 16: frames 1425, mean 0.1686 ms (x 1.5 0.2530) against 0.1 ms: OVER (advisory); worst frame 2.0130 ms (x 1.5 3.0195) against 0.4 ms: OVER (advisory); cut frames 91, mean 1.3749, worst 2.0130 ms; slice frames 1142, mean 0.0928, 99th percentile 0.1510, worst 0.2140 ms; last job 16 frames
PERF creature_activity_settle: settle 24: frames 1425, mean 0.1788 ms (x 1.5 0.2682) against 0.1 ms: OVER (advisory); worst frame 2.2300 ms (x 1.5 3.3450) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.4432, worst 2.2300 ms; slice frames 759, mean 0.1158, 99th percentile 0.1730, worst 0.2270 ms; last job 11 frames
PERF creature_activity_settle: settle 32: frames 1425, mean 0.1739 ms (x 1.5 0.2609) against 0.1 ms: OVER (advisory); worst frame 2.1470 ms (x 1.5 3.2205) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.4286, worst 2.1470 ms; slice frames 547, mean 0.1365, 99th percentile 0.2010, worst 1.6460 ms; last job 8 frames
PERF creature_activity_settle: settle 48: frames 1425, mean 0.1710 ms (x 1.5 0.2566) against 0.1 ms: OVER (advisory); worst frame 2.1420 ms (x 1.5 3.2130) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.4234, worst 2.1420 ms; slice frames 352, mean 0.1730, 99th percentile 0.2220, worst 0.2350 ms; last job 6 frames
PERF creature_activity_settle: settle 64: frames 1425, mean 0.1785 ms (x 1.5 0.2677) against 0.1 ms: OVER (advisory); worst frame 2.7740 ms (x 1.5 4.1610) against 0.4 ms: OVER (advisory); cut frames 95, mean 1.5612, worst 2.7740 ms; slice frames 231, mean 0.2216, 99th percentile 0.3710, worst 0.7700 ms; last job 4 frames
PERF creature_activity_settle: settle 4096: frames 1425, mean 0.1735 ms (x 1.5 0.2603) against 0.1 ms: OVER (advisory); worst frame 2.6050 ms (x 1.5 3.9075) against 0.4 ms: OVER (advisory); cut frames 96, mean 1.9045, worst 2.6050 ms; slice frames 0, mean 0.0000, 99th percentile 0.0000, worst 0.0000 ms; last job 1 frames
PERF creature_activity_settle: largest whose worst frame x 1.5 is inside 0.4 ms: NONE; largest whose worst slice (no cut) x 1.5 is inside: 48; whose 99th-percentile slice is: 48 (container; ADVISORY)
```

  By ruling 6 (the 99th-percentile slice) 48 stands. The cut frame, 1.37 to 1.57 ms mean at every sliced value, is story 110's.
- **Not touched:** `tools/place/`, `tests/picture/`, `tests/integration/places/`, `src/party/`. No git command that changes state was run. The new tool has no `.uid` file yet (the engine writes one on the next editor import; no import was run).
