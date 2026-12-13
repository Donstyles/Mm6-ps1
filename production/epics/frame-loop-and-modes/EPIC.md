# Epic: Frame loop, clocks and modes

> **Layer**: Foundation (Platform `core/frame` and `core/clock`, plus system 6 (Foundation in code, architecture § 3.3))
> **GDD**: design/gdd/game-flow.md
> **Architecture Module**: `src/core/frame/` (`FrameLoop`, `ClockSource`, `FrameTimer`), `src/core/clock/` (`ClockView`, `ClockWriter`), `src/flow/` (Game flow: mode stack, pause levels, slow requests, Loading's tasks, `ModeRequests`, `ModeChoices`)
> **Milestone**: 1 (Technical setup). The play modes' rows (Exploring, Pause, Watching, the stand-in Defeat) are exercised again in Milestone 3's combat room
> **Status**: Ready (parts Blocked: ADR-0002, ADR-0014)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: Not yet created: run `/create-stories frame-loop-and-modes`

## Overview

This epic builds the spine every other module hangs on: the one `_process` in game code, the named phases it runs every drawn frame whatever the pause level (`f0_modes`, the clock call, `f2_input`, `w1_heroes` to `w4_landings`, `f4_stage`, `f5_end_frame`, `f6_present`, `f7_between`), and Game flow, which owns the mode stack, the three pause levels, the three clocks and Loading's tasks. Game flow's GDD says why it matters to the player: when the world clock stops, the whole world holds still at once, without each system needing a pause rule of its own.

ADR-0004 settles the shape. Steps are registered once at Boot in a fixed order; Game flow alone writes the clocks in F1 from the engine's delta, capped at `max_play_step`; a mode change accepted in frame N is applied in F0 of N+1, one change a frame; the world is stopped by its clock, never by pausing the tree or `Engine.time_scale`. ADR-0013 adds `FrameTimer`, the one reader of machine time, as an optional collaborator of `FrameLoop`. ADR-0006 governs how Game flow announces (only on a change, in the order TR-flow-014 gives).

For Milestone 1 the epic must deliver the loop, the clocks, the mode stack with its data rows, and the Boot, Loading and Title rows that let the game start to a title. The combat room's modes (Exploring, Pause, Watching, the stand-in Defeat, Notice) are data rows and rules here too, so they are built and unit-tested now, and played in Milestone 3.

Risks: Knowledge risk is HIGH (4.5 to 4.7 are past the model's knowledge). The phase order is the contract every later epic relies on; a change to it after the play modules exist is expensive, which is why it is built and tested first. Loading's tasks are built here as a mechanism; the real place tasks belong to the world-structure epic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Frame order, modes and clocks | One `FrameLoop._process` runs the same phases every frame; Game flow alone writes the world, stage and interface clocks in F1; a mode change accepted in frame N applies in F0 of N+1; Loading runs tasks a bounded slice a frame | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0006: Event architecture | Typed past-tense signals on the narrowest base, no bus; only App connects, in one wiring order; a handler records or defers to the one `Deferrer`, drained after each phase | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-flow-001 | Modes and phases as data rows (seven fields); adding a mode is data plus an owner | ADR-0004 ✅ |
| TR-flow-002 | A mode stack with a base mode at the bottom; `max_stack_depth` | ADR-0004 ✅ |
| TR-flow-003 | Three pause levels; the level in force is the most stopped on the stack | ADR-0004 ✅ |
| TR-flow-004 | Three clocks: world, stage, interface; reading machine time anywhere else is a fault | ADR-0004 ✅ |
| TR-flow-005 | `world_step = min(frame_time, max_world_step) x world_speed x world_running`; `frame_time` never more than `max_play_step` 1.0 s | ADR-0004 ✅ |
| TR-flow-006 | Slow requests (slowest wins, cut at `slow_max_duration` on the interface clock); `resume_delay` | ADR-0004 ✅ |
| TR-flow-007 | A request answered in its frame, applied at the start of the next; one change a frame; priority; Defeat never lost | ADR-0004 ✅ |
| TR-flow-008 | Only the owner leaves its mode; a base change closes overlays top down, "closed from outside" | ADR-0004, ADR-0005 ✅ |
| TR-flow-009 | The combat room's modes (Boot, Loading, Exploring, Pause, Defeat stand-in, Notice owned by Game flow) and their reasons | ADR-0004 ✅ |
| TR-flow-010 | Party down leads to Defeat; Watching lasts `party_down_hold` 1.5 s on the stage clock | ADR-0004 ✅ |
| TR-flow-011 | No fight mode; nothing queued while the world is stopped; a play press during the resume delay is dropped | ADR-0004 ✅ |
| TR-flow-012 | Starting again, pause menu, play-cannot-go-on cases (controller, focus, load, an internal fault handled as a failed leave), closing never refused | ADR-0004, ADR-0006, ADR-0008 ✅ |
| TR-flow-013 | Loading as tasks reporting progress and a result; stall after `loading_stall_time` raises a notice while tasks go on; retry re-runs the load from the first task, never the leave; a leave failure goes to Title or quit-only | ADR-0004, ADR-0008 ✅ |
| TR-flow-014 | Announcement order: what changed, level if changed, top mode + phase + context + reason | ADR-0004, ADR-0006 ✅ |
| TR-flow-015 | Play time on `play_step` | ADR-0004 ✅ |
| TR-flow-016 | Focus loss enters Pause when `pause_on_focus_loss` is on | ADR-0004 ✅ |
| TR-flow-018 | At most 0.05 ms a frame (proposal) | ADR-0013 ✅ |
| TR-flow-019 | Notice mode owned by Game flow, each notice by its asker; a Game flow notice displaces a kit notice, which keeps its queue head; no notice takes an answer in its first shown frame | ADR-0004, ADR-0011 ✅ |
| TR-flow-022 | Announces only on a change and keeps nothing new per frame | ADR-0004, ADR-0013 ✅ |

**Requirements covered by Accepted ADRs**: 19 / 19

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The `f6_present` steps of Figures and the RenderBridge: **Blocked until ADR-0014 and ADR-0002 are accepted** (manifest, Blocked Until Accepted; ADR-0004 D2). Their slots in the fixed step order are named; nothing registers them yet.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- `FrameLoop` is the only `_process` in game code, proved by the static check the manifest names
- A test drives the loop frame by frame with a fixed `ClockSource` (ADR-0004 D10)
