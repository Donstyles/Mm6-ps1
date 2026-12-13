# ADR-0004: Frame order, modes and clocks

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12

## Last Verified

2026-12-12 (first form and two revisions); amended 2026-12-13. Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents'
cloud container, Linux. Probes are in `prototypes/adr-probes/adr-0004/`; the world-query spike's
report is `prototypes/world-query-spike/REPORT.md`. All MEASURED:

| Probe | What it showed |
|---|---|
| P1 | `_process` runs by `process_priority`, then tree order, parent first. An input event sent during frame k reached `_input` after every `_process` of frame k |
| P2 | On their own time: default `AnimationPlayer`, unpaused `Tween`, `Timer`, `SceneTreeTimer`, `AnimatedSprite3D`. Held exactly: manual `AnimationPlayer`, a paused tween with `custom_step`. `time_scale` scales every delta. Pause spares `ALWAYS` nodes. Interpolation off by default |
| P4 | Delta is capped at `max_physics_steps_per_frame / physics_ticks_per_second` (8/60 by default; at 60/60 a 0.75 s hitch gave 0.7503, a 2 s one 1.0002). Frames near 0 s follow a hitch. Jitter fix 0: deltas match real time; 0.5: not. `--fixed-fps 60` gives 1/60 |
| P5 | `get_tree().quit()` inside `_process` lets that `_process` finish; no later frame runs |
| P6 | X11 window under Xvfb: close and focus loss arrive between `_process` calls; `auto_accept_quit` false keeps the game running; `WM_WINDOW_FOCUS_OUT` came in the frame of the loss, `APPLICATION_FOCUS_OUT` 16 frames later |
| P7 | A prototype of this record's loop and clock arithmetic parses; Game flow AC-07, AC-08, AC-15, AC-23, AC-27 pass; step order and `add_step` faults as Decision 2; 25 empty steps cost 13 to 17 µs a frame |
| P8 | `set_process(false)` before `add_child`, or before `_ready`, is undone at `_ready` for a node with `_process`; in `_ready` it holds |
| P9 | Jolt, 300 static trimesh bodies (173,400 triangles), 60 navigation regions, cap 60/60, 25 hitches of 1 s: next delta 1.000, 60 ticks, cost median 0.22 ms, worst 0.38 ms; twice the world, the same |
| P10 | `call_deferred` from `_process` runs after every `_process` of the frame (so after F7). Enum-typed returns, members and signal parameters parse and run. Two `ModeAsker`s with one label are not `is_same` |

Not measured: Windows, macOS, a window manager, a window drag, vsync, particles, `Skeleton3D`'s
manual mode (ADR-0014), anything on the reference machine (not named).

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are in the Review record.

## Summary

Game code has one `_process`, `FrameLoop`'s, which runs the same named phases every drawn frame,
whatever the level in force: `f0_modes`, the one clock call (F1), `f2_input`, `w1_heroes` to
`w4_landings`, `f4_stage`, `f5_end_frame`, `f6_present`, `f7_between`; modules add
`func(clocks: ClockView) -> void` steps at Boot, and the Deferrer drains after every phase but the
last two. Game flow alone writes the three clocks in F1 from the engine's delta, which is real time
up to 1.0 s (`max_play_step`, pinned as the engine's own cap). A mode change accepted in frame N is
applied first in F0 of N+1; Loading's tasks then run one bounded slice a frame, one task at a time,
with a run-once list that a retry never reaches. The world is stopped by its clock, never by
pausing the tree or `Engine.time_scale`; engine objects that keep their own time are banned or
stepped by hand. The close request and focus loss are recorded between frames and read in F0 and F2.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (main loop, processing, window notifications), Animation and Input at the edges |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`VERSION.md`) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/animation.md`, `modules/input.md`, `modules/physics.md`. None covers process order, delta, `time_scale`, pause, `auto_accept_quit` or focus: NOT SOURCEABLE, so probed. Names and defaults checked in the 4.7.2 class reference (`godot --doctool`) |
| **Post-Cutoff APIs Used** | `@abstract` (4.5; P7, P10). `AnimationMixer.callback_mode_process` manual (P2). `Skeleton3D.modifier_callback_mode_process` manual, `SpringBoneSimulator3D`, `LookAtModifier3D` (4.4+): none used yet (ADR-0014); a modifier added later sets `relative` explicitly (4.7 changed its default) |
| **Avoided** | Pause, `process_mode` or `time_scale` to stop the world; `_physics_process`; engine objects on their own time; `NOTIFICATION_APPLICATION_FOCUS_OUT`; deferred calls in play code; physics interpolation |
| **Verification Required** | Validation 19 to 23 on real machines; P1, P2, P4, P5, P8, P9, P10 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | ADR-0005 (step signature; `FrameLoop`, `ClockWriter`, `AppExit`, `ModeAsker`s built at Boot); ADR-0006 (drain points, `enter_phase`, `overflowed` heard by Game flow; it owns the Deferrer's rules and "the change in hand"); ADR-0007 (`ModeRow`, `FlowTuning`); ADR-0008 (the `LoadingTask` contract and run-once list; it writes the place tasks); ADR-0009 (input read in F2, stamped with `interface_time()`, releases on focus loss marked cancelled); ADR-0011 (interface clock; menus act in F2; `ModeChoices`); ADR-0012 (the clocks, `world_running()`, Sound in F6); ADR-0013 (loop and hitch-frame cost); ADR-0014 (world and stage steps; animation and skeleton advanced by hand); ADR-0015 (Settings' two steps); ADR-0017 (`step_view` last in `f4_stage`, `level_in_force()`, `frame_index()`); ADR-0018 (steps, phases, `LoadingTask`) |
| **Blocks** | Every Milestone-1 story. First: `FrameLoop`, `ClockView`/`ClockWriter`, Game flow's clock and mode stack |
| **Ordering Note** | Rests on no other record. Takes the frame as architecture document version 3 sets it (§ 5.1, § 6.4, § 6.5, § 6.9, § 7.3, § 13.2 to § 13.5), including § 13.3's `Deferrer` (`defer`, `drain`, `enter_phase`, `pending`) and `Log`, used and not redefined, and the world-query spike (§ 6.6). ADR-0001 to ADR-0003 do not touch the frame |

## Context

### Problem Statement

Thirteen GDDs state order rules inside a frame: who acts first in the world, when an end-of-frame
count is made with the world stopped, when a change shows, when a request takes effect. Godot's
processing (one `_process` per node in tree order, plus engine objects on their own time) does not
give that order. Six Foundation records cite phases by name, so the names, the step signature, the
clocks and the mode stack must be fixed before code.

### Current State

No game code. The architecture document proposes the frame (§ 6.5), `FrameLoop` (§ 13.2), the clock
view and writer (§ 13.3) and the engine-time table (§ 6.9), and leaves four things here (§ 15): the
order inside F0, the `LoadingTask` slice, frame 1, and where close and focus are read.

### Constraints

- Godot 4.7.2, GDScript, no autoloads (§ 6.1), injection (§ 6.2), data outside code.
- Tests run headless with `--fixed-fps 60` (delta 1/60, one physics tick a frame).
- Queries run on the main thread from `_process` and see changes at once (§ 6.6); nothing is
  simulated; physics is Jolt.

### Requirements

- Every order rule in the GDDs holds (39 rows below).
- A change accepted in frame N is in force for all of N+1, from its first clock step.
- With the world stopped, nothing in it moves, engine objects included.
- Heroes and party's count runs every frame, after every call of the frame.
- Loading never blocks a frame on a whole place; its stall is measured; a retry never repeats an
  unload. Game flow under 0.05 ms a frame (AC-34, advisory).

## Decision

### Decision 1: one loop on `_process`, every phase every frame

`FrameLoop` (`src/core/frame/frame_loop.gd`) is the only node in game code with `_process`; none has
`_physics_process`. Each frame it runs:

```
f0_modes      a drain after each    w4_bodies     steps, drain
F1            clock_source.advance  w4_shots      steps, drain
f2_input      steps, drain          w4_landings   steps, drain
w1_heroes     steps, drain          f4_stage      steps, drain
w2_creatures  steps, drain          f5_end_frame  steps, drain
w3_conditions steps, drain          f6_present    steps, no drain (queue must be empty)
                                    f7_between    steps, no drain
