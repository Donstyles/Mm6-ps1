# Story 040: Game flow's own work averages under 0.05 ms a frame (advisory)

> **Epic**: Frame loop, clocks and modes
> **Status**: Ready
> **Layer**: Foundation (system 6 Game flow)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Game flow's time budget is a proposal until the benchmark runs on the reference machine (ADR-0013 Decision 3: proposed times never block). The measurement is written now so the number exists; it runs in the advisory perf suite, never in `tests/run.sh`.

**GDD**: `design/gdd/game-flow.md` (AC-34, ADVISORY)
**Requirement**: `TR-flow-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: Decision 4 row 2: Game flow 0.05 ms a frame (proposal). Decision 3: proposed times never block. Decision 10: `tests/perf/run_perf.sh` is advisory and never part of `tests/run.sh`. Decision 7: times come from `FrameTimer` only.
**ADR Version**: 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Container CPU times are not the reference machine's; the result is recorded, not judged.

**Control Manifest Rules (Foundation)**:
- Guardrail: Game flow 0.05 ms. (ADR-0013 D4 row 2)
- Required: blocking suites assert work done, never time taken; `tests/perf/run_perf.sh` is advisory. (ADR-0013 D10)

---

## Acceptance Criteria

*From GDD AC-34 (advisory until the reference machine runs the benchmark):*

- [ ] **GIVEN** story 026's 1,000 frames at 1/60 s with a change every tenth frame and a `FrameTimer` on, **WHEN** `tests/perf/run_perf.sh` runs the flow case, **THEN** it prints the mean of Game flow's step times (`apply_pending`, `step_loading`, `count_stage`, and the clock call) per frame and whether it is under 0.05 ms, and exits 0 either way.

---

## Implementation Notes

*Derived from ADR-0013 Decisions 3, 7 and 10:*

- The F1 clock call is not a step; time it as the F1 slot FrameLoop reports (phase index for F1, if the timer's phase list includes it; otherwise note the gap to the technical director).
- If `tests/perf/run_perf.sh` does not exist yet, this story waits for the measuring-and-budgets epic's runner rather than making its own.

---

## Out of Scope

- The reference machine run: the QA lead, with ADR-0013 (ADR-0004 Validation 23).

---

## Files

- `tests/perf/flow_cost_perf.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic (advisory)
**Required evidence**: `tests/perf/flow_cost_perf.gd`, runs under `tests/perf/run_perf.sh` (advisory, not a gate).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/frame-loop-and-modes/story-026-announces-only-on-a-change.md`, `production/epics/frame-loop-and-modes/story-039-frame-timer-times-steps-and-phases.md`; across epics, `tests/perf/run_perf.sh` from `production/epics/measuring-and-budgets/EPIC.md` (no stories yet)
- Unlocks: None
