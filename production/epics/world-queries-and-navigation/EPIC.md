# Epic: World queries, bodies and navigation

> **Layer**: Foundation (Platform `core/world_query` and `core/nav_query`)
> **GDD**: docs/architecture/architecture.md (§ 6.6 and § 6.7. Platform module, no system GDD; its requirements are Movement's, Creature behaviour's and Hits')
> **Architecture Module**: `src/core/world_query/` (`WorldQuery`, `CylinderWalker`, `MoverRegistry` and its narrow views, `PartMover`), `src/core/nav_query/` (`NavQuery`, `PathQueue`)
> **Milestone**: 2 (The walk) for `WorldQuery`, `CylinderWalker` and the `MoverRegistry`; navigation is first needed at Milestone 3
> **Status**: Ready (parts Blocked: ADR-0001)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories world-queries-and-navigation`

## Overview

This epic builds the only way game code asks about the world. ADR-0010: the engine's space holds only static bodies: cell chunks, parts, and body-only walls at deep water's edge. Parts are moved only by their owner through one `PartMover` capability with `body_set_state`. Bodies (the party, creatures) and shots live in the `MoverRegistry`, tested by our own cylinder arithmetic over a 4 m grid. Every world question goes through `WorldQuery` (`ray`, `sweep`, `overlap`, `ground_at`, `cell_state`). One `CylinderWalker` moves the party and every pushed, lunging or falling creature. Navigation has one map per size class; a path is searched only in the 3 x 3 cells round the creature, from a first-in first-out queue served `paths_per_frame_max` a frame.

The record chose our own arithmetic over physics bodies because no body moves by simulation in play (architecture § 1, Physics row), which keeps the same ground at 30, 60 and 144 steps a second and keeps the HIGH-risk Jolt changes away from movement.

No registered requirement is this module's alone; it is the mechanism for the movement, behaviour and hits requirements listed below, whose stories live in their own epics.

Risks: Knowledge risk HIGH. The rays and shape casts from `_process` with Jolt on the main thread are measured safe (architecture § 6.6). Real-place behaviour waits on ADR-0001.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0010: Collision, bodies and navigation | The engine holds only static bodies; party and creature cylinders live in the `MoverRegistry`; every world question goes through `WorldQuery`; one `CylinderWalker`; one nav map per size class, 3 x 3 cells, first-in first-out `PathQueue` | HIGH |
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0010, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-movement-001, TR-movement-002, TR-movement-005, TR-movement-006, TR-movement-007, TR-movement-008, TR-movement-009, TR-movement-010, TR-movement-011, TR-movement-012, TR-movement-018, TR-movement-019, TR-movement-020, TR-movement-021, TR-movement-022, TR-behaviour-001, TR-behaviour-002, TR-behaviour-003, TR-behaviour-004, TR-behaviour-007, TR-behaviour-008, TR-behaviour-009, TR-behaviour-010, TR-behaviour-013, TR-behaviour-014, TR-behaviour-019, TR-behaviour-020, TR-behaviour-021, TR-roster-011, TR-actions-007, TR-actions-009, TR-hits-001, TR-hits-002, TR-hits-003, TR-hits-004, TR-hits-005, TR-hits-006, TR-hits-007, TR-hits-012, TR-hits-013, TR-hits-020, TR-hits-021, TR-hits-022, TR-conditions-019, TR-feedback-024, TR-sound-008

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- Real-place stories and bake data: **Blocked until ADR-0001 is accepted** (ADR-0010, Depends On and Guidelines). Every query is built and tested on hand-built test geometry now.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- Query counts per step are asserted in tests (ADR-0013 D10), never times
