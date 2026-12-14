# Story 110: The cut frame inside four tenths: each piece's creatures listed in the slice that settles it, and a cheaper rank, so a job's last frame only ranks and cuts

> **Epic**: Creature behaviour
> **Status**: Done (cut frame 0.55 ms mean on the container, over 0.4 ms at x 1.5: carried to ADR-0013 as a named worst frame, lead ruling 6)
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.4
> **Last Updated**: 2026-12-14 (built; In Review by lead ruling 4: the cut frame at x 1.5 is over 0.4 ms)

## Context

Follow-up to story 107 lead ruling 5. Story 107 made the activity recompute a job: each frame settles at most `activity_settle_max` pieces (48, chosen by the 99th-percentile slice, lead ruling 6), and the job's last frame lists the candidates, ranks and cuts. Its slice frames sit inside ADR-0013 row 8's 0.4 ms at x 1.5 (99th percentile 0.222 to 0.257 ms at 48). The last frame does not: with 256 placements on story 106's two-floor place of 128 pieces, over `FakeActivityCreatures`, the cut frame measured about 1.45 ms mean on the container (1.37 to 1.57 ms at every sliced value in the sweep), against 0.4 ms for any one frame.

Story 107's scratch breakdown of the cut frame (settle 32 to 64, instrumented and removed):
- about 0.39 ms listing: `_list_piece` and `_list_row` over the settled pieces' creatures;
- about 0.28 ms copying the working set: about 91 rows, the quiet reads;
- about 0.53 ms `ActivityRules.rank` over those 91 rows (an in-place heap sort with a seven-key comparison);
- about 0.08 ms `cut_tiers`.

Slicing the search took the whole recompute from 1.9 ms to 1.45 ms; the rest is the cut. The 95 cut frames at about 1.45 ms alone also hold the mean over 0.1 ms (about 0.097 ms a frame).

The lead ruled (story 107 ruling 5): this story lists each piece's creatures in the slice that settles it and makes the rank cheaper (one packed int key and a plain sort), then re-measures. Spreading the cut itself over frames is not taken: a cut must see one moment's rows.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 4, 40; AC-90 to AC-96).
**Requirement**: TR-behaviour-020, TR-behaviour-002 (thinks spread over frames)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decisions 6 and 8 with amendment 2026-12-14 (b); ADR-0013 amendment 2026-12-14 (b), row 8
**ADR Decision Summary**: The recompute is a job over frames, cutting in its last frame; the rank is a total order (rule 4); the activity step is 0.1 ms mean and at most 0.4 ms in any one frame (proposed).
**ADR Version**: ADR-0020 2026-12-14 (Accepted), amended 2026-12-14 (b); ADR-0013 amended 2026-12-14 (b)
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Plain GDScript over packed arrays; `PackedInt64Array.sort()` is the plain sort. Check any engine name against `docs/engine-reference/godot/`.

**Control Manifest Rules (Layered places: pieces, visibility and activity (ADR-0020); Global, Performance Budgets)**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)
- Required: `FrameTimer` is the one machine clock; times advise, counts block. (ADR-0013 D3, D7)

---

## Acceptance Criteria

