# ADR-0004: Frame order, modes and clocks

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux. Probes are outside the repository, in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0004/` (a scratch folder that a reboot can
clear; the figures below are copied from their output):

| Probe | How | What it showed |
|---|---|---|
| P1 `p1_order.gd` | headless, `--fixed-fps 60`, nodes logging `_process` and `_input` | `_process` runs by `process_priority` (lower first), then in tree order, parent before child. A synthetic event (`Input.parse_input_event`) sent during frame k reached `_input` after every `_process` of frame k and before frame k+1's (MEASURED) |
| P2 `p2_engine_time.gd` | headless, `--fixed-fps 60`, 30 frames with nothing stepped by hand | On their own time: `AnimationPlayer` in its default mode (0.483 s after 30 frames), an unpaused `Tween` (0.5 s), `Timer` (fired 9 times at 0.05 s), `SceneTreeTimer`, `AnimatedSprite3D` (frame 0 to 2). Held: `AnimationPlayer` in `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` (0, then exactly 0.25 after `advance(0.25)`), a `Tween` paused at once (0, then 0.25 after `custom_step(0.25)`). `Engine.time_scale = 0.5` halves every node's delta. `SceneTree.paused` stops `_process` of `PROCESS_MODE_INHERIT` nodes (0 calls in 10 frames) but not `PROCESS_MODE_ALWAYS` (10 calls); a method called by hand on a paused node runs. Physics interpolation is off by default (MEASURED) |
| P4 `p4_delta.gd`, `p4b_delta.gd` | headless without `--fixed-fps`, `OS.delay_msec` inside `_process` | The engine caps one frame's delta at `max_physics_steps_per_frame / physics_ticks_per_second` (8/60 = 0.133 s): a 0.75 s and a 2.0 s hitch each gave 0.1336 with `physics_jitter_fix` 0, 0.145 with the default 0.5; with the cap raised to 100 they gave 0.750 and 1.667. Frames of 0.0000 and 0.0001 s follow a hitch. With jitter fix 0 every ordinary delta matched real time to 0.0001 s; with 0.5 they did not (0.0128 against 0.0069). The first frame after a 300 ms `_ready` had a delta of 0.15 s. With `--fixed-fps 60` every delta is 1/60 whatever happens (MEASURED) |
| P5 `p5_quit.gd` | headless | `get_tree().quit()` called inside `_process` lets the rest of that `_process` run and no later frame runs (MEASURED) |
| P6 `p6_window.gd` with `xhelper/xpoke.c` | a real X11 window under Xvfb (`--display-driver x11 --rendering-driver opengl3`), a small Xlib program moving the input focus away and back and sending `WM_DELETE_WINDOW` | `NOTIFICATION_WM_CLOSE_REQUEST` reached App between two `_process` calls, never inside one. With `auto_accept_quit` false the game ran on to the probe's end (frame 400); with true it quit at once. `NOTIFICATION_WM_WINDOW_FOCUS_OUT` arrived in the frame the focus moved; `NOTIFICATION_APPLICATION_FOCUS_OUT` arrived 16 frames later (about 0.27 s). Both reached a child node of root (MEASURED, X11 only, no window manager) |
| P7 `p7_loop.gd` with `core/*.gd` | headless; a prototype of this record's `FrameLoop`, `ClockView`, `ClockWriter` and Game flow's clock arithmetic | The Key Interfaces parse in 4.7.2. Game flow's AC-07, AC-08, AC-15, AC-23 and AC-27 pass on the arithmetic of Decision 5. Order with recording steps: f0, f2, w1, its deferred answer, w2 ... f7. An unknown phase and an `add_step` after the first frame each record one fault. 25 empty steps over 12 phases cost 13 to 17 µs a frame on the container (MEASURED, not the reference machine) |
| P8 `p8_set_process.gd` | headless | `set_process(false)` called before `add_child`, or after `add_child` but before the node's `_ready`, is undone: the node with a `_process` method processed anyway (4 and 5 calls). Called in `_ready` it holds (0 calls) (MEASURED) |

Not measured: the close request and focus on Windows or macOS, or with a window manager; a window
being dragged (on Windows this blocks the main loop; what delta follows is not known here); vsync
at 144 Hz; particles; audio playback position under a held clock (ADR-0012's); any cost on the
reference machine, which is not named.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

Game code has one `_process`, `FrameLoop`'s, which runs the same named phases every drawn frame,
whatever the level in force: `f0_modes`, then the one clock call (F1), then `f2_input`, the world
phase as `w1_heroes` to `w4_landings`, `f4_stage`, `f5_end_frame`, `f6_present` and `f7_between`;
modules add `func(clocks: ClockView) -> void` steps to a phase at Boot, and the Deferrer drains
after every phase but the last two. Game flow alone writes the three clocks in F1 from the engine's
delta, by its formulas 2 to 4; a mode change accepted in frame N is applied first thing in F0 of
N+1, so F1 of N+1 already sees the new level, and Loading's tasks then run one bounded slice each
frame, one task at a time, in F0. The world is stopped by its clock, never by pausing the tree or
by `Engine.time_scale`; every engine object that keeps its own time is either banned or stepped by
hand from a phase. The close request and focus loss arrive between frames, are recorded, and are
read in F0 and F2.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (main loop, scene tree processing, window notifications), with Animation and Input at the edges |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.5 to 4.7 are past the model's knowledge, `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/animation.md`, `modules/input.md`, `modules/physics.md`. None covers process order, delta, `time_scale`, pause, `auto_accept_quit` or focus notifications: NOT SOURCEABLE there, so each is probed (Last Verified). The 4.7.2 class reference printed by `godot --doctool` was searched for every name used; it confirms the names and defaults (`auto_accept_quit` true, `time_scale` 1.0, `max_physics_steps_per_frame` 8, `physics_jitter_fix` 0.5) and has no descriptions |
| **Post-Cutoff APIs Used** | `@abstract` classes and methods (4.5, already used by the architecture; parsed in P7). `AnimationMixer.callback_mode_process` with `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` (the mixer base class is in `modules/animation.md`; behaviour MEASURED in P2). Nothing else used here is newer than 4.4 |
| **Avoided** | `SceneTree.paused` and `process_mode` to stop the world; `Engine.time_scale` other than 1; `_physics_process`; `Timer`, `SceneTreeTimer`, `AnimatedSprite2D/3D`, `AnimatedTexture`, unpaused `Tween`, `AnimationPlayer` in its default mode; `NOTIFICATION_APPLICATION_FOCUS_OUT` (late on X11, P6); `call_deferred`, `set_deferred` and `CONNECT_DEFERRED` in play code; physics interpolation |
| **Verification Required** | On each shipped platform: the close request with `auto_accept_quit` false, and window focus out and in, arriving between frames as on X11 (Validation 14, 15); a window drag and a hitch, and the delta that follows; vsync at 60 and 144 Hz with `physics_jitter_fix` 0. On every engine upgrade: P1, P2, P4, P5 and P8 again |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | ADR-0005 (needs the step signature and that `FrameLoop`, `ClockWriter`, `AppExit` and the Deferrer are built in Boot stages 1 and 12); ADR-0006 (needs the drain points and `enter_phase` calls fixed here; it owns the Deferrer's rules); ADR-0007 (needs `ModeRow` and `FlowTuning` as the typed records it loads); ADR-0008 (needs the `LoadingTask` contract and the F0 order; it writes the place tasks); ADR-0009 (needs input read at F2 and stamped with `interface_time()`; it owns how); ADR-0011 (needs the interface clock and that menus act in F2); ADR-0012 (needs the three clocks, `level_in_force()` and that Sound presents in F6; it owns hold and resume); ADR-0013 (needs the loop's cost row); ADR-0014 (needs world and stage steps and that animation is advanced by hand from a step; it owns how) |
| **Blocks** | Every Milestone-1 story: no step can be written before the phase names and the step signature are Accepted. First: `FrameLoop`, `ClockView`/`ClockWriter`, Game flow's clock and mode stack |
| **Ordering Note** | This record rests on no other record. It takes the frame as the architecture document version 3 sets it (§ 5.1, § 6.4, § 6.5, § 6.9, § 7.3, § 13.2 to § 13.5) and the world-query spike's result that queries from `_process` see the world at once (§ 6.6), which is the precondition the document names, met. ADR-0001 to ADR-0003 do not touch the frame. The collect step and the place change are ADR-0008's tasks; this record says only where and how a task runs. |

## Context

### Problem Statement

Thirteen design documents state order rules inside a frame: who acts first in the world, when an
end-of-frame count is made even with the world stopped, when a change shows, when a request takes
effect. Godot's own processing (one `_process` per node, in tree order, plus engine objects that
keep their own time) does not give that order by itself. Six Foundation records cite phases by
name. The names, the step signature, the clocks and the mode stack must be fixed before any code.

### Current State

No game code exists. The architecture document (version 3) proposes the frame (§ 6.5), the
`FrameLoop` contract (§ 13.2), the clock view and writer (§ 13.3) and the engine-time table
(§ 6.9), and leaves four things to this record (§ 15): the order inside F0, the `LoadingTask`
slice, frame 1, and where the close request and focus loss are read. Two reviews (lead programmer
V5, technical director C4) asked the same.

### Constraints

- Godot 4.7.2, GDScript, no autoloads (§ 6.1), dependencies injected (§ 6.2).
- Tests run headless with `--fixed-fps 60`: delta exactly 1/60, one physics tick per frame
  (`tests/README.md`, P4).
- Physics queries run on the main thread from `_process` and see changes in the same call
  (world-query spike, § 6.6). No body is moved by simulation.
- Gameplay values are data. Every public method can be unit tested without a tree.

### Requirements

- Every order rule in the GDDs holds (GDD Requirements Addressed lists all 39).
- A mode change accepted in frame N is in force for all of frame N+1, from its first clock step.
- With the world stopped, nothing in the world moves: no engine object either.
- The end-of-frame count of Heroes and party runs every frame, after every call of the frame.
- Loading never blocks a whole frame on a whole place, and its stall is measured.
- Game flow's work stays under 0.05 ms a frame (its AC-34, advisory).

## Decision

### Decision 1: one loop on `_process`, every phase every frame

`FrameLoop` (`src/core/frame/frame_loop.gd`) is the only node in game code with `_process`; no
game code has `_physics_process`. Each frame it runs, in this order:

```
f0_modes      steps, then drain
F1            clock_source.advance(frame_time)   (not a phase: no steps, no drain)
f2_input      steps, then drain
w1_heroes     steps, then drain
w2_creatures  steps, then drain
w3_conditions steps, then drain
w4_bodies     steps, then drain
w4_shots      steps, then drain
w4_landings   steps, then drain
f4_stage      steps, then drain
f5_end_frame  steps, then drain
f6_present    steps, no drain (the queue must already be empty)
f7_between    steps, no drain
```

Before each phase's steps FrameLoop calls `deferrer.enter_phase(phase)`. Every phase runs every
frame, whatever the level in force; a stopped world is a frame whose world step is 0, never a
frame with phases skipped. Why: Heroes and party's end-of-frame count must run "even while the
world is stopped" (its rule 10), menus act in F2 while the world is stopped, and one fixed list
is the order every GDD citation fits (§ 6.5). The names are the architecture document's,
unchanged; later records cite them as written above, and "W1 to W4" means `w1_heroes` to
`w4_landings`.

### Decision 2: steps are registered once, at Boot, in a fixed order

A step is a `Callable` of one signature, `func(clocks: ClockView) -> void`, added with
`add_step(phase, step)`. Steps in one phase run in the order added. `add_step` with a phase not in
`PHASES` records one fault and adds nothing; `add_step` after the first frame has begun records one
fault and adds nothing (the list is sealed). App registers, in Boot stage 12, in exactly this
order:

| Phase | Steps, in order | Owner |
|---|---|---|
| `f0_modes` | `GameFlow.apply_pending`, then `GameFlow.step_loading` | Game flow (6) |
| `f2_input` | Input's read and delivery, then the kit's | ADR-0009, ADR-0011 |
| `w1_heroes` | Hero actions | 8 |
| `w2_creatures` | Creature behaviour (timing, then thinks: Decision 11) | 12 |
| `w3_conditions` | Conditions | 10 |
| `w4_bodies` | Movement, then Creature behaviour's walking | 2, 12 |
| `w4_shots` | `Hits.step_shots` | 9 |
| `w4_landings` | `Hits.charge_landings` | 9 |
| `f4_stage` | `GameFlow.count_stage`, then staged performers (39) when designed | 6, 39 |
| `f5_end_frame` | `HeroesAndParty.end_frame` | 7 |
| `f6_present` | HUD, Combat presentation, Sound, RenderBridge | 30, 31, 36, 4 |
| `f7_between` | Save and load | 27 |

A step returns before the next runs: it never `await`s. It reads time only from the `ClockView` it
is given. Why one signature: FrameLoop then knows no gameplay type, and a test can run any step
by calling it with a view it filled (Decision 10).

### Decision 3: the order inside F0

F0 runs Game flow's two steps, then one drain:

1. **`apply_pending`**, in this order:
   a. If `AppExit.close_requested()` is newly true, begin closing (Decision 8).
   b. Apply the one change accepted in the previous frame, if any (Decision 9), and make rule 20's
      announcements. On frame 1 the change is Boot's entry (Decision 5, "Frame 1").
   c. If no stack change was applied, apply the first granted phase change whose mode is on top.
   d. If the mode on top changed, look again at rule 17's held reasons, and ask for Pause if they
      still hold and the new top allows it.
   e. If Boot is on top and start-up is done, ask for Loading with the launch tasks.
2. **`step_loading`**: while Loading is the base mode, the current task does one slice
   (Decision 4).
3. **Drain**: every answer deferred by the announcements and by the task's work runs here.

Why this order: the change is applied before anything else in the frame, so a task's slice (an
unload's collect among them) sees the level of this frame, with Loading in force and the world
stopped, as the lead programmer asked (V5). Requests made anywhere in F0, the steps above
included, take effect at F0 of the next frame (one change a frame, Game flow rule 8).

**Change from § 13.2.** The document gives F0 a second owner, "World structure's one loading step
(a due place change, then the tasks' slices)". This record gives the task runner to Game flow,
which owns Loading, its task list, its stall time and its failure path (Game flow rule 18,
formula 5), and makes a place change an ordinary task: World structure hands Loading a task whose
first slice is collect, `area_left` and free (§ 5.3 PLACE CHANGE steps 1 to 3, LOAD step 0). The
order the document wanted holds: the unload runs in F0 after the mode change and before every
later task. If ADR-0008 adds a step for cells streamed in play, it registers it in `f0_modes`
between `apply_pending` and `step_loading`.

### Decision 4: Loading's tasks, one bounded slice a frame, one task at a time

Loading is given an ordered list of `LoadingTask`s and a base mode to enter when all are done
(Game flow rule 18). `step_loading` keeps an index into the list:

- When a task becomes current, `begin()` is called once, then its first `run_slice(clocks)` in the
  same frame. One slice runs per frame, of the current task only. Tasks run one after another,
  never side by side, because their order is the GDD's (rule 11b: build the party, then load the
  room, then make its creatures; § 5.3: reseed before building).
- `run_slice` returns a `LoadingTask.Status`: `WORKING` (nothing new, as when a threaded load is
  polled and not done), `PROGRESSED`, `DONE` or `FAILED`. `PROGRESSED` and `DONE` are progress.
- A slice is bounded by the task: it does one piece (instance some cells, poll one threaded load,
  warm one set of materials, read one save). Its size is the task's own data, set so that a slice
  takes no more than about one frame (16 ms) on the reference machine; that figure is ADR-0013's
  to confirm. A task never blocks F0 for a whole place and never `await`s: a threaded load is
  polled, slice by slice (§ 6.9).
- On `DONE` the next task becomes current in the next frame. When the last is done, Game flow asks
  for the base mode it was given, in that F0; it is entered at F0 of the next frame.
- A Loading with no tasks asks for its base mode in the F0 that entered it, so it ends on the next
  frame (Game flow AC-20).
- **Stall** (formula 5): Game flow keeps `last_progress_time`, the `interface_time()` of the last
  progress, set to the time Loading began. In `step_loading`, if
  `clocks.interface_time() - last_progress_time >= loading_stall_time`, Game flow raises the stall
  notice (rule 18). "Keep waiting" sets `last_progress_time` to now. Slices go on while the notice
  is open.
- **Failure**: `FAILED` stops the list. Game flow then follows rule 18: Title with
  `failure_text_key()`, or, with no Title, the notice offering "try again" (every task `begin()`s
  again from the first, inside the same Loading) or "quit".
- **Finished under the notice** (a reading, flagged to Game flow's owner): if the last task reports
  `DONE` while the stall notice is open, Loading's end waits until the notice is left, whichever
  choice is made, and then asks for the base mode.

Why sliced and sequential: the loading screen is drawn every frame and the interface clock keeps
running, so the stall can be measured and the "working" mark moves; one task at a time keeps the
GDD's order without tasks knowing of each other. Tasks run inside F0, before F1: a task must not
read `world_step()` and friends there (Decision 5); it may read `interface_time()`.

### Decision 5: the clocks, written once a frame in F1 by Game flow

Game flow implements `ClockSource` by a small adapter and holds the only `ClockWriter`. In F1,
`advance(frame_time)` does, in this order (formulas 1 to 4, rules 6, 7, 15, 21):

1. `ft = frame_time`; if `ft` is NaN, infinite or below 0, it is read as 0 and one fault is logged.
2. `frame_start = view.interface_time()`; `now = frame_start + ft`.
3. Slow requests: a request is live while `now - made_at < min(asked, slow_max_duration)`
   (less `TIME_EPSILON`); `world_speed` is the lowest live speed, or 1. Dead requests are dropped.
4. `level` is the level in force applied in this frame's F0 (formula 1; an empty stack gives
   Stopped).
5. Resume (rule 15): when `level` is Running and was not in the previous frame, `running_since =
   frame_start`. `world_running` is 1 when `level` is Running and `frame_start - running_since >=
   resume_delay - TIME_EPSILON`, else 0.
6. `capped = min(ft, max_world_step)`; `world_step = capped * world_speed * world_running`;
   `stage_step = capped * (1 if level <= STAGED else 0)`; `interface_step = ft`.
7. Play time: `play_time += min(ft, max_play_step)` when `level < STOPPED`.
8. `writer.write(world_step, stage_step, interface_step, world_speed, level)`, which adds each step
   to its time and increments `frame_index`.

`TIME_EPSILON` is 1e-6 s, a numerical guard and not a design value, so it is a constant. Slow
requests record `made_at = clocks.interface_time()` when `slow` is called; Combat presentation
calls it in F6, so the request first counts in F1 of the next frame (Combat presentation rule 48,
§ 6.5). `advance` emits no signal and defers nothing.

**What each phase sees.** From F2 to F7 the view holds this frame's steps, times and level. F0
runs before F1, so F0 sees the view as the previous frame left it: `interface_time()` is the time
at the start of this frame, and the steps and `frame_index()` are last frame's. F0 code may read
absolute times; it must never add a step to anything.

**`level_in_force()` on the view.** This record adds it to `ClockView` (and a `level` argument to
`ClockWriter.write`), so world systems can obey "not while the world is not Running" (Hits rule 27,
Hero actions rule 26, Movement rule 2) without holding Game flow. It is the level applied in this
frame's F0.

**Frame 1.** At Boot stage 13 Game flow is given Boot as its pending entry; the stack is empty
until then and the level reads Stopped (formula 1's empty-stack rule, not logged at start-up).
Frame 1's F0 applies Boot and announces "Boot entered" and the top (no level announcement: the
level stays Stopped). Its F1 gives world and stage steps of 0 and an interface step equal to frame
1's delta, which is whatever the engine gives (0.15 s after a 300 ms `_ready` in P4; 1/60 under
tests). **Correction to § 5.1**, which says every clock step is 0 on frame 1: the interface clock
always runs (Game flow rule 5), so it moves on frame 1. Boot is on top from frame 1's F2 on. If
start-up is done, frame 1's F0 also asks for Loading (Decision 3, 1e), entered on frame 2.

### Decision 6: frame time is the engine's delta, taken as it comes

`frame_time` is the `delta` given to `FrameLoop._process`, or the `frame_time` passed to
`run_frames`. It is the only read of machine time in game code. Measured (P4) and accepted:

- **The engine caps a frame's delta** at `max_physics_steps_per_frame / physics_ticks_per_second`,
  8/60 = 0.133 s at the defaults, which stay. So after a hitch or a stall longer than that, the
  interface clock loses time too, not only the world (which `max_world_step`, 0.10 s, already caps
  lower). Game flow rule 5 and Input rule 16 call the interface clock "real time"; it is real time
  to within that cap per frame. A note for Game flow's owner (formula 4's 28,800 s frame cannot
  happen in a running game; the formula and AC-23 stay, as a Logic test with a made-up frame).
- **Frames of 0 s happen** (P4: 0.0000 and 0.0001 just after a hitch). Every step must accept a
  world step of 0 while the level is Running: no division by a step, no "a frame always moves".
- **`physics/common/physics_jitter_fix` is set to 0** in `project.godot`. With the default 0.5 the
  engine bends each delta toward whole physics ticks (P4: 0.0128 against 0.0069 real); with 0 each
  delta matched real time. No body is simulated here, so nothing needs that smoothing. Checked on
  a real display at 60 and 144 Hz before Movement's first story closes (Validation 16).
- `Engine.time_scale` stays 1 and is never written (P2: it scales every delta).
- Physics interpolation stays off (the default, P2): nothing is simulated and drawn between ticks.

### Decision 7: engine time is held to our clocks

The world is never stopped by `SceneTree.paused`, `process_mode` or `Engine.time_scale`. The tree
is never paused. `FrameLoop.process_mode` is `PROCESS_MODE_ALWAYS`, so a pause made by mistake (or
by a debugger) cannot stop the game's own loop (P2). Each engine object that keeps its own time is
handled as follows; this extends § 6.9's table:

| Engine source | On its own (P2) | Rule |
|---|---|---|
| `AnimationPlayer`, `AnimationTree` | Advances on engine time | `callback_mode_process = ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`; `advance(step)` from the owning step with the clock its GDD names (MEASURED exact). How figures do it is ADR-0014's |
| `Tween` | Runs on engine time | Interface only, made by the kit's one helper, `pause()` at once, `custom_step(clocks.interface_step())` in F6 (MEASURED exact) |
| `Timer`, `SceneTreeTimer` | Fire on engine time | Not used (`Timer.new`, `create_timer` grepped) |
| `AnimatedSprite2D/3D`, `AnimatedTexture` | Advance on engine time | Not used; a frame shown is chosen by a step from a clock (new ban) |
| `GPUParticles3D`, `CPUParticles3D` | Run on engine time (not readable headless) | Not used (§ 6.9) |
| Shader `TIME` | Engine time | Not used; global uniforms `world_time`, `stage_time`, `interface_time` set in F6 (§ 6.9) |
| `AudioStreamPlayer` | Plays in real time | Held and resumed by Sound from the clocks in F6 (ADR-0012) |
| `call_deferred`, `set_deferred`, `CONNECT_DEFERRED` | Run at the engine's idle time, outside the phases (from memory, not verified) | Not used in `src/` outside `src/core/frame/` and `src/app/` (new ban; ADR-0006 owns the signal side) |
| Physics ticks | The server steps at 60 Hz | Harmless: no body is simulated; queries are made from steps (§ 6.6) |

### Decision 8: the close request and focus, recorded between frames, read in F0 and F2

Both arrive between two `_process` calls (P6, X11), never inside a phase.

- **Close request.** `get_tree().auto_accept_quit = false`, set by App in Boot stage 1 (P6: with
  false the game ran on; with true it quit at once). App's `_notification` sets a flag in its
  `AppExit` object on `NOTIFICATION_WM_CLOSE_REQUEST` and does nothing else. Game flow reads
  `close_requested()` first in F0 (Decision 3, 1a). Rule 19: never refused, never waits on a mode.
  Game flow announces `closing_began` (Save and load listens; what it writes is its rule, and F7 of
  this frame is where it may write) and calls `AppExit.exit_after_frame()`, which calls
  `get_tree().quit()`. P5: the rest of that frame runs, F7 included, and no later frame runs. So
  the game "begins closing in that frame" (AC-21) and ends at its close. "Quit" chosen on a screen
  (rules 11b, 18) calls `GameFlow.quit_game()`, which does the same from F2.
- **Focus.** InputReader records `NOTIFICATION_WM_WINDOW_FOCUS_OUT` and `_IN` in its event buffer,
  in arrival order with the input events. Not `NOTIFICATION_APPLICATION_FOCUS_OUT`: on X11 it came
  16 frames (about 0.27 s) after the window lost focus (P6). F2 delivers it: Input lets go of every
  held action (Input rule 18) and announces the loss. Game flow's listener records the reason and
  defers its rule-17 check to F2's drain, where it asks for Pause with the reason "window in the
  background" if `pause_on_focus_loss` is on and the top allows it. Pause is on top at F0 of the
  next frame: within two frames of the loss (AC-18). A lost controller takes the same path
  (AC-17); how Input learns of it is ADR-0009's.
- **Change from § 6.9**, which has Game flow read focus "at F0 of the next frame" and names the
  application notifications. Reading it in F2's drain is one frame sooner and keeps Input the one
  reporter, as Game flow's Interactions table wants ("In: the events of its rule 18").

### Decision 9: the mode stack

Game flow keeps, per frame:

- `_stack: Array[ModeRow]`, bottom first, with each entry's asker (its owner, rule 10) and phase.
- `_accepted`: at most one stack change accepted this frame (enter, leave, swap, base change,
  Loading), with its asker and priority. A later request of higher priority displaces it (the
  displaced asker is told `&"displaced"`); one of lower or equal priority is refused
  (`&"lower_priority"`, `&"same_priority_later"`).
- `_granted_phases`: phase changes granted (rule 2a), in order.
- `_held_defeat`: the asker of a held Defeat, or empty (rule 8a).
- `_reasons`: rule 17's held reasons (`&"controller_lost"`, `&"window_background"`).

Requests are answered at once, against the stack as it is in this frame, by rules 8 to 12, and
return a `RequestAnswer`. Every check in the GDD is Game flow's own code; this record fixes only
what the GDD leaves open:

- **A change's priority** is the priority of the mode it enters (a swap: the new mode; a base
  change: the base mode). **A leave's priority is that of the mode left** (a reading: rule 9 speaks
  of requests to enter only; flagged to Game flow's owner). The leave of a Notice that releases a
  held Defeat is one change with Defeat's priority, applied as "replaced on top" (rule 8a).
- **Who asks** is named by an `asker: StringName` passed with every request (`&"game_flow"`,
  `&"interface"`, `&"world_structure"`, `&"save_and_load"`, ...). The asker that entered a mode is its
  owner; only it may leave it, swap it or move its phase (rules 2a, 10).
- **When requests may be made**: from any step of any phase except `f6_present`, and from the
  drains. A listener's handler never asks directly: it defers a named method that asks (§ 7.1).
  Save and load's leave of Saving in F7 (§ 5.3) is allowed.

`apply_pending` (Decision 3, 1b and 1c) applies `_accepted` in one go: for a base change it tells
each overlay's owner `&"closed_from_outside"`, top down (AC-03), and drops a held Defeat; then it
changes `_stack`, works out the level by formula 1, and emits, in order, `mode_changed`,
`level_changed` only if the level changed, and `top_changed` (rule 20). A phase change emits
`mode_changed` (kind `PHASE_CHANGED`) and `top_changed`. Records announced are made once per
change and never per frame; a listener that keeps one keeps the reference it was given and does
not change it.

The modes, their rows and the reasons are data (`ModeRow`, loaded by ADR-0007); Game flow knows no
mode's purpose (rule 12). Defeat's Watching count (rule 11b) is `count_stage` in `f4_stage`: it
adds `clocks.stage_step()` and asks for the Menu phase when `party_down_hold` is reached, so a
Stopped mode over Defeat holds the count (AC-40).

### Decision 10: how tests drive the loop and one step

- **One step, no tree**: build a `ClockView` and a `ClockWriter`, `write(...)` the steps and level
  wanted, call `module.step_x(view)`. Every world rule can be tested this way.
- **The loop, no engine frames**: `FrameLoop.setup(..., driven_by_engine = false)`, add it under
  `scene_root`, then `run_frames(n, frame_time)` with a `ManualClockSource` or the real Game flow.
  `run_frames` runs synchronously. **Correction to § 13.2**: `setup` cannot call
  `set_process(driven_by_engine)`, because setup runs before `add_child` and the engine turns
  processing back on at `_ready` for a node that has `_process` (P8, MEASURED). `setup` stores the
  flag, `_ready` calls `set_process(_driven_by_engine)` (P8: holds), and `_process` returns at once
  when the flag is false. Without this a stepped test runs every frame twice.
- **The whole game**: App with `driven_by_engine` true, `await frames(n)` under `tests/run.sh`
  (`--fixed-fps 60`: every `frame_time` is 1/60).
- `run_frames` called while a frame is running records one fault and does nothing.

### Decision 11: two readings stated, not settled here

- **W2's inner order** (§ 19 row 16): Creature behaviour rule 3 says a release happens in the frame
  its tell ends and that thinks are separate; it does not say whether thinks come before or after
  timing in a frame. The architecture reads "timing, then thinks", and this record registers W2 so.
  The GDD's owner (game-designer) decides; only the order inside Creature behaviour's own step
  changes.
- **"The change in hand"** (Heroes and party rule 19, Conditions rule 21; § 7.3, § 19 row 23): the
  architecture reads it as the step in which the announcement was made, so an answer runs at the
  next drain point, which Decision 1 places after the phase. Under that reading a hero put Down
  inside W2 has its answers run after W2 and before W3. This record fixes where the drains are; the
  reading itself is for the owners of those two documents and ADR-0006.

### Architecture Diagram

```
OS events (keys, pads, focus) ----> InputReader._input / _notification -> buffer
Window close ---------------------> App._notification -> AppExit flag
                                        (both between frames, P1, P6)
FrameLoop._process(delta)           (only _process in game code; PROCESS_MODE_ALWAYS)
  f0_modes      GameFlow.apply_pending: close? -> apply accepted change -> rule 20 announcements
                                        -> rule 17 re-check -> Boot's end
                GameFlow.step_loading:  current LoadingTask.run_slice -> progress / stall / done
                [drain]
  F1            GameFlow(ClockSource).advance(delta) -> ClockWriter.write -> ClockView
  f2_input      Input: buffer -> stamped actions (interface_time) -> screens / kit / queue  [drain]
  w1_heroes .. w4_landings   world phase on world_step (0 when stopped)            [drain each]
  f4_stage      count_stage (stage_step); performers                                [drain]
  f5_end_frame  H&P end_frame: party down?                                          [drain]
  f6_present    HUD, Combat presentation, Sound, RenderBridge (read only; defer is a fault)
  f7_between    Save and load (a due save; a write on close)
Godot draws the frame
```

### Key Interfaces

```gdscript
# src/core/clock/clock_view.gd
## Read-only clocks for this frame. Fields are set only by ClockWriter (CI grep on `._` writes).
class_name ClockView extends RefCounted
enum Level { RUNNING = 0, STAGED = 1, STOPPED = 2 }
## Seconds the world clock moved this frame: 0 when the world is stopped, slowed or waiting.
func world_step() -> float
## Seconds the stage clock moved this frame (Running or Staged).
func stage_step() -> float
## Seconds the interface clock moved this frame: the frame's time, never stopped.
func interface_step() -> float
func world_time() -> float
func stage_time() -> float
## In F0, the time at the start of this frame; from F2 on, at its end.
func interface_time() -> float
## World speed in force this frame, 0 to 1 (Game flow formula 3).
func world_speed() -> float
## Level in force this frame, a ClockView.Level, as applied in this frame's F0.
func level_in_force() -> int
## Frames advanced so far; in F0 it is still the previous frame's number.
func frame_index() -> int

# src/core/clock/clock_writer.gd: held by Game flow only
class_name ClockWriter extends RefCounted
func _init(view: ClockView) -> void
## Sets the three steps, world_speed and the level; adds each step to its time; frame_index += 1.
func write(world_step: float, stage_step: float, interface_step: float, world_speed: float,
    level: int) -> void

# src/core/frame/clock_source.gd
## Advances the three clocks by one drawn frame. Called once a frame by FrameLoop, after f0_modes.
@abstract class_name ClockSource extends RefCounted
@abstract func advance(frame_time: float) -> void

# src/core/frame/app_exit.gd
## The window's close request and the way out. App implements it; tests fake it.
@abstract class_name AppExit extends RefCounted
## True once the window asked to close (set by App from NOTIFICATION_WM_CLOSE_REQUEST).
@abstract func close_requested() -> bool
## Ends the game after the current frame (App: get_tree().quit()).
@abstract func exit_after_frame() -> void

# src/core/frame/frame_loop.gd
## Runs every phase every frame, in PHASES order, with the one clock call between f0 and f2.
## Knows no gameplay type: it runs Callables of the form func(clocks: ClockView) -> void.
class_name FrameLoop extends Node
const PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes",
    &"w2_creatures", &"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings",
    &"f4_stage", &"f5_end_frame", &"f6_present", &"f7_between"]
## Stores its parts; sets process_mode ALWAYS. driven_by_engine is applied in _ready (P8):
## App passes true; a test that calls run_frames passes false.
func setup(deferrer: Deferrer, clock_source: ClockSource, clocks: ClockView, logger: Log,
    driven_by_engine: bool = true) -> void
## Adds a step to a phase; steps in one phase run in the order added. Boot only: an unknown
## phase, or a call after the first frame began, records one fault and adds nothing.
func add_step(phase: StringName, step: Callable) -> void
## The one Deferrer, read-only, for the wiring test (§ 7.3 rule 1).
func deferrer() -> Deferrer
## Runs n frames of frame_time each, synchronously, as _process would. A call made while a
## frame is running records one fault and does nothing.
func run_frames(n: int, frame_time: float) -> void

# src/flow/loading_task.gd
## One task of a Loading (Game flow rule 18). Runs at F0, one slice a frame, while current.
@abstract class_name LoadingTask extends RefCounted
enum Status { WORKING, PROGRESSED, DONE, FAILED }
## Called once each time the task becomes current, including after "try again".
@abstract func begin() -> void
## Does one bounded slice of work and says how it went. Never awaits; reads no step value.
@abstract func run_slice(clocks: ClockView) -> int
## A text key for the failure message, read after FAILED.
@abstract func failure_text_key() -> StringName
## A short id for logs, such as &"build_party".
@abstract func task_id() -> StringName

# src/flow/mode_row.gd: one row of rule 11's table, loaded and checked by ADR-0007
class_name ModeRow extends RefCounted
enum Kind { BASE, OVERLAY }
var mode_id: StringName
var kind: int                           # ModeRow.Kind
var level: int                          # ClockView.Level
var context: StringName                 # input context; ignored when phases is not empty
var phases: Array[StringName] = []      # rule 2a, in order
var phase_contexts: Array[StringName] = []
var entered_from: Array[StringName] = []   # mode ids, or &"launch", &"any_with_pause_menu", &"any_but_boot"
var pause_menu: bool
var priority: int

# src/flow/mode_change.gd, top_state.gd, request_answer.gd, flow_tuning.gd
class_name ModeChange extends RefCounted
enum Kind { ENTERED, LEFT, REPLACED, BASE_REPLACED, PHASE_CHANGED }
var kind: int
var mode_entered: StringName
var mode_left: StringName
var closed: Array[StringName] = []      # overlays closed from outside, top down

class_name TopState extends RefCounted
var mode_id: StringName
var phase: StringName                   # &"" when the mode has none
var context: StringName
var reasons: Array[StringName] = []     # rule 11a; two at once is allowed (rule 17)

class_name RequestAnswer extends RefCounted
enum Answer { YES, NO, HELD }
var answer: int
var why: StringName                     # rule 11a's refusal reasons; &"" for YES

class_name FlowTuning extends RefCounted   # Game flow's Tuning Knobs, from data
var max_world_step: float
var slow_max_duration: float
var resume_delay: float
var max_stack_depth: int
var loading_stall_time: float
var party_down_hold: float

# src/flow/mode_requests.gd
## Signals on the base (LP-S1): Sound, HUD, Input, the kit, Save and load are typed on it.
@abstract class_name ModeRequests extends RefCounted
signal mode_changed(change: ModeChange)         # rule 20, first
signal level_changed(level: int)                # rule 20, second, only if changed
signal top_changed(top: TopState)               # rule 20, third
signal asker_told(asker: StringName, mode_id: StringName, event: StringName)  # displaced, held, closed_from_outside
signal closing_began()                          # rule 19
@abstract func is_announcing() -> bool          # tests and debug asserts only (§ 7.3 rule 8)
@abstract func request(mode_id: StringName, asker: StringName) -> RequestAnswer
@abstract func request_loading(tasks: Array[LoadingTask], then_mode: StringName,
    asker: StringName) -> RequestAnswer
@abstract func leave(mode_id: StringName, asker: StringName) -> RequestAnswer
@abstract func swap(mode_left: StringName, mode_entered: StringName, asker: StringName) -> RequestAnswer
@abstract func next_phase(mode_id: StringName, asker: StringName) -> RequestAnswer
## Rule 7: speed brought into 0..1, duration cut to slow_max_duration; timed on the interface clock.
@abstract func slow(speed: float, duration: float) -> void
@abstract func top() -> TopState

# src/flow/game_flow.gd
class_name GameFlow extends ModeRequests
func setup(modes: Array[ModeRow], tuning: FlowTuning, writer: ClockWriter, clocks: ClockView,
    app_exit: AppExit, deferrer: Deferrer, logger: Log) -> void
## Boot stage 13: the entry F0 of frame 1 applies.
func start(boot_mode: StringName) -> void
func clock_source() -> ClockSource
func level_in_force() -> int
func play_time() -> float
## Rule 19 from a screen ("Quit"): announces closing_began, then AppExit.exit_after_frame().
func quit_game() -> void
## Player option from Settings (rule 17).
func set_pause_on_focus_loss(on: bool) -> void
func apply_pending(clocks: ClockView) -> void   # step, f0_modes, first
func step_loading(clocks: ClockView) -> void    # step, f0_modes, second
func count_stage(clocks: ClockView) -> void     # step, f4_stage
```

Every name above was checked against `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` and
`Control` by eye; P7 parsed `ClockView`, `ClockWriter`, `ClockSource` and `FrameLoop` in 4.7.2. P1
found that `Logger` is now a native class (a parse error as a script class name), which this record
does not use; the project's `Log` is unaffected.

### Implementation Guidelines

1. `FrameLoop` must be the only script in `src/` with `func _process`; no script in `src/` may have
   `func _physics_process`. (CI grep, § 6.9.)
2. A step must not `await`, must not call `run_frames`, and must read time only from the
   `ClockView` it is given.
3. Game code must never write `SceneTree.paused`, `Engine.time_scale`, `process_mode` (except
   `FrameLoop`'s own), `physics_jitter_fix` or `max_physics_steps_per_frame` at run time.
4. Game code must never read machine time: CI grep in `src/` for `Time\.get_(ticks|unix|datetime|date|time)`,
   `get_process_delta_time`, `get_physics_process_delta_time`, `Engine\.(get_process_frames|get_physics_frames|get_frames_drawn)`,
   `\bpaused\s*=`, `time_scale`, `AnimatedSprite`, `AnimatedTexture`, `call_deferred`, `set_deferred`,
   `CONNECT_DEFERRED`, plus § 6.9's list. Allowed only in `src/core/frame/` and `src/app/` where a
   line says why.
5. Every world step must treat `world_step() == 0` as "no time passed" and must accept it while the
   level is Running (P4's zero frames; a slow request at speed 0).
6. Code that runs in F0 must not add a step value to anything; it may read `interface_time()`.
7. A `LoadingTask` slice must be bounded by the task's own data and must never wait for a thread;
   a threaded load is polled once per slice.
8. Requests to Game flow must name their `asker`; a handler must defer a named method that asks,
   never ask itself. `f6_present` steps may call only `ModeRequests.slow` and `SoundRequests`.
9. App must set `get_tree().auto_accept_quit = false` in Boot stage 1, and its `_notification` must
   only set `AppExit`'s flag. InputReader must record `NOTIFICATION_WM_WINDOW_FOCUS_OUT` / `_IN`,
   not the application focus notifications.
10. `FrameLoop.setup` must store `driven_by_engine`; `_ready` must call `set_process` with it, and
    `_process` must return at once when it is false.
11. `project.godot` must set `physics/common/physics_jitter_fix = 0.0` and leave physics
    interpolation off.

## Alternatives Considered

### Alternative 1: run the loop from `_physics_process`

- **Description**: FrameLoop steps on the physics tick, at `physics_ticks_per_second`, with
  interpolation for drawing.
- **Pros**: a fixed step; Jolt's own timing.
- **Cons**: Movement rule 24 asks for one step per drawn frame and "no separate fixed step";
  presentation would then run on a different beat from the world; interpolation would be needed
  for every drawn mover. The spike showed queries from `_process` are safe (§ 6.6).
- **Estimated Effort**: higher (interpolation of every mover).
- **Rejection Reason**: contradicts a GDD rule and buys nothing the spike did not already give.
  Kept only as § 6.6's fallback against an engine upgrade.

### Alternative 2: stop the world by pausing the tree or by `Engine.time_scale`

- **Description**: Stopped modes set `SceneTree.paused`, world nodes `PROCESS_MODE_PAUSABLE`,
  interface `PROCESS_MODE_ALWAYS`; slowed moments set `Engine.time_scale`.
- **Pros**: engine objects (animation, tweens, particles) stop by themselves.
- **Cons**: P2: `time_scale` scales every delta, the interface's too, and Game flow rule 7 says a
  slowed world never slows a prompt; pause does not give Staged (performers move, others hold) or a
  held stage clock under Pause; world logic is not in nodes at all (it is in RefCounted modules
  stepped by FrameLoop), so pause would stop nothing that matters and would stop FrameLoop itself
  unless marked ALWAYS.
- **Estimated Effort**: lower at first, higher once Staged and slowed moments are built.
- **Rejection Reason**: cannot express three clocks; breaks rule 7 for the interface.

### Alternative 3: one `_process` per module, ordered by `process_priority`

- **Description**: each module is a Node with its own `_process`, ordered by priority (P1 shows
  priority orders `_process` reliably).
- **Pros**: no central loop; idiomatic.
- **Cons**: drain points between modules need a hook in each; a test cannot run one frame without
  the engine; F0's "applied before the first clock step" needs the clock module at the right
  priority; every module would read `delta` itself, which is the machine-time read the GDD bans
  outside the clocks.
- **Estimated Effort**: similar code, much harder tests.
- **Rejection Reason**: § 6.5's order is easier to keep and to test in one list of Callables.

### Alternative 4: every Loading task does a slice each frame, side by side

- **Description**: § 6.5's first wording: each task does one slice per frame.
- **Pros**: independent tasks finish sooner.
- **Cons**: the GDD's tasks are ordered (reseed, build, load place, make creatures); side by side
  they would need to know of each other.
- **Estimated Effort**: similar.
- **Rejection Reason**: order would leak into every task. A task that wants parallel work can poll
  several threaded loads inside its own slice.

### Alternative 5: measure real frame time with `Time.get_ticks_usec` in FrameLoop

- **Description**: ignore the engine's capped delta; take real elapsed time.
- **Pros**: the interface clock would be real time even after a long hitch.
- **Cons**: tests under `--fixed-fps` would see wall time and stop being repeatable; the world is
  capped lower anyway.
- **Estimated Effort**: small.
- **Rejection Reason**: repeatable tests matter more than an exact interface clock in a hitch of
  more than 0.133 s.

## Consequences

### Positive

- One list states the frame; every later record cites a phase by name.
- The end-of-frame count, the HUD's same-frame rule and the world order hold by construction.
- A stopped world stops everything, engine objects included, because nothing keeps its own time.
- Every rule of Game flow's clocks is unit testable with no tree (P7 ran five ACs on the arithmetic).

### Negative

- Engine conveniences are given up: `Timer`, free tweens, `AnimatedSprite`, default
  `AnimationPlayer`, particles. Each needs a hand-stepped replacement.
- Loading costs at least one frame per task.
- The interface clock is not real time after a hitch over 0.133 s (engine cap, accepted).

### Neutral

- Changes to the architecture document, listed in the report to its owner: § 13.2's registration
  line (Decision 3), its `driven_by_engine` comment (Decision 10), § 5.1 frame 1 (Decision 5),
  § 6.9's focus row and new bans (Decisions 7, 8), § 13.3 (`level_in_force`, `write`'s `level`) and
  § 13.4 (`ModeRequests` signatures, `AppExit`).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| The close request or focus behaves differently on Windows or macOS (inside a frame, or not at all with `auto_accept_quit` false) | Validation 14 and 15 on a real machine | The flag design already tolerates arrival anywhere: read at the next F0 or F2. If close is not delivered, App sets `auto_accept_quit` true and Save and load writes in `NOTIFICATION_WM_CLOSE_REQUEST` (synchronously, outside the phases, a documented exception) |
| A window drag on Windows blocks the loop for seconds | A real-machine check; the delta after a drag | Already capped: world 0.1 s, interface 0.133 s; nothing to add |
| `physics_jitter_fix = 0` gives uneven deltas with vsync on some display | Movement's 30/60/144 check (Validation 16) | Back to 0.5: deltas then bend toward ticks; the sum over time is unchanged except at the cap |
| A slice is too large and a frame stalls | Loading frames over 16 ms on the reference machine | Smaller slices from data; ADR-0013 sets the figure |
| A system keeps its own engine time by mistake | Game flow AC-06 repeated per system; the CI grep | Fix in that system; AC-06 exists for this |
| Two listeners that each assume F0's announcements have been answered before F1 | An order bug in a wiring test | Answers to F0's announcements run at F0's drain, before F1; stated in § 6.5 and here |
| The readings of Decision 11 or Decision 9 (leave priority, a load done under the stall notice) are overruled | The GDD owners' answers | Each touches one module's own step or Game flow's internal code; the phases do not move |

## GDD Requirements Addressed

| ID | GDD rule | How this record satisfies it |
|---|---|---|
| TR-flow-001 | game-flow.md rules 1, 2, 2a, 12 | `ModeRow` holds the seven fields and phases as data; phases change by `next_phase`, applied in F0 (Decisions 3, 9) |
| TR-flow-002 | game-flow.md rule 3 | Game flow's `_stack` with a base at the bottom and `max_stack_depth` from `FlowTuning` (Decision 9) |
| TR-flow-003 | game-flow.md rule 4, formula 1 | The level is worked out at each applied change and given to `advance` and `ClockView.level_in_force()` (Decisions 5, 9) |
| TR-flow-004 | game-flow.md rule 5 | Three clocks written only in F1 by Game flow; machine time banned elsewhere by grep (Decisions 5, 6, 7) |
| TR-flow-005 | game-flow.md rule 6, formula 2 | `advance` step 6; AC-07 and AC-31 run on it (Decision 5, P7) |
| TR-flow-006 | game-flow.md rule 7, formula 3; rule 15 | Slow requests timed on the interface clock from `made_at`; `resume_delay` from the start of frame R (Decision 5, P7 for AC-08 and AC-15) |
| TR-flow-007 | game-flow.md rules 8, 8a, 9 | Answered at once; one accepted change applied at F0 of N+1, before F1; priority, displacement and held Defeat (Decisions 3, 9) |
| TR-flow-008 | game-flow.md rule 10 | Owner is the asker that entered; base change tells owners "closed from outside" top down at F0 (Decision 9) |
| TR-flow-009 | game-flow.md rules 11, 11a | Modes and reasons are data rows; `TopState.reasons` carries rule 11a's words (Decision 9) |
| TR-flow-010 | game-flow.md rule 11b | Party down at F5, Defeat request drained there, applied F0 of N+1; Watching counted in `f4_stage` on the stage clock (Decisions 2, 9) |
| TR-flow-011 | game-flow.md rules 13, 14 | No fight mode exists in the data; W1 drops play presses delivered while not Running, and `level_in_force()` lets every world system refuse (Decisions 5, 9) |
| TR-flow-012 | game-flow.md rules 15 to 17, 19 | Resume delay in F1; Pause from `open_system_menu` in F2, applied next F0; rule 17 reasons via F2's drain; close read first in F0 and the game quits after that frame (Decisions 5, 8) |
| TR-flow-013 | game-flow.md rule 18, formula 5 | `LoadingTask` slices in F0, one task at a time, progress, stall on `interface_time()`, failure and try again (Decision 4); the place tasks are ADR-0008's |
| TR-flow-014 | game-flow.md rule 20 | `mode_changed`, `level_changed` if changed, `top_changed`, emitted in F0 and drained there (Decisions 3, 9); listener order is ADR-0006's |
| TR-flow-015 | game-flow.md rule 21, formula 4 | `play_time` in `advance` step 7 (Decision 5, P7 for AC-23) |
| TR-flow-016 | game-flow.md rule 17 (focus) | Window focus notification recorded by InputReader, delivered in F2, Pause asked in F2's drain when `pause_on_focus_loss` (Decision 8) |
| TR-actions-006 | hero-actions.md rules 12, 13 | Hero actions counts wind-ups on `world_step()` in `w1_heroes`; a release is one moment inside that step (Decisions 1, 5) |
| TR-actions-014 | hero-actions.md rule 26 | With the world stopped `world_step()` is 0 and `level_in_force()` is not Running, so hands hold (Decision 5) |
| TR-actions-017 | hero-actions.md rule 29 | `w1_heroes` is the first world phase; Hero actions' inner order is its own step's (Decision 2) |
| TR-behaviour-002 | creature-behaviour.md rules 2, 3 | Creatures step on `world_step()` in `w2_creatures`; `max_world_step` caps a frame below `think_interval` (Decisions 2, 5); timing then thinks is a stated reading (Decision 11) |
| TR-behaviour-011 | creature-behaviour.md rules 30, 31 | `w2_creatures` runs after `w1_heroes` and its drain; Creature behaviour must step every creature that was in the roster at the start of the frame, so a tell ending this frame releases though its creature died in W1 (Decision 2) |
| TR-conditions-007 | conditions.md rule 12 | Ticks counted on `world_step()` in `w3_conditions` (Decisions 2, 5) |
| TR-conditions-014 | conditions.md rule 24 | `w3_conditions` after W1 and W2, before W4; "laid this frame" told by `frame_index()` (Decisions 2, 5) |
| TR-hits-013 | hits-damage-and-defence.md rule 23 | `w4_landings` is the last world phase, after bodies and shots (Decision 2) |
| TR-hits-017 | hits-damage-and-defence.md rule 27 | W1 to W3 strike before `w4_bodies` moves anything; strikes resolve in issue order inside each step; refusal while not Running reads `level_in_force()` (Decisions 2, 5) |
| TR-party-006 | heroes-and-party.md rules 9, 10 | `f5_end_frame` runs every frame, the world stopped or not, after every phase's drain but F6 and F7 (Decisions 1, 2) |
| TR-hud-003 | hud.md rule 3 | `f6_present` is after every announcing phase of the frame (Decision 1) |
| TR-hud-010 | hud.md rules 19 to 22 | The HUD reads the hand's share in F6 of the frame W1 set it, so the fill is that frame's (Decision 1) |
| TR-hud-017 | hud.md rule 37 | HUD timers on `interface_step()`; what it shows of hands follows their world clock (Decisions 5, 7) |
| TR-feedback-002 | combat-presentation-and-feedback.md rule 3 | Combat presentation presents in F6 of the frame of the announcement (Decision 1) |
| TR-feedback-017 | combat-presentation-and-feedback.md rule 48 | `ModeRequests.slow` from F6, counted from F1 of the next frame on the interface clock (Decision 5) |
| TR-feedback-020 | combat-presentation-and-feedback.md rule 51 | World pieces on `world_step()`, interface pieces on `interface_step()`, mode and level from the announcements and `level_in_force()` (Decisions 5, 9) |
| TR-input-003 | input-and-bindings.md rules 3, 17 | The context changes at F0 with the mode; Input records it and uses it from F2 of the same frame (Decisions 1, 3) |
| TR-input-013 | input-and-bindings.md rule 16 | Input is read once a frame in `f2_input`, after F1, and stamped with that frame's `interface_time()` (Decisions 1, 5); every press and release delivered is ADR-0009's |
| TR-movement-002 | party-movement-and-camera.md rules 2, 24 | One Movement step per drawn frame in `w4_bodies`, of `world_step()`; no physics tick drives it; jitter fix 0 keeps delta true (Decisions 1, 6) |
| TR-movement-006 | party-movement-and-camera.md rule 11 | Landings announced in `w4_bodies` are charged in `w4_landings` of the same frame (Decision 2) |
| TR-ui-015 | interface-foundation.md rules 42, 43 | Interface motion on `interface_step()`, tweens stepped by hand in F6 (Decision 7) |
| TR-sound-004 | sound-playback-and-mix.md rules 6, 7 | Three clocks and `level_in_force()` give Sound what it holds and resumes on; Sound presents in F6 (Decisions 5, 7); how it holds is ADR-0012's |
| TR-sound-018 | sound-playback-and-mix.md rule 27 | Sound's `present` is after every step that can ask for a sound in the frame, so a sound asked in a frame starts in it (Decision 2) |

## Performance Implications

- **CPU**: the loop itself, 12 phases and 25 empty steps, cost 13 to 17 µs a frame on the cloud
  container (MEASURED, P7; not the reference machine). Game flow's clock arithmetic is a few
  dozen operations a frame (not measured alone; AC-34's 0.05 ms budget, advisory).
- **Memory**: no allocation per frame in the loop or the clocks; mode records are made per change.
- **Load Time**: Loading takes at least one frame per task, plus one to enter and one to leave.
- **Network**: none.

## Migration Plan

None: no code exists yet. The first stories build, in order: `ClockView`/`ClockWriter`, the
`Deferrer` (ADR-0006's rules), `FrameLoop` with `run_frames`, then Game flow's clock adapter
(formulas 2 to 4), then its mode stack and Loading. Each comes with the unit tests below.

**Rollback plan**: the phases are a list of names; moving a phase or a step is a change to App's
registration and to this record, not to modules.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `ClockWriter.write` sets steps, speed and level, adds to times, increments `frame_index`;
   `ClockView` has no setter (a test reads `get_script_method_list()`).
2. Game flow's clock adapter: AC-07, AC-08, AC-15, AC-23, AC-25, AC-27, AC-31 on `advance` with a
   real `ClockWriter` (P7's prototype passed the first five).
3. `advance(-1.0)`, `advance(NAN)`, `advance(INF)` give an interface step of 0 and one fault each.
4. Mode stack: Game flow's AC-01 to AC-05, AC-09 to AC-12, AC-20, AC-22, AC-26, AC-30, AC-32,
   AC-33, AC-35 to AC-39 with `run_frames` over Game flow and fake tasks.
5. Loading: tasks run one at a time, one slice a frame, `begin` once each; no tasks ends on the
   next frame; stall at 30 s and not at 29 s; try again restarts from the first; done under the
   notice ends Loading after the notice is left.

Integration tests (in the tree, `tests/run.sh`):

6. `FrameLoop` with recording steps in every phase and a real `Deferrer`: the order of steps,
   `enter_phase` calls and drains is exactly Decision 1's; F1 sits between f0 and f2.
7. `FrameLoop` set up with `driven_by_engine` false before `add_child`: after `await frames(5)` no
   step has run; `run_frames(3, 1/60)` runs exactly three frames (P8's trap).
8. An unknown phase and an `add_step` after frame 1 each record one fault (P7 showed both).
9. A step that defers in `f6_present` records the fault (§ 7.3 rule 7).
10. Frame 1: with Boot pending, frame 1's F0 announces Boot entered, F1 gives world and stage 0 and
    interface `frame_time`; Loading is on top in frame 2 when start-up is done.
11. A recording `AppExit` with `close_requested` true: `closing_began` is announced in F0, and
    `exit_after_frame` is called once, in that frame, in every mode (AC-21 with a fake exit).
12. Engine objects: an `AnimationPlayer` in manual mode and a paused tween do not move over 30
    frames with a stopped world (P2's figures as a regression test).
13. Game flow AC-06 (the world held for 10 s), repeated as each world system is built.

On a real machine (not runnable here):

14. Windows and macOS: closing the window with `auto_accept_quit` false; the flag is set between
    frames; the game closes after the frame that read it.
15. Windows and macOS: losing and regaining focus; `NOTIFICATION_WM_WINDOW_FOCUS_OUT` arrives in
    the frame of the loss; Pause is on top within two frames (AC-18).
16. With `physics_jitter_fix` 0 and vsync on, at 60 and 144 Hz: deltas match the display; Movement
    covers the same ground at 30, 60 and 144 fps within its AC-26.
17. Dragging the window on Windows for 2 s: the world moves at most 0.1 s, nothing passes a wall.
18. Game flow AC-34 on the reference machine, once ADR-0013 names one.

## Related

- `docs/architecture/architecture.md` § 5.1, § 6.4, § 6.5, § 6.9, § 7.3, § 11, § 13.2 to § 13.5,
  § 19 rows 16, 22, 23
- `design/gdd/game-flow.md` (rules 1 to 21, formulas 1 to 5, AC-01 to AC-43)
- `design/gdd/heroes-and-party.md` rules 9, 10, 19; `hero-actions.md` rules 12, 13, 26, 29;
  `creature-behaviour.md` rules 2, 3, 30, 31; `conditions.md` rules 12, 24;
  `hits-damage-and-defence.md` rules 23, 27; `party-movement-and-camera.md` rules 2, 11, 24;
  `input-and-bindings.md` rules 3, 16 to 18; `hud.md` rules 3, 19 to 22, 37;
  `combat-presentation-and-feedback.md` rules 3, 48, 51; `interface-foundation.md` rules 42, 43;
  `sound-playback-and-mix.md` rules 6, 7, 27
- Enables ADR-0005 to ADR-0014 as listed under ADR Dependencies
- `tests/README.md` (the runner, `--fixed-fps 60`)

## Review record

Written 2026-12-12; not yet reviewed.
