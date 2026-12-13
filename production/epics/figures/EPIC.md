# Epic: Figures

> **Layer**: Presentation (no system number; ADR-0014 Decision 1 makes it a module of its own)
> **GDD**: docs/architecture/adr-0014-figures-light-shadow-and-animation.md (no GDD; ADR-0014 is Proposed)
> **Architecture Module**: `src/presentation/figures/` (Node3D; `figures_task`, `FigureLightView`)
> **Milestone**: 3 (The fight)
> **Status**: Blocked: rests on ADR-0014 (Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories figures`

## Overview

Figures will draw every creature's and townsperson's figure: its nodes, pose, shown light, shadow copy, foot patch and skirt, on our clocks through a manually advanced `AnimationPlayer` (architecture § 4.5, ADR-0014).

**Status: Blocked.** ADR-0014 is Proposed, and the owner turned the first creature down on 2026-12-13 ("Probably have to do a different pipeline for animated characters or creatures"), so a new route for creatures is being tried before anything is built on figures (roadmap). No story is written until ADR-0014 is accepted.

It is listed so the gap is visible: eight registered requirements rest on ADR-0014 (behaviour, roster, feedback), and Milestone 3's fight needs creatures the owner can see.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

The record this module rests on, ADR-0014, is Proposed and is not a governing ADR until it is accepted. The table lists the Accepted records that already bind the module's edges.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0014, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-behaviour-012, TR-behaviour-022, TR-roster-012, TR-feedback-005, TR-feedback-009, TR-feedback-014, TR-feedback-018, TR-feedback-024

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The whole module: `src/presentation/figures/` is **Blocked until ADR-0014 is accepted** (manifest; ADR-0013 D4 row 15). Also the Figures row and caps (ADR-0013 D8), wiring 16 (ADR-0006 D4), the `f6_present` step (ADR-0004 D2) and Boot stage 10 (d), (e) (ADR-0005 D9).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0014 is Accepted before the first story is written
