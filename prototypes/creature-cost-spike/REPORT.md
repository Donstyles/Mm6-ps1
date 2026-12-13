<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Creature cost spike: the full report, copied from the session's scratch folder so it is kept. -->

# Creature cost spike: report

Spike `creature-cost-spike`, run 2026-12-13. Feeds ADR-0010 (collision, bodies and navigation) and ADR-0013 (performance budgets): architecture § 19 rows 2, 13, 15, 26 and 27.

Godot 4.7.2 stable (official Linux build), headless, `--fixed-fps 60`, cloud container with 4 shared cores and no GPU. Every run prints its settings at start: `physics=Jolt Physics`, `run_on_separate_thread=false`, `queries/use_enhanced_internal_edge_removal=true` (one comparison run with it false), `navigation/world/map_use_async_iterations=false` and `region_use_async_iterations=false`. All queries are made from `_process` on the main thread.

Prototype: `prototypes/creature-cost-spike/` (run `./run.sh <logdir>` from a copy outside the repository; it prints one summary table). Logs behind this report: `/tmp/claude-0/s/486740622801/scratchpad/spikes/cc-logs/` (`all_1.log`, `all_2.log`, `walk_backface_off.log`, `walk_edge_removal_off.log`); the printed table is `/tmp/claude-0/s/486740622801/scratchpad/spikes/cc-summary.md`.

**Every timing here is from a shared cloud core with no graphics card. Use it to compare choices, not as a budget.** Each timing is taken over 5 rounds (or over every move of a walk) and given as median and worst. The whole suite was run twice; run 2 agrees with run 1 within a few percent on every median (worst cases vary more, as on any shared core).

## The test place

A 3 x 3 block of 64 m cells (x and z from 0 to 192), made through `PhysicsServer3D` as server static bodies, shape first, as § 6.6 decides. **21,912 triangles**: ground 21,600, features 288, parts 24. Each cell is cut into chunks of at most 2,500 triangles (here 800 to 1,600 a chunk): 15 chunk bodies, plus 2 part bodies.

- Rolling ground: a height field turned into triangles, slopes up to about 26 degrees, flat in the middle of the centre cell where the features stand.
- Seams across slopes: the path crosses cell seams where the ground slopes 4.0, 9.1, 13.3 and 18.9 degrees.
- T-junctions: the outer columns use 1.6 m quads and the centre column 3.2 m quads, so the seams x = 64 and x = 128 carry a T-junction at every other vertex (the fine vertex is put exactly on the coarse edge, as a welded bake leaves it). The seams z = 64 and z = 128 match vertex for vertex.
- Features in the centre cell: a ramp at exactly 40 degrees (`max_slope`) up to a 2 m platform, a 1 m wide ledge 10 m long, and a 40 degree ramp down; a ramp at 45 degrees; a flight of 0.4 m risers (`step_height`) up and down; a flight of 0.5 m risers; a 3 m wall with a 1.0 m gap; a second gap closed by a door.
- Parts: a door (1.2 x 2.5 x 0.2 m) and a lift (2 x 0.2 x 2 m) as separate server static bodies, closed boxes.
- Navigation: one mesh per cell per size class, baked from the same triangles with the neighbours' ground inside a border of radius plus one cell (ADR-0001 Decision 15), cell size and height 0.125.

The Creature behaviour GDD names no size classes (rule 23 and ADR-0001 Decision 15 leave them to ADR-0010), so two classes were used, as the brief says: radius 0.4 and 1.0. The 0.4 class turned out not to work across seams (Q5), so the cost runs use **0.375** (0.4 put on the 0.125 grid) and **1.0**.

## Questions

1. Row 2. A party-sized cylinder moved by `cast_motion` and slide over a 524 m scripted path at step lengths 0.02, 0.08 and 0.5 m: snags, tunnels, falls through seams, climbs of what should stop it; the capsule beside it; normals at seams and T-junctions; the cost of one whole move.
2. Row 2. Does `backface_collision` change any count or cost?
3. Row 27. Ground probes for 12, 24 and 48 creatures at `ground_probe_step` spacing, at walking and fastest speeds, at 60 fps and in a 0.1 s frame; a per-creature cap that keeps the total under 0.5 ms here, and what a creature does past it.
4. Row 15. The queries of one think, one by one and together; N creatures thinking in one frame (8 to 96); the same spread over the think interval; how many thinks fit in 1 ms and in 2 ms here.
5. Rows 13 and 26. One navigation map per size class: what 4.7.2 offers, bake time and memory per cell per class, and whether neighbouring cells join so a path crosses cells.
6. Row 13 and 26. `query_path` and `map_get_path` cost for 10, 60 and 150 m, with the post-processing choices; 24 queries in one frame; what a query returns in the frame a region is added.
7. Row 27 (shots). 20 swept shots a frame, as a ray or a thin shape cast.