```

`f0_modes` drains after each of its steps (Decision 3). F1 is not a phase: no steps, no drain. Before each phase FrameLoop calls
`deferrer.enter_phase(phase)`. Every phase runs every frame, whatever the level; a stopped world is
a frame whose world step is 0, never one with phases skipped. Why: Heroes and party rule 10 counts
"even while the world is stopped", menus act in F2 with the world stopped, and one fixed list is the
order every GDD citation fits (§ 6.5). The names are the architecture document's, unchanged; "W1 to
W4" means `w1_heroes` to `w4_landings`.

**F7 announces nothing a screen shows.** It runs after F6, so it would show a frame late (HUD rule
3). F7 may write to disk and answer `closing_began`; a result a screen shows ("saved") is announced
from a step of the next frame.

### Decision 2: steps registered once, at Boot, in a fixed order

A step is a `Callable` of one signature, `func(clocks: ClockView) -> void`, added with
`add_step(phase, step)`; steps in one phase run in the order added. An unknown phase, or a call
after the first frame began, records one fault and adds nothing. A module may have more than one
step, each in a different phase and each listed here (ruling 23). App registers, at Boot stage 12:

| Phase | Steps, in order | Owner |
|---|---|---|
| `f0_modes` | `GameFlow.apply_pending`, then `GameFlow.step_loading` | 6 |
| `f2_input` | `InputSystem.read_input` and delivery; `Kit.step_interface`; `Settings.step_settings` (ADR-0015 Decision 8) | ADR-0009, ADR-0011, 28 |
| `w1_heroes` | Hero actions | 8 |
| `w2_creatures` | `PathQueue.serve` (ADR-0010), then Creature behaviour (timing, then thinks: Decision 11), stepping every creature in the roster at the frame's start | ADR-0010, 12 |
| `w3_conditions` | Conditions | 10 |
| `w4_bodies` | The parts' owner steps parts; Movement; creatures pushed by parts; the owner settles; creatures walk (ADR-0010 Decision 6); `Roster.step_read` last, at most 24 `MASK_WORLD` rays a frame (ADR-0018 Decision 13). Until system 14 exists a test-only owner steps parts and parts are frozen in play | 14, 2, 12, 13 |
| `w4_shots`, `w4_landings` | `Hits.step_shots`; `Hits.charge_landings` | 9 |
| `f4_stage` | `GameFlow.count_stage`; staged performers (39); Movement's second step, `PartyViewKeeper.step_view` (App registers `movement.view_keeper().step_view`), last, so the shown pose is built from this frame's final eye pose and any lease's pose (ADR-0017 Decision 8) | 6, 39, 2 |
| `f5_end_frame` | `HeroesAndParty.end_frame` | 7 |
| `f6_present` | `Kit.present`; HUD; Figures (poses, instance uniforms, then one `MoverFeet.write`, ADR-0002's); Combat presentation; Music (37, when written); Sound (last presentation step); RenderBridge (camera, light strengths and masks, global times) | ADR-0011, 30, ADR-0014, 31, 37, 36, 4 |
| `f7_between` | Save and load; `Settings.store_step` (ADR-0015 Decision 7); in benchmark builds the benchmark's step; then `App.close_if_asked` (always last) | 27, 28, ADR-0013, App |

In `f6_present` Combat presentation's step is added before Sound's, so a hit's sound is asked for
and started in the frame of the hit. `SoundRequests.play`, `stop` and `place` are called only from
`Kit.step_interface` in `f2_input` and from presentation steps in `f6_present` before Sound's step;
never from a signal handler or a play system. A request made after Sound's step, or in F7, starts at
the next frame's Sound step. In `f7_between` a module only records (and writes to disk); what
it recorded is acted on by its own step in the next frame's F0. The one exception is App's closing
step, `close_if_asked`, last in F7 (Decision 8). A step never `await`s and reads
time only from its `ClockView`. Game flow has no `f2_input` step:
`open_system_menu` and Input rule 18's device and focus events reach it as Input's announcements in
F2 (ADR-0009 names them); its handlers record and defer a named method, which asks for Pause in
F2's drain (rule 16, AC-16).

### Decision 3: the order inside F0

1. **`apply_pending`**:
   a. If `AppExit.close_requested()` is newly true, begin closing (Decision 8). **Once closing has
      begun, b to e are skipped**: nothing is applied or asked.
   b. Apply the one change accepted last frame, with rule 20's announcements (Decision 9). On
      frame 1 this is Boot's entry.
   c. If no stack change was applied, apply the first granted phase change whose mode is on top.
   d. If the top changed, look again at rule 17's held reasons; ask for Pause if they hold and the
      new top allows it.
   e. If Boot is on top and start-up is done, leave Boot (Decision 4, Launch).
2. **Drain**: the answers queued by step 1's announcements run now, against the world as it stands.
3. **`step_loading`**: if the Deferrer's `pending()` is not 0 it records one fault. While Loading is
   the base mode, the current task does one slice; once closing has begun it calls `abandon()`
   instead and runs no slice (Decision 4).
4. **Drain.**

Why: the change is applied before anything else, so a task's slice (an unload's collect among them)
sees this frame's level, Loading in force and the world stopped (LP-V5); and the drain between them
means no answer to an announcement runs against a world a slice has just refilled. Requests made in
F0 take effect at F0 of the next frame (rule 8).

**Change from § 13.2**, which gives F0 a second owner, "World structure's one loading step". Game
flow runs the tasks, since it owns Loading, its stall and its failure path (rule 18, formula 5);
leaving a place is a run-once task (Decision 4). A step for cells streamed in play, if ADR-0008 adds
one, goes between the two Game flow steps.

### Decision 4: Loading's tasks

`request_loading` takes two ordered lists and a base mode:

- **`leave_tasks`**, run once and never retried: leaving the old place (collect, `area_left`, free;
  § 5.3 PLACE CHANGE 1 to 3, LOAD 0), written by ADR-0008; empty when no place is loaded.
- **`tasks`**: what rule 18's "the same tasks again, from the first" re-runs.

They run as one sequence, `leave_tasks` first; a retry restarts at the first of `tasks`, so no code
path can reach an unload twice. Why not a promise in each task: the structure then holds whatever a
task's author does, for one extra argument.

- When a task becomes current, `begin()` is called once, then its first `run_slice(clocks)` in the
  same frame. One slice a frame, of the current task only: the GDD's tasks are ordered (rule 11b).
- `run_slice` returns `PROGRESSED` or `DONE` (progress), `WORKING` (nothing new, as a polled
  threaded load) or `FAILED`. A slice is bounded by the task's data, about a frame's work on the
  reference machine (ADR-0013); it never waits on a thread (§ 6.9).
- On `DONE` the next task becomes current next frame. After the last, Game flow asks for the base
  mode in that F0. A Loading with no tasks asks in the F0 that entered it, so ends next frame (AC-20).
- **`begin()`** leaves the task safe to run again from its start. **`abandon()`** lets go of what the
  task holds (a threaded request, half-made cells, an open file) and undoes no finished work. Game
  flow calls it once per task of the run that has begun, the current task first, then newest
  first, when the run stops: on `FAILED` (same `step_loading`), on "give up" or "try again" (next
  F0's `step_loading`), and on closing (Decision 8). A run that ends with every task `DONE` calls none.
- **Stall** (formula 5): if `clocks.interface_time() - last_progress_time >= loading_stall_time`
  (the last progress, first set when Loading began), Game flow raises the stall notice; "keep
  waiting" resets it. Slices go on under the notice; if the last task finishes then, Loading ends
  when the notice is left (a reading for Game flow's owner).
- **A failure in `tasks`** follows rule 18: Title with `failure_text_key()`, or with no Title the
  notice offering "try again" or "quit". "Try again" abandons nothing more (the run was abandoned
  on `FAILED`) and restarts at the first of `tasks`.
- **A failure in `leave_tasks`** cannot be retried: the old place is in an unknown state and play
  cannot go on (rule 17). With a Title, Title with the message (rule 18; a base change discards the
  world); with no Title, a notice offering "quit" only (a reading for Game flow's owner). Giving up
  on the stall notice while a leave task is current is a leave-task failure (rule 18: giving up is a
  failure).
- **The Deferrer overflows**: when `Deferrer.overflowed` is emitted (a drain hit `deferred_calls_max`
  and dropped the rest; the signal is ADR-0006's), play is no longer sound. One path in every build:
  at the cap the Deferrer logs a fault and emits `overflowed`; App wires it (ADR-0006 Decision 3) to
  `GameFlow._on_overflowed()`, which only records; the rest of that frame runs as it is, and
  the next F0 treats it exactly as a failed leave task.
- **A displaced Loading request**: Game flow keeps nothing; the asker decides whether to ask again
  (ADR-0008 for World structure).
- Tasks run in F0, before F1: they may read `interface_time()`, never a step value.

**Launch.** "Start-up is done" means App has finished Boot stages 1 to 13 and called
`GameFlow.start(boot_mode, launch_tasks, then_mode)` at stage 13; App says it because App runs the
stages, and collects the launch tasks (ADR-0008 Decision 4's combat room list). Start-up failure (a required file refused) is ADR-0007 Decision
8's: App draws its own screen before frame 1, never calls `start`, and no FrameLoop runs. At frame
1's F0, step 1e:
- a Title row exists: Boot is left for Title, a base change (rule 11, "Boot to Title"). Title
  replaces Loading: `launch_tasks` are not run; Title's owner (35) asks for Loading later.
- otherwise (the combat room): Loading with `launch_tasks`, no `leave_tasks`, then `then_mode`.

### Decision 5: the clocks, written once a frame in F1 by Game flow

Game flow implements `ClockSource` by an adapter and holds the only `ClockWriter`.
`advance(frame_time)` (formulas 1 to 4, rules 6, 7, 15, 21):

1. `ft = frame_time`; NaN, infinite or negative is read as 0 with one fault; then
   `ft = min(ft, MAX_FRAME_TIME)`, formula 4's `max_play_step`, 1.0 s, a constant (the GDD says it is
   not a design value).
2. `frame_start = view.interface_time()`; `now = frame_start + ft`.
3. Slow requests live while `now - made_at < min(asked, slow_max_duration) - TIME_EPSILON`;
   `world_speed` is the lowest live speed, or 1; dead ones are dropped.
4. `level`: applied in this frame's F0 (formula 1; empty stack gives Stopped).
5. Rule 15: when `level` turns Running, `running_since = frame_start`. `world_running` is true when
   `level` is Running and `frame_start - running_since >= resume_delay - TIME_EPSILON`.
6. `capped = min(ft, max_world_step)`; `world_step = capped * world_speed * (world_running ? 1 : 0)`;
   `stage_step = capped * (level <= STAGED ? 1 : 0)`; `interface_step = ft`.
7. `play_time += ft` when `level < STOPPED`.
8. `writer.write(world_step, stage_step, interface_step, world_speed, level, world_running)`.

`TIME_EPSILON` is 1e-6 s, a numerical guard. `slow()` records `made_at = clocks.interface_time()`;
Combat presentation calls it in F6, so it first counts at F1 of the next frame. `advance` emits and
defers nothing.

**`world_running()` against `level_in_force()`.** `ClockView.world_running()` is formula 2's
`world_running` exactly. It is what "while the world is not Running" means in the world's rules: W1's
acceptance of play presses, Hero actions rule 26, Hits rule 27, Conditions rule 24, Creature
behaviour rule 2, Movement rule 2. `level_in_force()` is for the level itself (panel or sheet,
stage sounds). **A press during the resume delay**, by the text: rule 15 holds only the world
clock; rule 14 covers Stopped and Staged and says nothing done there "may line up an act to happen
when the world runs again"; the delay exists so the player can get their hands back on the
controls. So W1 drops a play press delivered while `world_running()` is false, as while stopped.
The delay is 0 today; flagged to Game flow's owner.

**What each phase sees.** F2 to F7 see this frame's values. F0, before F1, sees last frame's:
`interface_time()` is the start of this frame; the steps, `frame_index()`, `level_in_force()` and
`world_running()` are last frame's. F0 may read absolute times, never add a step to anything.

**Frame 1.** At stage 13 Boot is the pending entry; the stack is empty and the level reads Stopped
(not logged at start-up). Frame 1's F0 applies Boot and announces it (no level change), then 1e
leaves Boot (Launch), applied on frame 2. Frame 1's F1 gives world and stage 0 and interface frame
1's delta. **Correction to § 5.1** (every step 0 on frame 1): the interface clock always runs.

### Decision 6: frame time is the engine's delta, real time up to 1.0 s

`frame_time` is `FrameLoop._process`'s `delta`, or `run_frames`' argument: the only read of machine
time in game code.

- **The engine's cap is pinned to the design's guard.** The cap is `max_physics_steps_per_frame /
  physics_ticks_per_second` (P4). `project.godot` pins `physics/common/physics_ticks_per_second = 60`
  and `physics/common/max_physics_steps_per_frame = 60`: a delta is real time up to 1.0 s
  (`max_play_step`) and cut there; `advance` cuts fake frames at the same constant. Cost: a frame
  after a hitch runs up to 60 physics ticks, 0.22 ms median and 0.38 ms worst with nothing simulated
  (P9). A unit test reads `project.godot` and checks the ratio equals `MAX_FRAME_TIME`. No run-time
  check: the value is a file setting, the test fails before any build ships, and at Boot stage 1
  there is no Game flow to show rule 17's notice.
- **Case (d), a 2 s hitch**: delta 1.0 (P4: 1.0002); world `min(1.0, 0.10) x speed` = 0.10 s; stage
  0.10 s; interface 1.0 s; play time +1.0 s; about 1.0 s of real time lost on every clock; frames
  near 0 s follow.
- **For Game flow's owner:** `frame_time` is real time since the last frame, never more than
  `max_play_step`, on every clock.
- **Frames of 0 s happen** (P4): every step accepts a world step of 0 while `world_running()`.
- **`physics/common/physics_jitter_fix = 0`**: the default bends deltas toward whole ticks (P4);
  nothing here is simulated.
- `Engine.time_scale` stays 1; physics interpolation stays off (P2).

### Decision 7: engine time is held to our clocks

The world is never stopped by `SceneTree.paused`, `process_mode` or `Engine.time_scale`; the tree is
never paused. `FrameLoop.process_mode` is `PROCESS_MODE_ALWAYS`, so a stray `paused = true` cannot
stop the loop (P2); a debugger break stops the whole main loop and is outside this. Extending
§ 6.9's table (which keeps its rows for input, Controls, `finished`, `ResourceLoader` polled at F0
and `VideoStreamPlayer` on the interface clock):

| Engine source | Rule |
|---|---|
| `AnimationPlayer`, `AnimationTree` | Manual callback mode; `advance(step)` from the owning step (P2, exact). ADR-0014 |
| `Skeleton3D` modifiers (`SpringBoneSimulator3D`, `LookAtModifier3D` transitions) | None used yet (ADR-0014). One added later: `MODIFIER_CALLBACK_MODE_PROCESS_MANUAL`, `advance(step)` from the owning step, and `relative` set explicitly (4.7 changed its default) |
| `Tween` (the kit makes none, ADR-0011), `Timer`, `SceneTreeTimer`, `AnimatedSprite2D/3D`, `AnimatedTexture`, particles, `RichTextLabel` effects | Not used; a frame or motion is chosen by a step from a clock |
| GUI's own timers (caret blink, tooltip) | Allowed: interface only, never a rule's timing |
| Doppler (`AudioStreamPlayer3D`, `Camera3D`) | Off (the default) |
| `NavigationAgent3D` avoidance | Not used; paths come from `NavQuery` in a step (ADR-0010) |
| Shader `TIME` | Not used. Shader code lives only in `.gdshader`/`.gdshaderinc`; the grep also covers `.tres`/`.tscn` and VisualShader time inputs |
| `call_deferred`, `set_deferred` (`CONNECT_DEFERRED`: never, ADR-0006 Decision 3) | Run after F7, outside the phases (P10); not in `src/` but `src/core/frame/` and `src/app/` |
| `AudioStreamPlayer` | Held and resumed by Sound in F6 (ADR-0012) |
| Physics ticks | Harmless: nothing simulated; queries from steps |

### Decision 8: close and focus, recorded between frames, read in F0 and F2

Both arrive between `_process` calls (P6).

- **Close.** App sets `get_tree().auto_accept_quit = false` at Boot stage 1; its `_notification`
  sets `AppExit`'s flag on `NOTIFICATION_WM_CLOSE_REQUEST` and nothing else. Game flow reads it first
  in F0 (step 1a; rule 19: never refused, never waits).
- **Beginning to close** (step 1a, or `quit_game()` from a screen's "Quit", rules 11b and 18): Game
  flow emits `closing_began`, calls `AppExit.exit_after_frame()`, which only records the wish, and
  applies nothing more. The rest of the frame runs; App's `close_if_asked`, the last `f7_between`
  step, then calls `teardown()` and `get_tree().quit()`; no later frame runs (P5).
  - From 1a: 1b to 1e are skipped; `step_loading` calls `abandon()` and runs no slice; F1 to F7 run
    as normal, world phases too (the frame ends anyway; stopping them would be one more special case).
  - From `quit_game()` in F2: it calls `abandon()` on Loading's begun tasks itself, since no later
    F0 comes; F3 to F7 run as normal. Requests after closing began get answers and are never applied.
  - **Save and load in F7 sees**: the stack and level as before this frame's F0 (from 1a) or as F0
    left them (from F2); `closing_began` heard and drained; world values after this frame's world
    phases. What it writes is its rule.
- **Focus.** InputReader records `NOTIFICATION_WM_WINDOW_FOCUS_OUT` and `_IN` in its buffer, not
  the application notifications (P6: 16 frames late). F2 delivers it: Input releases every held
  action **and marks it cancelled** (Input rule 18), and announces the loss. The world phases still
  run that frame, so Hero actions treats a cancelled release as no release: a held wind-up does not
  fire. Game flow's listener defers its rule-17 check to F2's drain, which asks for Pause ("window
  in the background") if `pause_on_focus_loss` is on and the top allows it: Pause is on top at
  N+1 (AC-18). A lost controller goes the same way (AC-17). **Change from § 6.9**, which reads focus
  at the next F0 and names the application notifications.

### Decision 9: the mode stack

Game flow keeps `_stack` (bottom first; each entry's row, owner `ModeAsker` and phase), `_accepted`
(at most one stack change this frame, with asker and priority), `_granted_phases`, `_held_defeat`
and `_reasons` (rule 17). Requests are answered at once against this frame's stack by rules 8 to 12
and return a `RequestAnswer`. This record fixes only what the GDD leaves open:

- **Who asks** is a `ModeAsker`, a token App makes once at Boot for each module that may ask
  (ADR-0005 decides who gets one). The asker that entered a mode owns it. Game flow compares tokens
  with `is_same`, never by label (P10), so only the owner leaves, swaps or moves the phase of its
  mode (rules 2a, 10). Game flow's own token is private; the label is for logs.
- **The reason on top** (rule 11a) is derived, so `request` takes none: "asked by the player" for
  Pause on `open_system_menu`; "controller lost" and/or "window in the background" for Pause by rule
  17; "returned to" when the mode above went; "by itself" for Boot and the base mode Loading ends
  into; otherwise "asked by its owner" (a held Defeat included).
- **Priority**: a change has the priority of the mode it enters (a swap: the new one); **a leave has
  that of the mode left** (a reading; rule 9 speaks of entering only). A Notice's leave that
  releases a held Defeat is one change at Defeat's priority, announced "replaced on top" (rule 8a).
- **Displaced**: a request accepted this frame is displaced only by a request of higher priority
  accepted later in the same frame; its asker is told `displaced` once. A request not above the one
  pending is refused in its `RequestAnswer`, never told as a `displaced` event. An asker told
  `displaced` that asks again in the same frame is answered the same way, by priority.
- **The player's choice on a mode Game flow owns**: Pause, the stand-in Defeat, and the notices
  Game flow raises (rules 17, 18). Its token is private, so the screens send the choice through a
  second narrow base, `ModeChoices`, which App hands only to the interface layer (a capability is an
  object you were handed, ADR-0005 Decision 4); Game flow answers it through an adapter that holds
  only method Callables (ADR-0005 Decision 3 rule 4). `choose(mode_id, choice)` is accepted only when
  `mode_id` is on top, Game flow owns it, and the choice is one it offers; anything else is refused
  with one fault. Like `request`, it is answered at once and applied at the next F0. The choices:

  | Mode | Choices | Effect |
  |---|---|---|
  | `pause` | `resume`, `quit` | leave Pause; `quit_game()` |
  | `defeat` (stand-in, Menu phase) | `try_again`, `quit` | Loading with the launch tasks (rule 11b); `quit_game()` |
  | `notice`, kind `stall` | `keep_waiting`, `give_up` | leave it, stall count from 0; a failure (Decision 4) |
  | `notice`, kind `failure` | `try_again`, `quit` | leave it, restart `tasks`; `quit_game()` |
  | `notice`, kind `quit_only` (leave failure, overflow) | `quit` | `quit_game()` |
  | `notice`, kind `controller_lost` | `dismiss` | leave it (any input answers it; Pause stays) |

  Pause's and Defeat's choices are their `ModeRow.choices`; a notice's are those Game flow gave it
  when it asked for it. System 35's screens add their own rows later.
- **Two askers of Notice.** Game flow owns the mode (its row, priority, level, the stack rule); each
  instance on the stack is owned by the asker whose token asked for it, as for every overlay. The
  interface kit owns the notice queue and the one Notice screen. A kit notice is asked with the
  kit's `ModeAsker` and left by the kit with `leave(&"notice", kit_asker)` when the player answers,
  never through `ModeChoices` (`choose` on it is refused, as above). Game flow's notices are entered
  with its token, drawn by the same screen and answered through `choose`. `top()` carries
  `notice_kind` and `choices` when Game flow owns the Notice on top; both are empty otherwise. Both
  asks are Notice at priority 95, so the priority rule cannot order them; this is its own rule:
  - **Game flow over the kit**: a Game flow notice asked while a kit notice is on top, or pending,
    displaces it in one change, announced "replaced on top". The kit's asker is told `displaced`; the kit keeps that notice at the head of its
    queue and asks again when the top is free. "No mode on the stack twice" stands.
  - **The kit over Game flow**: a kit notice asked while a Game flow notice is on top, or pending, is
    refused in its `RequestAnswer`, never told as an event; the kit keeps it queued.
- **When**: from any step of any phase but `f6_present`, and from drains. A handler never asks; it
  defers a named method that asks (§ 7.1). Save and load's leave of Saving in F7 (§ 5.3) is allowed.

`apply_pending` applies `_accepted` in one go: a base change tells each overlay's owner
`closed_from_outside`, top down (AC-03), and drops a held Defeat; then the stack changes, the level
is worked out (formula 1), and `mode_changed`, `level_changed` (only if changed) and `top_changed`
are emitted (rule 20). A phase change emits `mode_changed` (`PHASE_CHANGED`) and `top_changed`.
`top_changed` is emitted whenever any field of `TopState` changes, `base_mode_id` included.
`plates_wanted` is set in F0 with the phase, from the row's `phase_plates`; the HUD reads only it
(ADR-0011 Decision 7) and never names a mode.
`base_mode_id` is always set once Boot is applied in frame 1's F0 (Frame 1, Decision 5); it is never
`&""` after that. Readers take the base mode from `top()`, never by rebuilding the stack.
Records are made per change, never per frame. Defeat's Watching count (rule 11b) is `count_stage` in
`f4_stage` on `stage_step()`, so a Stopped mode over Defeat holds it (AC-40).

### Decision 10: how tests drive the loop and one step

- **One step**: a `ClockView` and `ClockWriter`; `write(...)`; call `module.step_x(view)`.
- **The loop without engine frames**: `FrameLoop.setup(..., driven_by_engine = false)`, add it under
  `scene_root`, `run_frames(n, frame_time)` with a `ManualClockSource` or the real Game flow.
  **Correction to § 13.2**: `setup` runs before `add_child`, and the engine turns processing back on
  at `_ready` (P8), so `setup` stores the flag, `_ready` applies it, and `_process` returns when it is
  false. A stepped test feeds input by writing InputReader's buffer.
- **The whole game**: App driven by the engine, `await frames(n)` under `tests/run.sh`.
- `run_frames` during a frame records one fault and does nothing.

### Decision 11: two readings stated, not settled here

- **W2's inner order** (§ 19 row 16): Creature behaviour rule 3 does not say whether thinks come
  before timing. W2 is "timing, then thinks"; the GDD's owner decides; only that step changes.
- **"The change in hand"** (H&P rule 19, Conditions rule 21; § 7.3, § 19 row 23): read by the
  architecture as the announcing step. The drain at the end of each phase is never early for H&P
  rule 19: it comes after the change and all its announcements. If the owners choose "at once after
  the change", drains move inside steps and § 7.3 rule 3 changes; ADR-0006 settles it.

### Key Interfaces

`Deferrer` and `Log` are § 13.3's, as written. Game flow's records are in the Appendix.

```gdscript
# src/core/clock/clock_view.gd
## Read-only clocks for this frame; fields set only by ClockWriter.
class_name ClockView extends RefCounted
enum Level { RUNNING = 0, STAGED = 1, STOPPED = 2 }
## World seconds this frame: 0 when stopped, waiting to resume, or at speed 0.
func world_step() -> float
func stage_step() -> float
## The frame's time, at most 1.0 s; never stopped.
func interface_step() -> float
func world_time() -> float
func stage_time() -> float
## In F0, the start of this frame; from F2 on, its end.
func interface_time() -> float
func world_speed() -> float
## Formula 2's world_running: level Running and resume_delay passed (rule 15).
func world_running() -> bool
## Written in F1 from the stack F0 left. From F2 to F7 it is this frame's level and reflects every
## mode change of this frame, since changes are applied only in F0; in F0 it is last frame's.
func level_in_force() -> ClockView.Level
## Frames advanced, raised in F1: one number for every step from F2 to F7 of a frame; F0's steps
## still see the previous frame's.
func frame_index() -> int

