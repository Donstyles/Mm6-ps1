# Epic: Frame loop, clocks and modes

> **Layer**: Foundation (Platform `core/frame` and `core/clock`, plus system 6 (Foundation in code, architecture § 3.3))
> **GDD**: design/gdd/game-flow.md
> **Architecture Module**: `src/core/frame/` (`FrameLoop`, `ClockSource`, `FrameTimer`), `src/core/clock/` (`ClockView`, `ClockWriter`), `src/flow/` (Game flow: mode stack, pause levels, slow requests, Loading's tasks, `ModeRequests`, `ModeChoices`)
> **Milestone**: 1 (Technical setup). The play modes' rows (Exploring, Pause, Watching, the stand-in Defeat) are exercised again in Milestone 3's combat room
> **Status**: Ready (parts Blocked: ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted (the RenderBridge's `f6_present` step lifted; ADR-0014 is still Proposed)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13
> **Stories**: 40 stories (see Stories below)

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
| TR-frame-001 to TR-frame-006 | The Platform `core/frame` module's own requirements (FrameLoop, its refusals, hand-driven frames, the physics pins, the frame ban check, FrameTimer), registered 2026-12-13 by `/create-stories`, one per story (see each story) | ADR-0004, ADR-0013 ✅ |

**Requirements covered by Accepted ADRs**: 25 / 25

### Untraced Requirements

None.

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13) marks them. No story is written for these parts until the record is accepted.

- The `f6_present` step of Figures: **Blocked until ADR-0014 is accepted** (manifest, Blocked Until Accepted; ADR-0004 D2). Its slot in the fixed step order is named; nothing registers it yet.
- The `f6_present` step of the RenderBridge: **Unblocked 2026-12-13: ADR-0002 Accepted** (manifest 2026-12-13.2, Blocked Until Accepted; ADR-0004 D2). Its slot in the fixed step order is named; the render bridge (period-rendering epic) registers it when built.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | [FrameLoop runs every phase every frame in order, with the Deferrer's drains](story-001-frame-loop-runs-every-phase-in-order.md) | Integration | In Review | ADR-0004, ADR-0006 |
| 002 | [add_step refuses an unknown phase and a late add, and run_frames refuses a call inside a frame](story-002-add-step-refuses-unknown-and-late.md) | Logic | In Review | ADR-0004 |
| 003 | [A FrameLoop not driven by the engine runs only the frames a test asks for](story-003-loop-driven-by-hand-in-tests.md) | Integration | In Review | ADR-0004 |
| 004 | [project.godot pins the physics settings, and their cap equals MAX_FRAME_TIME](story-004-physics-pins-match-the-frame-cap.md) | Logic | In Review | ADR-0004 |
| 005 | [The frame ban check finds a second _process, machine time and engine-timed objects](story-005-frame-ban-check-finds-planted-lines.md) | Integration | In Review | ADR-0004, ADR-0013 |
| 006 | [Game flow's records and narrow bases are declared as ADR-0004's Appendix gives them](story-006-game-flow-records-and-bases.md) | Logic | In Review | ADR-0004, ADR-0005, ADR-0006 |
| 007 | [Game flow answers a request in its frame and applies it at the start of the next](story-007-game-flow-applies-requests-next-frame.md) | Logic | In Review | ADR-0004 |
| 008 | [Game flow writes the world step by formula 2 and cuts a frame at 1.0 s](story-008-game-flow-writes-the-world-step.md) | Logic | In Review | ADR-0004 |
| 009 | [Game flow's schema reads its knobs and mode table from data](story-009-flow-schema-reads-knobs-and-modes.md) | Logic | In Review | ADR-0007, ADR-0004 |
| 010 | [The shipped mode table holds the combat room's six modes with rule 11's values](story-010-milestone-one-mode-rows.md) | Config/Data | In Review | ADR-0007, ADR-0004 |
| 011 | [A mode change is announced in rule 20's order, each announcement once](story-011-announcements-in-rule-20-order.md) | Logic | In Review | ADR-0004, ADR-0006 |
| 012 | [Loading runs its tasks one at a time, one slice a frame, and ends after the last](story-012-loading-runs-one-slice-a-frame.md) | Logic | In Review | ADR-0004 |
| 013 | [The launch announces Boot on frame 1 and leaves it for Title, or for Loading with the launch tasks](story-013-launch-leaves-boot-for-title-or-loading.md) | Integration | In Review | ADR-0004 |
| 014 | [A close request begins closing in the frame it is read, in any mode, and abandons Loading's tasks](story-014-closing-begins-in-any-mode.md) | Integration | Complete | ADR-0004 |
| 015 | [The level in force is the most stopped level on the stack, and Stopped when the stack is empty](story-015-level-in-force-from-the-stack.md) | Logic | Complete | ADR-0004 |
| 016 | [Staged holds the world clock, Stopped holds world and stage, and stopping is prompt](story-016-stopped-and-staged-hold-their-clocks.md) | Logic | Complete | ADR-0004 |
| 017 | [The slowest live slow request sets world speed, each cut at slow_max_duration on the interface clock](story-017-slow-requests.md) | Logic | Complete | ADR-0004 |
| 018 | [After Running returns, the world clock waits resume_delay on the interface clock](story-018-resume-delay.md) | Logic | Complete | ADR-0004 |
| 019 | [Play time adds each frame's time while the level is not Stopped, at most 1.0 s a frame](story-019-play-time.md) | Logic | Complete | ADR-0004 |
| 020 | [Leaving an overlay puts the mode beneath back on top, and one mode is always on top](story-020-overlays-return-to-the-mode-beneath.md) | Logic | Complete | ADR-0004 |
| 021 | [A base change closes every overlay from the top down, and the stack refuses a repeat or a mode past its depth](story-021-base-change-closes-overlays.md) | Logic | Complete | ADR-0004, ADR-0005 |
| 022 | [Only the mode on top can be left, and only by its owner's token](story-022-only-the-owner-leaves.md) | Logic | Complete | ADR-0004, ADR-0005 |
| 023 | [Two requests in one frame are settled by priority, a displaced asker is told once, and Defeat is never lost](story-023-priority-displaced-and-held-defeat.md) | Logic | Complete | ADR-0004 |
| 024 | [A swap replaces the top in one change, and only one change is applied a frame](story-024-swap-is-one-change-a-frame.md) | Logic | Complete | ADR-0004 |
| 025 | [A mode's next phase changes its context in one announcement, and plates_wanted follows the phase](story-025-defeat-phases-and-plates.md) | Logic | Complete | ADR-0004, ADR-0011 |
| 026 | [Game flow announces only on a change and keeps nothing new per frame](story-026-announces-only-on-a-change.md) | Logic | Complete | ADR-0004, ADR-0013 |
| 027 | [In F0 the answers to a change run before Loading's slice, which sees Loading in force](story-027-f0-answers-run-before-the-slice.md) | Integration | Complete | ADR-0004, ADR-0006 |
| 028 | [A Loading with no progress for loading_stall_time raises the stall notice while its tasks go on](story-028-loading-stall-notice.md) | Logic | Complete | ADR-0004 |
| 029 | [A failed task goes to Title with a message, or offers try again from the first task, never the leave](story-029-failed-task-title-or-try-again.md) | Logic | Complete | ADR-0004 |
| 030 | [A failed leave task, giving up on one, or a Deferrer overflow ends play: Title, or quit only](story-030-leave-failure-give-up-and-overflow-end-play.md) | Logic | Complete | ADR-0004, ADR-0006 |
| 031 | [Each choice on a mode Game flow owns does what Decision 9's table says, and anything else is refused](story-031-mode-choices-table.md) | Logic | Complete | ADR-0004, ADR-0005 |
| 032 | [A Game flow notice displaces a kit notice, a kit notice waits behind one, and a notice over Loading takes Menu input](story-032-game-flow-notices-and-the-kit.md) | Logic | Complete (Game flow half; kit half pending) | ADR-0004, ADR-0011 |
| 033 | [A mode row with no pause level or an unknown input context is refused at start and named in the report](story-033-bad-mode-row-refused-at-start.md) | Logic | Complete (named in the report; row not dropped, see notes) | ADR-0007, ADR-0004 |
| 034 | [open_system_menu puts Pause on top next frame, only where the mode allows it](story-034-system-menu-opens-pause.md) | Integration | Complete | ADR-0004, ADR-0006, ADR-0009 |
| 035 | [Losing window focus puts Pause on top within two frames when pause_on_focus_loss is on](story-035-focus-loss-pauses.md) | Integration | Complete | ADR-0004, ADR-0006, ADR-0015 |
| 036 | [A lost controller pauses with its reason and notice, and both rule 17 reasons in one frame pause once](story-036-controller-lost-pauses-with-reasons.md) | Integration | Complete | ADR-0004, ADR-0006 |
| 037 | [A controller lost during Loading pauses play when it begins, unless a device has answered since](story-037-lost-controller-remembered-through-loading.md) | Logic | Complete | ADR-0004 |
| 038 | [Party down enters the stand-in Defeat, which holds Watching for party_down_hold of stage clock](story-038-stand-in-defeat-watching-hold.md) | Logic | Complete (the `party_down` wire and catalogue row wait for `PartyStats`) | ADR-0004, ADR-0006, ADR-0018 |
| 039 | [FrameTimer, when on, times every step, phase and frame; when off it costs nothing but marks](story-039-frame-timer-times-steps-and-phases.md) | Logic | Complete | ADR-0013, ADR-0004 |
| 040 | [Game flow's own work averages under 0.05 ms a frame (advisory)](story-040-game-flow-cost-advisory.md) | Logic | Complete | ADR-0013 |

Build order is the numbering inside this epic. Across epics, the order that unblocks Boot first (written 2026-12-13 by `/create-stories` under the owner's standing leave, "You decide. Strong foundation."):

1. events-and-wiring 001 to 004 (the `Deferrer`), then this epic's 001 to 005 (FrameLoop, pins, ban check).
2. This epic's 006 to 008 (`GameFlow._init`, `clock_source()`), then, once the data-and-text epic's `Schema`, `DataCatalog` and `MemoryDataSource` exist, 009 and 010 (Game flow's schema and shipped rows).
3. Boot story 010 (stages 2 to 6; it also needs the data-and-text, settings-and-options and input epics' Milestone 1 classes).
4. This epic's 011 to 013 (announcements, Loading, `GameFlow.start` and Boot to Title), with events-and-wiring 005 to 007 (catalogue, defer graph, `Wiring` and the static check).
5. Boot story 011 (stages 11 to 13).
6. This epic's 014 (closing), then Boot story 012 (`close_if_asked`).
7. events-and-wiring 008 to 011 and this epic's 015 to 032; events-and-wiring 012 after 030 and 013 after 023.
8. 033 to 038 as the input, settings-and-options and heroes-and-party epics land their bases; 039 and 040 with measuring-and-budgets.

Choices and notes:

- **Granularity.** `story_granularity: fine`: one criterion a story. Each criterion is a GDD acceptance criterion or an ADR-0004 or ADR-0013 Validation item; closely tied GDD criteria that test one rule share a story (AC-04 with AC-26, AC-05 with AC-27, AC-08 with AC-25, AC-03 with AC-39, AC-32 with AC-38, AC-17 with AC-37).
- **The minimal classes are extended, not duplicated.** `ClockView` and `ClockWriter` (Boot story 009) already match ADR-0004's Key Interfaces and are used unchanged; Game flow holds the only writer. `AppExit` is the existing base; Game flow calls it (story 014), App answers it (Boot stories 009, 012). `ClockSource`, `FrameLoop` and `ManualClockSource` are new (story 001).
- **Requirement IDs.** TR-frame-001 to TR-frame-006 registered 2026-12-13 for the Platform `core/frame` parts; Game flow's stories carry TR-flow ids.
- **Left to other epics, not written here.** GDD AC-06, AC-13, AC-14, AC-28, AC-29 (each world system, Input, Hero actions), AC-41 (the kit), AC-42 and AC-43 (Heroes and party, HUD, Milestone 3); ADR-0004 Validation 4's W1 half and 15 (Hero actions, Input), 16 (a manual `AnimationPlayer`: Figures, ADR-0014 Proposed), 17 (AC-06), 19 to 23 (real machines, the QA lead). TR-flow-017 and TR-flow-021 are the data-and-text epic's.
- **Readings taken under standing leave, for the technical director.** `GameFlow._on_overflowed` takes `overflowed`'s two arguments so the wire check's arity rule passes (stories 030; events 012); ruled 2026-12-13 by the technical director, ADR-0004's Key Interfaces changed to match. If `project.godot` comments do not survive the editor, the pins' citation lives beside their test (story 004).
- **No Blocked stories are written.** The `f6_present` step of Figures gets none until ADR-0014 is accepted. The RenderBridge's step was unblocked on 2026-12-13 (ADR-0002 Accepted); it is registered by the period-rendering epic's render bridge.
- **QL-STORY-READY: NOT ASSESSED.** The qa-lead agent could not be reached from the session that wrote the stories; each story's QA Test Cases point to `/qa-plan`.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/game-flow.md that this epic's milestone reaches is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- `FrameLoop` is the only `_process` in game code, proved by the static check the manifest names
- A test drives the loop frame by frame with a fixed `ClockSource` (ADR-0004 D10)
