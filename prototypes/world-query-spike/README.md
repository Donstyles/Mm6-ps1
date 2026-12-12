<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# World query spike

Throwaway engine spike (Godot 4.7.2, Jolt, GDScript). Not for production; nothing outside this folder references it.

## Hypothesis

The game moves the party and creatures itself in `FrameLoop._process` and only asks the physics server questions (rays, shape casts) about static level geometry loaded cell by cell. An earlier record says a ray sees a newly added body only one physics tick after it is added. Hypothesis under test: with Jolt, the query side of the physics server reflects added, moved and removed bodies at a well-defined point that can be measured in process frames and physics ticks, and the game can query from `_process` (and without stepping physics at all) safely and cheaply.

## How to run

```
./run.sh /path/to/logdir        # every suite, about 30 s; logs one file per run
timeout 120 godot --headless --path . --fixed-fps 60 -- --suite=timing --tps=60
timeout 120 godot --headless --path . --fixed-fps 60 -s res://q6_tree.gd
```

Suites (`--suite=`): `timing` (Q1 to Q4), `q5`, `space` with `--space=world_inactive|server_inactive|second_space` (Q9), `cast` (Q7), `cost` (Q8); `q6_tree.gd` is Q6. `run.sh` writes and then deletes a temporary `override.cfg` for the separate-thread, query-edge-removal and GodotPhysics3D runs. Output lines start with `ENGINE|`, `TICKS|`, `EXP|`, `Q5RES|`, `Q6...|`, `CASE|`, `SLIDE|`, `COST|`.

Files: `main.gd` (runner, Q1 to Q5, Q9), `lib.gd` (builders and probes), `cast.gd` (Q7), `cost.gd` (Q8), `q6_tree.gd` + `q6_scene.tscn` (Q6), `main.tscn`, `project.godot` (Jolt set explicitly).

## Status

Concluded 2026-12-12. Full report with the rules for the game: kept outside the repository by the studio (world-query report for ADR-0004).

## Findings

### Answers

**Q1 New static body.** With Jolt and physics on the main thread, a StaticBody3D (box or 1,152-triangle trimesh), added in `_process` as a node or through the server, in either order of shape and body, is hit by a ray and a shape query in the same `_process` call, right after `add_child`, at every frame rate tried; no tick is needed. With physics on a separate thread it is first visible in the next `_physics_process`, before any step; the earlier record's "one tick late" matches GodotPhysics3D when the shape is added after the body enters the space, not Jolt.

**Q2 Moved body.** A server static body moved with `body_set_state(TRANSFORM)` is seen at the new place in the same call; a StaticBody3D node moved with `global_position` is seen at the next transform flush (the next physics or process callback, no step needed) or at once after `force_update_transform()`; kinematic bodies (AnimatableBody3D with sync on or off, server kinematic) are seen only after one physics step. No probe ever saw the body at both places or at neither.

**Q3 Removed body.** `free()`, `remove_child()`, `CollisionShape3D.disabled`, layer changes, `process_mode` DISABLED, `free_rid`, `body_set_shape_disabled`, `body_set_collision_layer`, `body_set_space(RID())` and `body_remove_shape` take effect in the same call; `queue_free()` takes effect when the node is deleted at the end of the frame, so from the next callback on, with no step needed.

**Q4 Forcing.** For Jolt on the main thread there is nothing to force except a StaticBody3D node's move, and `force_update_transform()` or `body_set_state` on its RID does that; nothing makes a kinematic body's move visible before a step, and `space_step`, `flush_queries` and `sync` are not exposed. A separate physics thread makes things worse.

**Q5 Where the query is made.** On the main thread a query from `_process` is always allowed (no errors in 300 queries) and gives the same answer as `_physics_process` of the same frame. With `run_on_separate_thread` every `_process` query fails ("Space state is inaccessible right now"), and a state object cached from `_physics_process` works only racily (in three runs 1 to 67 in 100 queries failed with "must not be called while the physics space is being stepped").

**Q6 Headless and tests.** With `-s` and `--fixed-fps 60` there is exactly one physics tick per process frame from the first frame on, and the tick runs before the frame's `_process`; without `--fixed-fps` the count depends on wall time (1,0,0,1,0 for frames 1 to 5). Bodies in a scene file or added in `_init`, `_initialize` or a `_ready` are not in the tree during `_initialize`, and are all queryable at the first callback (tick 1's `_physics_process`, before any step), so the earlier probe is confirmed for all of these cases; a trimesh added while the tree runs needs no await at all.

