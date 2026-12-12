<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Threaded load spike

Throwaway engine spike (Godot 4.7.2, Jolt, GDScript) for ADR-0008 (scene management and area loading) and ADR-0010 (navigation). Nothing in this folder is to be moved into the game; nothing outside it references it. The `.gdignore` keeps the game project from importing it.

## What it asked

1. `ResourceLoader.load_threaded_request` / `load_threaded_get_status` / `load_threaded_get`: signatures, and whether progress moves in steps a bar can show, with and without `use_sub_threads`.
2. With the loop at 60 frames a second, the main-thread cost of a cell arriving: get, instantiate, enter the tree; where the Jolt trimesh is built; a `StaticBody3D` in a packed scene against a body made through `PhysicsServer3D`.
3. Whether that cost can be moved off the main thread or cut into slices, and the best order.
4. Unload cost, and whether resources leave memory (cache modes).
5. Missing, truncated and wrong-type files; abandoning a load; requests nobody collects.
6. When a navigation region added in `_process` answers path queries (node and server; one and two cells; before it is ready; after it is freed).
7. A 9-cell place loaded behind Loading, one bounded slice a frame, with progress.

## How to run

```
./run.sh /path/to/logdir     # generates ./data (about 50 MB), then every suite; about 90 s
timeout 600 godot --headless --path . -s res://gen.gd                       # test data only
timeout 600 godot --headless --path . -s res://main.gd -- --suite=q3 --paced
```

Suites (`--suite=`): `data` (checks the generated data), `q1` (progress polled once a frame), `q1b` (progress polled every 50 µs, measurement only), `q2`, `q3`, `q4`, `q5` (`fail.gd`), `q6` (`nav.gd`, takes `--tps=`), `q7` (`place.gd`). `--paced` sets `Engine.max_fps = 60` (a real 60 frames a second); without it, run with `--fixed-fps N`. `run.sh` writes and then deletes a temporary `override.cfg` for the runs with synchronous navigation. Output lines start with `ENGINE|`, `DATA|`, `Q1|`, `Q1B|`, `Q2|`, `Q3W|`, `Q4|`, `Q5|`, `Q6|`, `Q7|`, `STAT|` (median, worst and every value).

Files: `gen.gd` (test data: nine 30,000-triangle cells and one four times larger, each as `cell.scn` + separate `.res` files and as one `full.scn`), `main.gd` (runner, helpers, Q1 to Q4), `fail.gd` (Q5), `nav.gd` (Q6), `place.gd` (Q7), `run.sh`, `project.godot` (Jolt set explicitly, physics on the main thread, query edge removal on).

## What it measured (cloud container, 4 cores, no GPU; for comparison, not budgets)

- A cell's files load on the loader thread in 0.3 to 2 ms (large cell 3 to 5 ms) from a warm disk cache; the main thread sees nothing of it. Progress has steps inside a file but every file finished within one frame, so a place bar must count files done and steps done.
- `use_sub_threads` leaves every external dependency in the cache for good after the scene is collected and dropped. Use it off.
- The Jolt trimesh is built on the main thread when a body holding the shape first enters a space: 7.7 ms for 10,000 triangles, 35 ms for 40,000. The build is kept on the shape. Building chunks of about 2,500 triangles in a scratch space, one a frame, then moving the bodies to the world (0.01 ms each) gave a worst slice of 3.3 to 3.5 ms. A build on a worker thread was not kept in 13 of 100 tries; rejected.
- Unload in one call: 0.07 to 0.22 ms. Resources leave memory once every reference is dropped.
- A failed load is `FAILED` at the first poll, prints an engine error, never crashes; `load_threaded_get` returns null. The type hint is not checked. There is no cancel; a request nobody collects keeps its resource in memory, and every request needs its own get.
- Navigation never answers in the call a region is added. Async iterations on (the default): 2 to 4 frames paced, wall-time dependent. Off (map and region): the next physics tick, every time; `map_force_update` then answers in the same call but is deprecated. A freed region was still used for 1 to 2 frames.
- A 9-cell place, chunked, one step a frame: 74 to 77 frames, 1.2 s, monotonic progress, worst slice 6.7 to 8.9 ms; with a 4 ms budget a slice, 15 to 18 frames, 0.25 s.

## What it could not measure here

Mesh and texture upload and material compile on a real renderer (headless uploads nothing), a cold or slow disk, the owner's machine. The report gives the manual check for a real machine.

## Status

Concluded 2026-12-12. Full report for ADR-0008 kept outside the repository by the studio (threaded-load report).