# src/core/clock/clock_writer.gd: Game flow only
class_name ClockWriter extends RefCounted
func _init(view: ClockView) -> void
## Sets steps, speed, level, world_running; adds each step to its time; frame_index += 1.
func write(world_step: float, stage_step: float, interface_step: float, world_speed: float,
    level: ClockView.Level, world_running: bool) -> void

# src/core/frame/clock_source.gd
## Advances the clocks by one frame; called by FrameLoop after f0_modes.
@abstract class_name ClockSource extends RefCounted
@abstract func advance(frame_time: float) -> void

# src/core/frame/app_exit.gd
## The window's close request and the way out; App answers it through an adapter, tests fake it.
@abstract class_name AppExit extends RefCounted
@abstract func close_requested() -> bool
## Only records the wish; App's close_if_asked, last in f7_between, calls teardown() then quit().
@abstract func exit_after_frame() -> void

# src/core/frame/frame_loop.gd
class_name FrameLoop extends Node
const PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes",
    &"w2_creatures", &"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings",
    &"f4_stage", &"f5_end_frame", &"f6_present", &"f7_between"]
## Stores its parts; process_mode ALWAYS; driven_by_engine applied in _ready (P8).
## timer (ADR-0013): when set, called around every phase and step and after F7; null in play.
func setup(deferrer: Deferrer, clock_source: ClockSource, clocks: ClockView, logger: Log,
    driven_by_engine: bool = true, timer: FrameTimer = null) -> void
