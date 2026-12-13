# Story 035: The busiest frame costs Hits at most 0.5 ms on the reference class (advisory)

> **Epic**: Hits, damage and defence
> **Status**: In Review
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3 (advisory)
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

The time half of the cost criterion. It is ADVISORY: per-system times are proposals until the benchmark runs on the reference class.

**GDD**: `design/gdd/hits-damage-and-defence.md` (AC-47a)
**Requirement**: `TR-hits-019`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: A 2019 integrated-graphics laptop class at 60 fps; per-system times are proposals until the benchmark runs (Hits: 0.5 ms, D4 row 5); `FrameTimer` is the one machine clock; `tests/perf/run_perf.sh` is advisory and never part of `tests/run.sh` (D10).
**ADR Version**: ADR-0013 2026-12-13
**ADR status check**: Accepted. Ready (advisory).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: timed only on the reference class; a container figure is a note, not a pass.

**Control Manifest Rules (Feature, Hits)**:
- Guardrail: Hits: 0.5 ms. (ADR-0013 D4 row 5)

---

## Acceptance Criteria

*From Hits AC-47a (cost, ADVISORY):*

- [ ] **GIVEN** the frame of AC-47, **WHEN** it is timed on the reference machine, **THEN** this system uses no more than 0.5 ms.

---

## Implementation Notes

- Reuse story 034's scene; time with `FrameTimer` around `step_shots` and the frame's strikes.

---

## Out of Scope

