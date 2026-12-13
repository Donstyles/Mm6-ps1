<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0004 probes (frame order, modes and clocks)

Record: `docs/architecture/adr-0004-frame-order-modes-and-clocks.md`, "Last Verified" (P1 to P10;
there is no P3). Run `godot --headless --path prototypes/adr-probes/adr-0004 --import` once first:
P7 and P10 use the `class_name` helpers in `core/`. Then
`timeout 90 godot --headless --fixed-fps 60 --path prototypes/adr-probes/adr-0004 -s <file>`
(P4, P4b and P9 were run without `--fixed-fps`, as their scripts set their own timing).

| File | What it asks | Command (after `--path`) | Result the record cites |
|---|---|---|---|
| `p1_order.gd` | Order of `_process` among parent, children, siblings; `_input` against `_process` | `-s p1_order.gd` | "`_process` runs by `process_priority`, then tree order, parent first"; input reaches `_input` after every `_process` of the frame |
| `p2_engine_time.gd` | What `time_scale`, `paused`, `process_mode` do; which engine objects move on their own time | `-s p2_engine_time.gd` | "On their own time: default `AnimationPlayer`, unpaused `Tween`, `Timer` ..." |
| `p4_delta.gd` | First frame's delta after a slow start, and delta after a hitch | `-s p4_delta.gd` (no `--fixed-fps`) | "Delta is capped at `max_physics_steps_per_frame / physics_ticks_per_second` (8/60 by default ...)" |
| `p4b_delta.gd` | Delta against real time after hitches, for given step cap and jitter fix | `-s p4b_delta.gd -- 60 0` | "at 60/60 a 0.75 s hitch gave 0.7503, a 2 s one 1.0002" |
| `p5_quit.gd` | What `quit()` does to the frame it is called in; close request with `auto_accept_quit` | `-s p5_quit.gd -- accept_false` (or `accept_true`) | "`quit()` inside `_process` lets that `_process` finish; no later frame runs" |
| `p6_window.gd` | A real X11 window under Xvfb: where close and focus arrive against `_process` | needs Xvfb and `xhelper/xpoke` (see below); `-- true` or `false` | "close and focus loss arrive between `_process` calls ... `APPLICATION_FOCUS_OUT` 16 frames later" |
| `p7_loop.gd` | A prototype of the FrameLoop and clock arithmetic against Game flow AC-07, 08, 15, 23, 27 | `-s p7_loop.gd` | "AC-07, AC-08, AC-15, AC-23, AC-27 pass; ... 25 empty steps cost 13 to 17 us a frame" |
| `p8_set_process.gd` | Does `set_process(false)` before `add_child` survive `_ready` | `-s p8_set_process.gd` | "undone at `_ready` ...; in `_ready` it holds" |
| `p9_hitch_cost.gd` | Frame after a 1 s hitch, cap 60/60, Jolt trimesh bodies and nav regions | `-s p9_hitch_cost.gd -- 60 300 578 60 25` | "next delta 1.000, 60 ticks, cost median 0.22 ms, worst 0.38 ms" |
| `p10_deferred_and_types.gd` | When `call_deferred` from `_process` runs; enum-typed returns, members, signal parameters | `-s p10_deferred_and_types.gd` | "runs after every `_process` of the frame"; "Two `ModeAsker`s with one label are not `is_same`" |

`core/` holds the helper classes P7 and P10 use (`FrameLoop`, `FlowClock`, `ClockView`, `ClockWriter`,
`Deferrer`, `ModeAsker`, ...). `xhelper/xpoke.c` sends the focus change and close request for P6.

**Run from this copy:** `p1_order` (order as cited), `p4_delta`, `p4b_delta` (0.7502 / 1.0002 at 60 0),
`p5_quit` (accept_false: frame finishes, no later frame), `p7_loop` (all ok, `fails: 0`, loop cost
11.46 us a frame on this run, a little under the record's 13 to 17 us, machine noise),
`p8_set_process` (4 / 4 / 0 calls), `p9_hitch_cost` (5 hitches: 60 ticks, delta 1.000, median 0.25 ms,
worst 0.36 ms), `p10`. All matched. `p2` and `p6` not run.

## Not kept

`doc/` (engine class reference), `.godot/`, `*.uid`, `project.godot.bak`, and the compiled
`xhelper/xpoke` binary. Rebuild it with `gcc xhelper/xpoke.c -o xhelper/xpoke -lX11` (not tried from this copy).

## Paths to fix before re-running

None. P6 needs Xvfb, a display and the rebuilt helper; its launch line was not kept in the scratch folder.