## Unknown phase, or a call after frame 1 began: one fault, nothing added.
func add_step(phase: StringName, step: Callable) -> void
## Read-only, for the wiring test (§ 7.3 rule 1).
func deferrer() -> Deferrer
## n frames, synchronously; a call during a frame records one fault.
func run_frames(n: int, frame_time: float) -> void

# tests/support/fakes/manual_clock_source.gd
## interface_step is the frame_time advance is given; the rest as set.
class_name ManualClockSource extends ClockSource
func _init(writer: ClockWriter) -> void
func set_next(world_step: float, stage_step: float, world_speed: float = 1.0,
    level: ClockView.Level = ClockView.Level.RUNNING, world_running: bool = true) -> void
func advance(frame_time: float) -> void

# src/flow/loading_task.gd
## One task of a Loading (rule 18); one slice a frame at F0 while current.
@abstract class_name LoadingTask extends RefCounted
enum Status { WORKING, PROGRESSED, DONE, FAILED }
## Once each time it becomes current; leaves it safe to run from its start.
@abstract func begin() -> void
## One bounded slice; never waits; reads no step value.
@abstract func run_slice(clocks: ClockView) -> LoadingTask.Status
## Lets go of what it holds; undoes no finished work; at most once per run.
@abstract func abandon() -> void
@abstract func failure_text_key() -> StringName
@abstract func task_id() -> StringName

