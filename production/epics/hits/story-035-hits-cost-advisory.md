# Story 035: The busiest frame costs Hits at most 0.5 ms on the reference class (advisory)

> **Epic**: Hits, damage and defence
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3 (advisory)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

**Status**: [ ] Not yet measured

---

## Dependencies

- Depends on: `production/epics/hits/story-034-one-busy-frame-is-bounded.md`
- Other epics: measuring-and-budgets (`production/epics/measuring-and-budgets/EPIC.md`, no stories yet): `run_perf.sh` and the reference machine.
- Unlocks: none
