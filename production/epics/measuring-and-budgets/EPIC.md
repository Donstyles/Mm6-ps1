# Epic: Measuring and the benchmark

> **Layer**: Foundation (Platform; `src/benchmark/`, `src/debug/`, `tests/perf/`)
> **GDD**: docs/architecture/adr-0013-performance-budgets-and-the-reference-machine.md (no system GDD; the per-system budgets are each GDD's own requirements)
> **Architecture Module**: `src/benchmark/` (the exported benchmark build), `src/debug/` (overlays), `tests/perf/run_perf.sh` (the advisory timing watch); both left out of the game's export preset
> **Milestone**: 2 (The walk): "frame time and memory measured on the reference machine"
> **Status**: Ready (parts Blocked: ADR-0003, ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (its parts lifted; ADR-0003 and ADR-0014 are still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories measuring-and-budgets`

## Overview

ADR-0013 names the reference machine as a class (a laptop of about 2019 with integrated graphics, 1920 by 1080) and gives each system a time budget a frame; those times are proposals until one exported benchmark build, which presses nothing and writes one text file of machine facts and frame times, has run on such a machine. Counts block now. The blocking suites assert work counts only; a headless timing watch raises advisory alarms and is never part of `tests/run.sh`.

`FrameTimer` itself is built in the frame-loop epic. This epic builds the benchmark build, the debug overlays and the advisory watch, so Milestone 2 can write its measurements down.

Risks: the benchmark's precondition is the Compatibility renderer, so the run itself waited on ADR-0002 (accepted 2026-12-13); it now waits on ADR-0002's acceptance story, which sets `gl_compatibility` in `project.godot` (period-rendering epic). The measuring program already built for a real card (`tools/`, roadmap) has only run on software drawing.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0013, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-input-017, TR-input-021, TR-flow-018, TR-flow-022, TR-hud-020, TR-movement-018, TR-behaviour-008, TR-behaviour-014, TR-behaviour-020, TR-roster-011, TR-roster-015, TR-party-016, TR-actions-019, TR-hits-004, TR-hits-019, TR-hits-021, TR-conditions-018, TR-feedback-016, TR-feedback-021, TR-sound-018, TR-sound-020

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The Figures row (0.5 ms) and figure caps: **Blocked until ADR-0014 is accepted** (ADR-0013 D4 row 15, D8).
- The save size and time budget: **Blocked until ADR-0003 is accepted** (ADR-0013 D6).
- The benchmark run (its `gl_compatibility` precondition), the rendering row, draw calls, primitives and instance uniforms: **Unblocked 2026-12-13: ADR-0002 Accepted** (ADR-0013 D4 row 16, D5, D9; manifest 2026-12-13.2, Blocked Until Accepted). Stories for them can now be written.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- The benchmark and overlays are excluded from the game export preset
