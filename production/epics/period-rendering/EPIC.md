# Epic: Period rendering and the render bridge

> **Layer**: Core
> **GDD**: docs/architecture/adr-0002-rendering-path.md (system 4 has no GDD (Not Started); ADR-0002 stands in, and it is Proposed)
> **Architecture Module**: `src/render/` (render bridge, the one `Camera3D` under `PartyView`, sun, light pool, light masks, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, `WarmUpTask`)
> **Milestone**: 2 (The walk): the walk needs a picture
> **Status**: Blocked: rests on ADR-0002 (Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories period-rendering`

## Overview

This epic will build ADR-0002's shaders, lights and the render bridge: the one `Camera3D`, written once a frame last in its `f6_present` step from the party view's drawn pose (ADR-0017), the sun, the party's carried light and the effect lights, light masks, the global shader values, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, and the `WarmUpTask` run when a place loads.

**Status: Blocked.** ADR-0002 (the rendering path) is Proposed. The roadmap records why: its first condition, the owner's look at a real creature, was not met (the owner turned the creature down on 2026-12-13), and it still waits for a run on a real graphics card. The renderer itself (Compatibility in ADR-0002; Forward+ in `project.yaml` today) is Blocked by the manifest. No story is written for this epic until ADR-0002 is accepted.

It is listed now so the gap is visible: Milestone 2's walk, Milestone 3's fight and the benchmark all need a picture, so ADR-0002's acceptance is on the critical path from Milestone 1 onward.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

The record this module rests on, ADR-0002, is Proposed and is not a governing ADR until it is accepted. The table lists the Accepted records that already bind the module's edges.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0002, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-ui-001, TR-feedback-004, TR-feedback-006, TR-feedback-008, TR-feedback-009, TR-feedback-014, TR-feedback-018

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The whole module: `src/render/` is **Blocked until ADR-0002 is accepted** (manifest, Source Folder Layout). Render bridge camera write, `ViewKick` and `PictureView` (ADR-0017 D5, D6); `WarmUpTask` (ADR-0008 D4); the rendering budget row, draw calls, primitives and instance uniforms (ADR-0013 D4 row 16, D5); render-data knobs (ADR-0007).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0002 is Accepted before the first story is written
