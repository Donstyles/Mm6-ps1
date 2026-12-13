# Story 029: Sound's own work averages at most 0.5 ms a frame on the reference class, and its idle pool and takes are measured (advisory)

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2 (advisory)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

TR-sound-020: Sound's own work at most 0.5 ms a frame, a proposal until the benchmark runs. ADR-0012 also owes the idle pool's cost on the real driver and the takes' memory (at most 64 MB from Boot).

**GDD**: `design/gdd/sound-playback-and-mix.md` (AC-35a, ADVISORY)
**Requirement**: `TR-sound-020`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0013: Performance budgets and the reference machine; ADR-0012: Sound
**ADR Decision Summary**: ADR-0013 Decision 4 row 12 (Sound 0.5 ms, 44 voices); per-system times are proposals until the benchmark runs; `FrameTimer` is the one machine clock; `tests/perf/` advisory. ADR-0012 Validation 26 (47 idle buses on the real driver) and 27 (takes at most 64 MB).
**ADR Version**: ADR-0013 2026-12-13; ADR-0012 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0013)
**Engine Notes**: A profiler finer than 10 ms for the idle pool.

**Control Manifest Rules (Foundation, ADR-0013)**:
- Required: blocking suites assert work done, never time taken; `tests/perf/run_perf.sh` is advisory. (ADR-0013 D10)

---

## Acceptance Criteria

*From Sound AC-35a (ADVISORY) and ADR-0012 Validation 26 and 27:*

- [ ] **GIVEN** story 024's scene on the reference class machine, **WHEN** 600 frames are timed by `FrameTimer`, **THEN** Sound's mean step time, the CPU of 47 idle buses against none, and the total memory of takes held from Boot are recorded in `tests/perf/` results and `production/qa/evidence/sound-story-029-cost/`, each with a pass or a named gap against 0.5 ms and 64 MB (advisory).

---

## Implementation Notes

- `tests/perf/sound_cost_perf.gd`, run by `tests/perf/run_perf.sh` only.

---

## Out of Scope

- Story 024: work counted, blocking.

---

## Files

- `tests/perf/sound_cost_perf.gd`, `production/qa/evidence/sound-story-029-cost/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: the advisory results in `production/qa/evidence/sound-story-029-cost/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-024-work-per-frame-is-bounded.md`; `production/epics/frame-loop-and-modes/story-039-frame-timer-times-steps-and-phases.md`
- Unlocks: None