# src/flow/mode_asker.gd
## A token for one module that may ask for modes; made once at Boot by App; compared by is_same.
class_name ModeAsker extends RefCounted
func _init(label: StringName) -> void
## For logs only.
func label() -> StringName

# src/flow/mode_requests.gd
## Signals on the base (LP-S1).
@abstract class_name ModeRequests extends RefCounted
signal mode_changed(change: ModeChange)          # rule 20, first
signal level_changed(level: ClockView.Level)     # rule 20, second, only if changed
signal top_changed(top: TopState)                # rule 20, third
## event: &"displaced", &"held", &"closed_from_outside"
signal asker_told(asker: ModeAsker, mode_id: StringName, event: StringName)
signal closing_began()                           # rule 19
@abstract func is_announcing() -> bool           # tests and debug asserts only
@abstract func request(mode_id: StringName, asker: ModeAsker) -> RequestAnswer
## leave_tasks run once, never retried; tasks are what "try again" re-runs.
@abstract func request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
    then_mode: StringName, asker: ModeAsker) -> RequestAnswer
@abstract func leave(mode_id: StringName, asker: ModeAsker) -> RequestAnswer
@abstract func swap(mode_left: StringName, mode_entered: StringName, asker: ModeAsker) -> RequestAnswer
@abstract func next_phase(mode_id: StringName, asker: ModeAsker) -> RequestAnswer
## Rule 7: speed into 0..1, duration cut to slow_max_duration; interface clock.
@abstract func slow(speed: float, duration: float) -> void
## notice_kind and choices are set only when Game flow owns the Notice on top.
@abstract func top() -> TopState

# src/flow/mode_choices.gd
## The player's choice on a mode Game flow owns; handed only to the interface layer.
@abstract class_name ModeChoices extends RefCounted
## Accepted only when mode_id is on top, Game flow owns it and offers choice; else one fault.
## Applied at the next F0.
@abstract func choose(mode_id: StringName, choice: StringName) -> RequestAnswer

# src/flow/game_flow.gd
class_name GameFlow extends ModeRequests
const MAX_FRAME_TIME := 1.0   # formula 4's max_play_step; the engine cap is pinned to it
func _init(modes: Array[ModeRow], tuning: FlowTuning, writer: ClockWriter, clocks: ClockView,
    app_exit: AppExit, deferrer: Deferrer, logger: Log) -> void
