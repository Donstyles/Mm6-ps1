<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0008 probes (scene management and area loading)

Record: `docs/architecture/adr-0008-scene-management-and-area-loading.md`, "Last Verified" (P1 to P8 and
the class-map probe Q). All run with Jolt on the main thread, edge removal on, navigation async off
(`project.godot`) and `--fixed-fps 60`:
`timeout 90 godot --headless --fixed-fps 60 --path prototypes/adr-probes/adr-0008 -s <file>`.
Run `--import` once. `lib.gd` is the shared helper. P5, P6 and P8 read `res://data/`, which is generated, see below.

| File | What it asks | Command (after `-s`) | Result the record cites |
|---|---|---|---|
| P1 `p1_swap.gd` | Swap a whole place under PlaceRoot in one frame; what a query sees | `p1_swap.gd` | "Ray hits A's floor, misses after the free, hits B's after the add; 165 us" |
| P2 `p2_free.gd` | `queue_free` against `free` for a whole place; body, region, shape leaks | `p2_free.gd` (arguments `--hold`, `--leak`, `--drop-shape`) | "Queue-freed node body still answers in the same call; `free` removes it at once" |
| P3 (in `p2_free.gd`) | Leaks at exit | `p2_free.gd -- --leak`, `-- --leak --drop-shape` | "signal 11 crash, 3 of 3" |
| P4 `p4_order.gd` | Order of `_enter_tree`, `_ready`, `_exit_tree`, predelete | `p4_order.gd` | "`_ready` and `_exit_tree` children first" |
| P5 `p5_gen.gd`, `p5_harness.gd` | Hand-stepped harness loading a place; threaded against synchronous | `p5_gen.gd` first, then `p5_harness.gd` | "Threaded files arrived at stepped frames 30, 36, 42; synchronous at frame 1" |
| P6 `p6_exit.gd` | Quit with threaded requests in flight | `p6_exit.gd` (needs generated data) | "No crash, 3 of 3; a `4 ObjectDB instances` warning" |
| P7 `p7_quit.gd` | At quit, a node holding a body, shape and region | `p7_quit.gd`, and `-- --tidy` | "Not freed: two leak lines, no crash. Freed in `_exit_tree`: clean" |
| P8 `p8_begin.gd` | Cost of 200 `load_threaded_request` calls; progress | `p8_begin.gd` (needs `data/big`, not regenerable here) | "386, 403, 436 us" |
| Q `review/q.gd` | The reviewer's class-map probe: id of a map never made active, active and empty | `--path .../adr-0008/review -s q.gd` | "Active, empty or with an empty region: 0, then 1 at the second physics tick" |

**Run from this copy:** P1 (ray y 0 then miss then 5; 179 us), P4 (order as cited), P5 (after `p5_gen.gd`: sync
files all in at stepped frame 1; threaded 21 slices; cache empty after the task is dropped), P6 (4 statuses, a
`4 ObjectDB instances` warning, no crash), P7 (two leak lines, no crash), Q (0 for the inactive map;
1 for empty ones). P2 and P3 (`p2_free.gd`; `-- --leak` crashes with signal 11, `-- --leak --drop-shape` prints the two leak lines, no crash) also matched. P8 not run.

## Not kept

`data/` (16 MB, generated), `out*.txt` (earlier output), `.godot/`, `*.uid`. `data/place_a/` is made by
`p5_gen.gd` (about 0.6 MB; delete it after use). `data/big/` (25 cells, `c0` to `c24`, each with `cell.scn`,
`collision_0..3.res`, `nav_small/large/huge.res`) was made by a script that was not kept, so P8 cannot be run from
this copy until a copy of `place_a`'s files is laid out under those names.

## Paths to fix before re-running

None.