## How the party's body was moved

The mover (`mover.gd`) follows Party movement rules 9 to 12 as a slide-and-step:

1. One `intersect_shape` start check, with the shape lifted by `step_height` (0.4 m) plus a 1 mm skin.
2. The horizontal move is cut into pieces of at most `ground_probe_step` (0.1 m). For each piece the lifted shape is swept with `cast_motion`; on a hit, `get_rest_info` at the safe place with margin 0.02 gives the normal, and the rest of the piece slides (walls: along the wall; walkable slopes: along the slope, keeping the horizontal length), up to 3 iterations.
3. After each piece one ray down the middle line, from the lifted feet to `step_height` below the old feet, sets the body down. Ground steeper than `max_slope` (40 degrees, exactly 40 walkable) that rises is a wall; no ground at all is a fall.

"pieces" sweeps once a piece. "whole" sweeps the whole move once and then rays every 0.1 m along the slid path. Both were run. Untimed checks after every move: a thinner cylinder (r 0.35, 0.45 to 1.45 m above the feet) must not overlap anything ("tunnel"), and a ray from 30 m above must not find a surface over the feet ("below the surface").

## Answers

| # | Question | Answer | Status | How |
|---|---|---|---|---|
| 1a | Cylinder on level shapes | **Cylinder, "pieces": 0 snags, 0 tunnels, 0 falls, 0 climbs, the door held, at 0.02, 0.08 and 0.5 m steps** (25,857, 6,468 and 1,038 moves). Up and down the 40 degree ramp, along the 1 m ledge, up and down 0.4 m stairs, through the 1.0 m gap, over the lift and across every seam and the two four-cell corners. Stopped at the 45 degree ramp and the 0.5 m stairs with the feet at 0.00 m (no climb) | MEASURED | `walk` suite, both runs |
| 1b | "whole" (one sweep a move) | Same counts except **1 snag at 0.5 m**: at the foot of the 0.4 m stairs the lifted sweep reaches the riser two treads up and the body moves 0.10 of 0.50 m that frame | MEASURED | `walk` suite |
| 1c | Capsule (r 0.4, total height 1.8) | No snags, no falls, no climbs, but **its round bottom rides 0.14 m into the 0.5 m riser**: the body's middle stops 0.26 m from the riser instead of 0.40, so the body overlaps the step (273, 68 and 12 moves flagged at 0.02, 0.08 and 0.5 m). The cylinder never overlapped anything | MEASURED | `walk` suite, inside-geometry log |
| 1d | Normals at seams and T-junctions | Rays exactly on seams, on T-junction vertices and between them: **0 misses** in 380 rays plus 316 on vertices; the normal is the touched triangle's own normal (0.00 degrees off). A cylinder dropped onto a seam and read with `get_rest_info` (margin 0.02): median 0.00 degrees off the facet, worst 1.38 (T-junction seams), 0.89 (matching seams), 1.06 (cell interiors, the control); the capsule at most 0.72. So **seams add no normal error of their own**. During the walk the lifted sweep met 165 contacts, none within 0.5 m of a seam; their normals were (-1,0,0) and (1,0,0) for walls, risers and the door, and (-0.71,0.71,0) for the 45 degree ramp, all right | MEASURED | `seam` suite; contact log |
| 1e | Cost of one whole move | Cylinder, "pieces": **median 4 to 5 µs at 0.02 and 0.08 m (3 queries: start check, one cast that touches nothing, one ray), 16 to 17 µs at 0.5 m (median 11 queries, at most 21)**; worst single move 36 to 773 µs (scheduling spikes on the shared core; most worst values 36 to 160 µs). "whole": 5 µs and 12 µs (7 queries at 0.5 m). Capsule the same within 1 µs | MEASURED | `walk` suite |
| 1f | Cost of each query on this level | Cylinder `cast_motion` lifted clear of everything **0.7 µs**; into a wall (hit) **6.1 µs**; skimming the ground at 1 cm **10.7 µs**; `get_rest_info` at a wall 3.1 µs; `intersect_shape` start check 0.7 µs. Capsule: 0.7, 3.8, 8.7 and 1.9 µs. A ray down 0.8 m 1.7 to 2.4 µs with the GDScript loop, about 1 µs on its own | MEASURED | `QCOST` and `probe` lines |
| 1g | Why a move is this cheap | Lifting the shape by `step_height` keeps the sweep away from the floor, so most casts touch nothing (0.7 µs) where a cast in contact costs 6 to 11 µs. The world-query spike's 24 to 42 µs was for casts meeting a dense trimesh | INFERRED from 1f | comparison |
| 2 | `backface_collision` on | **No count changed and no cost moved** beyond run-to-run noise, for either shape, mode or step (run with it off: identical counts, medians within 1 µs). This path never approaches a face from behind; what back faces stop (casts and rays from behind) was measured by ADR-0001's probes. Query edge removal off also changed no count on this path: the lifted sweep never has the floor within the rest margin, so the wrong-normal case of the world-query spike's Q7 does not arise | MEASURED | `walk_backface_off.log`, `walk_edge_removal_off.log` |
| 3a | Ground probes, rays and time a frame (one ray a piece) | 24 creatures: **60 fps: 24 rays, 0.043 ms (worst 0.08) at 3 and at 6 m/s; 48 rays, 0.082 ms at 12 m/s. 0.1 s frame: 72 rays 0.12 ms at 3 m/s, 144 rays 0.24 ms at 6 m/s, 288 rays 0.48 ms (worst 0.60) at 12 m/s**. 12 creatures: half; 48 creatures: double (576 rays, 0.96 ms, worst 1.38, at 12 m/s in a 0.1 s frame). Full table below | MEASURED | `probe` suite |
| 3b | Two rays a piece (down ray plus step-up ray) | About 1.6 times the cost of one ray from `+creature_step` to `-creature_step` (24 creatures, 12 m/s, 0.1 s: 0.78 against 0.48 ms). One ray from above the step to below it answers both questions | cost MEASURED; that one ray gives the same ground as two INFERRED, not checked | `probe` suite |
| 3c | Per-creature cap under 0.5 ms here | **12 pieces (1.2 m) per creature per frame at 24 awake** (median 0.48 ms, worst 0.58 to 0.84 ms); 25 pieces at 12; 6 at 48. At 24 awake the cap is never reached: `creature_speed_max` (12 m/s) times `max_world_step` (0.1 s) is exactly 1.2 m. At 60 fps no creature needs more than 2 pieces | MEASURED (one ray a piece about 1.7 µs with the loop) | `probe` suite, cap runs |
| 3d | Past the cap | The creature's move that frame ends at its last probed piece, standing on ground that piece found; the rest of the move is dropped (it goes slower in that long frame), never moved over unprobed ground. A push past the cap ends the same way. With 48 awake and the cap at 6, every creature faster than 6 m/s was cut short in a 0.1 s frame (48 of 48) | the rule INFERRED; the count of cut creatures MEASURED | cap run, 48 creatures |
| 4a | Queries of one think | From the GDD: one sight line, eye point to the party's view point (rule 6); nearness and slots from the `MoverRegistry` (rules 8 and 24: game arithmetic, no engine query); at most one path (rule 23); AC-37 caps it at one path and one line a think. Measured: **sight ray 1 µs; four rays (one per hero, the brief's variant) 2 to 3 µs; registry scan over 48 bodies in GDScript 15 µs; path to the party (5 to 25 m) 79 µs median, 143 to 375 worst; the whole think 96 µs median, 165 to 558 worst**. The path is about 80 % of a think | MEASURED | `think` suite |
| 4b | N creatures thinking in one frame | Medians (worst): **8: 0.58 ms (0.71); 16: 1.24 (1.35); 24: 1.94 (2.10); 48: 4.2 (4.8); 96: 9.8 (10.7)** | MEASURED | `think` suite |
| 4c | Spread over `think_interval` (0.2 s = 12 frames at 60 fps) | **8: 1 a frame, 0.07 ms; 16 and 24: 2 a frame, 0.15 to 0.16 ms (worst 0.21 to 0.32); 48: 4 a frame, 0.36 ms (0.50); 96: 8 a frame, 0.81 ms (0.95)** | MEASURED | `think` suite |
| 4d | How many thinks fit | **About 12 thinks in 1 ms and 24 in 2 ms on this machine** (81 µs a think). Spread over the interval, 96 creatures stay under 1 ms. **The real number waits for the reference machine.** The think's own mind logic beyond the registry scan was not built and is not in these figures | MEASURED here; reference NOT MEASURED | `think` suite |
| 5a | Maps per size class in 4.7.2 | `NavigationServer3D.map_create()` per class works; regions join a map with `region_set_map`. **A map has no agent radius**: its `map_set_*` methods are cell size, cell height, edge connection margin, use of edge connections, link radius, up, async iterations and merge rasterizer scale. Radius, height, climb and slope are `NavigationMesh` properties used at bake time. Map cell size and height must equal the mesh's (0.125 here) | MEASURED (class XML method list and use) | `nav` suite; `doctool/doc/classes/NavigationServer3D.xml` |
| 5b | Bake time and memory per cell per class | **Bake about 440 ms per cell per class** (median 441 and 444, worst 463 and 470) with `bake_from_source_geometry_data`, cell size 0.125, on 9 cells of source. **250 polygons and 149 vertices per cell** (r 0.375), 246 and 146 (r 1.0); **3.0 KB** per mesh saved compressed; **about 19 KB of static memory per mesh** held as a resource (0.34 MB for 18). The server's own copy on a map was not measured | MEASURED | `nav` suite |
| 5c | Do neighbouring cells join? | **Yes, when the radius is a whole number of 0.125 cells**: with r 0.375 and r 1.0 every cross-cell path (150 m across both T-junction seams, along z across matching seams, diagonally through the corners, and 10 m across x = 64) reached its target, **with edge connections on or off**. The border vertices of both cells' meshes were the same points (9 of 9 on x = 64). **With r 0.4 the engine warned that `agent_radius`, `agent_height` (1.8) and `border_size` were "ceiled to cell_size voxel units" and the cells did not join: 0 of 4 paths crossed without edge connections, 1 of 4 with them** (default margin 0.25) | MEASURED | `nav` suite; a diagnostic of border vertices |
| 6a | Path cost by length (9-cell map, r 0.375, funnel) | **10 m: 66 µs median (worst 177); 60 m: 95 µs (127); 150 m: 179 µs (304)**. All 50 of 50 paths reached the target at each length | MEASURED | `NAVCOST` lines |
| 6b | Where a short query's time goes | `map_get_closest_point` on the 9-cell map costs 42 µs; the same 10 m path on a one-cell map (250 polygons) costs **8 µs**. So the fixed part of a path's cost grows with the polygons on the map (2,250 here), not with the path's length | MEASURED for two map sizes; the scaling INFERRED | `NAVCOST` lines |
| 6c | Post-processing choices | Cost the same within about 10 % at every length: corridor funnel, edge centred, none, funnel plus `simplify_path`, metadata flags none or all (default 7). Edge centred and none give longer paths (150 m: 178 and 170 m of path against 156 m with the funnel). `map_get_path(map, from, to, optimize)` still exists in 4.7.2 and costs the same as `query_path` | MEASURED | `NAVCOST` lines; class XML |
| 6d | 24 path queries in one frame | **1.75 ms median, 1.98 to 2.77 ms worst** (5 to 25 m paths) | MEASURED | `NAVCOST` line |
| 6e | Query in the frame a region was added | **A fresh map: an empty path, no error. A map already ready, with a neighbour cell added in the call: the old map's path, ending at the border (x = 128.00), 32 m short of the target, no error.** Both answer one frame later with async iterations off. This confirms the threaded-load spike | MEASURED | `NAVREADY` lines |
| 7 | 20 swept shots a frame | **Rays: 0.012 to 0.034 ms a frame** (22 and 80 m/s, 60 fps and 0.1 s frames). **Sphere r 0.15 casts: 0.012 ms when they hit nothing, up to 0.32 ms at 80 m/s in a 0.1 s frame** with 97 % hitting (about 16 µs a hitting cast). At `max_shots` 64: rays 0.04 to 0.11 ms, sphere casts up to 1.04 ms | MEASURED | `shots` suite |

