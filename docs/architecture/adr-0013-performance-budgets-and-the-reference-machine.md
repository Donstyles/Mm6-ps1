# ADR-0013: Performance budgets and the reference machine

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

**No real machine has been measured.** Every figure here marked "measured" was taken in the
agents' cloud container: 4 shared cores of an "Intel(R) Xeon(R) Processor @ 2.30GHz", 16 GB, no
graphics card, a software driver (llvmpipe) or no rendering at all (headless). A container figure
is a ground for comparing choices, never a budget met. The budgets below stay **proposed** until
the benchmark of Decision 9 has run on a machine of the reference class or on the owner's machine
(Decision 3).

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official), agents' cloud container, headless only. Probes
P1 and P2 of this record, kept under `prototypes/adr-probes/adr-0013/`, all MEASURED:

| Probe | What it showed |
|---|---|
| Class reference (`godot --doctool`) | Present in 4.7.2 by name: `OS.get_processor_name`, `get_processor_count`, `get_memory_info`, `get_version`, `get_video_adapter_driver_info`, `get_static_memory_usage`; `RenderingServer.get_video_adapter_name`, `_vendor`, `_api_version`, `_type`, `get_current_rendering_method`, `get_current_rendering_driver_name`, `get_rendering_info` (`RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME`, `_PRIMITIVES_`, `_OBJECTS_`, `_VIDEO_MEM_USED`, `_TEXTURE_MEM_USED`), `viewport_set_measure_render_time`, `viewport_get_measured_render_time_cpu` and `_gpu`; `Viewport.get_render_info` (`RENDER_INFO_TYPE_VISIBLE`, `_SHADOW`); `DisplayServer.screen_get_size`, `screen_get_refresh_rate`, `window_get_size`. The dump has no descriptions: what each returns on a real card is not verified |
| P1, machine facts headless | Processor "Intel(R) Xeon(R) Processor @ 2.30GHz", 4 cores; `get_memory_info` a dictionary with `physical`, `free`, `available`, `stack`. Headless: adapter, vendor, API version empty, driver info an empty array, screen (0, 0), refresh -1. Method `forward_plus` with no project setting (the engine default), so the method must be read, never assumed. `get_executable_path` returns a full path, which on Windows holds a user name: never written (Decision 9) |
| P1, timer cost | `Time.get_ticks_usec()` about 48 ns a call (three runs, 47.5 to 48.8); timing 30 steps a frame about 3.1 µs a frame (3.06 to 3.18) |
| P2, timer origin | `Time.get_ticks_usec()` in the first script's `_init`: 77,769 and 84,218 µs. It counts from the engine's start, so start-up can be read from it |

Not measured here: anything on a graphics card; frame times of a drawn picture; draw calls of a
real place; the instance-uniform cap on a real driver; a running place's memory; start-up of an
exported build; the owner's machine.

## Decision Makers

The coordinating agent (the reference class, the frame target and floor, budgets proposed until the
benchmark runs) and this record's author, the performance agent writing ADR-0013. The owner has
delegated design and technical decisions to the agents and may overrule any of them. Reviews are
listed in the Review record.

## Summary

