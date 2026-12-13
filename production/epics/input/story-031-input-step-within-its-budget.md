# Story 031: Input's step averages under 0.2 ms a frame on the reference machine (advisory)

> **Epic**: Input and bindings
> **Status**: Ready
> **Layer**: Foundation (`src/input/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2 (with the benchmark)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Input's share of the frame is 0.2 ms, a proposal until the benchmark runs on the reference machine (ADR-0013). Time is measured only in the advisory perf run, never in the blocking suite.

**GDD**: `design/gdd/input-and-bindings.md` (AC-56)
**Requirement**: `TR-input-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0009: Input
**ADR Decision Summary**: Per-system times are proposals until the benchmark runs; Input 0.2 ms a frame (D4 row 1); `FrameTimer` is the one machine clock; `tests/perf/run_perf.sh` is advisory and never part of `tests/run.sh` (ADR-0013 Decisions 4, 10; ADR-0009 Validation 30).
**ADR Version**: ADR-0013 2026-12-13; ADR-0009 2026-12-13
**ADR status check**: both Accepted (ADR-0013's rows resting on ADR-0002 (Accepted 2026-12-13), 0003 and 0014 (Proposed) are not used). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Measured with `FrameTimer` (measuring-and-budgets epic).

**Control Manifest Rules (Input, ADR-0009)**:
- Guardrail: Input 0.2 ms a frame. (ADR-0013 D4 row 1)
- Test rule: blocking suites never assert time. (ADR-0013 D10)

---

## Acceptance Criteria

*From Input AC-56 and ADR-0009 Validation 30 (ADVISORY):*

- [ ] **GIVEN** the reference machine and the AC-43 setup with a fast mouse and two pads, **WHEN** `tests/perf/run_perf.sh` measures `read_input` with `FrameTimer` over 1,000 frames, **THEN** the average is reported against 0.2 ms in `production/qa/evidence/input-perf-evidence.md`; a figure over budget is raised with the technical director, not a failed build.

---

## Implementation Notes

- ADVISORY until the reference machine is named and the benchmark has run (GDD AC-56; ADR-0013).

---

## Out of Scope

- Story 029: the blocking work-done check.

---

## Files

- `tests/perf/input_step_perf.gd`
- `production/qa/evidence/input-perf-evidence.md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: the perf record in `production/qa/evidence/input-perf-evidence.md` (advisory).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/input/story-029-steady-state-allocates-nothing.md`; `FrameTimer` and `tests/perf/run_perf.sh` (measuring-and-budgets epic, no stories yet)
- Unlocks: None

### Carried in from story 029 (2026-12-13)

`Bindings.slot` keeps its output buffer (no refill that may reallocate each call); measure it here with the input step.
