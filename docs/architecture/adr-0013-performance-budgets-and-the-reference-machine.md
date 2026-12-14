# ADR-0013: Performance budgets and the reference machine

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

**No real machine has been measured.** Every figure here marked "measured" was taken in the
agents' cloud container: 4 shared cores of an "Intel(R) Xeon(R) Processor @ 2.30GHz", 16 GB, no
graphics card, a software driver (llvmpipe) or no rendering at all (headless). A container figure
is a ground for comparing choices, never a budget met. The budgets below stay **proposed** until
the benchmark of Decision 9 has run on a machine of the reference class or on the owner's machine
(Decision 3).

**Ordering, a departure.** Architecture § 15 puts this record after "0010's benchmark" (Wave 7)
and § 19 rows 15 and 27 say "ADR-0010, then ADR-0013"; it was written alongside ADR-0010 and fixes
the numbers ADR-0010 lays out. It may not be Accepted before ADR-0010 is Proposed with Decision 8's
three numbers (true since 2026-12-13, its Decisions 9 and 13); a change its review makes is carried here.

## Date

2026-12-13 (written, then revised the same day after the technical director's review)

Revised 2026-12-14 (b): row 3's busy frame becomes named worst frame (h) at 2.0 ms, row 3 kept at
0.5 ms; the activity step's 0.4 ms bounds any one frame of a sliced recompute; native code not
funded; bake time referred to ADR-0001 (Amendment 2026-12-14 (b) at the end).

Revised 2026-12-14 (c): an activity job's last frame, the cut, becomes named worst frame (i) at
1.6 ms, advisory until the class is measured (Amendment 2026-12-14 (c) at the end).

Revised 2026-12-14 (d): Decision 4 gains the interval frame, charged to row 14's reserve and judged
by S2's 95th percentile; the activity cut moves there as interval frame (1), 1.6 ms, and (i) is
withdrawn (Amendment 2026-12-14 (d) at the end).

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official), agents' cloud container, headless only; exports
with the installed 4.7.2 Linux templates. Probes P1 to P4 of this record, kept under
`prototypes/adr-probes/adr-0013/`, all MEASURED:

| Probe | What it showed |
|---|---|
| Class reference (`godot --doctool`) | Every engine call named in Decisions 7 and 9 exists in 4.7.2 by name (`OS`, `Engine.get_physics_frames`, `RenderingServer.get_rendering_info` and the render-time calls, `Viewport.get_render_info`, `DisplayServer`). No descriptions: what each returns on a real card is not verified |
| P1, machine facts headless | Processor "Intel(R) Xeon(R) Processor @ 2.30GHz", 4 cores; `get_memory_info` a dictionary (`physical`, `free`, `available`, `stack`). Headless: adapter, vendor, API version empty, driver info empty, screen (0, 0), refresh -1. Method `forward_plus` with no project setting, so the method must be read, never assumed. `get_executable_path` is a full path, which on Windows holds a user name: never written. `Time.get_ticks_usec()` about 48 ns a call; timing 30 steps about 3.1 µs a frame |
| P2, timer origin | `Time.get_ticks_usec()` in the first script's `_init`: 77,769 and 84,218 µs. It counts from the engine's start |
| P3, exports and relaunch | Debug and release exports of a small project. `OS.has_feature("benchmark")` true where the preset carries the custom feature. `OS.get_static_memory_usage()`: **23.7 MB debug, 0 release** (the technical director's finding, confirmed). The exported executable restarted itself with `OS.create_process(OS.get_executable_path(), ["--headless", "--fixed-fps", "60", "--", "--bench-child"])`: the child ran **600 frames, each delta 1/60 and exactly 1 physics tick**. `--fixed-fps 30`: 2 ticks a frame, deltas 1/30 (5 of 600 bent by the default jitter fix, which ADR-0004 pins to 0); `--fixed-fps 10`: 6 ticks, deltas 0.1. The relaunch was run on both templates (kept outputs: the release export at 60, the debug export at 10). A toy loop's median frame: 201 µs debug, 156 µs release |
| P4, calibration loop | Decision 1's fixed GDScript loop (54,000 rounds of mixed float, int, vector, call and dictionary work; check value 205,495): **2,030 ms median on the container**, 1,993 to 2,069 over ten runs, in the editor binary (a debug build) |

Not measured: anything on a graphics card or Windows; a real place's draw calls and memory; the
instance-uniform cap on a real driver; the owner's machine.

## Decision Makers

The coordinating agent (the class, target and floor, proposed budgets, its rulings on the review)
and this record's author, the performance agent. The owner has delegated design and technical
decisions to the agents and may overrule any of them. Reviews: Review record.

## Summary

The reference machine is a class: a laptop of about 2019 with integrated graphics (Intel UHD 620
or AMD Vega 8), 4 cores, 8 GB, 1920 by 1080, Windows 10 or 11. The game targets 60 frames a second
there with the world picture at 540 lines, and must stay playable and correct at 30 under the work
of a 1/30 s frame. Each system has a time budget a frame (Decision 4: 7.15 ms of game code, 9.5 ms
left for rendering and the engine); 24 creatures may be awake in a place with at most 1 path
query a frame; the game stays under 2,048 MB. Times are proposals until one exported benchmark
build (debug template), which presses nothing and writes one text file of machine facts and frame
times, has run on a machine of the class; counts block now. The blocking suites assert work
counts only, and a headless timing watch raises advisory alarms.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (frame timing, measurement); reads Rendering counters |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`VERSION.md`; Rendering is HIGH in `modules/rendering.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (Compatibility is OpenGL 3.3 / WebGL 2; Windows' default RenderingDevice driver is Vulkan), `current-best-practices.md`, `breaking-changes.md`; the 4.7.2 class reference from `--doctool` |
| **Post-Cutoff APIs Used** | `@abstract` (4.5, `breaking-changes.md`; measured in 4.7.2 by ADR-0004's P7 and P10) for `TextSink`. The other engine calls of Decisions 7 and 9 are NOT SOURCEABLE from `docs/engine-reference/**`; each was found by name in the 4.7.2 class reference, and the machine facts, the timer, `--fixed-fps`, the relaunch and the custom feature were run (P1 to P3) |
| **Verification Required** | On the class, Windows: (1) **UNVERIFIED**: UHD 620 and Vega 8 drivers give OpenGL 4.6, above Compatibility's 3.3 (from memory); (2) `viewport_get_measured_render_time_gpu` gives a non-zero time under Compatibility; (3) `get_video_adapter_driver_info` names the driver and version; (4) scene S5 finds the instance-uniform cap; (5) vsync can be turned off; (6) the relaunch and the custom feature in a Windows export (P3 ran Linux); (7) a 32:9 window, the world picture 1920 by 540, not measured; (8) a settings write on the class's disk |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Proposed: the renderer, `instance_uniform_max`), ADR-0004 (Accepted: FrameLoop's phases and steps, the clocks, `max_world_step`), ADR-0010 (Accepted: the spread of thinks and the `PathQueue`, Decision 13; the probe cap, Decision 9; this record fixes only the numbers); ADR-0003, ADR-0008, ADR-0011, ADR-0012, ADR-0014 (the save, loading, screens, sound and figures it budgets; ADR-0008, ADR-0011 and ADR-0012 Accepted, ADR-0003 and ADR-0014 Proposed). The budgets resting on ADR-0002, ADR-0003 or ADR-0014 stay blocked until those are accepted |
| **Enables** | Every story with an "ADVISORY until the reference machine is named" criterion; the Milestone 1 benchmark story; Milestone 2's performance gate (architecture § 19 row 14); `project.yaml`'s `performance` block; ADR-0015 (vsync in play, the benchmark's step); ADR-0018 (the creature cap bounding the roster's read) |
| **Blocks** | The benchmark story; closing any time criterion as met |
| **Ordering Note** | See Status, "Ordering". Reads ADR-0001, 0003, 0007, 0008, 0009, 0011, 0012 and 0014 as they stand and depends on none; what it needs from them is in "Asks of other records". ADR-0004 is asked for one optional collaborator (FrameTimer); it does not depend on this record, so there is no cycle. Precondition of the benchmark story: `project.godot` set to `gl_compatibility` by ADR-0002's acceptance story |

## Context

### Problem Statement

Twelve requirements carry a time in milliseconds, each "ADVISORY until the reference machine is
named in the Milestone 1 architecture record". Architecture § 17 holds the proposals; § 19 row 14
says no machine is named; rows 15 and 27 ask how many creatures may think in a place and what
their ground probes cost. Without a machine and a way to measure on it, no time criterion can pass
or fail, and no story knows its number.

### Current State

No game code exists. Container measurements: the creature-cost, world-query and threaded-load
spikes (`prototypes/`), ADR-0004's P7 and P9, ADR-0010's P1, P5 to P7, ADR-0014's P4 and P5,
ADR-0003's save timings, ADR-0012's sound figures. ADR-0002 drew no speed figure. `project.yaml` has
no `performance` block; `project.godot` still says `forward_plus`; the art bible (Section 8) sets no
draw-call budget and no memory ceiling.

### Constraints

- The owner's machine is unknown, and the owner, who asked not to be asked many questions, is sent
  no questionnaire. The one thing asked is to run one build and send back one file.
- The coding standards forbid time-dependent assertions in tests.
- Architecture § 6.9 bans `Time.get_ticks` in `src/`; ADR-0004 Decision 6 makes FrameLoop's
  `delta` the only machine time in game code.
- The renderer is ADR-0002's (Compatibility); the 540-line world picture is the art direction's.
  This record changes neither.

### Requirements

Every § 17 row with a number, basis, multiplier and owner; target and floor; the creature cap;
memory, loading, start-up; press to response; how budgets are checked; one file safe to send.

## Decision

### Decision 1: the reference machine is a class, testable from the file

**The reference class**: a laptop of about 2019 with integrated graphics, of the class of an Intel
UHD Graphics 620 (with an 8th-generation Core i5 such as the i5-8250U) or an AMD Radeon Vega 8
(Ryzen 5 3500U); 4 cores; 8 GB shared with the graphics; an SSD; 1920 by 1080 at 60 Hz; Windows 10
or 11 with the chip maker's current driver. Why: a late-1990s look drawn at 960 by 540 has no
business needing more, and a hobby game should run on what friends own.

**What ADR-0002's renderer needs**: Compatibility runs on OpenGL 3.3 (`modules/rendering.md`). It
draws a shadowed sun (2048 map), up to 8 lights a pixel in its own light function, 4x multisampling
on 960 by 540, instance uniforms, global shader uniforms, and one blended card a draw call
(ADR-0002 Decision 7, Performance Implications). Both chips are believed to have OpenGL 4.6 drivers
on Windows: **UNVERIFIED** (from memory; Verification Required 1). If that holds, the class can
run the renderer as far as its feature level goes. Whether at 60 frames a second is unknown:
ADR-0002 measured no speed, and an integrated chip is where a per-pixel light loop and a shadow
pass cost most. Scene S1 answers it.

**Is a machine at the class? Read it from the file.**
- **Processor**: the benchmark runs a fixed GDScript loop (P4) three times before any scene and
  writes the median as `calibration_ms`. On the container it is **2,030 ms**. The ratio
  `r = calibration_ms / 2030` is the measured main-thread multiplier (Decision 4). The machine is
  **at the class** for its processor when `0.8 <= r <= 3.0`, **above** when `r < 0.8`, **below**
  when `r > 3.0`. The 2,030 is the editor binary's; the benchmark story retakes it with the debug
  template on the container and this record takes that value.
- **Graphics** (information): in class, Intel UHD 620 to 630, Iris Plus 640 to 655, Radeon Vega 6
  to 10 (Ryzen 2000, 3000 mobile); above, Iris Xe, Radeon 680M, any discrete card; below, HD and
  UHD 500 to 615.

**If the class fails** (S1's 99th percentile over 33.3 ms): first ADR-0002's rollback order
(`fx_lights_max` 0, `shade_patch` off, then Mobile, its Alternative 2), run with this benchmark.
The 540 lines are fixed by art direction and are **not a performance step**. If the class still
cannot hold the target after the rollback, the choice between the next class up (a laptop of about
2021 with Iris Xe or Vega 7 on a Ryzen 5000, or a desktop with a GTX 1050-class card) and fewer
lines goes **to the owner**.

The owner's machine is a second data point; if it is below the class, the coordinator decides
whether to lower the class (a revision here).

### Decision 2: the frame target and the floor

- **Target**: 60 frames a second (16.67 ms) at 1920 by 1080 on the class, the world picture at 960
  by 540 smoothed up (ADR-0002), the interface at the window's resolution (ADR-0011). Met when, in
  each play scene at 1/60 s (S1, S2, S3), the 95th percentile of frame time is at most 16.67 ms and
  the 99th at most 25 ms (ADR-0002 Validation 8's "95 in 100 frames under 16.7 ms"). The world
  picture is 540 lines high and as wide as the window's shape asks: 720 by 540 to 1920 by 540 on the
  supported shapes (4:3 to 32:9, Interface foundation rule 5), twice 16:9's pixels at 32:9; the
  reference measurement is at 16:9 (960 by 540), 32:9 is Verification Required 7.
- **Floor**: 30 frames a second. **Met when the frame's 99th percentile is at most 33.3 ms under
  the 1/30 s work** (scene S2-30: the clocks advance 1/30 s a frame, so each frame does a 30 fps
  frame's thinks, probes, pieces and two physics ticks). Correctness at any rate is ADR-0004's:
  every clock advances by the frame's real time (its Decision 5), the world and stage steps capped
  by `max_world_step` (0.10 s) and every clock by `max_play_step` (1.0 s); rules read steps only from
  `ClockView`; Creature behaviour rule 3's step bound keeps a frame from owing two thinks.
- **The spiral, and what bounds it.** A slower frame brings more world work (more pieces, probes
  and thinks, twice the physics ticks at 30: Decision 4's floor table), which makes the next frame
  slower. ADR-0004 Decision 5 step 6 bounds it: `world_step = min(frame_time, max_world_step) x ...`,
  so past 0.1 s frames the work stops growing and the world slows instead; inside that, the caps
  hold (13 thinks, 1 path, 12 probe rays). The measured work at 0.1 s, about 3.4 ms at x 1.5, is
  far under a 0.1 s frame, so the spiral settles. `max_world_step` above 0.10 s (Game flow allows up
  to 0.20) doubles the per-step work (ADR-0010: the party's 29 queries at 0.1 s; its bound, 718, is held by `pieces_max` counted across a step's walk rounds) and needs a revision here.
- Vsync stays on in play. The benchmark turns it off to see the real cost (Decision 9).

### Decision 3: proposed times never block; proposed counts do

Every **time** in Decisions 4 to 8 and 12 is **proposed**. It becomes **measured** when a benchmark
file from a machine of the class, or the owner's, is read into a revision of this record, the file
kept in `production/qa/evidence/benchmark/`. Until then every GDD time criterion stays ADVISORY;
`/perf-profile` and `/gate-check` read `project.yaml` with `performance.enforce: warn`; a container
time is written "container", never "met". **A proposed time never blocks.**

**Proposed counts do block**: the draw-call and primitive ceilings (Decision 5) and the creature,
path, probe, figure and shot caps (Decision 8). Why: a count is exact on any machine, a ceiling is
cheap to raise by a revision here, and a place built over one is expensive to rework. **A count ceiling is changed only by
revising this record, never waived for one story.** When a measured figure disagrees with a row,
the row changes in a revision and the system's GDD owner is told.

### Decision 4: the frame budget table (main thread, reference class)

**Multiplier**: a shared 2.3 GHz Xeon against a 2019 laptop chip at 1.6 to 3.4 GHz that slows when
hot: plausibly **0.8 to 3** (a boosting i5 may beat it; a 15 W Ryzen may be far slower). Budgeted at
**1.5**, measured as `r` (Decision 1). Drawing has **no multiplier** (llvmpipe is no basis).

| # | Row (TR) | Budget | Basis on the container, 1/60 s | x 1.5 | Owner |
|---|---|---|---|---|---|
| 1 | Input (TR-input-017) | 0.2 ms | not timed | unknown | Input, ADR-0009 |
| 2 | Game flow (TR-flow-018) | 0.05 ms | not timed alone (ADR-0004) | unknown | Game flow (6) |
| 3 | Heroes and party (TR-party-016) | 0.5 ms | not timed | unknown | H&P (7) |
| 4 | Hero actions (TR-actions-019) | 0.1 ms | not timed | unknown | Hero actions (8) |
| 5 | Hits, `max_shots` 64 (TR-hits-019, TR-hits-004) | 0.5 ms | 64 shots a step 53 to 77 µs (ADR-0010 P7); strike sight rays: Decision 8's named worst frame | 0.08 to 0.12 ms | Hits (9) |
| 6 | Conditions (TR-conditions-018) | 0.2 ms (rule 24's 1 ms the ceiling) | not timed | unknown | Conditions (10) |
| 7 | Movement (TR-movement-018) | 0.5 ms | 5 queries, 7 to 21 µs a move (ADR-0010 P1); `step_view`, last in `f4_stage`, under 5 µs guessed (ADR-0017) | under 0.04 ms | Party movement (2) |
| 8 | Creature behaviour, 24 awake (TR-behaviour-020) | 1.5 ms | thinks, 2 or 3, 1 with a path: 0.45 to 0.58 ms (ADR-0010 P10, P11 medians; worst of 25 up to 1.56 ms, a named worst frame); probes 0.04 to 0.08 ms (spike 3a); parts sweeps, 48 rays, 0.07 to 0.12 ms; clipping 24 bodies 0.13 ms (ADR-0010 P6); mind logic not built | 1.04 to 1.37 ms | Creature behaviour (12); ADR-0010 |
| 9 | World queries, all callers | counted inside rows 5, 7, 8, 12, 14, 15 | ray 1.5 to 1.7 µs (ADR-0010 P8), 1.7 to 2.4 with a GDScript loop (spike 1f) | a count (Decision 8) | ADR-0010 |
| 10 | HUD (TR-hud-020) | 0.5 ms | not timed | unknown | HUD (30) |
| 11 | Combat presentation, 96 pieces (TR-feedback-016) | 1.0 ms | not timed | unknown | Combat presentation (31) |
| 12 | Sound, 44 voices (TR-sound-020) | 0.5 ms | `play()` and updates for 32 voices under 0.1 ms; worst 40 wall rays about 65 µs (ADR-0010); own GDScript 0.1 to 0.2 ms guessed (ADR-0012) | about 0.25 ms plus the GDScript | Sound (36), ADR-0012 |
| 13 | FrameLoop, drains, the timer | 0.1 ms | 25 empty steps 13 to 17 µs (ADR-0004 P7); timer 3.1 µs (P1) | about 0.03 ms | ADR-0004, ADR-0006 |
| 14 | Unlisted: render bridge (its camera write 0.16 µs, ADR-0017), kit, Text, F7's record step, Settings' `step_settings` (a flag test) and `store_step` (below), the roster's read (at most 24 rays, under 0.05 ms), GDScript overhead | 1.0 ms reserve | not timed | unknown | ADR-0005 |
| 15 | Figures: 24 animated, 16 with patch and skirt (ADR-0014) | 0.5 ms | animation of 24 figures of 33 bones 0.25 ms (worst 0.37); lookups 0.015 ms (ADR-0014 P5) | 0.40 to 0.58 ms | Figures (ADR-0014) |
| | **Game code** | **7.15 ms** | | | |
| 16 | Rendering and the engine (Decision 5) | **9.5 ms** main thread; **14 ms** GPU | nothing (no real card) | unknown: S1 | ADR-0002 |
| | 0.02 ms unallocated | | | | |
| | **Frame** | **16.67 ms** | | | |

Rows 1 to 12 sum to 5.55 ms, each its GDD's own proposal (§ 17); row 8 holds at 1 path a frame (Decision 8).
Row 9 is not added: § 17's 0.6 ms counted the callers' queries twice; it becomes a count. **Settings'
write** (`store_step`, `f7_between`): 391 µs for an 8.8 KB file on the container (ADR-0015), at most
once per `write_delay` (0.5 s) after a change, never in a frame without one; row 14 carries it (about
0.6 ms at x 1.5). Neither 50 ms covers it (Decision 13's ends at the showing frame; Decision 6's is
Loading's); S6 changes one option and writes `settings_write_ms` (information). Rows 13 and 14 are this record's. Row 15 is
ADR-0014's ask: its 0.5 ms is **taken from the engine's main-thread share**, since the engine would
otherwise have advanced the animation itself; so 10.0 ms becomes 9.5. **What is left after game
code, 9.5 ms of the main thread**, is rendering's (culling, Compatibility's draw calls issued from
the main thread, the shadow pass), the engine's physics tick with nothing simulated (0.22 ms median
after a hitch, ADR-0004 P9) and the system's. The GPU runs alongside: 14 ms, 2.7 ms
short of 60 Hz; ADR-0014's shadow-copy skinning and patch and skirt reads are inside it.

**At the top of the multiplier's range.** The measured parts at 1/60 s (rows 5, 7, 8, 12, 13, 15)
are 1.2 to 1.6 ms on the container: 1.8 to 2.4 ms at x 1.5, **3.6 to 4.7 ms at x 3**. Rows 8 and 15
pass their rows first; the 1.0 ms reserve covers both to about x 2.3 (`calibration_ms` about 4,700:
(0.91 r - 1.5) + (0.385 r - 0.5) = 1.0), not x 3: at x 3 Figures is up to 0.7 ms over and row 8 up
to 1.2. Past x 2.3 is Risks' decision point: `anim_far_halve` first (nothing lost to play), then the creature cap, then Hits'
worst frame; the unmeasured rows are untested.

A row is a mean over a scene. One step may take up to 4 times its row in one frame only in a
**named worst frame** (Decision 8), so no step eats the reserve by habit. A named worst frame is
rare: it lands outside the frames the 95th percentile counts. **A frame that recurs at a bounded
rate is an interval frame**, never a named worst frame: its rate bound is stated, it takes at most
4 times its step's one-frame line in any one frame, its mean excess over that line at x 1.5 is
charged to row 14's 1.0 ms reserve (interval frames that can share a frame add their charges), and
S2's 95th percentile on the class judges it (amendment 2026-12-14 (d)).

**The floor's work** (container, rows that grow with the step; others do not):

| Row | 1/60 s | 1/30 s (S2-30) | 0.1 s (S2-10) |
|---|---|---|---|
| 5 Hits, 64 shots | 53 to 77 µs | the same: one ray a shot a step | the same |
| 7 Movement | 5 queries, 7 to 21 µs | about 11 queries, 20 to 40 µs (inferred) | 23 to 29 queries, 61 to 73 µs (ADR-0010 P1) |
| 8 thinks, 1 with a path | 2 or 3: 0.45 to 0.58 ms | 4 or 5: 0.49 to 0.62 ms | 12 or 13: 0.64 to 0.77 ms (inferred: a path at 0.41 to 0.54 ms, the rest 19 µs) |
| 8 parts sweeps, 48 rays | 0.07 to 0.12 ms | the same | the same |
| 8 probes | 0.04 to 0.08 ms | 0.08 to 0.16 ms (inferred) | 0.12 to 0.48 ms (spike 3a) |
| 8 clipping | 0.13 ms | 0.13 ms | 0.13 ms |
| Row 8, x 1.5 | 1.04 to 1.37 ms | 1.16 to 1.55 ms, over 1.5 at the top in a 33 ms frame | 1.44 to 2.25 ms: a named worst frame |
| Physics ticks a frame | 1 | 2 (P3) | 6 (P3) |

### Decision 5: rendering's budget, draw calls, and the instance-uniform cap

- **Share**: 9.5 ms main thread and 14 ms GPU a frame at 60 (Decision 4), measured by S1 through
  `viewport_set_measure_render_time` and `viewport_get_measured_render_time_cpu` / `_gpu` on the
  world and root viewports.
- **Draw calls**: ADR-0002 sets no ceiling. Proposed, and blocking as a count (Decision 3): **at
  most 1,000 in a frame** (`RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME`, whole frame) in the worst
  view of any place, with 96 cards and 24 figures in view. A guess for an integrated chip under
  OpenGL. The counter misses the shadowed sun's pass (ADR-0002, light spike `probe6`), so S1 also
  records the world viewport's `RENDER_INFO_TYPE_SHADOW` count.
- **Primitives**: at most **300,000** in a frame, blocking as a count. The whole gorge is 98,382
  triangles (ADR-0001).
- **Counts need no card**: a place story checks them on the software renderer under Xvfb
  (ADR-0002's method). A place's **worst view** is the eye position on its fixed route
  (`assets/data/benchmark/benchmark_scenes.json`) with the most draw calls there.
- **`instance_uniform_max`** (ADR-0002 Decision 7: 200 in the render data, 255 measured on the
  container's driver). It does **not** cap creatures: past it a mover or card takes its own
  duplicated material (ADR-0002, measured exact, same draw count). The 200 is shared out:
  **figures 24** (one a figure; the shadow copy holds none, ADR-0014 Decision 5), **travelling parts
  16**, **cards with a fade 96**: 136, with 64 spare. S5 measures the real cap on the class. If it is below 200,
  `instance_uniform_max` becomes the measured value less 8 (a margin for engine-owned instances),
  and the shares shrink in this order: spare, cards, parts. Below 64, ADR-0002 is asked whether
  instance uniforms are worth keeping on that driver.

### Decision 6: loading, start-up, screens and the save

- **A place loads in at most 5 s** on the class from an SSD, warm-up included (container: 9 cells,
  74 to 77 frames, 1.2 s, threaded-load spike). A cold disk is left to Loading's stall notice.
- **The longest slice**: `f0_modes`, where `step_loading` runs, takes **at most 8 ms** in any frame
  of Loading (ADR-0008 Validation 16's streaming line). Container: a chunk build 2.1 ms median,
  3.3 ms worst. **`load_steps_per_slice` starts at 1** (3.3 ms x 1.5 = 5 ms) and is raised only from
  a benchmark file whose S4 shows the longest F0 at or under 4 ms.
- **After Loading**: no frame over 50 ms in the first 10 s of play (ADR-0008 Validation 18), by S4: the loading gate. ADR-0002 Validation 7's 33 ms on the gorge walk is the rendering record's stricter check and governs the warm-up's acceptance.
- **Start-up**: the first drawn frame within **3 s** of launch and Title ready within **10 s**, on
  the class from an SSD, from FrameTimer's marks (P2). ADR-0007's Boot load is not timed yet.
- **Opening a screen** (ADR-0011) is a named case: its opening frame may take up to **33.3 ms**
  (the world is stopped by the screen). Not measured; S6 records it.
- **The save** (an ask of ADR-0003): a file of at most **2 MB**, written in at most **500 ms** on the
  class, **never inside a play frame** (it runs behind Loading's notice or the save screen).
  Arithmetic: 0.93 MB in 119 to 143 ms on the container (ADR-0003) is 128 to 154 ms a MB; 2 MB is
  256 to 308 ms on the container and 384 to 461 ms at x 1.5, under 500. If ADR-0003 refuses, the
  figure is recorded as information and the save story measures it. ADR-0003's 64 MiB refusal
  stays the hard limit.

### Decision 7: FrameTimer, the one machine clock for measuring

Measuring gets one collaborator of FrameLoop (game code reads machine time only through `delta`,
ADR-0004 Decision 6): `FrameTimer`, `src/core/frame/frame_timer.gd`, the only file in
`src/` that may call `Time.get_ticks_usec()`. It records each step's and each phase's time (drain
included), the frame's whole time (F0 start to F7 end), the physics ticks the frame ran (from
`Engine.get_physics_frames()`), and named marks (Boot stages, first frame, Title ready) in µs since
the engine started. A step's label comes from its `Callable` (its object's script global name and
`get_method()`), so `add_step` keeps its signature; FrameLoop takes it as an optional trailing
`timer: FrameTimer = null` on `setup`. Off by default; on in the benchmark and the CI timing watch.
Cost about 3 µs a frame for 30 steps (P1).

**Who may read it, checked**: architecture § 6.9's CI grep is extended. `Time.get_ticks` is allowed
only in `frame_timer.gd`; calls to `last_frame_steps_usec`, `last_frame_phases_usec`,
`last_frame_usec`, `last_frame_ticks` and `mark_usec` are allowed only under `src/benchmark/` and
in the debug overlay's one file, `src/debug/frame_overlay.gd`. The overlay is left out of release
exports (the game preset's exclude filter).

### Decision 8: the creature numbers, the caps and the named worst frames

- **`creatures_awake_max` = 24** living creatures in the held place. Basis: 0.69 to 0.91 ms on the
  container for 24 with 1 path a frame (Decision 4), leaving 0.1 to 0.5 ms of row 8 at x 1.5 for
  the think's own logic. A content limit: ADR-0001's bake refuses a place past it, and the creature
  task (systems 12 and 47) logs a fault at load (ADR-0008 refused it: World structure makes none). No creature is put to sleep (rule 3).
- **Thinks a frame**: at most `ceil(awake x world_step / think_interval) + 1` (rule 3's even
  spread). With 24: 2 (3) at 60, 4 (5) at 30, 12 (13) in a 0.1 s frame. ADR-0010 Decision 13 lays
  it out.
- **`paths_per_frame_max` = 1** (range 1 to 3): past it a request waits in ADR-0010's first-in
  first-out `PathQueue` (its Decision 13: a wait, not "no way"),
  and a creature walks its present path meanwhile. One path on ADR-0010's window (`nav_window` 1,
  its Decision 12) costs 0.41 to 0.54 ms at the median, 0.99 to 1.56 ms at the worst of 25 (ADR-0010 P10, P11). At 2 a frame that is about 1 ms typical
  and up to about 3.1 ms, every frame while 24 hunt: past row 8. At 1, 0.41 to 0.54 ms typical; the
  worst lands as a named worst frame. **The wait**: 24 hunting ask 120 paths a second; 1 a frame
  answers each within 24 frames: 0.4 s at 60, 0.8 s at 30, 2.4 s in 0.1 s frames. **Rule**, replacing
  the 0.5 ms one: `paths_per_frame_max` x one path's median, with the rest of row 8, stays inside
  row 8 at x 1.5, and the worst path inside 4 times the row. 2 is tried when S2 on the class shows
  row 8 has room: a tuning step, not a revision; above 3, or a larger `nav_window`, is a revision.
- **Ground probes**: at most **12 rays a creature a frame, gap rays counted** (`probe_rays_max`,
  ADR-0010 Decision 9; spike 3c: under 0.5 ms at 24 awake). Past the cap the move ends at the last
  probed piece. Plus 2 rays a creature for the parts sweep: 48.
- **Figures** (ADR-0014): at most **24 figures animated**, **16 with patch and skirt** (the nearest),
  `figure_bones_max` 48 a figure; row 15 assumes the 24 average 33 bones or
  fewer, and ADR-0014's `anim_far_halve` is the first lever if not.
- **Hits**: `max_shots` = **64** in flight (TR-hits-004, Hits rule 8): 53 to 77 µs a step (ADR-0010
  P7), inside row 5.
- **The query count** (engine queries): typical in a 1/60 s frame; worst in any frame up to
  `max_world_step` (0.1 s):

  | Source | Typical | Worst | Source of the worst |
  |---|---|---|---|
  | Paths | 1 | 1 | the cap |
  | Creature sight rays | 2 | 13 | one a think, 0.1 s frame |
  | Creature probe rays | 24 | 288 | 24 x 12, gap rays counted |
  | Parts sweeps | 48 | 48 | 2 a creature (ADR-0010) |
  | Party move | 5 | 29 (bound 718 + 2 a pushing part) | 9 m/s, 0.1 s; bound: 3 + 32 a piece x `pieces_max` 20 + 25 an air round x 3 = 718 (ADR-0010 Decision 3, revised 2026-12-14) |
  | Sound wall rays | 8 | 40 | ADR-0010 Decision 10 |
  | Shot rays | 20 | 64 | `max_shots` |
  | Hits' strike sight rays | 16 | 512 | Hits AC-47's frame |
  | Figures' ground-light rays | 0 | 24 | only at a build or a jump with no hit kept (ADR-0014) |
  | Roster's read rays | 1 | 24 | `Roster.step_read`, last in `w4_bodies`: one `MASK_WORLD` ray a candidate, to the first clear one; at most the 24 awake, no cap of its own (ADR-0018 Decision 13) |
  | Look lights' stand-off | 1 | 6 rays (and 6 body lists, which are no engine query) | one `MASK_WORLD` ray and one `MoverRegistry.bodies_along` for each look's light alive, each frame; at most `fx_lights_max` (ADR-0002 Decision 4) |
  | **Total** | **about 126** | **about 1,049** (bound 1,049 - 29 + 718 = 1,738 + 2 a pushing part) | |

  Container cost: typical about 0.6 to 0.9 ms, most of it the path; worst **about 2.7 to 3.6 ms**
  (ADR-0010's 482 about 0.8 ms, Hits' 512 0.87 to 1.23 ms, a worst path 0.99 to 1.56 ms), spread across
  the callers' rows. **Whose arithmetic governs**: ADR-0010's table for its 482 (bound 1,171) and the
  party's 718 + 2 a pushing part, Hits AC-47 for the 512, ADR-0014 and ADR-0018 for their 24; this table only adds them. The roster's 24 count against
  `creatures_awake_max`, the count that blocks; this record adds no cap of the read's own.
- **Named worst frames**, allowed up to 4 times their row in that one frame, never as a mean: (a)
  **Hits' 512 strike sight rays** (AC-47): 0.87 to 1.23 ms container, 1.3 to 1.8 ms at x 1.5, up to
  2.0 ms with shots, at row 5's limit; past x 1.5 the first over it; (b) **a worst path** (1.56 ms): row 8 up
  to 2.9 ms at x 1.5; (c) **row 8 in a 0.1 s frame**: up to 2.3 ms; (d) **opening a screen** (Decision 6); (e) **a blast
  that pushes many creatures** (ADR-0010's walker, beside Hits' (a), not in the every-frame total):
  24 pushed, about 120 queries at 60; bound 24 x 384 = 9,216, **provisional** (the rows' own arithmetic, 12 pieces x 32 a creature, ADR-0010's walker row, until Creature behaviour names the creature walker's bound; 5,520 from 24 x 230 before the 2026-12-14 revision), only in 0.1 s frames with every piece
  sliding and retrying; a cut-off rest is carried to the next frame, never dropped. Capped at
  `probe_rays_max` a frame like any creature move, the rest carried (ADR-0010 Decision 9), so a push
  is never shortened, only its end may come a frame or two late; times advise (Decision 3); (f) **the party's walker at its bound**
  (ADR-0010 Decision 3), 0.1 s frames only: 718 queries, 718 x 2 µs = 1.44 ms container, up to about 2.2 ms at x 1.5
  (1.44 x 1.5 = 2.15). **(f) has its own allowance of 2.2 ms**, not 4 x row 7 (2.0 ms); row 7 stays
  0.5 ms. Why: it is reachable only in 0.1 s frames (the spiral's cap), where the frame has already
  missed, and only with a roof edge at every one of 20 pieces; built scenes measure far below it
  (162 queries with a roof edge at every piece).

### Decision 9: the benchmark

A story of Milestone 1, not built here. **Precondition**: `project.godot` uses `gl_compatibility`
(set by ADR-0002's acceptance story; the coordinator updates `project.yaml` then). The benchmark
writes the method in use and flags any other as `renderer_warning: not gl_compatibility`.

**The build.** One export preset, `benchmark`, **exported with the debug template** (P3: static
memory is tracked only in debug builds; it reads 0 in a release export), with the custom feature
`benchmark`, Windows x86_64 (Linux for the agents), the pack embedded in the executable (export
option, not probed; else the `.pck` beside it). Its step times are **debug-template times**. The
shipped release build is expected to be no slower (P3's toy loop: 156 µs release against 201
debug; one loop, not the game), so a debug-template pass is taken to hold for the release game. A
second preset, `benchmark_release` (release template, the same
feature), is built and run for **S2 and S3 timing only** when a row lands between 0.8 and 1.0 of its
budget, or fails it by less than 25 %; its memory lines read 0 and are ignored. `--benchmark` and
the benchmark's code are honoured only when `OS.has_feature("benchmark")` is true; the game's own
preset excludes `src/benchmark/`, `src/debug/` and `assets/data/benchmark/` from its export filter.

**How it runs: identical work, by relaunch.** The executable the person opens is a launcher: it
shows "Measuring, about 4 minutes; press nothing" and starts itself again with
`OS.create_process(OS.get_executable_path(), ["--fixed-fps", "60", "--", "--benchmark-run=main"])`,
then quits. Under `--fixed-fps 60` every frame's delta is 1/60 s and runs exactly one physics tick
(P3; ADR-0004 P4), so every machine does the same work frame for frame, and the frame's real cost is
read by FrameTimer. The `main` run does S0 to S6, then starts the `floor30` run
(`--fixed-fps 30`, S2-30), which starts `floor10` (`--fixed-fps 10`, S2-10), which shows the end
screen. Vsync is off and `Engine.max_fps` 0 in each run. Every chance
stream is reseeded from the scene's seed; each scene first runs 120 unrecorded frames; input is a
recorded action script through Input's own path (ADR-0009's harness), never the keyboard. The
executable's path is read to relaunch, never written; `ticks_per_frame` shows a run whose ticks are
not 1, 2 and 6.

| Scene | What runs | Recorded | Seed |
|---|---|---|---|
| S0 start-up | Launch to first drawn frame, to Boot done, timed in the launcher (the person's own start, cold); the child's start is written as `relaunch_first_frame_ms` for information; then `calibration_ms` (Decision 1) | marks | none |
| S1 worst view | The first place, the eye at its worst view, then its route; torch on, `fx_lights_max` + 1 lights | 1,200 frames | 1301 |
| S2 creatures | The first place, 24 creatures hunting the party; S2-48 the same with 48 (information) | 1,200 each | 1302 |
| S3 fight | The combat room, scripted: 96 effect pieces, 64 shots in flight at its peak, 16 or more voices | 1,200 | 1303 |
| S4 place load | Combat room to the first place through Loading, then play | Loading, then 600 | 1304 |
| S5 instance uniforms | Offscreen, k quads with an instance-uniform colour encoding k, k up to 512, read back; the cap is how many of the k quads draw their own colour (a count: the defaults are not the last made; ADR-0002, real-card kit finding 3) | one per k | none |
| S6 screens | Open and close the system menu, character sheet and options, 5 times each, and change one option (information) | the opening frames | 1306 |
| S2-30, S2-10 | S2 at `--fixed-fps 30` and `--fixed-fps 10`: the floor's work (S2-30 is the floor's test; S2-10 information) | 600 each | 1302 |

**The file**: `folded_kingdom_benchmark.txt`, UTF-8, `key: value` lines in sections, each run
appending its own, written **beside the executable**, or in `user://` if that folder cannot be
written (the end screen then shows that path; the path is never written into the file). Times in
ms to two decimals; percentiles by nearest rank (sorted ascending, the p-th is index
`ceil(p / 100 x n) - 1`).

```
[benchmark] format, build, engine, template (debug|release), date (UTC day)
[machine]   processor, cores, memory_mb, os, adapter|vendor|type, api, driver, renderer,
            renderer_warning, window, screen @ Hz, world_picture, audio_output_latency_ms,
            calibration_ms
[S1]...     frames, fixed_fps, ticks_per_frame; frame_ms, gpu_ms: median p95 p99 worst;
            render_cpu_ms; phase.<name>_ms, step.<Script.method>_ms: mean p95 worst;
            draw_calls, world_shadow_draw_calls, primitives, objects: median worst;
            static_memory_mb, video_memory_mb, texture_memory_mb: peak; instance_uniforms_in_use
[S4] adds load_ms, load_frames, f0_worst_ms, frames_over_50ms_after_load; [S0] first_frame_ms,
boot_done_ms; [S5] instance_uniform_cap; [S6] open_<screen>_ms, settings_write_ms; then [end]
```

**What in it is personal: nothing but machine facts.** No user name, no computer name, no path, no
time of day, no save, no player setting, nothing from the network. The person can read every line
before sending it. The file holds observations, not a verdict: the studio compares it with this
record, and a helper that prints each row beside its budget does not judge.

**The owner's side.** A zip handed over in the working session; they extract it anywhere and open
`folded_kingdom_benchmark.exe`. At "Windows protected your PC" they choose **More info**, then **Run
anyway** (if the relaunched copy asks again, not known, the same). Nothing else; the end screen
says where the file is, and they send it back in the session.

### Decision 10: what CI checks with no graphics card

- **The blocking suites assert work, never time.** Counts of queries, allocations, announcements
  and steps (Movement AC-39, Hits AC-47, Hero actions AC-54, Conditions AC-55, Game flow AC-30, Input AC-43, the
  counts of Decision 8) are ordinary tests under `tests/unit/` and `tests/integration/`. No test
  there reads or asserts a time; FrameTimer is not given to those suites.
- **A timing watch, advisory.** `tests/perf/run_perf.sh` (never `tests/run.sh`) runs headless
  timing scenes (S2, S3 undrawn, S4's file and physics side) under `--fixed-fps 60`, in the
  benchmark's format. A step whose median is over **2 times** `tests/perf/baseline.txt`'s (taken on
  the same kind of CI runner) prints `PERF-ALARM <step> <ms> <baseline ms>`. The job has
  `continue-on-error: true` and never blocks: shared cores vary widely. A baseline is replaced only
  with a written reason.
- **Counts, blocking** (Decision 3): a place story's worst-view draw calls and primitives on the
  software renderer under Xvfb against Decision 5; a place's creatures against
  `creatures_awake_max` at the bake; the § 6.9 greps of Decision 7.

### Decision 11: what a story must attach

A story attaches a measurement in `production/qa/evidence/` when it (1) adds or changes a FrameLoop
step: its GDD's work counts (a test) and the timing watch's figure for the step, written
"container"; (2) adds counted content: a place or view (worst view's draw calls and primitives), a
place's creatures, a figure kind (its bones), a light, a kind of card, a sound take or textures
(the memory share, Decision 12); (3) closes a GDD time criterion: it closes with the container
figure and "ADVISORY: awaiting the reference machine" until a benchmark file covers it.

### Decision 12: memory, and the project's settings

On the class the graphics share the 8 GB, so one ceiling covers both: **under 2,048 MB**, read in
the debug-template benchmark as the engine's static memory (`OS.get_static_memory_usage`, above 0
only in a debug build, P3) plus `RENDERING_INFO_VIDEO_MEM_USED`, at the peak of every scene.

| Share | Budget | Basis |
|---|---|---|
| Engine, code, interface pictures and fonts | 256 MB | 23.7 MB static, small debug export (P3); rest a guess |
| Data tables and text (ADR-0007) | 32 MB | not measured |
| Sound: every take held from Boot (ADR-0012) | 64 MB | about 25 minutes of mono 22,050 Hz 16-bit; not measured |
| The held place (one at a time, ADR-0008) | 512 MB | the gorge 21.4 MB with textures (ADR-0001); nav 19 KB a mesh a class (spike 5b); Jolt shapes not measured |
| of which its textures | 256 MB | art bible Section 8: 2,000 textures of 128 px with mipmaps, 167 MiB |
| The save store in memory (file at most 2 MB) | 32 MB | ADR-0003: 0.93 MB for 5,000 objects |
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
  enforce: warn              # times are proposed (ADR-0013 Decision 3) until the benchmark runs

platform:
  targets: [PC]
```

`performance.enforce` may be overridden in `project.local.yaml`; this binds the shared file and CI
only. It moves to `block` only on a class benchmark file read into a revision here, every row at or
under budget or re-budgeted; by the owner, or the technical director on the owner's word.

### Decision 13: press to response

Input's target: 50 ms from a press to the first thing seen or heard (Input and bindings' timing
targets; Hero actions' Visual/Audio table; Combat presentation rule 13, `sound_start_ms`). **The 50
ms is the game's share**: at 60 it is 3 frames, the press waiting for the next F2 (up to 1), the act
beginning and showing in that frame (1), the frame reaching the screen (1, with vsync and double
buffering: from memory, not verified). The display's and the system's own latency, and a
compositor's extra frame on a windowed game, are outside it; **ADR-0012
Validation 24 measures Sound rule 27's own 50 ms**, asking frame to sound out, driver included;
press to sound is the two added, not measured end to end. At 30 the game's share is about 100 ms, which this record accepts at
the floor. The share holds by ADR-0009 (events read at the next F2), ADR-0004 (F2 before W1, F6 in the
same frame), Hero actions rule 7 (an act begins in the press's frame), ADR-0011 (the HUD draws in
that F6) and ADR-0012 (a sound asked in F6 starts that frame); an integration test checks it. The
benchmark writes `AudioServer.get_output_latency()`.

### Architecture Diagram

```
 folded_kingdom_benchmark.exe (debug template, feature "benchmark")
   launcher --create_process--> run "main" (--fixed-fps 60) -> run "floor30" (30) -> "floor10" (10)
                                FrameLoop -> FrameTimer -> BenchmarkReport <- MachineFacts
                                                               |
                                 folded_kingdom_benchmark.txt <+  --(person sends)-->
                                 production/qa/evidence/benchmark/ -> revision of ADR-0013
 CI:    tests/unit + tests/integration: work counts and count ceilings, blocking
        tests/perf/run_perf.sh: FrameTimer on, PERF-ALARM at 2 x baseline, advisory
 story: work counts + container timing + draw-call counts on software GL
```

### Key Interfaces

```gdscript
# src/core/frame/frame_timer.gd
## Times steps, phases and frames; the only reader of Time.get_ticks_usec in src/ (Decision 7).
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
## After F7: closes the frame's record, with the physics ticks run since the last frame.
func frame_ended() -> void
## The last finished frame's step times in µs, into out (resized to the label count).
func last_frame_steps_usec(out: PackedInt64Array) -> void
## The last finished frame's phase times in µs, into out.
func last_frame_phases_usec(out: PackedInt64Array) -> void
## The last finished frame's time, F0 start to F7 end, in µs.
func last_frame_usec() -> int
## The physics ticks the last finished frame ran.
func last_frame_ticks() -> int
## Records a named moment in µs since the engine started. Works while off.
func mark(label: StringName) -> void
## A mark's time in µs since the engine started, or -1 if never marked.
func mark_usec(label: StringName) -> int

# src/benchmark/machine_facts.gd
## Reads the [machine] facts from the engine only; never a path, user name or computer name.
class_name MachineFacts extends RefCounted
## The [machine] keys and values in the file's order (calibration_ms added by the runner).
func read_facts() -> Dictionary

# src/benchmark/calibration.gd
## The fixed GDScript loop of Decision 1 (P4's work, 54,000 rounds).
class_name Calibration extends RefCounted
## Runs the loop `runs` times; returns the median time in ms. Check value written beside it.
func run_median_ms(runs: int) -> float

# src/benchmark/text_sink.gd
## Where the report's lines go: a file, or a list in tests.
@abstract class_name TextSink extends RefCounted
@abstract func write_line(text: String) -> void
@abstract func close() -> void

# src/benchmark/benchmark_report.gd
## Collects a scene's frames; writes the file through a sink.
class_name BenchmarkReport extends RefCounted
## timer: FrameLoop's FrameTimer; facts: MachineFacts.read_facts(); sink: a file or a fake.
func setup(timer: FrameTimer, facts: Dictionary, sink: TextSink) -> void
## Starts a scene's section; recorded_frames sizes its arrays once.
func begin_scene(scene_id: StringName, recorded_frames: int) -> void
## Once a recorded frame, from the last f7_between step before App.close_if_asked.
func frame_recorded(counters: FrameCounters) -> void
## Works out median, p95, p99 and worst by nearest rank; writes the scene's lines.
func end_scene() -> void
## One key line in the current section (marks, the S5 cap, load figures).
func write_value(key: StringName, value: String) -> void
## Writes "[end]" and closes the sink.
func finish() -> void
```

`FrameCounters` is a record refilled in place each frame (§ 6.8): draw calls, world shadow draw
calls, primitives, objects, static, video and texture memory, GPU and render CPU µs, physics ticks,
instance uniforms in use. Data (ADR-0007's table form): `assets/data/benchmark/benchmark_scenes.json`
(per scene: id, run, place, route, recorded and warm-up frames, seed, creature count, action
script) and `benchmark_knobs.json` (`perf_alarm_ratio` 2.0, `instance_probe_max` 512,
`calibration_rounds` 54,000, `calibration_container_ms` 2,030). Decision 8's three creature
numbers live in ADR-0010's `assets/data/world/world_collision_knobs.json`.

### Implementation Guidelines

1. FrameLoop calls the timer only through the calls above; off, each is one bool check. Never
   branch play on a time.
2. The benchmark's per-frame work is the last `f7_between` step before `App.close_if_asked`, itself timed; arrays sized once a
   scene, no allocation per frame.
3. Nothing personal reaches the file (Validation 5 and 7); the greps of Decision 7; the export
   filter and feature check of Decision 9.
4. Every number this record gives a system to read is data, never a constant.

## Alternatives Considered

### Alternative 1: ask the owner for their machine and make it the reference

- **Pros**: fits the one machine the game is surely played on.
- **Cons**: the owner asked not to be asked many questions; one machine is a poor target for a game
  friends play; answers are less exact than the engine's facts.
- **Rejection Reason**: the benchmark file gives the facts exactly, and the class covers friends.

### Alternative 2: container figures times a factor, declared met

- **Cons**: the factor is a guess (0.8 to 3); drawing cannot be scaled; it calls a container figure
  a budget met. **Rejection Reason**: `calibration_ms` measures the factor instead.

### Alternative 3: timing assertions in the unit suite with a tolerance

- **Cons**: the coding standards forbid them; shared cores vary by large factors; flaky blocking
  tests get switched off. **Rejection Reason**: counts block, times advise (Decision 10).

### Alternative 4: the engine's monitors and profiler instead of FrameTimer

- **Cons**: `Performance.TIME_PROCESS` is one number for all of FrameLoop; the profiler needs the
  editor attached. **Rejection Reason**: one file must say which step is slow; the monitors are
  still written for memory, draw calls and render times.

### Alternative 5: a fixed clock source in game code (the first form)

- **Description**: App wraps Game flow's clock source in a `FixedStepClockSource` feeding 1/60 s.
- **Pros**: no relaunch.
- **Cons**: the physics tick still runs on real time, so per-frame work differs between a fast and
  a slow machine; a second clock source in `src/` and an ADR-0004 amendment.
- **Rejection Reason**: P3's relaunch with `--fixed-fps` gives exactly one tick a frame at 60 (2 at
  30, 6 at 10). Kept as the fallback if the relaunch fails on Windows.

### Alternative 6: the benchmark on real frame time

- **Cons**: a slow machine does different work, so files cannot be compared row for row.
  **Rejection Reason**: real-time play is covered by ADR-0002 Validation 8's walk and S4; the
  floor's work by S2-30.

### Alternative 7: the release template, with another memory measure

- **Cons**: static memory reads 0 (P3); `get_memory_info` is the whole system's.
  **Rejection Reason**: the debug template is conservative for time and gives memory; a release
  pass runs only when a row is close (Decision 9).

## Consequences

- **Positive**: every story knows its number, owner and check; one file says whether the foundation
  holds and whether the machine is at the class; nothing time-dependent blocks, exact counts do.
- **Negative**: no time budget is met before the benchmark runs on the class; one more exception to
  the machine-time ban, policed by a second grep; the benchmark is a real story (two presets, the
  relaunch); 24 creatures and 1,000 draw calls are content limits now, though guesses.
- **Neutral**: `project.yaml` gains its blocks with `enforce: warn`; § 17's query row becomes a count.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| The class cannot draw ADR-0002's picture at 30 | S1's p99 over 33.3 ms on the class | Decision 1: ADR-0002's rollback order, then the owner chooses the next class up or fewer lines |
| The multiplier is past 2.3 | `calibration_ms` over 4,700 | Reserve gone: `anim_far_halve`, then the creature cap, then Hits' worst frame to its owner |
| The instance-uniform cap is far below 200 | S5 | Decision 5's order; the duplicated material keeps every card drawn |
| Intel's Windows OpenGL driver misdraws or is slow | S1, the renderer line, what the person reports | ADR-0002's Alternative 2 (Mobile) |
| The relaunch fails on Windows (security software, SmartScreen again) | The end screen never comes; only the launcher ran | `--fixed-fps 60` in a shortcut shipped in the zip; else Alternative 5 |
| GPU time reads 0 under Compatibility | `gpu_ms` all 0 | "gpu: not reported"; frame time minus main-thread time |
| Vsync cannot be turned off | `frame_ms` stuck at 16.67 or 33.33 | Read as capped; step and phase times still give the CPU side |
| A count ceiling is wrong | A place cannot fit under 1,000 draw calls | A revision of this record raises it (Decision 3), never a waiver |

## GDD Requirements Addressed

Each time row is proposed on the named class (Decisions 1, 3), measured by the benchmark's step
lines (Decision 9); each work count blocks (Decision 10).

| TR | GDD rule | How |
|---|---|---|
| TR-input-017 | `input-and-bindings.md` AC-56 (0.2 ms) | Decision 4 row 1 |
| TR-movement-018 | `party-movement-and-camera.md` AC-39a (0.5 ms) | Decision 4 row 7, with the floor's figures; AC-39's count blocks. AC-39 now carries ADR-0010's count: 2 queries plus 3 a piece on open ground (29 at 9 m/s, 0.1 s), 718 + 2 a pushing part at worst (419 before the 2026-12-14 revision) (ruling R98, point 18, as AC-39 allowed) |
| TR-flow-018 | `game-flow.md` AC-34 (0.05 ms) | Decision 4 row 2; FrameTimer times its steps (Decision 7) |
| TR-party-016 | `heroes-and-party.md` AC-26 (0.5 ms) | Decision 4 row 3; FrameTimer instead of the editor's profiler (Alternative 4) |
| TR-actions-019 | `hero-actions.md` AC-55 (0.1 ms) | Decision 4 row 4; AC-54's counts and container time as evidence (Decision 11) |
| TR-hits-004 | `hits-damage-and-defence.md` rule 8 (`max_shots` 64) | Decision 8 keeps 64 inside row 5 (53 to 77 µs a step); S3 runs 64 |
| TR-hits-019 | `hits-damage-and-defence.md` AC-47a (0.5 ms) | Decision 4 row 5; AC-47's 512-ray frame a named worst frame (Decision 8) |
| TR-conditions-018 | `conditions.md` AC-56 (0.2 ms; rule 24's 1 ms the ceiling) | Decision 4 row 6 |
| TR-behaviour-020 | `creature-behaviour.md` rule 3, Open Questions ("how many creatures may think") | Decision 8: 24 awake, thinks spread and 1 path a frame (ADR-0010 Decision 13), 12 probe rays; the floor's growth (Decision 4) |
| TR-hud-020 | `hud.md` rule 41, AC-70 (0.5 ms) | Decision 4 row 10; S3 is AC-70's fight |
| TR-feedback-016 | `combat-presentation-and-feedback.md` rule 47, AC-83 (96 pieces, 1.0 ms, 50 ms) | Decision 4 row 11; Decision 5's draw calls and shares; S3 reaches 96; Decision 13 |
| TR-sound-020 | `sound-playback-and-mix.md` AC-35a (0.5 ms) | Decision 4 row 12; 64 MB of takes (Decision 12); S3 |

## Performance Implications

FrameTimer about 3 µs a frame when on (MEASURED, P1), one bool check a call when off (not
measured); the benchmark's stored frames about 0.5 MB a scene (worked out). No load time in play,
no network.

## Migration Plan

None: no code exists. Milestone 1 stories: (1) FrameTimer with ADR-0004's amendment and the § 6.9
greps; (2) `tests/perf/` and its advisory job; (3) the benchmark, after `gl_compatibility` is set,
first with S0, S3 to S6, gaining S1 and the S2 runs as the first place and creatures arrive.

## Validation Criteria

Unit tests (project runner, `tests/unit/frame/` and `tests/unit/benchmark/`):

1. FrameTimer off: every call but `mark` changes nothing; `last_frame_usec()` stays 0.
2. FrameTimer on, under `run_frames` with empty steps: a figure exists for every step label and
   phase, each 0 or more (no time is asserted).
3. `Calibration` returns the same check value as P4 (205,495 at 54,000 rounds); no time asserted.
4. `BenchmarkReport` with a fake sink and frame figures from a fixture file writes median, p95, p99
   and worst by nearest rank exactly as the fixture expects.
5. `BenchmarkReport` with a fake sink and fixed facts: no line holds `/` or `\`.
6. The step labels FrameLoop gives the timer match ADR-0004 Decision 2's table, in order.
7. The real `MachineFacts.read_facts()`: no value contains the environment's user name or computer
   name (read in the test only), `OS.get_user_data_dir()` or `OS.get_executable_path()`.

Integration tests (`tests/integration/`):

8. A frame of 24 awake creatures, 64 shots and a party move in a 0.1 s frame stays within Decision
   8's worst counts; with 2 creatures asking a path in one frame, the second is served the next frame.
9. A place with more than `creatures_awake_max` creatures fails ADR-0001's bake; loaded unbaked, the
   creature task logs one fault at load.
10. A press of `attack` at F2 leads to the HUD's change and Sound's request in the same frame.

On the container (advisory):

11. The debug-template build runs headless through S0, S3, S4, S6 and both relaunches; its file has
    `static_memory_mb` above 0 and `ticks_per_frame` 1, 2 and 6 in the three runs; adapter lines may
    be empty headless (P1). `calibration_container_ms` is retaken here. The `benchmark_release`
    build relaunches the same way and writes `ticks_per_frame` 1 for S2 and S3.
12. `tests/perf/run_perf.sh` writes a file in the benchmark's format and prints no `PERF-ALARM` on
    the run that made the baseline.

On a real machine (one run, nothing pressed):

13. **The class**: the file kept in `production/qa/evidence/benchmark/`; this record revised from it.
14. **The owner's machine**: the same zip and file, kept beside it.
15. S5's cap on the class sets `instance_uniform_max` (Decision 5); it is ADR-0002's acceptance
    item B6.

## Asks of other records

| Record | Ask |
|---|---|
| ADR-0004, ADR-0005 | **Met**: the trailing `timer: FrameTimer = null` on `FrameLoop.setup`, around every phase and step (Decision 7); ADR-0005 notes it at stage 12 |
| Architecture | § 6.9: the `frame_timer.gd` exception and the readers' grep. § 15, § 19 rows 15 and 27: this record's ordering (Status). § 17: point to Decision 4; the query row becomes Decision 8's count. § 19 row 14 closes on acceptance. If refused: this record governs |
| ADR-0010 | **Met**: Decision 13's spread and `PathQueue`, Decision 9's `probe_rays_max` 12 with gap rays, its Performance table; `paths_per_frame_max` 1 (Decision 8); clipping and parts sweeps in row 8. A larger `nav_window` only with a revision here. If refused: S2 re-measures row 8 |
| ADR-0008 | **Met**: `load_steps_per_slice` starts at 1, raised only from a benchmark file; a place in 5 s. **Refused**: the fault past `creatures_awake_max`; the creature task logs it (Decision 8, Validation 9) |
| ADR-0001 | The bake refuses more creatures alive at once than `creatures_awake_max` and lists each place's benchmark route. If refused: the load fault is the only check; S2's routes are named here |
| ADR-0002 | Its acceptance story sets `gl_compatibility` (the benchmark's precondition); Decision 5's shares (24 / 16 / 96, 64 spare, as it reads) and shrinking order; the draw-call and primitive ceilings as blocking counts; its rollback order run with this benchmark if S1 fails. If refused: no benchmark runs on another method; the ceilings advise |
| ADR-0003 | A save of at most 2 MB in at most 500 ms on the class, never inside a play frame; if refused, information, measured by the save story |
| ADR-0011 | Opening a screen: a named case, its opening frame at most 33.3 ms, recorded by S6. If refused: S6 records it as information |
| ADR-0012 | Takes within 64 MB; Validation 24 reads `audio_output_latency_ms` and measures rule 27's 50 ms. If refused: sound comes from the spare |
| ADR-0014 | Answered: row 15, 0.5 ms; 24 animated, 16 with patch and skirt; 24 rays in the count; texel reads and shadow-copy skinning in the GPU's 14 ms; `figure_bones_max` 48 kept, the row assuming an average of 33, `anim_far_halve` the first lever |
| GDD owners | Time criteria wait for the benchmark on the class. Creature behaviour: 24 a place is a content limit. Game flow: `max_world_step` above 0.10 s needs a revision here. Hits: AC-47's 512-ray frame is a named worst frame. If refused: the rows here govern |
| Coordinator | **Met**: the `performance` and `platform` block. Update `engine.rendering` when `gl_compatibility` is set; if refused, the config misnames the renderer |

## Related

Architecture § 6.9, § 15, § 17, § 19; ADR-0001, 0002, 0003, 0004, 0008, 0010, 0012, 0014, 0015, 0017,
0018 as cited; the rulings in `docs/architecture/review-rulings-2026-12-13.md`;
`prototypes/creature-cost-spike/`, `threaded-load-spike/`, `world-query-spike/`; art bible Section
8; `.claude/docs/effects-map.md`.

## Review record

Written 2026-12-12; not yet reviewed at first writing.

**2026-12-13, technical director (TD-ADR): CONCERNS, 3 blocking, 15 advisory.** Revised the same
day on the coordinator's rulings; no finding was disagreed with. What changed, by finding:
(1) memory read 0 in a release export, confirmed by P3: the benchmark uses the debug template, its
times are debug-template times, a release pass of S2 and S3 runs only near a budget, Validation 11
checks `static_memory_mb` above 0, Alternative 7; (2) the save ask, 2 MB in 500 ms (Decision 6); (3) the floor: a table at 1/30 and 0.1 s,
S2-30 and S2-10, the floor stated under the 1/30 s work, the spiral named and bounded by ADR-0004's
`max_world_step` cap (Decisions 2, 4); (4) the multiplier's range 0.8 to 3 and the reserve at x 3;
(5) named worst frames, the query total and its cost, the paths rule against ADR-0010's window
(Decision 8); (6) `calibration_ms` and the class rule (P4, Decision 1); (7) the driver claim UNVERIFIED, 540
lines fixed; (8) the relaunch with
`--fixed-fps` (P3) adopted, `FixedStepClockSource` and its ask of ADR-0004 dropped (Alternative 5),
ticks written per frame; (9) the owner's side; (10) the export filter; (11) the readers' grep (Decision 7); (12) Validation 7 on the real `read_facts()`; (13) Decision 3:
times never block, counts do, a ceiling changed only by revision; (14) `gl_compatibility` a precondition; (15) the ordering departure named in Status; (16) `@abstract`
listed; (17) the 50 ms is the game's share (Decision 13); (18) the two `project.yaml` notes
(Decision 12). Also folded in: ADR-0010's figures into rows 7 and 8 and Decision 8, ADR-0014's into row 15.

2026-12-13, `technical-director`, confirming look: APPROVE. Four small points folded in.

2026-12-13, amendment: slots 24 / 16 / 96, 64 spare; ADR-0010's final numbers (1 path a frame, its
`PathQueue` and Decision 13, worst 1,019 queries, the reserve to x 1.9); the load fault to the creature task; asks met.

2026-12-13, ADR-0010's seam retry (P12): the party's bound 419, the worst frame's 1,409 (718 and, with the later look-lights row, 1,738 since the revision of 2026-12-14); AC-39 rewritten to ADR-0010's count by ruling R98, point 18; a blast pushing many creatures named a worst frame.

2026-12-13: amended after the architecture review (items B2-3, 4, 5, 6, 8, 9, 10, 11, 15; S1 TR-input-021; S2 TR-roster-011; Names 12 to 16).

2026-12-13, second pass: ADR-0018's read rays in Decision 8 (no cap of their own); Settings' steps, `step_view` and the camera write given rows 7 and 14; the 32:9 picture (1920 by 540) and a settings write in Verification Required; Enables gains ADR-0015, ADR-0018.

2026-12-13, the real-card kit, on the `technical-director`'s check of ADR-0002's amendment: scene S5's cap is a count of quads drawing their own colour, not the first quad in the default colour (the engine does not hand out its slots in the order the quads were made; `prototypes/real-card-kit-spike/README.md`, finding 3). One row reworded; no figure changed.

2026-12-13, after the owner's look test, on the `technical-director`'s check of ADR-0002's follow-up: Decision 8's query table gains the look lights' stand-off row (1 typical, 6 worst), and its totals follow (about 126, about 1,049, bound 1,439; 1,738 since the revision of 2026-12-14). Changed by the coordinator in the reviewer's words.

## Amendment 2026-12-14: activity tiers, culling, far forms, place size and texture memory (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs. Written by the
technical director for the owner's direction of 2026-12-14, with the coordinator's two additions
(texture memory at the art bible's new sizes; a far reach of 2 to 5 km).

- **Decision 8, the creature cap.** `creatures_awake_max` becomes `creatures_active_max`, still
  24, with the same row 8 basis. "No creature is put to sleep (rule 3)" is replaced: at most 24
  creatures are Active (in the think ring), at most `creatures_still_max` 24 more are Still (a body
  in the registry, nothing per frame of their own), the rest of up to `creatures_placed_max` 256 a
  place are Dormant (ADR-0020 Decision 5). The bake's check is against 256. Harm or a cry may wake
  past 24 to `creatures_active_ceiling` 32: **named worst frame (g)**, row 8 up to 4/3 of its
  24-creature figure. Counts, blocking.
- **Decision 8's query table.** The roster's read: worst 48 rays (was 24). The totals become about
  126 typical, about 1,073 worst. Probes, sweeps and sight stay at 24 creatures: Still creatures
  make none.
- **Decision 4's rows.** Row 8 carries the activity step (0.1 ms mean, a recompute up to 0.4 ms),
  proposed. Row 14 carries the render bridge's `PieceCuller` (0.02 ms; up to 0.3 ms on a piece
  change), proposed.
- **Decision 5.** The 1,000 draw calls and 300,000 primitives are counted with culling on and the
  far picture included; the far picture alone at most 32 draw calls and 100,000 primitives;
  `far_forms_max` 16 a place, 20,000 triangles each. Counts, blocking.
- **Decision 6.** A held place is bounded by counts: `place_collision_triangles_max` 1,000,000
  (400 chunks; 0.84 s of chunk builds at the container's median) and `place_pieces_max` 4,096.
  The 5 s load then needs `load_steps_per_slice` 2 or 3, raised only from S4 as written.
- **Decision 12, the textures row.** "of which its textures, 256 MB, 2,000 textures of 128 px" is
  replaced by **`place_textures_max` 192 MiB a held place, as the engine holds them**, counted by
  the bake over the place's world tiles, atlases, prop sheets, sky and the figure sheets of the
  kinds it places. Basis: the art bible's example place at 512 px tiles, about 133 MiB lossless
  (Section 8, 2026-12-14), with about 45 percent room. Lossless under the budget; past it, block
  compression in ADR-0020 Decision 10's order (BPTC a quarter of the size, DXT1 an eighth,
  measured under Compatibility on llvmpipe, V5), in the art director's order, least seen texel
  first: BPTC for far-mass tiles, then for ground, rock, masonry, bark and dressed features, then
  for foliage atlases; DXT1 only for far-mass tiles with no cut-out. Figure sheets, the sky and
  interface pictures are never compressed: a place over budget on figures places fewer kinds. The
  held place's 512 MB share is unchanged. A count, blocking at the bake.
- **The far reach.** The world camera's far is baked per place within ADR-0017's 300 to 4,000 m;
  landmarks at 2 to 5 km are drawn in the far picture, out to `far_reach` 8,000 m (ADR-0020
  Decision 4). S1 records the far picture's draw calls with the world's.
- **Decision 9** gains scene **S2-layers**: a two-floor place, 200 placements, 24 Active hunting;
  row 8 at or under S2's (information until the class runs it).

## Revision (2026-12-14)

The party's worst per frame in ADR-0010 Decision 3 rose from 419 to 718 + 2 a pushing part
(world-queries story 024b; story 024 lead ruling 1: the walker was capped, then the figure revised
once to the capped count, including story 018 ruling 7's unlifted re-sweep). Every figure here
built on 419 is recomputed with 718; the typical figures (5, 29) and the measured times do not
change. Changed in place:

- **Decision 2**, the spiral: the party's bound reads 718, held by `pieces_max` counted across a
  step's walk rounds.
- **Decision 8, Party move row**: bound 3 + 32 x 20 + 3 x 25 = 3 + 640 + 75 = 718 + 2 a pushing part
  (was 3 + 19 x 20 + 2 x 18 = 419).
- **Decision 8, Total row**: bound 1,049 - 29 + 718 = 1,738 + 2 a pushing part (was 1,049 - 29 + 419
  = 1,439). With the ADR-0020 amendment's worst of about 1,073 (the roster's read at 48), which
  governs, the bound is 1,073 - 29 + 718 = 1,762 + 2 a pushing part (it would have been 1,463 with
  419; the amendment named no bound).
- **Decision 8, Whose arithmetic governs**: ADR-0010's worst frame of queries, bound 288 + 48 + 13 +
  718 + 40 + 64 = 1,171 (was 872); its 482 typical-worst is unchanged.
- **Decision 8, named worst frame (e)**: ADR-0010's creature walker row now reads 32 a piece, so
  the blast's bound is 24 x (12 x 32) = 24 x 384 = 9,216 (was 24 x 230 = 5,520, from 12 x 19 = 228).
  **Provisional**: the rows' own arithmetic, until Creature behaviour names the creature walker's
  bound (world-queries story 024 lead ruling 3). No new figure now (lead ruling, 2026-12-14).
- **Decision 8, named worst frame (f)**: 718 x 2 µs = 1.44 ms on the container, x 1.5 = 2.15 ms,
  about 2.2 ms (was 419 x 2 µs = 0.84 ms, x 1.5 = 1.26 ms, about 1.3 ms). That is over 4 x row 7
  (4 x 0.5 = 2.0 ms) by about 0.15 ms. **Lead ruling (2026-12-14)**: (f) gets its own allowance of
  2.2 ms and row 7 is not raised. It is reachable only in 0.1 s frames (the spiral's cap), where
  the frame has already missed, and only with a roof edge at every one of 20 pieces; built-scene
  measures are far below (162 queries with a roof edge at every piece). Times stay proposed and
  advise (Decision 3); the count of 718 blocks.
- **GDD Requirements Addressed, TR-movement-018**: 718 + 2 a pushing part at worst.
- **Review record**: the 419 and 1,439 notes keep their history and name the new figures.

## Amendment 2026-12-14 (b): three container timings ruled

In effect from 2026-12-14. Written by the technical director on three items routed by the leads,
under the owner's standing approval ("I approve everything that leads to these goals",
2026-12-14). Every figure below is the agents' cloud container (Linux, Xeon 2.30 GHz, 4 shared
cores), never the reference class; Decision 3 holds throughout: times stay proposed and advise,
counts block. Where the lines above differ, this amendment governs.

- **Row 3, Heroes and party: the busy frame is a named worst frame (h); the row stays 0.5 ms.**
  Source: heroes-and-party story 023 rulings 7 and 8; `production/qa/evidence/party-busy-frame.md`
  ("Performance pass"). AC-27's frame (one modifier changed on each of 36 bearers in one frame)
  measured 1.557 ms mean (2.209 before the performance pass, 5.986 before story 023). The analyst
  puts GDScript's floor for that frame on this machine at about 0.7 to 0.9 ms; no GDScript change
  reaches 0.5 ms. Ruled:
  - Row 3 stays **0.5 ms as a mean over a scene**, which is what a row is (Decision 4). A typical
    frame changes a handful of bearers, not 36.
  - AC-27's frame is **named worst frame (h)**: all 36 bearers changed in one frame, allowed up to
    4 times row 3, **2.0 ms at the class**. Container 1.557 ms is 2.34 ms at x 1.5, over (h) by
    about 0.34 ms; the analyst's remaining GDScript steps (one pass for flat and percent totals in
    `_work_out_steps`, `held_index` handed from `check_change` to `make_change`, an integer bearer
    key) are worked out at about 1.3 ms container, 1.95 ms at x 1.5, inside (h). Those steps are
    funded as a follow-up story.
  - **Native code is not funded now.** A GDExtension modifier store is the one route to 0.5 ms for
    this frame, but it adds a native toolchain, per-platform binaries and a second language to a
    one-owner hobby project, to win a stress frame. It is reopened, as a new record evaluating the
    GDExtension (ADR-0018 Key Interfaces stay the contract), only if the benchmark on the class
    (Decision 9) shows either (h) over 2.0 ms after the GDScript follow-up, or row 3's mean over
    0.5 ms in S2.
  - The GDD owner is told (Decision 3): AC-27's time half compares the frame with (h)'s 2.0 ms;
    the harness's `BUDGET_MS` names (h), not row 3.
- **Row 8, the activity step: the design changes; no line is raised and `route_reach_max` is not
  lowered.** Source: creature-behaviour story 106 ruling 3 (and story 102 ruling 4). With 256
  placements on a hand-built two-floor place of 128 pieces, over fake creature views: mean 0.175 to
  0.187 ms against 0.1 ms; 96 recompute frames at 1.83 to 1.97 ms mean, 2.35 to 2.60 ms worst,
  against 0.4 ms. A recompute every `activity_interval` (0.25 s) lands in about one frame in 15, so
  a 3 to 4 ms frame at x 1.5 sits in the 95th percentile Decision 2 judges: a named worst frame
  cannot carry it (a named worst frame is never a habit), and a higher line would only hide the
  spike. Lowering `route_reach_max` (150 m) trades away the owner's interconnected, layered places
  to buy time and is the level designer's figure (ADR-0020 Open question 3). Ruled: the recompute
  is sliced over frames and touches only the working set (ADR-0020 amendment 2026-12-14 (b) gives
  the design). The 0.1 ms mean stays; **0.4 ms now bounds the activity step in any one frame**,
  sliced or not. Both proposed. Measured again on the real creature store when it exists.
- **Bake time is not a frame budget and is not this record's.** Source: place-pipeline story 018
  ruling 22. The bake's time budget is ADR-0001's (its amendment 2026-12-14 (d)). This record
  keeps only what a bake changes for the player: the 300,000 primitives a view (Decision 5);
  gate court draws 52,902 triangles for the whole place after the finer sun split, well inside.
- **Named worst frames gain (h)** as above. The letters (a) to (g) are unchanged.

## Amendment 2026-12-14 (c): the activity cut frame, named worst frame (i)

> Superseded in part by Amendment 2026-12-14 (d): the cut is interval frame (1), not named worst
> frame (i), and (i) is withdrawn. The cut's definition, measurement, 1.6 ms ceiling, advisory
> status and reopening triggers below carry over; the frame accounting is (d)'s.

In effect from 2026-12-14. Written by the technical director for creature-behaviour story 110's
lead ruling 6 (at close, 2026-12-14), under the owner's standing approval ("I approve everything
that leads to these goals", 2026-12-14). Every figure below is the agents' cloud container (Linux,
Xeon 2.30 GHz, 4 shared cores), never the reference class; Decision 3 holds: times stay proposed and
advise, counts block. Where the lines above differ, this amendment governs.

- **What it is.** The last frame of an activity job (ADR-0020 amendment 2026-12-14 (b)): the last
  slice's own settling and listing of its pieces' creatures, the working-set copy with the quiet
  test read for every bodied creature (story 110 lead ruling 2), the rank, the wakes and
  `ActivityRules.cut_tiers`, and applying the changes; `track_pieces`, which runs every frame, is
  inside the measured frame. Every other frame of a job is a slice and stays under the activity
  step's 0.4 ms in any one frame (amendment (b), row 8).
- **How often.** Once per activity job: about every `activity_interval` (0.25 s of world time,
  about one frame in 15 at 60), and once after a change of the party's piece or a gate change, a
  restart replacing the running job rather than adding a cut.
- **Measured.** `bash tests/run.sh creature` (`PERF creature_activity`), 256 placements on the
  128-piece two-floor fixture over a fake creature store, `activity_settle_max` 32: 95 cut frames,
  **0.55 ms mean, 0.92 ms worst** (about **0.83 and 1.38 ms at x 1.5**); cut-frame mean 0.50 to
  0.64 ms across the settle sweep, two runs. Per cut: last slice's settling and listing 0.08 ms,
  working-set copy 0.22, rank 0.07, wakes and `cut_tiers` 0.09, applying changes 0.08,
  `track_pieces` 0.046. Slice frames: 99th percentile 0.252 ms, worst 0.284 ms, inside 0.4 ms.
- **Its ceiling: 1.6 ms at the class**, for the activity step in a cut frame. Why:
  - It is **4 times the activity step's 0.4 ms one-frame line**, Decision 4's rule for a named
    worst frame, as (h) is 4 times row 3.
  - It holds the measured worst at x 1.5 (1.38 ms) with **0.22 ms of room, about 16 percent**, and
    the mean at x 1.5 (0.83 ms) with about half the ceiling spare. On the container that is a cut
    frame up to about 1.07 ms.
  - **The frame keeps its budget.** At the measured worst the cut's excess over the 0.4 ms line,
    0.98 ms at x 1.5, sits inside row 14's 1.0 ms reserve; at the ceiling the excess is 1.2 ms, the
    reserve and 0.2 ms of rows running under their budgets (row 8's measured parts leave 0.13 to
    0.46 ms of it at x 1.5, Decision 4). Since a cut lands in about one frame in 15, it is in the
    frames S2's 95th percentile counts (Decision 2), and S2 on the class judges it.
- **Advisory until measured on the reference class** (Decision 3): a proposed time, written
  "container" until the benchmark of Decision 9 runs on a machine of the class or the owner's.
- **Who is told** (Decision 3). The creature behaviour GDD owner. The `PERF creature_activity` line
  compares cut frames with (i)'s 1.6 ms and slice frames with the 0.4 ms line; until a story changes
  it, its "worst frame against 0.4 ms: OVER" reads as the cut frame against the wrong line. No code is
  changed by this amendment.
- **What reopens it**, each a revision here, never a waiver for one story:
  - the re-measure on the real creature store (story 107 AC8, carried to the creature store
    story; story 110 lead ruling 6), where (i) is judged next, putting the cut frame over 1.6 ms at
    x 1.5 (over about 1.07 ms on the container);
  - the benchmark on the class showing a cut frame over 1.6 ms, or S2's 95th percentile over
    16.67 ms with cut frames among its slowest 5 in 100;
  - `activity_interval` lowered below 0.25 s, or `creatures_placed_max` or `place_pieces_max`
    raised, since each makes the cut more frequent or larger.
  When reopened, the first lever is the cut's own work (the working-set copy's quiet reads, which
  story 110 lead ruling 2 keeps at the cut until the core guarantee for Still creatures is built and
  tested), not a higher ceiling.
- **Named worst frames gain (i)** as above. The letters (a) to (h) are unchanged.

## Amendment 2026-12-14 (d): the interval frame, and the activity cut moved there

In effect from 2026-12-14. Written by the technical director on the coordinator's acceptance
(2026-12-14) of the technical director's objection to amendment (c): the cut recurs, so it is not a
rare frame, and naming it (i) stretched Decision 4's rule ("so no step eats the reserve by habit")
and amendment (b)'s line ("a named worst frame is never a habit") over it. Under the owner's
standing approval ("I approve everything that leads to these goals", 2026-12-14). Figures are the
agents' cloud container; Decision 3 holds. Where the lines above differ, this amendment governs.

- **Decision 4 gains the interval frame**, written into Decision 4 in place. An interval frame is a
  frame of one step that recurs at a bounded rate, too often to fall outside the frames the 95th
  percentile counts. Its record states:
  - **its rate bound**, the most often it can land;
  - **its ceiling**, at most 4 times the step's one-frame line in any one of its frames (Decision
    4's one-frame rule, as for a named worst frame);
  - **its charge**: its mean over its own frames, less the step's one-frame line, at x 1.5, taken
    from row 14's 1.0 ms reserve. Interval frames that can land in one frame add their charges, and
    together they fit the reserve. Settings' write, which row 14 already carries, is not one: it
    follows an option change, never play by habit;
  - **its judge**: S2's 95th percentile on the class (Decision 2). Advisory until then.
  Named worst frames stay rare frames; (a) to (h) are unchanged.
- **Interval frame (1): the activity cut**, an activity job's last frame, as amendment (c) defines
  it (the last slice's own settling and listing, the working-set copy with the quiet reads, the
  rank, the wakes and `ActivityRules.cut_tiers`, applying the changes). **Named worst frame (i) is
  withdrawn; the letter is not reused.**
  - **Rate bound.** At most once per job, and a job settling P pieces runs at least
    ceil(P / `activity_settle_max`) frames, the cut being its last. A restart replaces the running
    job, so crossing pieces faster than a job's length gives fewer cuts, not more. On the
    256-placement fixture at settle 32 a job runs 8 frames: **about one frame in 8** while the party
    keeps crossing pieces, about one in 15 on the interval alone (0.25 s at 60). A place whose job is
    one frame can cut every frame its triggers come, but then the cut lists and ranks few pieces.
  - **Ceiling: 1.6 ms at the class**, kept from amendment (c): 4 times the activity step's 0.4 ms
    one-frame line; the measured worst at x 1.5 (1.38 ms) sits under it with 0.22 ms, about 16
    percent.
  - **Charge: 0.43 ms of row 14's 1.0 ms reserve** (mean 0.55 ms container, 0.83 ms at x 1.5, less
    0.4), leaving 0.57 ms. It fits at one frame in 8 as at one in 15: the rate puts the cuts inside
    the 95th percentile, but the charge is per frame. At one frame in 8 the slowest 5 percent of
    frames are about the slowest 40 percent of cuts, so the 95th percentile frame is near the cuts'
    middle, about their mean here (cut means 0.50 to 0.64 ms against a 0.92 ms worst). A single cut
    at the measured worst would charge 0.98 ms, still inside; one at the ceiling would charge
    1.2 ms, which only the cuts' tail can reach and which the 99th percentile's 25 ms room carries.
    The 1.6 ms ceiling therefore stays.
  - **Reopened** by amendment (c)'s triggers, read against this charge as well as the ceiling: the
    re-measure on the real creature store (story 107 AC8, carried to the creature store story) with
    a cut over 1.6 ms or a mean charge over 1.0 ms at x 1.5 (a cut mean over about 0.93 ms
    container); the class's benchmark with a cut over 1.6 ms or S2's 95th percentile over 16.67 ms
    with cuts among its slowest 5 in 100; `activity_interval` lowered, `activity_settle_max` raised,
    or `creatures_placed_max` or `place_pieces_max` raised. The first lever stays the cut's own work.
- **Follow-up, for the producer to make a story** (creature behaviour; no code is changed by this
  amendment): the `PERF creature_activity` line compares cut frames with 0.4 ms, so its "worst frame
  against 0.4 ms: OVER" judges the cut against the wrong line. It should compare cut frames' worst
  with interval frame (1)'s 1.6 ms ceiling and report their mean's charge against row 14's 1.0 ms
  reserve (both at x 1.5), and keep comparing slice frames with 0.4 ms. Advisory, as now.
- **Who is told** (Decision 3): the creature behaviour GDD owner; story 110's lead ruling 6 reads
  "interval frame (1)" where it says "worst frame (i)".