The reference machine is a class: a laptop of about 2019 with integrated graphics (Intel UHD 620
or AMD Vega 8), 4 cores, 8 GB, 1920 by 1080, Windows 10 or 11. The game targets 60 frames a second
there with the world picture at 540 lines, and must stay playable and correct at 30. Each system
has a time budget a frame (Decision 4: 6.65 ms of game code, 10.0 ms left for rendering and the
engine); 24 creatures may be awake in a place with at most 3 path queries a frame; the game stays
under 2,048 MB. These are proposals until one exported benchmark build, which presses nothing and
writes one text file of machine facts and frame times, has run on a machine of the class. Until
then the blocking suites assert work counts only, a headless timing watch raises advisory alarms,
and stories attach counts and container timings.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (frame timing, measurement); reads Rendering counters |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`VERSION.md`; Rendering is HIGH in `modules/rendering.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (Compatibility is OpenGL 3.3 / WebGL 2; Windows' default RenderingDevice driver is Vulkan), `current-best-practices.md`, `breaking-changes.md`; the 4.7.2 class reference from `--doctool` |
| **Post-Cutoff APIs Used** | None known to be new in 4.5 to 4.7. Every engine call in Decisions 7 and 9 is NOT SOURCEABLE from `docs/engine-reference/**`; each was found by name in the 4.7.2 class reference, and the machine facts and the timer were run headless (P1, P2) |
| **Verification Required** | On a real card: (1) `viewport_get_measured_render_time_gpu` gives a non-zero time under Compatibility; (2) `get_video_adapter_driver_info` names the Windows driver and version; (3) scene S5 finds the instance-uniform cap; (4) an export preset's custom feature is seen by `OS.has_feature` (from memory, not verified); (5) vsync can be turned off on the class's drivers |

Avoided: `NavigationServer3D.map_force_update` (deprecated, ADR-0008).

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Proposed: the renderer, `instance_uniform_max`), ADR-0004 (Proposed: FrameLoop's phases and steps, the clocks, `max_world_step`), ADR-0010 (being written: how thinks are spread and what a creature does past a cap; this record fixes only the numbers) |
| **Enables** | Every story with an "ADVISORY until the reference machine is named" criterion; the Milestone 1 benchmark story; Milestone 2's performance gate (architecture § 19 row 14); `project.yaml`'s `performance` block |
| **Blocks** | The benchmark story; closing any time criterion as met |
| **Ordering Note** | Reads ADR-0001, 0003, 0007, 0008, 0009, 0011 and 0012 as they stand and depends on none; what it needs from them is in "Asks of other records". ADR-0004 is asked for one collaborator (FrameTimer) and one clock source; it does not depend on this record, so there is no cycle |

## Context

### Problem Statement

Twelve requirements carry a time in milliseconds, each "ADVISORY until the reference machine is
named in the Milestone 1 architecture record". Architecture § 17 holds the proposals; § 19 row 14
says no machine is named; rows 15 and 27 ask how many creatures may think in a place and what
their ground probes cost. Without a machine and a way to measure on it, no time criterion can pass
or fail, and no story knows its number.

### Current State

No game code exists. Measured on the container: the creature-cost spike
(`prototypes/creature-cost-spike/`), the world-query spike (`prototypes/world-query-spike/`), the
threaded-load spike (`prototypes/threaded-load-spike/`), ADR-0004's loop probes (P7, P9), ADR-0003's
save timings, ADR-0012's sound figures. ADR-0002 drew no speed figure (llvmpipe frame times mean
nothing). `project.yaml` has no `performance` or `platform` block; the art bible (Section 8,
Technical view) says "No draw-call budget is set. No memory ceiling is set."

### Constraints

- The owner's machine is unknown, and the owner, who asked not to be asked many questions, is sent
  no questionnaire. The one thing asked is to run one build and send back one file.
- The coding standards forbid time-dependent assertions in tests.
- Architecture § 6.9 bans `Time.get_ticks` in `src/`; ADR-0004 Decision 6 makes FrameLoop's
  `delta` the only machine time in game code.
- The renderer is ADR-0002's (Compatibility); this record does not change it.

### Requirements

Every § 17 row with a number, a basis, a container-to-class multiplier and an owner; a frame
target and a floor; the creature cap; memory, loading and start-up budgets; press to response; how
a budget is checked in CI, per story and on a real machine; one benchmark file a person can send
without a second thought.

## Decision

### Decision 1: the reference machine is a class

**The reference class**: a laptop of about 2019 with integrated graphics, of the class of an Intel
UHD Graphics 620 (with an 8th-generation Core i5 such as the i5-8250U) or an AMD Radeon Vega 8
(Ryzen 5 3500U); 4 cores; 8 GB shared with the graphics; an SSD; 1920 by 1080 at 60 Hz; Windows 10
or 11 with the chip maker's current driver. Why: a late-1990s look drawn at 960 by 540 has no
business needing more, and a hobby game should run on what friends own.

**What ADR-0002's renderer needs**: Compatibility runs on OpenGL 3.3 (`modules/rendering.md`). It
draws a shadowed sun (2048 map), up to 8 lights a pixel in its own light function, 4x multisampling
on 960 by 540, instance uniforms, global shader uniforms, and one blended card a draw call
(ADR-0002 Decision 7, Performance Implications). Both chips have OpenGL 4.6 drivers on Windows
(from memory, not verified). **So the class can run the renderer ADR-0002 chose, as far as its
feature level goes.** Whether at 60 frames a second is unknown: ADR-0002 measured no speed, and an
integrated chip is where a per-pixel light loop and a shadow pass cost most. Scene S1 answers it.

**If the class fails** (S1's 99th percentile over 33.3 ms, so even the floor fails): the next class
up is a laptop of about 2021 with Intel Iris Xe (80 or 96 units) or Radeon Vega 7 on a Ryzen 5000,
or a desktop with a GTX 1050-class card. This record does not change the renderer; it asks ADR-0002
to run its rollback order (`fx_lights_max` 0, `shade_patch` off, then Mobile, its Alternative 2)
with this benchmark on the failing machine, and to choose between a lighter picture and the next
class up.

The owner's machine, when its file arrives, is a second data point, not a replacement. If it is
weaker than the class, the coordinator decides whether to lower the class (a revision here).

### Decision 2: the frame target and the floor

- **Target**: 60 frames a second (16.67 ms) at 1920 by 1080 on the class, the world picture at 960
  by 540 smoothed up (ADR-0002), the interface at the window's resolution (ADR-0011). Met when, in
  each play scene (S1 to S3), the 95th percentile of frame time is at most 16.67 ms and the 99th at
  most 25 ms (ADR-0002 Validation 8's "95 in 100 frames under 16.7 ms").
- **Floor**: 30 frames a second. Playable and correct; met when the 99th percentile is at most
  33.3 ms in each play scene. Correctness at any rate is ADR-0004's: every clock advances by the
  frame's real time (its Decision 5), capped by `max_world_step` (0.10 s) for world and stage and
  `max_play_step` (1.0 s) for all; rules read steps only from `ClockView`; thinks are spread over
  `think_interval` (0.2 s) and Creature behaviour rule 3's step bound keeps a frame from owing two
  thinks. Below 10 frames a second the world slows rather than jumps.
- Vsync stays on in play. The benchmark turns it off to see the real cost (Decision 9).

### Decision 3: budgets stay proposed until the benchmark has run

Every number in Decisions 4 to 8 and 12 is **proposed**. It becomes **measured** when a benchmark
file from a machine of the class, or the owner's, is read into a revision of this record, the file
kept in `production/qa/evidence/benchmark/`. Until then every GDD time criterion stays ADVISORY;
`/perf-profile` and `/gate-check` read `project.yaml` with `performance.enforce: warn`; a container
time is written "container", never "met". When a measured figure disagrees with a row, the row
changes in that revision and the system's GDD owner is told.

### Decision 4: the frame budget table (main thread, reference class)

**Multiplier**: the container's core is a shared 2.3 GHz Xeon; a 2019 laptop chip of the class runs
at 1.6 to 3.4 GHz and slows when hot. This record **assumes 1.5** (the class half as slow again)
for GDScript, Jolt queries and navigation. A guess: the benchmark measures it as the ratio of the
class's step times to the container's for the same scene. Drawing has **no multiplier**: llvmpipe
is not a basis (ADR-0002).

| # | Row (TR) | Budget | Basis on the container | x 1.5 | Owner |
|---|---|---|---|---|---|
| 1 | Input (TR-input-017) | 0.2 ms | not timed | unknown | Input, ADR-0009 |
| 2 | Game flow (TR-flow-018) | 0.05 ms | not timed alone (ADR-0004) | unknown | Game flow (6) |
| 3 | Heroes and party (TR-party-016) | 0.5 ms | not timed | unknown | H&P (7) |
| 4 | Hero actions (TR-actions-019) | 0.1 ms | not timed | unknown | Hero actions (8) |
| 5 | Hits, `max_shots` 64 (TR-hits-019, TR-hits-004) | 0.5 ms | 20 shot rays 0.012 to 0.034 ms; 64 rays 0.04 to 0.11 ms (creature-cost spike, Q7); strike sight rays not timed | queries 0.06 to 0.17 ms | Hits (9) |
| 6 | Conditions (TR-conditions-018) | 0.2 ms (rule 24's 1 ms the ceiling) | not timed | unknown | Conditions (10) |
| 7 | Movement (TR-movement-018) | 0.5 ms | a party move 4 to 5 µs walking, 16 to 17 µs at a 0.5 m frame (spike, 1e) | under 0.03 ms; about 0.4 ms at 9 m/s in a 0.1 s frame | Party movement (2) |
| 8 | Creature behaviour, 24 awake (TR-behaviour-020) | 1.5 ms | 2 thinks a frame 0.15 to 0.16 ms (worst 0.21 to 0.32); probes 0.043 ms at 60 fps, 0.48 ms at 12 m/s in a 0.1 s frame (spike, 3a, 4c); mind logic not built | thinks 0.24 to 0.48; probes 0.07 to 0.72 | Creature behaviour (12); ADR-0010 |
| 9 | World queries, all callers | counted inside rows 5, 7, 8, 12 | ray about 1 µs (1.5 to 2.4 with a GDScript loop); lifted cast 0.7 µs, at a wall 6.1, skimming ground 10.7 (spike, 1f) | a count (Decision 8) | ADR-0010 |
| 10 | HUD (TR-hud-020) | 0.5 ms | not timed | unknown | HUD (30) |
| 11 | Combat presentation, 96 pieces (TR-feedback-016) | 1.0 ms | not timed | unknown | Combat presentation (31) |
| 12 | Sound, 44 voices (TR-sound-020) | 0.5 ms | `play()` and updates for 32 voices under 0.1 ms; 8 wall rays about 12 µs; own GDScript 0.1 to 0.2 ms guessed (ADR-0012) | about 0.15 ms plus the GDScript | Sound (36), ADR-0012 |
| 13 | FrameLoop, drains, the timer | 0.1 ms | 25 empty steps 13 to 17 µs (ADR-0004 P7); timer 3.1 µs (P1) | about 0.03 ms | ADR-0004, ADR-0006 |
| 14 | Unlisted: render bridge, kit, Text, F7's record step, GDScript overhead | 1.0 ms reserve | not timed | unknown | ADR-0005 |
| | **Game code** | **6.65 ms** | | | |
| 15 | Rendering and the engine (Decision 5) | **10.0 ms** main thread; **14 ms** GPU | nothing (no real card) | unknown: S1 | ADR-0002 |
| | **Frame** | **16.67 ms** | | | |

Rows 1 to 12 sum to 5.55 ms: each is its GDD's own proposal (§ 17), kept because no measurement
says to move it. Row 9 is no longer added: § 17 added its 0.6 ms on top of the callers that make
the queries, counting them twice; it becomes a count. Rows 13 and 14 are this record's. **What is
left after game code, 10.0 ms of the main thread**, is rendering's (culling, the draw calls
Compatibility issues from the main thread, the shadow pass), the engine's physics tick with
nothing simulated (0.22 ms median after a hitch, ADR-0004 P9) and the system's. The GPU runs
alongside: 14 ms, leaving 2.7 ms against a 60 Hz deadline.

A row is a mean over a scene. One step may never take more than 4 times its row in one frame, so
no step eats the reserve. At the floor the rows stay the same in milliseconds.

### Decision 5: rendering's budget, draw calls, and the instance-uniform cap

- **Share**: 10.0 ms main thread and 14 ms GPU a frame at 60 (Decision 4), measured by S1 through
  `viewport_set_measure_render_time` and `viewport_get_measured_render_time_cpu` / `_gpu` on the
  world and root viewports.
- **Draw calls**: ADR-0002 sets no ceiling (draw calls follow how places are cut, the movers and
  the cards, one each). Proposed: **at most 1,000 in a frame** (`RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME`,
  whole frame) in the worst view of any place, with 96 cards and 24 creatures in view. A guess for
  an integrated chip under OpenGL. The counter misses the shadowed sun's pass (ADR-0002, light
  spike `probe6`), so S1 also records the world viewport's `RENDER_INFO_TYPE_SHADOW` count.
- **Primitives**: at most **300,000** in a frame. The whole gorge is 98,382 triangles (ADR-0001).
  A guess.
- **Counts need no card**: draw calls and primitives come out the same on the container's
  software renderer under Xvfb (ADR-0002's method) as on a card, so a place story checks them
  there (Decision 10). The **worst view** of a place is the eye position, from the place's fixed
  route in `assets/data/benchmark/benchmark_scenes.json`, with the most draw calls there.
- **`instance_uniform_max`** (ADR-0002 Decision 7: 200 in the render data, 255 measured on the
  container's driver). It does **not** cap creatures: past it a mover or card takes its own
  duplicated material (ADR-0002, measured exact, same draw count). The 200 is shared out:
  **creature figures 48** (24 awake, up to 2 instances each), **travelling parts 16**, **cards with
  a fade 96**: 160, with 40 spare. S5 measures the real cap on the class. If it is below 200,
  `instance_uniform_max` becomes the measured value less 8 (a margin for engine-owned instances),
  and the shares shrink in this order: spare, cards (the cheapest to lose to the duplicated
  material), parts. Below 64, ADR-0002 is asked whether instance uniforms are worth keeping on that
  driver.

### Decision 6: loading, start-up and the save

- **A place loads in at most 5 s** on the class from an SSD, Loading's first frame to play's first,
  ADR-0002's warm-up included. Container: 9 cells at one step a slice, 74 to 77 frames, 1.2 s
  (threaded-load spike; ADR-0008). A cold disk is not budgeted; Loading's stall notice covers it.
- **The longest slice**: `f0_modes`, where `step_loading` runs, takes **at most 8 ms** in any
  frame of Loading. Why 8: the Loading screen keeps drawing at 60 with the interface in the rest of
  the frame, and ADR-0008 Validation 16 already draws its streaming line at 8 ms. Container: a chunk
  build 2.1 ms median, 3.3 ms worst. ADR-0008 makes a slice a count because a slice is not timed in
  game code: **`load_steps_per_slice` starts at 1** (3.3 ms x 1.5 = 5 ms) and is raised only from a
  benchmark file whose S4 shows the longest F0 at or under 4 ms.
- **After Loading**: no frame over 50 ms in the first 10 s of play (ADR-0008 Validation 18), by S4.
- **Start-up**: the first drawn frame within **3 s** of launch and Title ready within **10 s**, on
  the class from an SSD, read from FrameTimer's marks (from the engine's start, P2). ADR-0007's
  Boot load is not timed yet.
- **The save**: a file of at most **4 MB**, written in at most **250 ms** on the class, only while
  the world is stopped or Loading shows. Container: 0.93 MB written in 119 to 143 ms (ADR-0003),
  whose 64 MiB refusal stays the hard limit.

### Decision 7: FrameTimer, the one machine clock for measuring

Game code reads machine time only through FrameLoop's `delta` (ADR-0004 Decision 6), so measuring
gets one collaborator of FrameLoop: `FrameTimer`, `src/core/frame/frame_timer.gd`, the only file in
`src/` that may call `Time.get_ticks_usec()` (an exception to § 6.9's grep, asked below). It
records each step's and each phase's time (drain included) per frame, the frame's whole time (F0
start to F7 end), and named marks (Boot stages, first frame, Title ready) in µs since the engine
started. Nothing in play reads it: only the benchmark's report and a debug overlay. A step's label
comes from its `Callable` (its object's script global name and `get_method()`), so `add_step` keeps
its signature. Off by default; on in the benchmark and the CI timing watch. Cost about 3 µs a frame
for 30 steps (P1).

### Decision 8: the creature numbers

- **`creatures_awake_max` = 24** living creatures stepped by Creature behaviour in the held place.
  Basis: 24 thinking, spread, 0.15 to 0.16 ms, and their ground probes 0.04 ms at 60 fps on the
  container (spike, 4c, 3a); x 1.5 about 0.3 ms of row 8's 1.5 ms, leaving about 1 ms for the
  think's own logic (not built). A content limit: ADR-0001's bake checks a place's placements, and
  World structure logs a fault past it at load. Creature behaviour rule 3 has every living creature
  think and no rule for one that does not, so this record puts no creature to sleep.
- **Thinks a frame**: spread evenly over `think_interval` (rule 3): at most
  `ceil(awake x world_step / think_interval) + 1` in one frame. With 24 awake: 2 (3 at most) at 60
  frames a second, 4 (5) at 30, 12 (13) in a 0.1 s frame. Which creature thinks in which frame is
  ADR-0010's.
- **`paths_per_frame_max` = 3**. The path is about 80 % of a think (79 µs median, spike 4a); 3 paths
  about 0.24 ms on the container, 0.36 ms x 1.5. A think that cannot have its path this frame keeps
  its last one and asks at its next think (ADR-0010 owns this; this record owns the 3).
- **Sight rays**: one a think (Creature behaviour rule 6, AC-37), so at most 13 a frame.
- **Ground probes**: one ray a piece of `ground_probe_step` (0.1 m), **at most 12 pieces (1.2 m) a
  creature a frame** at 24 awake (spike, 3c: under 0.5 ms; `creature_speed_max` 12 m/s x
  `max_world_step` 0.1 s is exactly 1.2 m, so no creature at its speed is cut). Past the cap the move
  ends at the last probed piece (ADR-0010).
- **The query count** (§ 17's query row, now a count): at most 3 paths, 13 sight rays, 288 probe
  rays, the party's move (3 queries walking, up to about 37 at 9 m/s in a 0.1 s frame: spike 1e),
  8 sound wall rays, 64 shot rays, and Hits' sight rays (512 in Hits AC-47's worst frame).
- **Headroom**: S2 also runs 48 awake, for information only.
- **Hits**: `max_shots` = 64 in flight (TR-hits-004, Hits rule 8), 64 rays 0.04 to 0.11 ms on the
  container, inside row 5.

### Decision 9: the benchmark

A story of Milestone 1, not built here. One exported build, `folded_kingdom_benchmark` (Windows
x86_64; Linux for the agents), from its own export preset with the custom feature `benchmark`.
When `OS.has_feature("benchmark")` (from memory, not verified; else `--benchmark` from
`OS.get_cmdline_user_args()`), App boots into the benchmark instead of Title. The person **starts
it and presses nothing**. It opens 1920 by 1080 (or the screen's size if smaller), runs the scenes
in about 3 minutes, writes one file and shows one line: where the file is, and "send this file".

**How it runs.** The real game: App's Boot, FrameLoop, every system, the real place and combat
room. Two differences: vsync off and `Engine.max_fps` 0, so a frame's time is its cost; and the
clocks are fed a fixed 1/60 s a frame by `FixedStepClockSource`, so every machine does the same
work frame for frame. Every chance stream is reseeded from the scene's seed. Each scene runs 120
unrecorded frames first. Input is a recorded action script delivered through Input's own path
(ADR-0009's harness), never the keyboard.

| Scene | What runs | Recorded | Seed |
|---|---|---|---|
| S0 start-up | Launch to first drawn frame and to Boot done | marks | none |
| S1 worst view | The first place, the eye at its worst view, then its route; torch on, `fx_lights_max` + 1 lights | 1,200 frames | 1301 |
| S2 creatures | The first place, 24 creatures hunting the party; again with 48 (information) | 1,200 each | 1302 |
| S3 fight | The combat room, scripted: 96 effect pieces, 64 shots in flight at its peak, 16 or more voices | 1,200 | 1303 |
| S4 place load | Combat room to the first place through Loading, then play | Loading, then 600 | 1304 |
| S5 instance uniforms | Offscreen, k quads each with an instance-uniform colour encoding k, k up to 512, the picture read back; the cap is the first k drawn in the default colour | one per k | none |

**The file**: `folded_kingdom_benchmark.txt`, UTF-8, `key: value` lines in sections, written beside
the executable or, if that folder cannot be written, in `user://` (the screen says which). Times in
ms to two decimals; percentiles by nearest rank (sorted ascending, the p-th is index
`ceil(p / 100 x n) - 1`).

```
[benchmark]  format, build (version and commit), engine version, date (UTC, day only)
[machine]    processor, cores, memory_mb, os and version, adapter | vendor | type, api,
             driver (get_video_adapter_driver_info), renderer (method | driver name),
             window, screen @ refresh Hz, world_picture 960x540 msaa 4,
             audio_output_latency_ms
[S1] ...     frames; frame_ms, gpu_ms: median p95 p99 worst; render_cpu_ms;
             phase.<name>_ms and step.<Script.method>_ms: mean p95 worst;
             draw_calls, world_shadow_draw_calls, primitives, objects: median worst;
             static_memory_mb, video_memory_mb, texture_memory_mb: peak;
             instance_uniforms_in_use: worst
[S2] [S2-48] [S3] the same; [S4] adds load_ms, load_frames, f0_worst_ms,
             frames_over_50ms_after_load; [S0] first_frame_ms, boot_done_ms;
[S5]         instance_uniform_cap (or "not found up to 512")
[end]
```

**What in it is personal: nothing but machine facts.** No user name, no computer name, no path (the
executable's path holds a user name on Windows and is never written, P1), no time of day, no save,
no player setting, nothing from the network. The person can read every line before sending it.
The file holds observations, not a verdict: the studio compares it with this record, and a helper
that prints each row beside its budget does not judge.

### Decision 10: what CI checks with no graphics card

- **The blocking suites assert work, never time.** Counts of queries, allocations, announcements
  and steps (Movement AC-39, Hits AC-47, Hero actions AC-54, Conditions AC-55, Game flow AC-30,
  the counts of Decision 8) are ordinary tests under `tests/unit/` and `tests/integration/`. No
  test there reads or asserts a time; FrameTimer is not given to those suites.
- **A timing watch, advisory.** `tests/perf/` holds headless timing scenes (S2 and S3 without
  drawing, S4's file and physics side), run by `tests/perf/run_perf.sh`, never by `tests/run.sh`,
  writing the benchmark's format. A step whose median is over **2 times** the baseline's
  (`tests/perf/baseline.txt`, taken on the same kind of CI runner, which it names) prints
  `PERF-ALARM <step> <ms> <baseline ms>`. The job runs with `continue-on-error: true` and never
  blocks a merge: shared cores vary widely run to run (the spike's worst cases far more than its
  medians). A baseline is replaced only with a written reason. An alarm is a prompt to look.
- **Counts that need no card**, blocking for a place story: a view's draw calls and primitives on
  the software renderer under Xvfb against Decision 5; a place's creatures against
  `creatures_awake_max` at the bake.

### Decision 11: what a story must attach

A story attaches a measurement in `production/qa/evidence/` when it (1) adds or changes a FrameLoop
step: its GDD's work counts (a test) and the timing watch's figure for the step, written
"container"; (2) adds counted content: a place or view (worst view's draw calls and primitives), a
place's creatures, a light, a kind of card, a sound take or textures (the memory share, Decision
12); (3) closes a GDD time criterion: it closes with the container figure and "ADVISORY: awaiting
the reference machine" until a benchmark file covers it (Decision 3).

### Decision 12: memory, and the project's settings

On the class the graphics share the 8 GB, so one ceiling covers both: **under 2,048 MB**, read as
the engine's static memory (`OS.get_static_memory_usage`) plus `RENDERING_INFO_VIDEO_MEM_USED`, at
the peak of every scene.

| Share | Budget | Basis |
|---|---|---|
| Engine, code, the interface's pictures and fonts | 256 MB | 25 MB static for an empty headless engine (P1); the rest a guess |
| Data tables and text (ADR-0007) | 32 MB | not measured |
| Sound: every take held from Boot (ADR-0012) | 64 MB | about 25 minutes of mono 22,050 Hz 16-bit; not measured |
| The held place (one at a time: ADR-0008 frees the old first) | 512 MB | the gorge as one scene 21.4 MB with textures (ADR-0001); navigation about 19 KB a mesh a class (spike, 5b); Jolt's shapes not measured |
| of which its textures | 256 MB | art bible Section 8: a 128 px texture with mipmaps 85 KiB; 2,000 of them 167 MiB for the whole game |
| The save store in memory (file at most 4 MB) | 32 MB | ADR-0003: 0.93 MB for 5,000 objects |
| Spare: driver, fragmentation, a threaded load in flight | 1,152 MB | the rest |
| **Ceiling** | **2,048 MB** | |

The block for `project.yaml` (the coordinator adds it; key names from `.claude/docs/effects-map.md`
and `.claude/docs/config-resolution.md`'s `perf_budgets`):

```yaml
performance:
  target_framerate: 60
  frame_budget_ms: 16.67
  draw_call_limit: 1000
  memory_ceiling_mb: 2048
  enforce: warn              # budgets are proposed (ADR-0013 Decision 3) until the benchmark runs

platform:
  targets: [PC]
```

`enforce` moves to `block` only once budgets are measured, by the owner or the technical director.

### Decision 13: press to response

Input's target: 50 ms from a press to the first thing seen or heard (Input and bindings' timing
targets; Hero actions' Visual/Audio table; Combat presentation rule 13, `sound_start_ms`). At 60
that is **3 frames**: the press waits for the next F2 (up to 1), the act begins and shows in that
frame (1), the picture reaches the screen (1, with vsync and double buffering: from memory, not
verified). At 30 it is 1.5 frames, so **the 50 ms holds at the target rate only; at the floor a
press takes about 100 ms**, which this record accepts as playable. What makes it true: ADR-0009
(events read at the first F2 after they arrive); ADR-0004 (F2 before W1, F6 presents in the same
frame); Hero actions rule 7 (an act begins in the frame of the press); ADR-0011 (the HUD draws in
that F6); ADR-0012 (a sound asked in F6 starts that frame; the driver's latency is its Validation
23, by camera and speaker). The benchmark writes `AudioServer.get_output_latency()`; the game's
part (press to request in one frame) is an integration test.

### Architecture Diagram

```
 benchmark build: App -> FixedStepClockSource -> FrameLoop -> FrameTimer -> BenchmarkReport
                  MachineFacts (engine only) ------------------------------^       |
                                                  folded_kingdom_benchmark.txt <---+
                                                  -> production/qa/evidence/benchmark/
                                                  -> revision of ADR-0013 (measured)
 CI:   tests/unit + tests/integration: work counts, blocking
       tests/perf/run_perf.sh: FrameTimer on, PERF-ALARM at 2 x baseline, advisory
 story: work counts + container timing + draw-call counts on software GL
```

### Key Interfaces

```gdscript
# src/core/frame/frame_timer.gd
## Times steps, phases and frames with machine time. The only file in src/ that reads
## Time.get_ticks_usec (§ 6.9 exception). Nothing in play reads its figures.
class_name FrameTimer extends RefCounted
## Off by default; while off every call but mark() is a no-op.
func set_enabled(on: bool) -> void
## Once after Boot's add_step calls: every step's label ("Script.method"), in run order.
func set_step_labels(labels: PackedStringArray) -> void
## Around each phase (index into FrameLoop.PHASES), drain included.
func phase_started(phase_index: int) -> void
func phase_ended(phase_index: int) -> void
## Around each step (index into the labels).
func step_started(step_index: int) -> void
func step_ended(step_index: int) -> void
## After F7: closes the frame's record.
func frame_ended() -> void
## The last finished frame's step times in µs, into out (resized to the label count).
func last_frame_steps_usec(out: PackedInt64Array) -> void
## The last finished frame's phase times in µs, into out.
func last_frame_phases_usec(out: PackedInt64Array) -> void
## The last finished frame's time, F0 start to F7 end, in µs.
func last_frame_usec() -> int
## Records a named moment in µs since the engine started. Works while off.
func mark(label: StringName) -> void
## A mark's time in µs since the engine started, or -1 if never marked.
func mark_usec(label: StringName) -> int

# src/benchmark/fixed_step_clock_source.gd
## Advances the inner clock source by a fixed frame time whatever the real delta.
## Built by App in the benchmark and the timing watch only.
class_name FixedStepClockSource extends ClockSource
## inner: Game flow's adapter; frame_time: from benchmark data (1/60 s).
func _init(inner: ClockSource, frame_time: float) -> void
## Ignores frame_time; advances inner by the fixed time.
func advance(frame_time: float) -> void

# src/benchmark/machine_facts.gd
## Reads the [machine] facts from the engine only; never a path, user name or computer name.
class_name MachineFacts extends RefCounted
## The [machine] keys and values in the file's order.
func read_facts() -> Dictionary

# src/benchmark/benchmark_report.gd
## Collects a scene's frames and writes the benchmark file through a sink.
class_name BenchmarkReport extends RefCounted
## timer: FrameLoop's FrameTimer; facts: MachineFacts.read_facts(); sink: a file or a test fake.
func setup(timer: FrameTimer, facts: Dictionary, sink: TextSink) -> void
## Starts a scene's section; recorded_frames sizes its arrays once.
func begin_scene(scene_id: StringName, recorded_frames: int) -> void
## Once a recorded frame, from the benchmark's last f7_between step.
func frame_recorded(counters: FrameCounters) -> void
## Works out median, p95, p99 and worst by nearest rank; writes the scene's lines.
func end_scene() -> void
## One key line in the current section (marks, the S5 cap, load figures).
func write_value(key: StringName, value: String) -> void
## Writes "[end]" and closes the sink.
func finish() -> void
```

`FrameCounters` is a record refilled in place each frame (§ 6.8): draw calls, world shadow draw
calls, primitives, objects, static, video and texture memory, GPU and render CPU µs, instance
uniforms in use. `TextSink` is a narrow `@abstract` base (`write_line(text: String) -> void`,
`close() -> void`); tests fake it. Data (ADR-0007's table form):
`assets/data/benchmark/benchmark_scenes.json` (per scene: id, place, route, recorded and warm-up
frames, seed, creature count, action script) and `benchmark_knobs.json` (`frame_time` 1/60,
`perf_alarm_ratio` 2.0, `instance_probe_max` 512). Decision 8's `creatures_awake_max`,
`paths_per_frame_max` and `probe_pieces_max` live in Creature behaviour's data, in ADR-0010's
tables.

### Implementation Guidelines

1. FrameLoop calls the timer only through the calls above; with the timer off each is one bool
   check. Never branch play on a time.
2. The benchmark's per-frame work runs as the last `f7_between` step and is itself timed. Arrays
   are sized once a scene; no allocation per frame.
3. No `get_executable_path`, `OS.get_environment`, `get_user_data_dir` or user name reaches the
   file (Validation 5 tests it).
4. § 6.9's `Time.get_ticks` grep keeps its ban on `src/` except `src/core/frame/frame_timer.gd`.
5. The benchmark is its own export preset, never shipped as the game.
6. Every number this record gives a system to read (`paths_per_frame_max`, `creatures_awake_max`,
   `probe_pieces_max`, `load_steps_per_slice`, `instance_uniform_max`) is data, never a constant.

## Alternatives Considered

### Alternative 1: ask the owner for their machine and make it the reference

- **Pros**: fits the one machine the game is surely played on.
- **Cons**: the owner asked not to be asked many questions; one machine is a poor target for a game
  friends play; answers are less exact than the engine's own facts.
- **Rejection Reason**: the benchmark file gives the facts exactly for one run, and the class
  covers friends' machines.

### Alternative 2: container figures times a factor, declared met

- **Pros**: no real machine needed.
- **Cons**: the factor is a guess; drawing cannot be scaled at all; it presents a container figure
  as a budget met.
- **Rejection Reason**: the multiplier stays a stated assumption (Decision 4) that the benchmark
  replaces.

### Alternative 3: timing assertions in the unit suite with a tolerance

- **Pros**: a regression is caught at once.
- **Cons**: the coding standards forbid time-dependent assertions; shared cores vary by large
  factors; flaky blocking tests get switched off.
- **Rejection Reason**: work counts block; time alarms advise (Decision 10).

### Alternative 4: the engine's monitors and profiler instead of FrameTimer

- **Pros**: nothing to write.
- **Cons**: `Performance.TIME_PROCESS` is one number for all of FrameLoop; the profiler needs the
  editor attached, which an owner's exported build lacks.
- **Rejection Reason**: one file must say which step is slow. The monitors are still written where
  they add something (memory, draw calls, render times).

### Alternative 5: the benchmark on real frame time

- **Pros**: exactly what the player sees.
- **Cons**: a slow machine does different work (longer world steps, more probes and thinks), so two
  files cannot be compared row for row.
- **Rejection Reason**: a fixed step makes the work the same; real-time play is covered by ADR-0002
  Validation 8's walk and S4's frames after loading.

## Consequences

### Positive

- Every story knows its number, its owner and how it is checked.
- One file from one run says whether the foundation holds, and turns proposed rows into measured.
- Nothing time-dependent enters the blocking suites.
- The creature cap and the instance-uniform shares are fixed, with headroom visible.

### Negative

- Until the benchmark runs on the class, no time budget is met; gates report advisory findings.
- FrameTimer is one more exception to the machine-time ban.
- The benchmark is a real Milestone 1 story (scenes, data, export preset).
- 24 creatures a place is a content limit for the level designer.

### Neutral

- `project.yaml` gains `performance` and `platform` blocks with `enforce: warn`.
- § 17's query row becomes a count.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| The class cannot draw ADR-0002's picture at 30 | S1's p99 over 33.3 ms on the class | Decision 1: ADR-0002's rollback order with this benchmark, or the next class up |
| The 1.5 multiplier is wrong | S2, S3 step times against the container's | Rows rescaled; past 3 times, the creature cap is cut first |
| The instance-uniform cap is far below 200 | S5 | Decision 5's order; the duplicated material keeps every card drawn |
| Intel's Windows OpenGL driver misdraws or is slow | S1, the renderer line, what the person reports | ADR-0002's Alternative 2 (Mobile) |
| The export feature is not seen | The build opens Title | `--benchmark` through a shortcut shipped with it |
| GPU time reads 0 under Compatibility | `gpu_ms` all 0 | "gpu: not reported"; frame time minus main-thread time |
| Vsync cannot be turned off | `frame_ms` stuck at 16.67 or 33.33 | Read as capped; step and phase times still give the CPU side |
| One noisy run | p99 far above p95 | The person may run it twice; both kept, the better read |

## GDD Requirements Addressed

| TR | GDD rule | How this record satisfies it |
|---|---|---|
| TR-input-017 | `input-and-bindings.md` AC-56 (0.2 ms) | Decision 4 row 1 on the named class (Decision 1), measured by the benchmark's step lines (Decision 9); advisory until then (Decision 3) |
| TR-movement-018 | `party-movement-and-camera.md` AC-39a (0.5 ms a step) | Decision 4 row 7 with its container basis; AC-39's count is blocking (Decision 10) |
| TR-flow-018 | `game-flow.md` AC-34 (0.05 ms) | Decision 4 row 2; FrameTimer times Game flow's steps (Decision 7); AC-30's counts blocking |
| TR-party-016 | `heroes-and-party.md` AC-26 (0.5 ms) | Decision 4 row 3; timed per step by FrameTimer instead of the editor's profiler (Decision 7, Alternative 4) |
| TR-actions-019 | `hero-actions.md` AC-55 (0.1 ms) | Decision 4 row 4; AC-54's counts and container time are the story's evidence (Decision 11) |
| TR-hits-004 | `hits-damage-and-defence.md` rule 8 (`max_shots` 64) | Decision 8 keeps 64 inside row 5 (64 rays 0.04 to 0.11 ms, container); S3 runs 64 in flight; the sweep is ADR-0010's |
| TR-hits-019 | `hits-damage-and-defence.md` AC-47a (0.5 ms) | Decision 4 row 5; AC-47's query counts blocking (Decision 10) |
| TR-conditions-018 | `conditions.md` AC-56 (0.2 ms; rule 24's 1 ms the ceiling) | Decision 4 row 6; AC-55's counts blocking |
| TR-behaviour-020 | `creature-behaviour.md` rule 3 and Open Questions ("how many creatures may think in one place") | Decision 8: 24 awake, thinks spread with at most `ceil(awake x step / interval) + 1` a frame, 3 paths a frame, 12 probe pieces; the layout of the spread is ADR-0010's |
| TR-hud-020 | `hud.md` rule 41, AC-70 (0.5 ms) | Decision 4 row 10; S3 is AC-70's fight on the class |
| TR-feedback-016 | `combat-presentation-and-feedback.md` rule 47, AC-83 (96 pieces, 1.0 ms, 50 ms to the wind-up sound) | Decision 4 row 11; 96 cards inside Decision 5's draw calls and instance-uniform share; S3 reaches 96; the 50 ms by Decision 13 |
| TR-sound-020 | `sound-playback-and-mix.md` AC-35a (0.5 ms over 600 frames) | Decision 4 row 12 on ADR-0012's figures; takes within 64 MB (Decision 12); S3 times Sound's step over 1,200 frames |

## Performance Implications

- **CPU**: FrameTimer about 3 µs a frame when on (MEASURED, container, P1); one bool check a call
  when off (not measured). The benchmark's own step is timed and reported.
- **Memory**: the benchmark's stored frames, about 1,200 x (30 steps + 12 phases + 10 counters) x 8
  bytes, about 0.5 MB a scene (worked out).
- **Load Time**: none in play. **Network**: none; the file travels by hand.

## Migration Plan

None: no code exists. First stories, Milestone 1: (1) FrameTimer in FrameLoop, with ADR-0004's
amendment and the § 6.9 grep exception; (2) `tests/perf/` and its advisory CI job; (3) the
benchmark: `FixedStepClockSource`, `MachineFacts`, `BenchmarkReport`, the scene data, the export
preset, S5. Until the first place and creatures exist it ships with S0, S3, S4 and S5, and gains S1
and S2 as their content arrives.

## Validation Criteria

Unit tests (project runner, `tests/unit/frame/` and `tests/unit/benchmark/`):

1. FrameTimer off: every call but `mark` changes nothing; `last_frame_usec()` stays 0.
2. FrameTimer on, under `run_frames` with empty steps: a figure exists for every step label and
   phase, each 0 or more (no time is asserted).
3. `FixedStepClockSource.advance(0.5)` advances the inner fake by exactly the fixed frame time.
4. `BenchmarkReport` with a fake sink and frame figures from a fixture file writes median, p95, p99
   and worst by nearest rank exactly as the fixture expects.
5. `MachineFacts` and `BenchmarkReport` with a fake sink: no line holds `/` or `\` once the facts'
   values are fixed strings, nor the user name the environment gives.
6. The step labels FrameLoop gives the timer match ADR-0004 Decision 2's table, in order.

Integration tests (`tests/integration/`):

7. A frame of 24 awake creatures, 64 shots and a party move in a 0.1 s frame stays within Decision
   8's counts.
8. A place with more than `creatures_awake_max` creatures fails the bake and logs one fault at load.
9. A press of `attack` at F2 leads to the HUD's change and Sound's request in the same frame.

On the container (advisory):

10. `tests/perf/run_perf.sh` writes a file in the benchmark's format and prints no `PERF-ALARM` on
    the run that made the baseline.
11. The benchmark build runs headless through S0, S3 and S4 and fills `[machine]` where the engine
    gives values (empty adapter lines are expected headless, P1).

On a real machine (one run, nothing pressed):

12. **The class**: the file is kept in `production/qa/evidence/benchmark/`; Decisions 2, 4, 5, 6
    and 12 are checked row by row, and this record is revised with measured figures (Decision 3).
13. **The owner's machine**: the same build and file, kept beside it.
14. S5's cap on the class sets `instance_uniform_max` (Decision 5); it is ADR-0002's acceptance
    item B6.

## Asks of other records

| Record | Ask |
|---|---|
| ADR-0004 | Add `FrameTimer` as an optional collaborator of FrameLoop (`setup(..., timer: FrameTimer = null)`), called around every phase and step (Decision 7); let App build FrameLoop over `FixedStepClockSource` in the benchmark and the timing watch only |
| Architecture | § 6.9: exempt `src/core/frame/frame_timer.gd` from the `Time.get_ticks` grep. § 17: point to Decision 4 and make the query row a count. § 19: row 14 closes when this record is Accepted; rows 15 and 27 are answered by Decision 8 (numbers) and ADR-0010 (behaviour) |
| ADR-0010 | Lay out the spread so no frame runs more than `ceil(awake x world_step / think_interval) + 1` thinks; past `paths_per_frame_max` (3) a think keeps its last path; the 12-piece probe cap; the three numbers in its data. ADR-0010's file held only headings when this record was written, so nothing could be compared: if it chooses other numbers, this record is revised to match |
| ADR-0008 | `load_steps_per_slice` starts at 1, raised only from a benchmark file; a place loads in 5 s; World structure logs a fault past `creatures_awake_max` |
| ADR-0001 | The bake refuses a place with more creatures alive at once than `creatures_awake_max`, and lists each place's benchmark route |
| ADR-0002 | Take Decision 5's shares of `instance_uniform_max` (48 / 16 / 96, 40 spare) and its order of shrinking, and the draw-call and primitive ceilings as proposals; if S1 fails on the class, run its rollback order with this benchmark |
| ADR-0003 | A save file at most 4 MB, written in at most 250 ms on the class, only while the world is stopped or Loading shows |
| ADR-0012 | Takes within 64 MB; its Validation 23 reads the benchmark's `audio_output_latency_ms` |
| GDD owners | Each "ADVISORY until the reference machine is named" now waits for the benchmark on the class (Decision 3); Creature behaviour: 24 living creatures a place is a content limit |
| Coordinator | `project.yaml` says `engine.rendering: "Forward+"`; ADR-0002 chose Compatibility. ADR-0002's to settle; noted because `/perf-profile` reads that key |

## Related

Architecture § 6.9, § 15 (ADR-0013's row), § 17, § 19 rows 14, 15, 27. ADR-0002 (Decision 7,
Performance Implications, Validation B and 8), ADR-0004 (Decisions 2, 5, 6; P7, P9), ADR-0008
(Decision 4, Validation 16 to 18), ADR-0003 and ADR-0012 (Performance Implications), ADR-0001
(sizes). `prototypes/creature-cost-spike/` (README, REPORT), `prototypes/threaded-load-spike/`,
`prototypes/world-query-spike/`. `design/art/art-bible.md` Section 8. `.claude/docs/effects-map.md`.

## Review record

Written 2026-12-12; not yet reviewed.
