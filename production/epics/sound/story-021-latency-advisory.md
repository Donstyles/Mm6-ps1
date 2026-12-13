# Story 021: A sound leaves the machine within 50 ms of being asked, measured on the reference class (advisory)

> **Epic**: Sound playback and mix
> **Status**: Ready (waiting on the owner's machine and a listener; see story 018 lead rulings)
> **Layer**: Core (`src/audio/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1 (advisory)
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 27's second half: 50 ms from the ask to leaving the machine, ADVISORY. ADR-0012 names the method: a flash and a click in one frame, filmed at 240 frames a second or more, cross-checked with the engine's latency figures.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 27; AC-29a)
**Requirement**: `TR-sound-018`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0012 Validation 24 (harness in `tools/sound/`, 50 flashes, count frames from flash to waveform; cross-check `get_output_latency()` plus `get_time_to_next_mix()`). ADR-0013: a 2019 integrated-graphics laptop class at 60 fps; advisory figures never block (D10); `audio_output_latency_ms` in the benchmark (D13).
**ADR Version**: ADR-0012 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Real machine (Windows) only.

**Control Manifest Rules (Foundation, ADR-0013)**:
- Required: `tests/perf/` is advisory and never part of `tests/run.sh`. (ADR-0013 D10)

---

## Acceptance Criteria

*From Sound AC-29a (ADVISORY), by ADR-0012 Validation 24's method:*

- [ ] **GIVEN** the reference class machine at 60 fps and the harness, **WHEN** a click and a white flash are asked in one frame 50 times and filmed, **THEN** the median and worst frame-to-waveform times and the engine's logged latency figures are recorded in `production/qa/evidence/sound-story-021-latency/`, with a pass or a named gap against 50 ms (advisory, not blocking).

---

## Implementation Notes

- `tools/sound/latency_harness.tscn`.

---

## Out of Scope

- Story 006: the same-frame start (blocking).

---

## Files

- `tools/sound/latency_harness.tscn`, `production/qa/evidence/sound-story-021-latency/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: the documented run in `production/qa/evidence/sound-story-021-latency/` (advisory).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/sound/story-007-sound-built-at-stage-ten-wired-and-torn-down.md`
- Unlocks: None
