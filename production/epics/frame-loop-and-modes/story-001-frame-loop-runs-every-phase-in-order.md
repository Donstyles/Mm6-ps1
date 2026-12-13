# Story 001: FrameLoop runs every phase every frame in order, with the Deferrer's drains

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

This is the spine every other module hangs on: the one `_process` in game code, running the named phases every drawn frame whatever the pause level. The phase order is the contract every later epic relies on, which is why it is built and tested first (EPIC.md Risks). It also adds the `ClockSource` base and the `ManualClockSource` fake, so the loop can be driven without Game flow; Boot story 011 then calls `FrameLoop.setup` at stage 12.

The clocks already exist: `ClockView` and `ClockWriter` (`src/core/clock/`, Boot story 009) match ADR-0004's Key Interfaces and are **used unchanged**. This story adds no clock fields and no second writer; `ManualClockSource` writes through a `ClockWriter` the test makes (tests are outside `spine_check`'s `ClockWriter.new(` ban, which covers `src/` only).

**GDD**: `design/gdd/game-flow.md` (rule 5: the world stopped by its clock, not by skipping work)
**Requirement**: `TR-frame-001`
*Registered 2026-12-13 by this run (Platform module `core/frame`); text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0004 Decision 1: `FrameLoop` is the only node with `_process`; each frame it runs `f0_modes` (a drain after each of its steps), then F1 (`clock_source.advance(frame_time)`, no steps, no drain), then `f2_input` to `f5_end_frame` (steps, then a drain), `f6_present` and `f7_between` (steps, no drain); before each phase it calls `deferrer.enter_phase(phase)`. Every phase runs every frame. ADR-0006 Decision 7: answers run at the drain after the phase of the announcement.
**ADR Version**: ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: both Accepted. The `f6_present` steps of Figures and RenderBridge rest on ADR-0014 (Proposed) and ADR-0002 (Accepted 2026-12-13); none is registered here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `process_mode = PROCESS_MODE_ALWAYS` so a stray `paused = true` cannot stop the loop (P2). `setup` runs before `add_child`; `driven_by_engine` is applied in `_ready` (P8; story 003). `@abstract` (4.5) for `ClockSource`.

**Control Manifest Rules (Foundation)**:
- Required: FrameLoop is the only node with `_process`; it runs every phase every frame in the D1 order. (ADR-0004 D1)
- Required: a step is `func(clocks: ClockView) -> void`, never awaits, reads time only from its `ClockView`. (ADR-0004 D2)
- Required: a Node takes its dependencies in `setup(...)` before `add_child`, sets `_set_up` and checks it in `_ready`. (ADR-0005 D2)
- Required: an adapter or fake lives in `tests/support/fakes/`. (ADR-0005 D3)
- Guardrail: FrameLoop, drains and the timer 0.1 ms a frame. (ADR-0013 D4 row 13)

---

## Acceptance Criteria

*From ADR-0004 Validation 10:*

- [x] **GIVEN** a `FrameLoop` set up with a real `Deferrer`, a `ManualClockSource`, the `ClockView` and `driven_by_engine` false, with two recording steps in `f0_modes` and one in every other phase, where one step in each of `f0_modes`, `f2_input` and `f5_end_frame` defers a recording answer, **WHEN** `run_frames(2, 1.0 / 60.0)` runs, **THEN** each frame's record is, in order: `enter_phase(f0_modes)`, step, drain, step, drain, `advance(1/60)`, then for each of `f2_input` to `f5_end_frame` `enter_phase`, its step, its drain (each deferred answer in the drain of its own phase), then `enter_phase(f6_present)`, step, `enter_phase(f7_between)`, step, with no drain after `f6_present` or `f7_between`; and `frame_index()` is 2.

---

## Implementation Notes

*Derived from ADR-0004 Decisions 1, 2, 10 and Key Interfaces:*

- `src/core/frame/clock_source.gd`: `@abstract class_name ClockSource extends RefCounted` with `@abstract func advance(frame_time: float) -> void`. Add it to Boot story 006's narrow-bases test list.
- `tests/support/fakes/manual_clock_source.gd`: `class_name ManualClockSource extends ClockSource`, `_init(writer: ClockWriter)`, `set_next(world_step, stage_step, world_speed = 1.0, level = RUNNING, world_running = true)`, `advance(frame_time)` writes `interface_step = frame_time` and the set values.
- `src/core/frame/frame_loop.gd`: `class_name FrameLoop extends Node`, `const PHASES` exactly as Key Interfaces; `setup(deferrer, clock_source, clocks, logger, driven_by_engine = true, timer: FrameTimer = null)`; `add_step(phase, step)`; `deferrer()`; `run_frames(n, frame_time)`; `_process(delta)` calls the same one-frame method as `run_frames`.
- `timer` is typed `FrameTimer`, which is story 039's. Until then declare the parameter and leave it null; if the class must exist to parse, add story 039's file with its class header only.
- Steps per phase are `Array[Callable]` built once; the frame loop allocates nothing per frame.
- `delta` is the only read of machine time (Decision 6). No `Time.*` call here (story 005's check).
- If the Deferrer's `PHASES` stub exists from events story 004, fill this file in around it.

---

## Out of Scope

- Story 002: `add_step` and `run_frames` refusals. Story 003: `driven_by_engine`. Story 039: `FrameTimer`.
- Game flow's real clock source: story 007. Registering the game's steps: Boot story 011.

---

## Files

- `src/core/frame/frame_loop.gd`
- `src/core/frame/clock_source.gd`
- `tests/support/fakes/manual_clock_source.gd`
- `tests/integration/frame/frame_phase_order_test.gd`
- `tests/unit/app/app_narrow_bases_test.gd` (add `ClockSource`)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/frame/frame_phase_order_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/events-and-wiring/story-004-deferrer-phase-checks.md`; `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md` (done: `ClockView`, `ClockWriter`)
- Unlocks: `production/epics/frame-loop-and-modes/story-002-add-step-refuses-unknown-and-late.md`, `production/epics/frame-loop-and-modes/story-003-loop-driven-by-hand-in-tests.md`, `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md` (its FrameLoop part)

---

## Implementation Notes (as built, 2026-12-13)

- Added `ClockSource` (`@abstract`, in `app_narrow_bases_test.gd`'s witness list via `ManualClockSource`), `ManualClockSource` fake, `FrameLoop`, and a header-only `FrameTimer` (`src/core/frame/frame_timer.gd`) so `setup`'s parameter parses; story 039 fills it in. `timer` is stored, not yet called. `ClockView`, `ClockWriter` and `AppExit` were used unchanged. The test's `SpyDeferrer` and `SpyClockSource` subclass the real classes to record call order. F0 drains after each step; with no F0 step there is no F0 drain. Steps per phase are built once in `setup`.
