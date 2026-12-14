# Story 110: The cut frame inside four tenths: each piece's creatures listed in the slice that settles it, and a cheaper rank, so a job's last frame only ranks and cuts

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.4
> **Last Updated**: Not started (written 2026-12-14 from story 107's lead ruling 5)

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

- [ ] **GIVEN** a running job, **WHEN** a slice settles a piece, **THEN** that piece's creatures are listed in the same slice (the work `_list_piece` and `_list_row` do today), so the job's last frame lists nothing and only ranks and cuts; a test reads the listing work per frame (a counting fake or the job's own count) and sees none in the last frame beyond the rank and the cut.
- [ ] **GIVEN** `ActivityRules.rank`, **THEN** it ranks by one packed int key a row and a plain sort, and gives the same order as today's rank (not quiet, candidates, first band, route cost, straight distance, placement number, index), tested against today's rank kept as a reference in the test on every fixture: story 101's rule fixtures, story 106's `TwoFloorPlace` and story 102's 40-creature crowd.
- [ ] **GIVEN** story 107's sliced-against-whole fixtures (`TwoFloorPlace` at five party spots, the gate shut and open, settle 1, 3 and 7) and story 102's 40-creature crowd, **THEN** the tiers after every cut are identical to story 107's on every fixture, the same on every run.
- [ ] **GIVEN** story 107's PERF line (`creature_activity_counts_test.gd`, 256 placements, `activity_settle_max` 48), **WHEN** re-run, **THEN** the cut frame's mean and worst are re-measured and recorded in the builder notes against 0.4 ms at x 1.5, with the container figure and x 1.5 (printed, not asserted: ADR-0013 Decision 3).
- [ ] **GIVEN** the change, **THEN** the cut is not spread over frames: the rank, the wakes and `cut_tiers` run in one frame over one moment's rows (story 107 lead ruling 5); a test shows no tier changes before a job's last frame (story 107's test, kept passing).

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-107-the-activity-recompute-as-a-sliced-job.md` (Done)
- Unlocks: none