## Boot stage 13, when stages 1 to 13 are done; never called on a start-up failure (ADR-0007 D8).
func start(boot_mode: StringName, launch_tasks: Array[LoadingTask], then_mode: StringName) -> void
## The adapter App hands to the interface layer.
func mode_choices() -> ModeChoices
## App connects Deferrer.overflowed to it; only records; the next F0 fails as a leave task would.
## Takes the signal's two arguments, typed as declared (ADR-0006 Decision 10 rule 2), unused.
func _on_overflowed(_last_method: StringName, _dropped: int) -> void
func clock_source() -> ClockSource
func level_in_force() -> ClockView.Level
func play_time() -> float
## Rule 19 from a screen: closing_began, abandon Loading's begun tasks, exit after the frame.
func quit_game() -> void
func set_pause_on_focus_loss(on: bool) -> void
func apply_pending(clocks: ClockView) -> void   # step, f0_modes, first
func step_loading(clocks: ClockView) -> void    # step, f0_modes, second
func count_stage(clocks: ClockView) -> void     # step, f4_stage
```

No public name shadows a member of `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` or
`Control`. `Logger` is a native class in 4.7.2 (P1) and is not used.

### Implementation Guidelines

1. `FrameLoop` must be the only script in `src/` with `func _process`; none may have
   `func _physics_process`.
2. A step must not `await` or call `run_frames`, and reads time only from its `ClockView`.
3. Game code must never write `SceneTree.paused`, `Engine.time_scale`, `process_mode` (but
   `FrameLoop`'s) or a physics setting. `project.godot` must pin `physics_ticks_per_second = 60`,
   `max_physics_steps_per_frame = 60` and `physics_jitter_fix = 0.0` (under `physics/common/`), each
   with a comment citing this record; a unit test must check the cap ratio equals `MAX_FRAME_TIME`.
4. CI grep in `src/`: `Time\.get_(ticks|unix|datetime|date|time)`, `get_process_delta_time`,
   `get_physics_process_delta_time`, `Engine\.(get_process_frames|get_physics_frames|get_frames_drawn)`,
   `\bpaused\s*=`, `time_scale`, `create_tween`, `AnimatedSprite`, `AnimatedTexture`, `call_deferred`,
   `set_deferred`, `CONNECT_DEFERRED`, `avoidance_enabled\s*=\s*true`, `doppler_tracking`, plus
   § 6.9's list; `\bTIME\b` in `*.gdshader`, `*.gdshaderinc`, `*.tres`, `*.tscn`; `input_name = "time"`
   in `*.tres`, `*.tscn`. Exceptions only in `src/core/frame/` and `src/app/`, with a line saying why.
5. World rules that say "while the world is not Running" read `world_running()`; every world step
   accepts a world step of 0 while it is true.
6. Code in F0 must not add a step value to anything.
7. A `LoadingTask` is bounded by its own data, never waits on a thread, makes `begin()` repeatable
   and `abandon()` let go of what it holds.
8. A module asks only with its own `ModeAsker`; a screen on a mode Game flow owns uses only
   `ModeChoices`; a handler defers a named method that asks;
   `f6_present` calls on another owner only `ModeRequests.slow`, `SoundRequests` and
   `VibrationRequests.vibrate` (it makes the engine call itself; all run on the interface clock and
   change no play state); reads of `WorldQuery` and `MoverRegistry` are allowed (Figures, Combat
   presentation); F7 announces nothing a screen shows.
9. App sets `auto_accept_quit = false` at stage 1; its `_notification` only sets `AppExit`'s flag.
   InputReader records the window focus notifications.
10. `FrameLoop.setup` stores `driven_by_engine`; `_ready` applies it; `_process` returns when false.
11. Hero actions treats a release marked cancelled as no release.

## Alternatives Considered

### Alternative 1: run the loop from `_physics_process`

A fixed step, with interpolation for drawing. Rejected: Movement rule 24 asks for one step per drawn
frame and no separate fixed step, presentation would run on another beat, and the spike showed
`_process` is safe (§ 6.6). Kept only as § 6.6's fallback against an engine upgrade.

### Alternative 2: stop the world by pausing the tree or by `Engine.time_scale`

Engine objects would stop by themselves. Rejected: `time_scale` slows the interface too (P2),
against rule 7; pause has no Staged level or held stage clock; world logic is RefCounted modules,
not nodes, so pause stops nothing that matters.

### Alternative 3: one `_process` per module, ordered by `process_priority`

Rejected: drains between modules would need hooks in each, a frame could not run in a test without
the engine, and every module would read `delta` itself.

### Alternative 4: every Loading task slices each frame, side by side

Rejected: the GDD's tasks are ordered and would need to know of each other. A task wanting parallel
work polls several threaded loads in its own slice.

### Alternative 5: read real time with `Time.get_ticks_usec` when driven by the engine

The engine delta under tests, real elapsed time otherwise. Rejected: the engine delta was chosen as
the one source of time; with its cap pinned at 1.0 s it is real time up to the guard the design
already names (P4, P9), so a second read of real time is not worth having.

## Consequences

### Positive

- One list states the frame; every later record cites a phase by name.
- The end-of-frame count, the HUD's same-frame rule and the world order hold by construction.
- A stopped world stops everything, engine objects included; a retry cannot repeat an unload.
- Game flow's clock rules are unit testable with no tree (P7).

### Negative

- Engine conveniences are given up (`Timer`, free tweens, `AnimatedSprite`, default
  `AnimationPlayer`, particles); each needs a hand-stepped replacement.
- Loading costs at least a frame per task; a frame after a long hitch runs up to 60 physics ticks.

### Neutral

- Changes to the architecture document, in the report to its owner (§ 5.1, § 6.9, § 13.2 to § 13.4).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Close or focus differ on Windows or macOS | Validation 19, 20 | The flag tolerates arrival anywhere. If close is not delivered, `auto_accept_quit` true and Save and load writes inside the notification, a documented exception |
| The hitch frame's 60 ticks cost more on the reference machine or a larger world | ADR-0013 repeats P9 (Validation 23) | A lower cap; then the design's guard must be amended |
| `physics_jitter_fix = 0` gives uneven deltas with vsync | Validation 21 | Back to 0.5 |
| A slice is too large | Loading frames over 16 ms | Smaller slices from data (ADR-0013) |
| A system keeps its own engine time | AC-06 per system; the grep | Fix in that system |
| A reading here is overruled (leave priority, a press in the resume delay, a load done under the notice, a quit-only notice, W2's order, "the change in hand") | The owners' answers | Each touches Game flow's own code or one step; the phases do not move |

## GDD Requirements Addressed

"D" is this record's Decision.

| ID | GDD rule | How |
|---|---|---|
| TR-flow-001 | game-flow.md 1, 2, 2a, 12 | D9: rows as data; phases applied in F0 |
| TR-flow-002 | game-flow.md 3 | D9: the stack, `max_stack_depth` from data |
| TR-flow-003 | game-flow.md 4, F1 | D5, D9: level on each change, on the view |
| TR-flow-004 | game-flow.md 5 | D5 to D7: clocks written only in F1; real time to 1.0 s; grep |
| TR-flow-005 | game-flow.md 6, F2 | D5 step 6 (P7) |
| TR-flow-006 | game-flow.md 7, F3; 15 | D5: slow on the interface clock; `world_running()` (P7) |
| TR-flow-007 | game-flow.md 8, 8a, 9 | D3, D9: answered at once, applied at F0 of N+1 |
| TR-flow-008 | game-flow.md 10 | D9: owner token; closed from outside |
| TR-flow-009 | game-flow.md 11, 11a | D9: rows; derived reasons |
| TR-flow-010 | game-flow.md 11b | D2, D9: F5 request; `count_stage` on the stage clock |
| TR-flow-011 | game-flow.md 13, 14 | D5: W1 drops presses while not `world_running()` |
| TR-flow-012 | game-flow.md 15 to 17, 19 | D2, D5, D8: resume; Pause via F2; the closing frame |
| TR-flow-013 | game-flow.md 18, F5 | D4: slices, run-once list, `abandon`, stall, retry |
| TR-flow-014 | game-flow.md 20 | D9: three signals in order, in F0 |
| TR-flow-015 | game-flow.md 21, F4 | D5 step 7 (P7) |
| TR-flow-016 | game-flow.md 17 (focus) | D8: window focus in F2, Pause at N+1 |
| TR-actions-006 | hero-actions.md 12, 13 | D1, D5: W1 on `world_step()` |
| TR-actions-014 | hero-actions.md 26 | D5: `world_running()` false, step 0 |
| TR-actions-017 | hero-actions.md 29 | D2: W1 first |
| TR-behaviour-002 | creature-behaviour.md 2, 3 | D2, D5, D11: W2; step cap below `think_interval` |
| TR-behaviour-011 | creature-behaviour.md 30, 31 | D2: W2 steps every creature in the roster at the frame's start |
| TR-conditions-007 | conditions.md 12 | D2, D5: W3 on `world_step()` |
| TR-conditions-014 | conditions.md 24 | D2, D5: W3 after W1, W2; `frame_index()` |
| TR-hits-013 | hits-damage-and-defence.md 23 | D2: `w4_landings` last |
| TR-hits-017 | hits-damage-and-defence.md 27 | D2, D5: W1 to W3 before W4; `world_running()` |
| TR-party-006 | heroes-and-party.md 9, 10 | D1, D2: F5 every frame, after every call |
| TR-hud-003 | hud.md 3 | D1: F6 after every announcement; F7 shows none |
| TR-hud-010 | hud.md 19 to 22 | D1: W1's share read in the same frame's F6 |
| TR-hud-017 | hud.md 37 | D5, D7: `interface_step()` |
| TR-hud-023 | hud.md 7; game-flow.md 11b | D9: `TopState.plates_wanted` from the phase's `phase_plates` |
| TR-feedback-002 | combat-presentation-and-feedback.md 3 | D1: F6 of the event's frame |
| TR-feedback-017 | combat-presentation-and-feedback.md 48, F8 | D5: `slow` from F6, counted from N+1 |
| TR-feedback-020 | combat-presentation-and-feedback.md 51 | D5, D9: world and interface steps; level |
| TR-input-003 | input-and-bindings.md 3, 17 | D1, D3: context changes in F0, used in F2 |
| TR-input-013 | input-and-bindings.md 16 | D1, D5: F2, stamped with `interface_time()` |
| TR-movement-002 | party-movement-and-camera.md 2, 24 | D1, D6: one step per drawn frame; true delta |
| TR-movement-006 | party-movement-and-camera.md 11, F5 | D2: `w4_landings` |
| TR-ui-015 | interface-foundation.md 42, 43 | D7: interface motion set by the kit's step from `interface_step()`; no `Tween` |
| TR-sound-004 | sound-playback-and-mix.md 6, 7 | D5, D7: clocks and `world_running()`; ADR-0012 |
| TR-sound-018 | sound-playback-and-mix.md 27 | D2: Sound's step after every requester's in F6; no step of Sound's runs in F7, and a request made there starts at the next frame's step |

## Performance Implications

- **CPU**: loop with 25 empty steps 13 to 17 µs a frame (P7); a frame after a 1 s hitch adds 60
  physics ticks, 0.22 ms median, 0.38 ms worst (P9); both on the container. Game flow's arithmetic
  not measured alone (AC-34, advisory).
- **Memory**: no allocation per frame in the loop or clocks; mode records per change.
- **Load Time**: at least a frame per task, plus one to enter and one to leave.

## Migration Plan

None: no code exists. First stories, in order: `ClockView`/`ClockWriter`, the `Deferrer` (ADR-0006),
`FrameLoop`, Game flow's clock, its mode stack and Loading, the launch path; the three
`project.godot` pins with the first source tree. **Rollback**: phases are a list of names; moving a
step changes App's registration and this record, not modules.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `ClockWriter.write` sets steps, speed, level, `world_running`, adds to times, increments
   `frame_index`; `ClockView` has no setter.
2. Game flow AC-07, AC-08, AC-15, AC-23, AC-25, AC-27, AC-31 on `advance` (P7 ran the first five).
3. `run_frames(1, 2.0)`: world 0.10, stage 0.10, interface 1.0, play time +1.0. -1, NaN, INF: 0 and
   one fault each.
4. `resume_delay` 0.5, frames of 0.1 s: `world_running()` false in R to R+4; a play press then is
   dropped by W1.
5. Mode stack: AC-01 to AC-05, AC-09 to AC-12, AC-20, AC-22, AC-26, AC-30, AC-32, AC-33, AC-35 to
   AC-39. A leave by another `ModeAsker` with the owner's label is refused.
5a. WHEN Pause is left by `choose(&"pause", &"resume")`, the mode beneath is on top next frame. Each
   row of Decision 9's choice table does what it says. `choose` on a mode not on top, not Game
   flow's, or with a choice it does not offer: refused, one fault, nothing applied.
5b. With a kit Notice on top, `top()` gives `notice_kind` &"" and no choices; with Game flow's stall
   notice, `stall` and its two choices.
5c. A Game flow notice asked over a kit notice: next frame it is on top, one Notice on the
   stack, the kit told `displaced` once.
5d. A kit notice asked over a Game flow notice: refused in its answer, no `asker_told`, stack unchanged.
5e. After each flow in 5 to 14, `top().base_mode_id` equals the bottom of Game flow's stack. The
   first `top_changed` a listener wired at Boot receives has `base_mode_id == boot_mode`.
5f. Stand-in Defeat: `plates_wanted` true in Watching, false in Menu, each from that phase's F0.
6. Loading: one task at a time, one slice a frame, `begin` once each; no tasks ends next frame;
   stall at 30 s, not 29 s; done under the notice ends when the notice is left.
7. Try again after a failure in `tasks`, with a recording leave task: the leave task began once in
   all; each begun task in `tasks` got one `abandon`, newest first, before beginning again.
8. Failure in `leave_tasks`, `give_up` while a leave task is current, and `Deferrer.overflowed`: each
   gives, with no Title, a quit-only notice; with a Title, Title next frame. "Try again" after
   `FAILED` calls no `abandon`.
9. The first slice, in the F0 that applied Loading, finds Loading on top; that frame's world step is 0.
   An answer deferred by `mode_changed` runs before that slice; `step_loading` with a call still
   pending records one fault.

Integration tests (`tests/run.sh`):

10. Recording steps in every phase, real `Deferrer`: order, `enter_phase` calls and drains exactly as
    Decision 1; F1 between f0 and f2.
11. `driven_by_engine` false before `add_child`: no step in `await frames(5)`; `run_frames(3, 1/60)`
    runs three (P8).
12. Unknown phase, `add_step` after frame 1, `defer` in `f6_present`: one fault each.
13. Launch: `start` with Boot, two recording tasks and Exploring: frame 1 announces Boot, F1 gives
    world and stage 0 and interface `frame_time`; Loading on top in frame 2; tasks in order;
    Exploring after the last. With a Title row: Title in frame 2, no task begun.
14. Close during Loading with a real list (a recording leave task, a task holding a fake threaded
    load): in the closing frame no slice runs, each begun task gets one `abandon`, last frame's
    accepted change is not applied, `closing_began` once, `exit_after_frame` once, F7 runs.
    `quit_game()` from F2 likewise. AC-21 with a fake `AppExit` in Boot, Loading, Exploring, Pause.
15. A window focus-out written to InputReader's buffer with a wind-up held: the release is marked
    cancelled, no act releases, Pause is on top next frame.
16. A manual `AnimationPlayer` does not move over 30 frames (P2).
17. Game flow AC-06, repeated for each world system.
18. A unit test reading `project.godot` fails when the cap ratio is not `MAX_FRAME_TIME` (run with 8).

On real machines (owner: the QA lead; 19 and 20 before the story that closes the game, 21 and 22
before Movement's first story closes, 23 with ADR-0013):

19. Windows, macOS: close with `auto_accept_quit` false; the flag set between frames; the game
    closes after the frame that read it.
20. Windows, macOS: focus out and in; the window notification in the frame of the loss; Pause on top
    within two frames (AC-18).
21. Pins in place, vsync on, 60 and 144 Hz: each delta within 1 ms of 1/refresh in 99% of frames
    over 60 s; Movement's ground at 30, 60, 144 fps within its AC-26.
22. Windows, the window dragged for 2 s: next delta at most 1.0 s, world at most 0.10 s.
23. P9 on the reference machine with a real place: the hitch frame under 5 ms; Game flow AC-34.

## Related

- `docs/architecture/architecture.md` § 5.1, § 6.4, § 6.5, § 6.9, § 7.3, § 11, § 13.2 to § 13.5,
  § 19 rows 16, 22, 23; `design/gdd/game-flow.md` and the rules cited above; `tests/README.md`;
  `docs/architecture/review-rulings-2026-12-13.md` (rulings cited by number)

## Appendix: Game flow's records

Owned by Game flow's stories, loaded by ADR-0007; here so later records can cite them.

```gdscript
class_name ModeRow extends RefCounted         # one row of rule 11's table
enum Kind { BASE, OVERLAY }
var mode_id: StringName
var kind: ModeRow.Kind
var level: ClockView.Level
var context: StringName                       # ignored when phases is not empty
var phases: Array[StringName] = []
var phase_contexts: Array[StringName] = []
var phase_plates: Array[bool] = []           # parallel to phases; true asks for the HUD's plates; default false
var entered_from: Array[StringName] = []      # ids, or &"launch", &"any_with_pause_menu", &"any_but_boot"
var pause_menu: bool
var priority: int
var choices: Array[StringName] = []           # for ModeChoices, modes Game flow owns only