**Q7 Shape casts.** Against single-sided trimesh, `cast_motion` gave the expected safe and unsafe fractions for floor, wall, step, edges, inner corner and a 100 m motion (no tunnelling) for cylinder, capsule and box; a shape that starts overlapping is not stopped (1.0), and a cast from behind a single-sided wall passes through. Sliding 20 m in 0.08 m steps the cylinder and the box had no step under 1 at any clearance (including 0) across cell seams; the capsule snagged (1, 16 and 112 of 250 steps) at clearance 0 only. The normal from `get_rest_info` is the touched triangle's face normal and can be wrong (the floor or step top instead of the step side) unless `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal` is on, which fixed every wrong normal measured.

**Q8 Cost.** A ray costs about 1.5 µs whatever the trimesh size (2k to 100k triangles), a cylinder cast 24 to 42 µs (growing with triangle count), a capsule cast 22 µs and a box cast 17 µs at 20k triangles; a radius-10 sphere `intersect_shape` costs 0.6 µs with nothing about, 33 µs with 50 small bodies and 137 µs with 200, roughly in proportion to the bodies it returns. Figures are from a GPU-less cloud container and are for relative size only.

**Q9 Second space / no simulation.** With the world space set inactive, with the whole server set inactive, or in a second space that was never activated, all static adds, moves (server static or node) and removals are visible exactly as with simulation on (same call, or next callback for node moves and `queue_free`); only kinematic moves never apply. At 1 physics tick per second static queries also behaved identically, so the game can query a space it never steps.

## Findings tables

### How to read the timing tables

Each change is made in `_process` of a runner node (process and physics priority -1000, so it runs first) on frame N. The runner then probes, with a ray straight down through the spot (5 m above to 5 m below) and a 0.3 m sphere `intersect_shape`, in every later `_physics_process` and `_process` call until at least 4 frames and 4 physics steps have passed. The cell gives the first probe from which the answer stayed at its final value:

- `same call`: right after the change, in the same `_process` call (`after force`: after the extra call named in the row).
- `_physics_process f+N sK`: in a physics callback that runs within process frame N+N (before that frame's `_process`), after K physics steps have completed since the change. The step of a tick runs after its `_physics_process`, so `s0` there means no step has run yet.
- `_process f+N sK`: in `_process` of frame N+N, after K completed steps.
- Columns are display rate / physics rate, set with `--fixed-fps` and `Engine.physics_ticks_per_second`. 60/60 is one tick per frame; 240/60 one tick every 4 frames; 20/60 three ticks per frame; 60/1 one tick every 60 frames. MT is `physics/3d/run_on_separate_thread=true`. Jolt everywhere except the GodotPhysics column (comparison only).
- In MT columns queries from `_process` always fail (Q5), so MT cells use only the `_physics_process` probes.

Measured ticks per process frame over the first 12 frames: 60/60 `[1,1,1,...]`; 240/60 `[0,1,0,0,0,1,0,0,0,1,0,0]`; 20/60 `[2,3,3,3,...]`; 60/1 all 0 (same with MT).

### Q1 A new static body (trimesh: 2 m patch of 1,152 triangles; box: 1 m)

`shape_first`: the shape (CollisionShape3D, or `body_add_shape`) is added before the body enters the space. `body_first`: the body enters the space first and the shape is added after it, in the same call.

| added in `_process` | 60/60 | 240/60 | 20/60 | 60/1 | MT 60/60, 240/60, 20/60 | GodotPhysics 60/60 |
|---|---|---|---|---|---|---|
| node StaticBody3D + box, shape_first | same call | same call | same call | same call | _physics_process f+1 s0 | same call |
| server body + box, shape_first | same call | same call | same call | same call | _physics_process f+1 s0 | same call |
| node StaticBody3D + box, body_first | same call | same call | same call | same call | _physics_process f+1 s0 | _physics_process f+1 s0 |
| server body + box, body_first | same call | same call | same call | same call | _physics_process f+1 s0 | _process f+1 s1 (one step) |
| node StaticBody3D + trimesh, shape_first | same call | same call | same call | same call | _physics_process f+1 s0 | same call |
| server body + trimesh, shape_first | same call | same call | same call | same call | _physics_process f+1 s0 | same call |
| node StaticBody3D + trimesh, body_first | same call | same call | same call | same call | _physics_process f+1 s0 | _physics_process f+1 s0 |
| server body + trimesh, body_first | same call | same call | same call | same call | _physics_process f+1 s0 | _process f+1 s1 (one step) |

Ray and shape query always agreed. In MT "f+1 s0" is the first physics callback after the change; at 240/60 that can be up to 4 process frames later.

### Q2 A moved body (box moved 3 m in `_process`)

| moved in `_process` | 60/60 | 240/60 | 20/60 | 60/1 | MT 60/60 | MT 240/60 | MT 20/60 |
|---|---|---|---|---|---|---|---|
| StaticBody3D node, `global_position =` | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 | _physics_process f+1 s0 | _physics_process f+1 s0 |
| AnimatableBody3D, sync_to_physics on | _physics_process f+2 s1 | _physics_process f+8 s1 | _physics_process f+1 s1 | _physics_process f+120 s1 | _physics_process f+2 s1 | _physics_process f+8 s1 | _physics_process f+1 s1 |
| AnimatableBody3D, sync_to_physics off | _process f+1 s1 | _process f+4 s1 | _physics_process f+1 s1 | _process f+60 s1 | _physics_process f+2 s1 | _physics_process f+8 s1 | _physics_process f+1 s1 |
| server static body, `body_set_state(TRANSFORM)` | same call | same call | same call | same call | _physics_process f+1 s0 | _physics_process f+1 s0 | _physics_process f+1 s0 |
| server kinematic body, `body_set_state(TRANSFORM)` | _process f+1 s1 | _process f+4 s1 | _physics_process f+1 s1 | _process f+60 s1 | _physics_process f+2 s1 | _physics_process f+8 s1 | _physics_process f+1 s1 |

Old and new place were never both hit, and never both missed, in any main-thread run. A StaticBody3D node is late only because its transform reaches the server at the next transform flush (start of the next physics tick or process frame, whichever comes first). A kinematic body moves only during a step. With sync_to_physics on, the node itself snaps back to the old place (`global_position` reads the old value) until the step moves it. GodotPhysics3D gave the same Q2 and Q3 results as Jolt at 60/60.

### Q3 A removed or disabled body

| change in `_process` | 60/60 | 240/60 | 20/60 | 60/1 | MT (all three rates) |
|---|---|---|---|---|---|
| node box `queue_free()` | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 |
| node trimesh `queue_free()` | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 | _process f+1 s0 | _physics_process f+1 s0 |
| node `free()` | same call | same call | same call | same call | _physics_process f+1 s0 |
| `remove_child()` | same call | same call | same call | same call | _physics_process f+1 s0 |
| `CollisionShape3D.disabled = true` (box and trimesh) | same call | same call | same call | same call | _physics_process f+1 s0 |
| `collision_layer = 2` (query mask 1) | same call | same call | same call | same call | _physics_process f+1 s0 |
| `process_mode = DISABLED` (disable_mode REMOVE) | same call | same call | same call | same call | _physics_process f+1 s0 |
| `PhysicsServer3D.free_rid` | same call | same call | same call | same call | _physics_process f+1 s0 |
| `body_set_shape_disabled` (box and trimesh) | same call | same call | same call | same call | _physics_process f+1 s0 |
| `body_set_collision_layer(2)` | same call | same call | same call | same call | _physics_process f+1 s0 |
| `body_set_space(RID())` | same call | same call | same call | same call | _physics_process f+1 s0 |
| `body_remove_shape` | same call | same call | same call | same call | _physics_process f+1 s0 |

### Q4 Forcing a change to be visible in the same call

| attempt | result |
|---|---|
| nothing (Jolt, main thread) | adds, removals, server static moves: already visible in the same call; nothing to force |
| `force_update_transform()` after moving a StaticBody3D node | works: same call |
| `PhysicsServer3D.body_set_state(rid, TRANSFORM, t)` on a StaticBody3D node's RID | works: same call |
| a server static body instead of a node | works: same call |
| `force_update_transform()` on an AnimatableBody3D with sync_to_physics on | does not work (one step, as without it) |
| `body_set_state` with the node's transform on an AnimatableBody3D with sync on | does not work, and cancelled the move: the node had already reset its own transform to the old place |
| anything for a kinematic body | does not work: it moves only in a step; toggling it to static and back lost the move entirely |
| `PhysicsServer3D.set_active(false/true)`, `space_set_active` toggle, `body_set_space` out and in, mode toggle, `body_set_shape` again, `body_set_shape_transform`, layer toggle, `remove_child` + `add_child` | no effect on Jolt (already immediate). On GodotPhysics3D, for a body_first add: re-adding to the space, `body_set_state`, `force_update_transform`, the layer toggle and `remove_child`+`add_child` made it visible at once; the rest did not |
| `PhysicsServer3D.space_step`, `flush_queries`, `sync`, `step` | not exposed: absent from the 4.7.2 class reference (`godot --doctool`); `PhysicsServer3D` exposes `set_active`, `space_set_active`, `space_get_direct_state` only |
| `PhysicsServer3D.space_get_direct_state(space)` instead of `get_world_3d().direct_space_state` | same results (the probes in this spike use it) |
| physics on a separate thread | worse: nothing is visible to `_process` at all; changes appear in the next `_physics_process` |

### Q5 Where the query is made (box in the scene file, 60/60)

| setup | from `_process`, fresh state each call | from `_process`, state cached in `_physics_process` | from `_physics_process` |
|---|---|---|---|
| main thread (default) | 101/101 hit, no errors | 100/100 hit, no errors | 201/201 hit |
| separate thread | 0/101: `space_get_direct_state` returns null and prints "Space state is inaccessible right now, wait for iteration or physics process notification." every call | rays 98, 99 and 99/100, shapes 96, 100 and 33/100 (three runs); each miss printed "intersect_ray (or intersect_shape) must not be called while the physics space is being stepped." This is a data race | 201/201 hit |

On the main thread every timeline above gave the same answer in `_process` as in `_physics_process` of the same frame, apart from the flush and `queue_free` cases, which show up in the next callback of either kind.

### Q6 Headless runs driven by a SceneTree script (`-s`)

| measurement | `--fixed-fps 60` | no `--fixed-fps` | `--fixed-fps 60`, separate thread |
|---|---|---|---|
| ticks run before `_process` of frames 1..5 (cumulative) | 1, 2, 3, 4, 5 | 1, 1, 1, 2, 2 (wall-clock dependent) | 1, 2, 3, 4, 5 |
| `root.is_inside_tree()` inside `_initialize` | false | false | false |
| ray in `_initialize` at bodies added in `_init` or `_initialize` | miss (not in the tree yet) | miss | state null |
| first probe that hits, for each of: scene file instanced in `_init`; scene file instanced in `_initialize`; code body added in `_init`; in `_initialize`; in a node's `_ready` (box and trimesh each, 10 bodies) | all ten: `_physics_process` of tick 1, before any step and before frame 1's `_process` | same | same |
| trimesh added while running (shape after body), probed at once | hit | hit | miss (state null in `_process`) |
| ... after `await process_frame` from the SceneTree's `_process` | hit (it resumed in the same frame, 0 ticks later) | hit | miss (state null) |
| ... after `await physics_frame` | hit (1 tick) | hit | hit |
| ... after `await physics_frame` twice | hit | hit | hit |

### Q7 Shape casts against trimesh (single-sided, 0.5 m quads)

Level: floor of four 20 m cells (separate bodies, 12,800 triangles), a wall, a 0.3 m step block, an inner corner. Party cylinder r0.4 h1.8, capsule r0.4 h1.8, box 0.8 x 1.8 x 0.8. Normal columns: `get_rest_info` at the unsafe transform, and at the safe transform with `margin = 0.02`. Last column: the same two with `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal=true` (default false); fractions were identical with it on.

| case (expected) | shape | safe | unsafe | normal at unsafe | normal at safe, margin 0.02 | both, edge removal on |
|---|---|---|---|---|---|---|
| drop 0.5 m onto floor (0.5, up) | cylinder, box | 0.4980 | 0.5000 | empty (touching, no overlap) | (0,1,0) | same |
| | capsule | 0.4980 | 0.5000 | (0,1,0) | (0,1,0) | same |
| drop onto the corner of four cells (0.5, up) | all three | 0.4980 | 0.5000 | as above | (0,1,0) | same |
| into wall from 1.6 m (0.8, (-1,0,0)) | all three | 0.7998 | 0.8013 | (-1,0,0) | (-1,0,0) | same |
| into wall from behind (single-sided: 1.0) | all three | 1.0 | 1.0 | - | - | same |
| 100 m motion into wall (0.046) | all three | 0.0460 | 0.0460 | (-1,0,0) | (-1,0,0) | same |
| starts overlapping the wall | all three | 1.0 | 1.0 | - | - | same; `intersect_shape` at the start finds 3 to 4 bodies |
| into 0.3 m step side, 1 cm above floor (0.8, (-1,0,0)) | cylinder | 0.7998 | 0.8013 | (-1,0,0) | (0,1,0), the floor | (-1,0,0) / (-1,0,0) |
| | capsule (true contact normal (-0.96,0.275,0) at 0.8077) | 0.8071 | 0.8086 | (0,1,0) | (0,1,0) | (-0.96,0.28,0) / (-0.96,0.27,0) |
| | box | 0.7998 | 0.8013 | (0,1,0) | (0,1,0) | (-1,0,0) / (-1,0,0) |
| over the step edge 5 mm above its top (1.0) | all three | 1.0 | 1.0 | - | - | same |
| along the step top and off the far edge (1.0) | all three | 1.0 | 1.0 | - | - | same |
| drop half over the step edge (0.4, up) | all three | 0.3984 | 0.4004 | (0,1,0) | (0,1,0) | same |
| diagonal into inner corner (0.8) | all three | 0.7998 | 0.8005 | (0,0,1), one wall only | (0,0,1) | same |
| along a wall 1 cm off it (1.0) | all three | 1.0 | 1.0 | - | - | same |

Slide: 250 steps of 0.08 m (20 m), each step its own `cast_motion` from the planned position, bottom of the shape at the given clearance above the flat floor. Steps with safe fraction under 1:

| shape | clearance | along x across cell seam x=0 (z=-2.5) | along x on cell seam z=0 | diagonal (1,0,0.1) |
|---|---|---|---|---|
| cylinder | 0, 0.001, 0.01, 0.04 m | 0 / 250 | 0 / 250 | 0 / 250 |
| capsule | 0 m | 1 / 250 (x=-0.04, at the seam, safe 0.484) | 16 / 250 (e.g. x=-17.56 safe 0.734; x=-14.12 safe 0.000) | 112 / 250 (safe 0.28 to 0.87, normal up or empty) |
| capsule | 0.001, 0.01, 0.04 m | 0 / 250 | 0 / 250 | 0 / 250 |
| box | 0, 0.001, 0.01, 0.04 m | 0 / 250 | 0 / 250 | 0 / 250 |

Query edge removal on did not change any slide count. The repository's engine reference (`docs/engine-reference/godot/`) has no note on Jolt cylinder shapes; the above is what was observed.

### Q8 Cost per query from `_process` (cloud container, 4 cores, no GPU: relative size only)

10,000 queries per run, 5 runs, median of the per-run mean; the 5 runs were within 3% of each other. Trimesh: 20 m square grid with a small height wobble. Rays: random, slanted, 6 m long, all hit. Casts: from 0.3 m above the surface, motion (0.3,-0.6,0.2), all hit. GDScript loop overhead without a query: 0.11 µs.

| query | 2,048 tris | 20,000 tris | 100,352 tris |
|---|---|---|---|
| ray `intersect_ray` | 1.45 µs | 1.61 µs | 1.66 µs |
| cylinder `cast_motion` | 23.6 µs | 30.0 µs | 41.6 µs |
| capsule `cast_motion` | | 22.0 µs | |
| box `cast_motion` | | 17.2 µs | |

| query | 0 bodies | 50 bodies (27 inside) | 200 bodies (114 inside) |
|---|---|---|---|
| `intersect_shape` sphere r10, `max_results` 512, 0.5 m static boxes scattered within 12 m | 0.56 µs | 32.5 µs | 136.6 µs |

### Q9 Queries with simulation switched off (60/60, switched off on frame 3)

| change in `_process` | world space `space_set_active(false)` | `PhysicsServer3D.set_active(false)` | second space from `space_create()`, never activated, queried via `space_get_direct_state` |
|---|---|---|---|
| add box or trimesh, node or server, either order | same call | same call | same call (server bodies only) |
| move StaticBody3D node | next callback, no step | next callback | n/a |
| move server static body | same call | same call | same call |
| move server kinematic body | never | never | never |
| node `queue_free` | next callback | next callback | n/a |
| `CollisionShape3D.disabled`, `free_rid`, `body_set_shape_disabled` | same call | same call | same call |

## Not measured

- The project owner's own machine, a GPU build, and Windows or macOS: only the cloud container was available. Timing results are about engine call order and should not depend on the machine; the Q8 figures do.
- A gdUnit4 test run itself: the addon is not in the prototype. Q6 emulates a runner with a SceneTree script and awaits from its `_process`; gdUnit resumes tests from its own callbacks, so the exact `await process_frame` resume point there was not measured.
- Level trimeshes exported from a real level: Q7 used generated flat grids, walls and a box step. Sloped floors, non-manifold seams and T-junctions were not built.
- Physics interpolation and `Engine.time_scale`: left at defaults.
- MT probes from `_process` cannot be made (Q5), so MT timing is reported from `_physics_process` only.
- `PhysicsServer3D.get_class()` returns `PhysicsServer3D`, not the engine's class, so "Jolt active" is shown by the setting, the `modules/jolt_physics` error locations and the different behaviour from the GodotPhysics3D run, not by a class name.

## What this means for the game

**(a) Static geometry of a newly loaded cell. MEASURED.** Keep `physics/3d/run_on_separate_thread` off (the default). Add the cell's trimesh bodies in `FrameLoop._process` and query them in the same call: with Jolt on the main thread they are visible at once, by node or by server, in either order, at any frame rate, and removing them is also immediate (use `free()`, `remove_child()` or `free_rid`, not `queue_free()`, if the same frame must stop seeing them). Add the shape before the body enters the space anyway: it is equally fast on Jolt and is the only order that is also immediate on GodotPhysics3D (MEASURED in the comparison run).

**(b) Movers. MEASURED timings, INFERRED recommendation.** Keep movers in the game's own registry and test party against creature with the game's own cylinder maths; give them engine bodies only if something must find them with engine rays (for example line of sight that must stop at a creature). If they do get bodies, make them server static bodies (or StaticBody3D nodes) and move them with `PhysicsServer3D.body_set_state(rid, BODY_STATE_TRANSFORM, t)`, which is seen in the same call. Never use AnimatableBody3D or kinematic bodies for them (one physics step late, and with sync_to_physics the node jumps back), and never move a StaticBody3D node through its transform without `force_update_transform()`. Overlap queries against many small bodies cost roughly 1 µs per body returned (MEASURED), which is a further reason not to put every mover in the space.

**(c) What a headless test must await. MEASURED.** With `--fixed-fps 60` there is one tick per frame from frame 1. Bodies created while the tree is running need no await: query right after adding them. Bodies created in a SceneTree script's `_init` or `_initialize` are not in the tree until after `_initialize`, so the test must let the first frame start before querying them (measured: all are hit in tick 1's `_physics_process`, before any step; one `await physics_frame` reaches that point). Always pass `--fixed-fps` (without it the tick count per frame depends on wall time) and never enable the separate physics thread in tests (queries from `_process` and from `await process_frame` then fail with a null state).

**(d) Shape for the party's sweep. MEASURED for this geometry, INFERRED for real levels.** Use the cylinder r0.4 h1.8 with `cast_motion`: its fractions were right at floor, wall, step, step edges, inner corner and a 100 m motion, and it had no false stop in 3,000 slide steps across cell seams even at zero clearance, where the capsule snagged; the capsule also rides over step edges on its round bottom (stops at 0.807 instead of 0.8). Keep a small skin (1 mm or more) above the floor, and turn on `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal`, because without it `get_rest_info` returned the floor or step-top normal instead of the step side. Take the normal from `get_rest_info` at the safe transform with `margin` about 0.02, knowing it reports one contact only (one wall in an inner corner, and the floor when the floor is within the margin), and check for a starting overlap with `intersect_shape`, because `cast_motion` does not report one. A cylinder cast costs about 24 to 42 µs here, against about 17 µs for a box, so a few sweeps per frame are cheap but hundreds are not.
