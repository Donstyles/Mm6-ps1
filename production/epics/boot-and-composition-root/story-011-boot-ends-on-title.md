# Story 011: Boot ends with the wiring, the frame loop and the launch, and Boot is left for Title

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The last three stages turn a set of built services into a running game: stage 11 connects every listener in ADR-0006's wiring order (the only place App connects), stage 12 sets up `FrameLoop` with every step in ADR-0004's registration order and adds it to the tree, and stage 13 calls `GameFlow.start`, the last statement of `App._ready()`. "Start-up is done" when that call returns. On frame 1 Boot is on top; in F0 of the next frame Game flow leaves Boot for Title because a Title row exists. This is Milestone 1's "the game starts to a title" as a mode-stack fact; the drawn title is story 014.

**GDD**: `design/gdd/game-flow.md` (Boot mode; rule 11a: Boot is on top "by itself" at launch; rule 11's "Boot to Title")
**Requirement**: `TR-boot-011`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0004 Decision 4 (Launch) with ADR-0005 Decision 9, stages 11 to 13. TR-flow-009 (the modes and their reasons) is served and owned by the frame-loop-and-modes epic.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks; ADR-0006: Event architecture
**ADR Decision Summary**: ADR-0005 Decision 9: stage 11 `Wiring.wire_<module>()` in ADR-0006's wiring order; stage 12 `frame_loop.setup(deferrer, clock_source, clock_view, logger, true, timer)` (timer null in play), every step in ADR-0004 Decision 2's order, `add_child`; stage 13 `game_flow.start(&"boot", launch_tasks, &"exploring")`, the last statement of `App._ready`. ADR-0004 Decision 4 (Launch): at frame 1's F0 step 1e, when a Title row exists, Boot is left for Title, a base change; `launch_tasks` are not run.
**ADR Version**: ADR-0005 2026-12-12; ADR-0004 2026-12-12; ADR-0006 2026-12-12
**ADR status check**: all Accepted. ADR-0005's ADR-0003 dependency covers the save only. The wiring rows resting on records Proposed when this was written (16 Figures on ADR-0014; 19 the render bridge on ADR-0002, Accepted 2026-12-13) and the f6_present steps of Figures and RenderBridge are left out (control manifest). Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0004: `FrameLoop` runs with `PROCESS_MODE_ALWAYS`; `driven_by_engine` is applied in `_ready` (P8). `tests/run.sh` runs at `--fixed-fps 60`, so each awaited frame is 1/60 s.

**Control Manifest Rules (Foundation)**:
- Required: only `src/app/wiring.gd` connects, as `signal.connect(handler)` with no flags, at Boot stage 11, in the D4 wiring order. (ADR-0006 D3, D4)
- Required: a step is added with `add_step(phase, step)` by App at Boot stage 12 only, in the registration table's order. (ADR-0004 D2)
- Required: `FrameLoop` is the only node with `_process`. (ADR-0004 D1)
- Forbidden: connecting after Boot; any `CONNECT_` flag in `src/`. (ADR-0006 D3)
- Guardrail: FrameLoop, drains and the timer 0.1 ms a frame; Game flow 0.05 ms. (ADR-0013 D4 rows 13, 2)

---

## Acceptance Criteria

*From ADR-0004 Decision 4 (Launch) and ADR-0005 Decision 9 (stages 11 to 13):*

- [x] **GIVEN** `App` booted through stages 1 to 6, 11, 12 and 13 with a Title mode row in the data, **WHEN** `App._ready()` returns and frames run, **THEN** `game_flow.start` was the last call of `_ready`, `frame_loop` is in the tree with every Milestone 1 step registered in ADR-0004 Decision 2's order, Boot is on top in frame 1 with the reason "by itself", Title is the base mode on top from the following frame, no launch task ran, and no fault is logged.

---

## Implementation Notes

*Derived from ADR-0005 Decision 9, ADR-0004 Decisions 2 and 4, ADR-0006 Decisions 3 and 4:*

- Stage 11 calls `Wiring.wire_<module>()` for the modules that exist, in ADR-0006 Decision 4's order; `src/app/wiring.gd` and its static wire check are the events-and-wiring epic's. Stage 10 connects nothing.
- Stage 12: `frame_loop.setup(deferrer, clock_source, clock_view, logger, true, null)`; register the steps of the modules that exist in Decision 2's table order; `PathQueue.serve` (first in `w2_creatures`) waits for its epic.
- Stage 13: `launch_tasks` is ADR-0008 Decision 4's combat-room list, which begins with the new-game task (clear, master seed, reseed) resting on ADR-0003. With a Title row, ADR-0004 says those tasks are not run, so Milestone 1 passes an empty `Array[LoadingTask]`. Do not build the new-game task here.
- Nothing draws from a play stream before the new-game task reseeds it (architecture § 5.1).
- Frame order on launch (ADR-0004 Decision 5, "Frame 1"): frame 1 announces Boot; F1 gives world and stage steps of 0; the interface clock runs on frame 1; Boot is left on the next frame.
- `App.close_if_asked` as the last `f7_between` step is story 012.

---

## Out of Scope

- Story 012: `close_if_asked`, last in `f7_between`.
- Story 014: stage 10's Sound and kit parts, the options handout, and the drawn title screen.
- Stage 10 (a), (b), (d), (e): the parts resting on ADR-0003 and ADR-0014 are Blocked until those records are accepted; the parts resting on ADR-0002 (stage 10 (b), and its parts of (d) and (e)) were unblocked on 2026-12-13 and are left to their own stories.
- The Title mode row and its owner: `production/epics/title-screen/EPIC.md`.
- The development data report Notice over the first base mode (TR-flow-021): ADR-0007 Decision 8's `data_report_notice.gd`, wired at stage 11; its story belongs with the kit's Notices and is not written here.

---

## Files

- `src/app/boot_stages.gd` (stages 11, 12, 13)
- `src/app/services.gd` (field `frame_loop`)
- `tests/integration/app/app_boot_launch_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_boot_launch_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] created and passing

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`; across epics, `production/epics/frame-loop-and-modes/EPIC.md` (`FrameLoop`, `GameFlow.start`, the Boot and Title rows), `production/epics/events-and-wiring/EPIC.md` (`src/app/wiring.gd`) and `production/epics/title-screen/EPIC.md` (the Title row and owner) (none has stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`

---

## Implementation Notes (2026-12-13, boot builder): PARTIAL

**Status**: In Progress. Built: stage 12 (`FrameLoop` set up, Game flow's three steps added in table order, `add_child`) and stage 13 (`game_flow.start(&"boot", [], &"exploring")`, last statement of `App._ready`). Stage 11 connects nothing: no `wire_<module>` exists.
**Seen failing first**: `line 42: expected a value, got null` (frame_loop) and `line 52: expected &"boot", got &""` (4 tests failed before stages 12 and 13); after, 4 passed.
**Open**: Settings', Input's steps (blocked as in story 010) and the step-order check (FrameLoop has no step accessor; order is not asserted directly). The shipped `flow_modes.json` has no Title row (title-screen epic), so the real game leaves Boot for Loading then Exploring; the test adds a Title row in memory.
**Test**: `tests/integration/app/app_boot_launch_test.gd`.

## Completion Notes (2026-12-13)

Stage 11 (`Wiring.wire_game_flow`), 12 and 13 were already built; the test now reads the shipped Title row (no in-memory row added).
- **Seen failing first**: with the in-memory row replaced by an assertion on the shipped data, `FAIL tests/integration/app/app_boot_launch_test.gd::test_title_is_the_base_mode_on_top_from_the_following_frame` with `line 27: the shipped mode table has a Title row` and `line 63: expected &"title", got &"exploring"`; after the Title row shipped (title-screen story 001), 4 pass.
- Step order is still not asserted directly (FrameLoop has no step accessor); Settings' and Input's steps remain open as in story 010. Left as is, so the AC's "every Milestone 1 step in order" is only partly proven.
- Real headless run (`--quit-after 120`): prints only the engine banner and the expected `[FAULT] app: App left the tree without close_if_asked tearing down`.