### Ground probes in full (one ray a piece, medians, worst in brackets, ms)

| creatures | 3 m/s, 60 fps | 6 m/s, 60 fps | 12 m/s, 60 fps | 3 m/s, 0.1 s | 6 m/s, 0.1 s | 12 m/s, 0.1 s |
|---|---|---|---|---|---|---|
| 12 | 12 rays, 0.021 (0.048) | 12, 0.021 (0.045) | 24, 0.041 (0.066) | 36, 0.060 (0.099) | 72, 0.119 (0.222) | 144, 0.235 (0.352) |
| 24 | 24, 0.043 (0.080) | 24, 0.043 (0.077) | 48, 0.082 (0.113) | 72, 0.121 (0.263) | 144, 0.240 (0.399) | 288, 0.480 (0.601) |
| 48 | 48, 0.086 (0.129) | 48, 0.087 (0.128) | 96, 0.165 (0.214) | 144, 0.245 (0.373) | 288, 0.494 (0.639) | 576, 0.958 (1.375) |

### Ratios (this machine)

- A ray: about 1 µs alone, 1.5 µs in the world-query spike, 1.7 to 2.4 µs with a GDScript loop around it.
- **One think = about 96 rays** at 1 µs (about 64 at 1.5 µs). **One path on a 9-cell map = about 66 rays** at 1 µs (10 m), 179 rays (150 m); on a one-cell map, 8 rays.
- One party move at walking speed = about 4 rays; at a 0.5 m frame about 16.
- One sphere cast that hits = about 16 rays; one that misses = about 1.