- [x] **GIVEN** a running job, **WHEN** a slice settles a piece, **THEN** that piece's creatures are listed in the same slice (the work `_list_piece` and `_list_row` do today), so the job's last frame lists nothing and only ranks and cuts; a test reads the listing work per frame (a counting fake or the job's own count) and sees none in the last frame beyond the rank and the cut.
- [x] **GIVEN** `ActivityRules.rank`, **THEN** it ranks by one packed int key a row and a plain sort, and gives the same order as today's rank (not quiet, candidates, first band, route cost, straight distance, placement number, index), tested against today's rank kept as a reference in the test on every fixture: story 101's rule fixtures, story 106's `TwoFloorPlace` and story 102's 40-creature crowd.
- [x] **GIVEN** story 107's sliced-against-whole fixtures (`TwoFloorPlace` at five party spots, the gate shut and open, settle 1, 3 and 7) and story 102's 40-creature crowd, **THEN** the tiers after every cut are identical to story 107's on every fixture, the same on every run.
- [x] **GIVEN** story 107's PERF line (`creature_activity_counts_test.gd`, 256 placements, `activity_settle_max` 48), **WHEN** re-run, **THEN** the cut frame's mean and worst are re-measured and recorded in the builder notes against 0.4 ms at x 1.5, with the container figure and x 1.5 (printed, not asserted: ADR-0013 Decision 3).
- [x] **GIVEN** the change, **THEN** the cut is not spread over frames: the rank, the wakes and `cut_tiers` run in one frame over one moment's rows (story 107 lead ruling 5); a test shows no tier changes before a job's last frame (story 107's test, kept passing).

---

## Implementation Notes

- Listing in the slice moves the copy of each listed creature's row (the quiet read included) into the slice that settles its piece. A creature whose quiet test changes between its slice and the cut is the builder's to name: read it again at the cut for the creatures listed (the working set, about 91 rows), or show why the slice's read holds. The lead rules if it changes a cut.
- Route cost and straight distance are floats: packing them into one int needs a quantum. Today's order must hold on every fixture; any pair a quantum could order differently from today's floats is named in the builder notes with how it is broken (the lower keys still decide), so rule 4's total order stays.
- A restart (story 107 lead ruling 1) drops the rows a job has listed, as it drops its settled pieces.
- No new allocation in a frame once the arrays have the working set's size.

---

## Out of Scope

- Spreading the cut over frames (turned down, story 107 lead ruling 5).
- The re-measure on the real creature store (story 107's AC8, moved to the creature store story, lead ruling 8).
- Lowering `route_reach_max` (ADR-0020 Open question 3).

---

## Files

- `src/gameplay/creatures/creature_activity.gd` (listing in the slice; the last frame ranks and cuts)
- `src/gameplay/creatures/activity_rules.gd` (`rank` by one packed int key and a plain sort)
- `tests/unit/creatures/activity_rules_test.gd` (the rank against today's order)
- `tests/unit/creatures/creature_activity_job_test.gd` (listing per frame; tiers unchanged)
- `tests/integration/creatures/creature_activity_counts_test.gd` (the PERF line re-run)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the AI programmer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.) Edge cases to cover: a job restarted mid-listing; a creature removed after its piece is listed; ties on every key down to the index; route cost `NO_ROUTE`; `activity_settle_max` 1.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/activity_rules_test.gd` and `tests/unit/creatures/creature_activity_job_test.gd` passing under `bash tests/run.sh creature`; the PERF line's cut frame recorded in the builder notes.
**Status**: [x] Created and passing. `tests/unit/creatures/activity_rules_test.gd`: every ranking fixture and the exhaustive story 109 states compared with today's rank kept as a test-side reference (`tests/support/activity_rank_reference.gd`); five new tests (ties on every key down to the index, NO_ROUTE against large finite costs, figures closer than the quantum, a 97-row mixed fixture in three orders, a keys array longer than the count), seen failing first (no `keys` argument) and four again with the guard pass disabled. `tests/unit/creatures/creature_activity_job_test.gd`: four new tests (listing per frame `[0,0,0,0,0,0,0,0,8]` before, `[0,1,...,1]` after; a restart mid-listing against a whole recompute; a creature removed after its piece was listed ends Dormant with NO_ROUTE; rank order against the reference after every cut on `TwoFloorPlace` and the 40-creature crowd), each seen failing on code broken on purpose. `bash tests/run.sh creature`: 171 passed, 13 suites (162 before). `bash tools/ci/spine_check.sh .`: exit 0.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md` (Done)
- Unlocks: none

## Design settled by the first builder (2026-12-14; no code written)

Measured cut frame today (container, `timed_walk(48)`): mean 1.36 to 1.47 ms; listing 0.38 to 0.40, working-set copy 0.24 to 0.27 (quiet reads about 0.13 for about 47.5 bodied creatures; 91 rows), `ActivityRules.rank` 0.50 to 0.53, `cut_tiers` 0.07 to 0.08, applying changes about 0.08; `track_pieces` about 0.046 every frame. Expected after this story: about 0.4 to 0.5 ms, still over 0.267 ms on the container.

1. **Job-private figures in two sides** indexed `entry * 2 + side`: `_fig_job` (stamp), `_fig_route`, `_fig_distance`, `_fig_flags` (candidate, first band, still-only bits). `_front` / `_front_job` name the last cut's side; a job writes the other side under its own stamp; the cut flips `_front`. `route_cost_of` reads the front side and checks `_living`. A restart takes a new stamp. `_listed`/`_listings` go. `_job_cand` swaps with `_candidates` at the cut. `_serve_alone` reads the front side.
2. **Listing in the slices** (`_run_slice`): after each `settle(budget)`, list pieces settled since `_job_list_at`; when a class's search finishes, list that class's untested creatures in the row's pieces with `NO_ROUTE` (per class, so a creature's route comes only from its own class's search, as today). `_place.row_of(_job_start, _row)` moves to the job's start.
3. **One party position per job** (`_job_feet`, from the start or restart); at the cut `_party_feet = _job_feet`.
4. **The quiet test is read again at the cut for every bodied creature**, as today.
5. **AC1's reading:** the last frame settles and lists only its own pieces (story 107's frame counts stay pinned); it lists nothing from earlier slices. A public `listing_count()` tests it at settle 1 on the chain (fails first on today's code).
6. **Exact packed rank key:** int64 per row: quiet bit 62, not-candidate bit 61, not-first-band bit 60, then route code and distance code, `D = (60 - I) / 2` bits each, index in the low `I` bits. Quantum 1/1024 m; values at or past `code_max / 1024` (INF and NaN included) take `code_max`. `keys.sort()`, tail padded with the largest int64; then one insertion guard pass with an exact comparison falling back to today's `_before` where codes tie. Signature `rank(rows, out_order, count := -1, keys := PackedInt64Array())`. `_sift` goes; `_before` stays.
7. Working-set row order changes (class by class); the index decides only on placement-number ties, which a place never has.

## Lead rulings (2026-12-14, lead programmer)

1. **Choices 1 to 3 and 6 are accepted as the design.** One party position per job is covered by `activity_margin`; write it in the Builder notes as deliberate.
2. **Choice 4: the quiet test stays read at the cut for every bodied creature.** Trusting the slice's reading for Still creatures is not taken: it rests on a core guarantee (a Still creature's quiet test changes only with a wake request) that no story builds or tests yet.
3. **Choice 5's reading of AC1 is accepted:** the last frame lists only the pieces it settles itself.
4. **If the cut frame at x 1.5 is still over 0.4 ms, the story closes In Review with the measured breakdown**, and the lead decides then between a further story and an ADR-0013 line for the cut frame. Do not restructure past this design to chase the number.
5. If the 99th-percentile slice rule now picks a settle value under 48, take it and update the data and constants as story 107 did.

## Builder notes (2026-12-14)

**State.** Built: choices 1 to 3 and 6. AC1, AC2, AC3 and AC5 hold and are tested; AC4 is re-measured below. The cut frame at x 1.5 is still over 0.4 ms, so by lead ruling 4 the story is In Review. Not yet written: these notes in full, the Test Evidence block and the AC ticks.

**PERF line, shipped settle 32 (`bash tests/run.sh creature`, container):** PERF creature_activity: 256 placements, 128 pieces, activity_settle_max 32; frames 1425, mean 0.1366 ms (x 1.5 0.2050) against 0.1 ms: OVER (advisory); worst frame 0.9220 ms (x 1.5 1.3830) against 0.4 ms: OVER (advisory); cut frames 95, mean 0.5519, worst 0.9220 ms; slice frames 547, mean 0.1908, 99th percentile 0.2520, worst 0.2840 ms; last job 8 frames; machine: Linux, Intel(R) Xeon(R) Processor @ 2.30GHz, 4 cores (container); ADVISORY: proposed times, awaiting the reference machine

**Cut frame breakdown at settle 32, per cut (scratch timers, since removed):** the last slice's own settle and listing 0.08 ms; working-set copy 0.22 ms (the quiet reads at the cut, lead ruling 2); rank 0.07 ms (was 0.50 to 0.53); wakes and `cut_tiers` 0.09 ms; applying changes 0.08 ms; `track_pieces` 0.046 ms every frame. Cut frame mean 0.50 to 0.64 ms across the sweep (was 1.37 to 1.57).

**Lead ruling 5 applied:** the 99th-percentile rule picks 32 in both sweeps (48 now gives 0.317 to 0.332 ms). The JSON, the schema note, `SHIPPED_SETTLE` and `SETTLE_SHIPPED` now say 32, and `schema.md` has been regenerated. At 32 a job on this place runs 8 frames, which is past story 081's `activity_job_frames_warn` (6). This is for the lead.

**Added at close (from the builder's report, 2026-12-14):**
- **Guard pass, changed from the design.** Falling back to `_before` only where codes tie was not enough: two rows with one route code but different exact costs (within one quantum, or both at or past the largest code, such as NO_ROUTE against 1e9) could be ordered wrongly by the distance code. The tests caught it. The guard groups rows by flags plus route code, skips a row whose predecessor has the identical route cost and a smaller distance code, and otherwise inserts with `_before`. The order is exactly today's; NaN is outside the domain, as it already was.
- **One party position per job is deliberate** (lead ruling 1): distances are from the party's feet at the job's start or restart, covered by `activity_margin`.
- **A creature walking from an unsettled piece into a settled one is missed for one cut** and takes the default figures. Only one that keeps doing so could be demoted, and that needs `demote_delay` of quiet cuts.
- **Sweep, two runs:** cut-frame mean 0.50 to 0.64 ms at every sliced value; whole recompute (4096) 1.32 ms. 99th-percentile slice 0.242 to 0.253 ms at 32, 0.317 to 0.332 ms at 48. Both pick 32 (raw lines kept in the session scratchpad at close).
- **Cut frame at settle 32, per cut:** last slice's own settling and listing 0.08 ms (listing alone was 0.38 to 0.40); working-set copy 0.22 (0.24 to 0.28; mostly the quiet reads kept at the cut by ruling 2); rank 0.07 (0.50 to 0.53); wakes and `cut_tiers` 0.09; applying changes 0.08; `track_pieces` 0.046 every frame.

## Lead rulings (2026-12-14, lead programmer, at close)

6. **The cut frame becomes a named worst frame in ADR-0013, not a further story now.** It runs once per job (about every `activity_interval`), at 0.55 ms mean and 0.92 ms worst on the container (about 0.83 and 1.38 at x 1.5). The technical director writes the line, naming it worst frame (i) and its ceiling, and says what reopens it. The re-measure on the real creature store (story 107 AC8, carried to the creature store story) is where it is judged next.
7. **The guard-pass change is accepted;** the order is exactly today's, which is what AC2 asks.
8. **Settle 32 is accepted** (story 107 ruling 6's percentile rule).
9. **Story 081's `activity_job_frames_warn` stays 6.** The 8-frame job is the 256-placement fixture, not a real place; 081 reports real places' frames, and the warning is an observation.
10. **The missed walker is accepted** for the reason in the Builder notes.
11. AC1 to AC5 ticked; AC4 asks for the figure recorded, and it is. The story is Done.
12. **Ruling 6 is read as interval frame (1), not worst frame (i)** (2026-12-14, after the technical director's review). The cut recurs, about one frame in 8 while the party keeps crossing pieces, so it is not a rare frame. ADR-0013 amendment 2026-12-14 (d) adds the interval-frame category to Decision 4 and moves the cut there: ceiling 1.6 ms, its mean excess at x 1.5 (about 0.43 ms) charged to row 14's 1.0 ms reserve, judged by S2's 95th percentile on the class. (i) is withdrawn.