class_name ModeChange extends RefCounted
enum Kind { ENTERED, LEFT, REPLACED, BASE_REPLACED, PHASE_CHANGED }
var kind: ModeChange.Kind
var mode_entered: StringName
var mode_left: StringName
var closed: Array[StringName] = []            # closed from outside, top down

class_name TopState extends RefCounted         # first one announced in frame 1's F0 (D5, Frame 1)
var mode_id: StringName
var base_mode_id: StringName   # the base mode under the top; equals mode_id when the top is a base mode
var phase: StringName                         # &"" when none
var context: StringName
var reasons: Array[StringName] = []           # rule 11a; two at once allowed
var notice_kind: StringName                   # D9's kinds when Game flow owns the Notice on top; else &""
var choices: Array[StringName] = []           # that notice's choices; else empty
var plates_wanted: bool                       # the top's present phase asks for the HUD's four plates

class_name RequestAnswer extends RefCounted
enum Answer { YES, NO, HELD }
var answer: RequestAnswer.Answer
var why: StringName                           # rule 11a's refusal reason; &"" for YES

class_name FlowTuning extends RefCounted      # Game flow's Tuning Knobs
var max_world_step: float
var slow_max_duration: float
var resume_delay: float
var max_stack_depth: int
var loading_stall_time: float
var party_down_hold: float
```

## Review record

Written 2026-12-12. Reviewed 2026-12-12 by `technical-director` (TD-ADR: CONCERNS, 3 blocking, 11
advisory; central decision stands). All closed in the first revision: B1 (D4; V7, V8), B2 (D4;
V13), B3 (D3, D8; V14), A1 (D6, Alternative 5), A2 (D5), A3 (D7, P10), A4 (pins; V21), A5 (D2, D9,
Key Interfaces), A6 (D8; V15), A7 (D1), A8 (D4), A9 (D11), A10 (Validation), A11 (61 to 51 KB).

Confirming look 2026-12-12 by `technical-director`: B1 to B3 and ten advisories closed; N1 blocking,
N2 advisory. Closed in a second revision, with asks of three sibling records:

- N1: `ModeChoices.choose`, handed only to the interface layer, with each owned mode's choices (D9; V5a).
- N2: "try again" after `FAILED` abandons nothing more; giving up in a leave task is a leave failure (D4; V8).
- `refusal_text_key` removed: start-up failure is ADR-0007 D8's, before frame 1; the cap check is a unit test (D4, D6; V18).
- `GameFlow.setup` is `_init`; App answers `AppExit` through an adapter (ADR-0005).
- F0 drains between `apply_pending` and `step_loading`; a pending call there is a fault (D3; V9; ADR-0006).
- `Deferrer.overflowed` is treated as a failed leave task (D4; V8; ADR-0006).
- F6 order Combat presentation before Sound; F7 only records (D2; ADR-0006).

Amended 2026-12-13 from the sibling reviews: App wires `overflowed` to `_on_overflowed`
(ADR-0006); `exit_after_frame` records, `App.close_if_asked` closes last in F7 (ADR-0005);
`VibrationRequests.vibrate` allowed in F6 (ADR-0009); displacement stated (D9; ADR-0006); Notice's
two askers (D9; V5b to V5d; ADR-0011). ADR-0012 (B6) and ADR-0011: `TopState.base_mode_id` (D9; V5e).
ADR-0011 and ADR-0012 (B2): the kit's two steps and Sound's place and callers in D2's table; probe
path moved to `prototypes/adr-probes/adr-0004/`.
Asks of later records, all taken in D2's table, D7 and Key Interfaces: ADR-0014's F6 order and
Figures' step; ADR-0010's `w4_bodies` order and `PathQueue.serve` first in W2; ADR-0013's `timer`
on `setup` (no `FixedStepClockSource`); ADR-0011: no kit `Tween`; ADR-0006's wiring order matches.
2026-12-13: amended after the architecture review (items S1 TR-hud-023, S2 TR-roster-011, B2-3,
B2-14c, B3-6; B1-2 not applicable: the record lists no listeners).
2026-12-13, second pass: ruling 23 (Settings' two steps, `step_view`, `Roster.step_read` in D2's
table), ruling 31 (`level_in_force()` and `frame_index()` docs), Enables gains ADR-0015, 0017, 0018.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F3 Decision 2's `f4_stage` row names the object that owns `step_view`.

2026-12-13, after the owner's look test, on the `technical-director`'s check of ADR-0002's follow-up: rule 8 says outright that `f6_present` may read `WorldQuery` and `MoverRegistry` (Figures already did; ADR-0006 Decision 8 already let presentation read anything). Changed by the coordinator in the reviewer's words.

2026-12-13, after acceptance: the table row of engine deferrals no longer allows `CONNECT_DEFERRED` in `src/core/frame/` and `src/app/`; ADR-0006 Decision 3 bans every `CONNECT_` flag in `src/`, and its CI grep holds it. Found writing the control manifest; ruled by the technical director.

2026-12-13, after acceptance: Key Interfaces' `_on_overflowed` takes `overflowed`'s two arguments, `(_last_method: StringName, _dropped: int)`, typed as ADR-0006 declares the signal, because ADR-0006 Decision 10 rule 2 needs as many handler parameters as signal arguments and the engine fails a zero-argument handler at emit. Decision 4 is unchanged: the handler only records. Asked by the events-and-wiring stories (012; frame-loop 030); ruled by the technical director.

2026-12-13, after acceptance: the Amendment below (`GameQuit`; `TopState.message_key`), asked by title-screen story 005 (Blocked) and frame-loop story 029; ruled by the technical director. ADR-0005 is amended the same day for the handouts.

## Amendment 2026-12-13: Quit from a screen Game flow does not own, and rule 18's message

Ruled by the technical director on 2026-12-13. Decisions 4, 8 and 9 stand; this section adds two
names they left out. Where it and the text above differ, this section is the later word.

**A. `GameQuit`, the route from a system 35 screen's "Quit" to `quit_game()`.** Decision 8 lets
`quit_game()` be called from a screen's "Quit" in F2, but Decision 9 gives screens only
`ModeChoices`, accepted only on a mode Game flow owns and offering that choice. Title is system
35's: its row has no `choices` and its entries are system 35's acts. So:

- A narrow base, `src/flow/game_quit.gd`:

```gdscript
## Rule 19 from a system 35 screen's "Quit"; Game flow implements it through an adapter.
@abstract
class_name GameQuit
extends RefCounted