## What ADR-0010 should decide

1. **The party's body is the cylinder** (r 0.4, h 1.8; ruling R96). The capsule rides 0.14 m into a riser over `step_height` (MEASURED), as the world-query spike found it rides step edges; the cylinder had no snag, tunnel, fall or climb on this level at any step length.
2. **Move by lift-and-sweep in pieces**: lift the shape by `step_height` plus a 1 mm skin, cut the move into pieces of at most `ground_probe_step`, one `cast_motion` a piece with up to 3 slide iterations (each adding one `get_rest_info`), one ground ray down the middle line after each piece, rising ground steeper than `max_slope` is a wall. Not one sweep a move: it snagged once at 0.5 m on stairs (MEASURED). Count per move: 3 queries at walking speed, median 11 and at most 21 at a 0.5 m frame; at `walk_speed_max` 9 m/s in a 0.1 s frame (9 pieces) expect about 19 to 37 (INFERRED). § 17's "1 + 4 x 2 + 2" count is too low for long frames and should be restated per piece.
3. **Keep `backface_collision` on and query edge removal on**: neither changed a count or a cost here (MEASURED); their reasons stand from ADR-0001 and the world-query spike. Note that the lifted sweep rarely needs a floor normal at all.
4. **Navigation classes must be whole numbers of the 0.125 cell**: radius, height and border. Make the party-sized class 0.375 (or 0.5), not 0.4; 0.4 is ceiled with a warning and its cells do not join (MEASURED). The bake must fail on a radius or height off the grid, as ADR-0001 already says for cell size. One map per class through `map_create`; async iterations off for maps and regions; keep edge connections on as a safety net (they cost nothing seen here, but they did not rescue the 0.4 class).
5. **Which class a creature paths with**: the smallest class whose radius is at least the creature's (the GDD's 0.3 and 0.35 to 0.375; 0.6 to 1.0 or a 0.625 class). Not measured: whether a 0.6 m creature on the 1.0 map loses passages the design needs (the 1.0 class is closed by the 1.0 m gap, MEASURED: 44 m detour against 8 m).
6. **Readiness**: a cell's navigation answers one frame after its region is added (async off). In the adding frame the caller sees an empty path (fresh map) or the old path stopping at the border (MEASURED). § 6.7's "closed until answered" rule stands, with the iteration-id check of the threaded-load report.
7. **Creature ground probes**: one ray a piece from `creature_step` above to `creature_step` below the old feet; a cap of **12 pieces per creature per frame at 24 awake** (the total stays under 0.5 ms here and no creature at or under `creature_speed_max` is cut at 24); past the cap, the move ends at the last probed piece. If more than 24 may be awake, the cap is `floor(budget / (ray cost x awake))` and fast creatures go slower in long frames.
8. **Shots are rays**, one per shot per step (the Hits GDD's choice): 20 shots cost 0.03 ms or less here. A 0.15 m sphere cast is 1 to 16 times dearer per shot and only matters for a shot grazing a wall.

## What ADR-0013 should decide

1. **Spread thinks over `think_interval`** (rule 3 already says so). Measured here: 24 awake = 2 thinks a frame = 0.16 ms; 96 awake = 8 a frame = 0.81 ms. All 24 in one frame would cost 1.9 ms, over § 17's 1.5 ms for the whole system.
2. **The path is the cost of a think** (about 80 %), and **its fixed part grows with the polygons on the map** (8 µs on one cell, 66 µs on nine). Budget paths per frame, not thinks: § 17's "at most 3 thinks a frame, each one path" is about 0.3 ms here. Set the cap as paths a frame; let a think that cannot have its path this frame keep its last one.
3. **The creature cap**: on this machine 24 awake fits in 0.16 ms of thinking plus 0.04 to 0.48 ms of ground probes. The cap itself waits for the reference machine (and for `instance_uniform_max`, ADR-0002).
4. **Restate the query row of § 17**: a party move is about 3 queries at walking (not 11) but grows by about 2 queries per 0.1 m in a long frame; creature probes are 24 to 288 rays at 24 awake; shots 20 to 64 rays.

## What stays open

- **The reference machine.** Every number here is from a shared cloud core with no GPU. NOT MEASURED there.
- **A real baked place.** The level is generated in the shapes ADR-0001 describes (welded, cut at 64 m, T-junctions, chunks), not exported by ADR-0001's tool. Overhangs, roofs (the lift assumes headroom over the party: no roof on the path), thin walls, water and drops of more than `step_height` on the path were not built.
- **Falls and slides.** The path has no drop and no steep ground walked down, so falling, Sliding and landing were not exercised (0 of each met).
- **Parts in motion.** The door and lift were static. Riding a moving lift and a part that pushes the party (§ 6.6's open items) were not measured.
- **The think's own logic** (minds, slots arithmetic beyond a distance scan, tells): not built; only engine queries and a registry scan are in the think figures.
- **Path query scaling** beyond one and nine cells, `path_search_max_polygons`, `navigation/pathfinding/max_threads`, and `query_path` with a callback (asynchronous): not measured.
- **Server-side navigation memory** per map: only the resource side was measured.
- **One ray against two rays a piece giving the same ground**: cost measured, equivalence not checked.
- **GodotPhysics3D**: not run.

## Reference-machine checklist

Copy `prototypes/creature-cost-spike/` to a folder outside the game project and run `./run.sh out` (needs `godot` 4.7.2 on the PATH; about 40 s here). It prints one table. Check each row against this report:

1. `walk cylinder pieces step 0.02/0.08/0.50`: snags, tunnels, falls 0, climbs none, door passed false. A failure is any non-zero count. Note the "one move" median and worst.
2. `query cost cylinder: ...`: the five per-query costs. Use them to rescale § 17's query row.
3. `probes 24 creatures, 12 m/s, long frame 0.1 s` and `probe cap for 24 creatures`: the cap in pieces that keeps the median under 0.5 ms. If it falls below 12, fast creatures will be cut in long frames on that machine.
4. `24 thinks in one frame`, `24 creatures spread over 12 frames` and `thinks that fit in one frame here`: the number of thinks in 1 ms and 2 ms, for ADR-0013's creature cap.
5. `path 10/60/150 m`, `10 m path, one-cell map against 9-cell map` and `24 path queries in one frame`: the paths a frame budget.
6. `nav seams, class r0.375/r1.0`: 4 of 4 with edge connections on and off; `class r0.4`: fewer than 4 (expected).
7. `navigation readiness`: an empty path and an old path in the adding call; answers after 1 frame.
8. `shots 20 shots ...`: rays and sphere casts a frame.
9. The `TOTAL` lines: 21 pass and 7 fail is the expected result. The 7 FAILs are the capsule walks (6) and the cylinder "whole" walk at 0.5 m (1), which this report expects to fail; any other FAIL is a difference to report.