- Any change to the budget (ADR-0013's).

---

## Files

- `tests/perf/hits/hits_busy_frame_time_perf.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration (advisory)
**Required evidence**: a timing from `bash tests/perf/run_perf.sh` on the reference class, recorded in the completion notes. Not part of `tests/run.sh`.

**Status**: [x] container figure recorded (ADVISORY: awaiting the reference machine); `tests/perf/run_perf.sh` does not exist yet

---

## Dependencies

- Depends on: `production/epics/hits/story-034-one-busy-frame-is-bounded.md`
- Other epics: measuring-and-budgets (`production/epics/measuring-and-budgets/EPIC.md`, no stories yet): `run_perf.sh` and the reference machine.
- Unlocks: none

---

## Completion Notes (2026-12-14)

**Built** (no change to `src/`):
- `tests/harness/hits_busy_frame.gd` (`HitsBusyFrame`): story 034's busiest frame as one shared setup (16 receivers, 32 bursts each over all 16, 64 shots in flight, one real `FrameLoop` frame with the strikes in `w1_heroes`, `step_shots`, `charge_landings`, ray-count probes between). Optional `in_place` (a `HitsTestPlace`, so every sight and path ray is the engine's) and `quiet` (doubles that record no call as text). `prepare_sample()` readies a repeat outside the frame (old shots spent through Hits' `party_ready` answer in `f0_modes`, health given back, 64 shots loosed, 32 bursts queued); `is_the_busiest()` says the frame did AC-47's work.
- `tests/perf/hits/hits_busy_frame_time_perf.gd`: the advisory timing, a SceneTree script like `tests/perf/flow_cost_perf.gd`; `FrameTimer` sums the three Hits steps per frame; 20 warm-up and 300 timed frames from `tests/perf/hits/hits_busy_frame_budget.json` (row 0.5 ms, named worst frame factor 4). Not in `tests/run.sh` (ADR-0013 D10). Run by hand: `godot --headless --fixed-fps 60 --path . -s tests/perf/hits/hits_busy_frame_time_perf.gd`.
- `tests/perf/hits/hits_cost_report.gd` (`HitsCostReport`): pure figures (mean, nearest-rank median and p95, worst) and the one `PERF hits_busy_frame:` line. Following the story's wording ("advisory"), the exit is 0 whatever the time; it is 1 only when a timed frame was not AC-47's frame or nothing was timed, since then the figure measures nothing. The mean is judged against 0.5 ms (D4: a row is a mean), the worst against 4 x 0.5 ms (D8 (a), named worst frame). The line says "container" and "ADVISORY: awaiting the reference machine", never "met" (D11).
- `tests/support/fakes/quiet_receivers.gd` (`QuietReceivers`) and `tests/support/fakes/quiet_party_stats.gd` (`QuietPartyStats`): the recording doubles without per-call string formatting. Measured: the recording doubles alone added about 6 ms to the frame (about 2,300 receiver calls at 1 to 3 us each), which is not Hits' time. `HitsRig._init` gained two optional trailing parameters, `router` and `party_stats`, to hand them in; every other caller is unchanged.

**Tests** (normal suite; none reads or asserts a time, none is given `FrameTimer`, ADR-0013 D10):
- `tests/unit/hits/hits_cost_report_test.gd`, 8 tests: the figures by nearest rank from supplied microseconds; the caller's array is not reordered; under and over the row both exit 0; a worst past 2.0 ms is reported OVER and still exits 0; a frame that was not the busiest, or no frames, exits 1 and says why; the line carries every figure, "container" and the awaiting words, and never "met" or "PASS".
- `tests/integration/hits/hits_busy_frame_timed_setup_test.gd`, 7 tests: the timed frame (in the place, quiet doubles) asks 512 engine sight rays and 64 engine path rays, harms 32 x `max_targets_limit` (8) = 256, adds no node; three samples back to back each do the same and put nobody down; 31 strikes, or no shots, is not the busiest; the quiet doubles harm the same receivers by the same amounts as the recording ones; the timed steps are exactly `HitsBusyFrame.issue_strikes`, `Hits.step_shots`, `Hits.charge_landings`, no probe; the perf script compiles and its budget is ADR-0013 row 5 with factor 4.

**Seen failing** (against stubs written first):
- report suite: `line 39: five frames counted expected 5, got 0`, `line 58: 0.4 ms is under 0.5 ms expected "UNDER", got ""`, `line 66: an advisory time never fails the run expected 0, got -1`, `line 73: 2.5 ms is past the named worst frame's 2.0 ms expected "OVER (advisory)", got ""`, `line 81: a time of the wrong frame is no measure expected 1, got -1`, `line 89: nothing timed is no measure expected 1, got -1`, `line 97: one PERF line:`. `test_the_figures_do_not_reorder_the_frames_handed_in` passed against the stub (it made no figures); break B2 is its evidence.
- setup suite: `line 39: one sample: one engine sight ray for each strike and receiver expected 512, got 0`, `line 41: ... path ray for each shot expected 64, got 0`, `line 44: ... no node added to the tree expected 0, got -1`, `line 63: sample 0: nobody went down expected 0, got -1`, `line 71: 31 strikes is not AC-47's frame`, `line 80: no shot stepped is not AC-47's frame`, `SCRIPT ERROR: Invalid call. Nonexistent function 'step_labels' in base 'Nil'` (step-label test), `line 103: the perf script loads`, `line 107: the budget file is a JSON object`. The quiet-doubles test first failed to parse (`Too many arguments for "new()" call`, `Could not find type "QuietReceivers"`). Building the real harness then showed two errors of my own: harm is 256, not 512 (`max_targets_limit` 8), and a repeat sample faulted 66 times because `party_ready`'s answer was deferred in `f7_between` and refused; both fixed in the harness.

**Deliberate breaks** (each restored from a copy, restore checked with `diff`):
- B1, an over-budget mean fails the run (`exit_code` returns 1 when the mean is over the budget): `line 66: an advisory time never fails the run expected 0, got 1`.
- B2, the figures sort the caller's array in place (no `duplicate()`): `line 51: the caller's frames are left as they were expected PackedInt64Array(300, 1000, 100, 400, 200), got PackedInt64Array(100, 200, 300, 400, 1000)`.
- B3, the probe steps are timed as Hits' work: `line 115: three steps are Hits' work: ... expected 3, got 5`, `line 119: the two ray-count probes are not timed expected 2, got 0`.
- B4, `prepare_sample` without entering `f0_modes`: `line 40: sample 1: every strike and shot was taken expected 0, got 66`, `line 47: sample 1: the frame says it was AC-47's`.

**Container figure** (three runs, 2026-12-14, this container, 300 frames each, exit 0 each):
`PERF hits_busy_frame: Hits mean 13.3064 ms, median 13.1240 ms, p95 14.1590 ms, worst 22.7830 ms over 300 frames (container). Mean against the proposed 0.50 ms: OVER (advisory). Worst against the named worst frame's 2.00 ms: OVER (advisory). ADVISORY: awaiting the reference machine` (the other two runs: mean 13.53 and 13.61 ms).

Breakdown taken by hand with a throwaway probe (not kept): the 32 bursts take about 13.0 ms (about 444 us a burst), `step_shots` about 0.39 ms for 64 shots, `charge_landings` about 0. In one burst: `_gather_burst` about 184 us (the registry's `bodies_near` about 30 us, 16 engine rays about 29 us, `_may_touch` about 2.7 us a body with the quiet doubles), and the rest, about 260 us, is working out, applying and announcing 8 hits (about 32 us a hit). ADR-0013 D8 (a) planned 0.87 to 1.23 ms for this frame from its 512 rays alone; the rays are about 1 ms of the 13.

Lead ruling needed: the container figure for AC-47's frame is about 13.3 ms mean, about 26 times ADR-0013 row 5's proposed 0.5 ms and 6.6 times the named worst frame's 2.0 ms, before any reference-machine multiplier. It never blocks (D3), but it is most of a 16.67 ms frame. Should a Hits performance story be written (the per-hit work-out, accounts and announcement, about 32 us a hit, and `_gather_burst`'s per-body cost are the first targets), or should ADR-0013 row 5 and D8 (a) be revised?

Lead ruling needed: the timing uses `QuietReceivers` and `QuietPartyStats` so the receivers' recording is not counted as Hits'. With the recording doubles the mean was about 19 ms. Real receivers (Heroes and party, the roster) do not exist; their own cost belongs to their rows. Accept the quiet doubles as the stand-in?

Lead ruling needed: story 034's counting suite still builds its frame itself; `HitsBusyFrame` copies that setup rather than replacing it, so story 034's Complete file was not touched. Should `hits_busy_frame_counts_test.gd` be moved onto `HitsBusyFrame` (one setup, not two)?

Lead ruling needed: `tests/perf/run_perf.sh` and the reference-class run belong to the measuring-and-budgets epic (no stories yet). The story's required evidence (a timing from `run_perf.sh` on the reference class) cannot be had, so the status is In Review with the container figure, not Complete. Like `flow_cost_perf.gd` (frame-loop story 040, lead ruling 2026-12-13), this script reads `last_frame_steps_usec` from `tests/perf/`.


## Lead rulings (2026-12-14)

1. **A performance story is written. The row is not revised.** Story 037 cuts Hits' per-hit and per-burst work, aiming for a container mean of 2.0 ms or less. ADR-0013's row 5 stays at 0.5 ms and is judged on the reference class.
2. **The quiet doubles are accepted as the stand-in.** The receivers' own cost belongs to their rows.
3. **One setup.** Story 034's counting suite moves onto `HitsBusyFrame` in story 037.
4. **Status stays In Review**, with the container figure, until the measuring-and-budgets epic runs `tests/perf/run_perf.sh` on the reference class.