## As GameFlow.quit_game(): never refused; does nothing once closing began.
@abstract func quit_game() -> void
```

- `GameFlow.game_quit() -> GameQuit` returns an adapter made once in `_init` and kept, so every
  call returns the same object. It is an inner class holding only `Callable(self, "quit_game")`
  (ADR-0005 Decision 3 rule 4): it checks `is_valid()` and logs one fault if Game flow is gone.
- App hands it at Boot stage 10 (f) only to a system 35 screen owner whose screen has a "Quit"
  entry: Title's owner now (ADR-0005, amendment of this date). The owner gives it to its own
  screen root through the root's `setup(parts, ...ports)` (ADR-0011 Decision 6 rule 1).
- It is called only from that screen's act, in the kit's `f2_input` step (Decision 8's F2), never
  from a handler.
- Game flow's own modes keep their `quit` through `ModeChoices` (Decision 9's table); the pause
  panel, Defeat and the notice screen are not given `GameQuit`.
- Fake: `RecordingGameQuit` in `tests/support/fakes/`, counting calls.

Not chosen: a `choices` entry on the Title row (accepted only while Game flow's token happens to
own the Title on the stack, and it makes Game flow answer a system 35 act); `quit_game()` on
`ModeChoices` (a second meaning on a base whose rule is "a choice on a mode Game flow owns", and
`choose` handed to an owner with no use for it); `quit_game()` on `ModeRequests` (every listener
could then quit); a bare `Callable` (ADR-0005 Decision 3: what a test fakes is held as a narrow
base).

**B. Rule 18's message, `TopState.message_key`.** Decision 4 sends a failure to "Title with
`failure_text_key()`", and rule 18 with no Title shows the message, but no record named where the
key travels: `TopState` and `ModeChange` carry none. So:

- `TopState` gains `var message_key: StringName`, rule 18's message as a Text key. It is set only
  on the `TopState` made by the change a Loading failure causes: Title entered as the base mode,
  or Game flow's `failure` or `quit_only` notice entered. Every other `TopState`, the next one
  made included, has `&""`. It is announced in that change's `top_changed` and read from `top()`
  until the next change.
- The key: a task (in `tasks` or `leave_tasks`) that returned `FAILED` gives its
  `failure_text_key()`, or `sys.flow.load_failed` when that is `&""`; `give_up` on the stall
  notice gives `sys.flow.load_given_up`; `Deferrer.overflowed`, which has no task, gives
  `sys.flow.play_unsound`. These are Text keys in the `sys` group (ADR-0007), not gameplay values;
  the words are the writer's.
- Readers: the kit draws it with the kind's words in Game flow's `failure` and `quit_only` notices
  (ADR-0011 Decision 6). Title's owner reads `top().message_key` when its screen opens (the
  root's `_opened()`, in the kit's step) and shows it on the sheet; App hands that owner
  `ModeRequests` at stage 10 (f) for it, which the owner needs anyway to ask for Loading later
  (Decision 4, Launch).

Validation, added:

- 7a. With a Title row, a `FAILED` task in `tasks` puts Title on top with `message_key` equal to
  the task's key, in that change's `top_changed` and in `top()`; the next change's `TopState` has
  `&""`. With no Title, the `failure` notice's `TopState` carries it. `give_up` gives
  `sys.flow.load_given_up`; a task key of `&""` gives `sys.flow.load_failed`.
- 8a. `game_quit()` returns the same object twice; its `quit_game()` emits `closing_began` once
  and calls `exit_after_frame` once, as `quit_game()` does; with Game flow gone it logs one fault
  and does nothing.
