# ADR-0008: Scene management and area loading

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, headless, no graphics card. Two sources:

1. **The threaded-load spike** (`prototypes/threaded-load-spike/README.md`; its full report is kept
   outside the repository by the studio). Its measured findings are taken as given and not
   repeated: background loading of a cell's files costs the main thread nothing visible; the Jolt
   trimesh is built on the main thread when a body first enters a space (7.7 ms for 10,082
   triangles, 35 ms for 40,328), the same for a node and a server body; a build on a worker thread
   was not kept in 13 of 100 tries (rejected); collision cut into chunks of about 2,500 triangles,
   built one a frame in a scratch space and then moved to the world together, gave a worst slice of
   3.3 to 3.5 ms; a navigation region is never ready in the call that adds it (with async
   iterations off, at the next physics tick); `map_force_update` is deprecated; `use_sub_threads`
   leaves dependencies cached for good; there is no cancel call, and a request nobody collects
   keeps its resource; the type hint is not checked.
2. **This record's probes**, in `/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0008/` (a
   scratch folder a reboot can clear; figures copied from their output). Its `project.godot`
   names Jolt, physics on the main thread, edge removal on, and both navigation async settings off.
   All runs `--headless --fixed-fps 60`.

| Probe | How | What it showed (MEASURED) |
|---|---|---|
| P1 `p1_swap.gd` | Place A (server floor body at y 0, server navigation region, mesh, light) under `PlaceRoot`; in one call: free A by hand, build B (floor at y 5) | In that call: before the swap the ray hits y 0; between free and add it misses; after the add it hits y 5. The whole swap took 165 µs for this small place. A path asked in the same call still ran on A's freed region (ends at y 0); from the next frame it runs on B (y 5). The map's iteration id moved from 1 to 2 at the next tick |
| P2 `p2_free.gd` | A place with a `StaticBody3D` node, a server body, a `NavigationRegion3D` node, a server region, an `OmniLight3D` and a `DirectionalLight3D`; `queue_free` against `remove_child` + `free` | `queue_free`: the node body still answers rays in the same call, nodes and lights are still valid; all gone next frame. `free`: node body and lights gone in the same call. Either way the server body and the server region **stay**: the body answers rays and the region stays on the map after the nodes are gone, frames later |
| P2 (shape on the node) | The server body's shape held only in the place node's metadata | When the node was freed the shape was released, and the body silently lost its collision (ray misses) while its RID stayed valid. A body's shape must be held by whoever holds the body, for as long as the body lives |
| P3 `p2_free.gd --leak` | A server body and a region left unfreed until exit | Region left: `ERROR: 1 RID allocations of type '11NavRegion3D' were leaked at exit`. Body left, its shape held by a script object freed late at exit: **the engine crashed with signal 11, 3 runs of 3**. Body left with its shape released first: `ERROR: 1 RID allocations of type 'P10JoltBody3D' were leaked at exit`, no crash |
| P4 `p4_order.gd` | A place subtree (`Place` > `Cells` > two cells, `Parts` > one part) added, removed, freed | `add_child`: `_enter_tree` parent first, in order; `_ready` children first (cell_0_0, cell_1_0, Cells, part_lift, Parts, Place). `remove_child`: `_exit_tree` children first, last child first (part_lift, Parts, cell_1_0, cell_0_0, Cells, Place). `free` of a subtree still in the tree: the root's `NOTIFICATION_PREDELETE` comes **before** its children's `_exit_tree` |
| P5 `p5_gen.gd`, `p5_harness.gd` | A generated two-cell place (each cell: `cell.scn`, two collision chunks of 4,096 triangles, `nav_small.res`); a hand-stepped loop runs a sliced place task (chunks into a scratch space, move and probe, instance, add, region, wait for navigation); real threaded files against a synchronous file source; three runs | Threaded files, frames stepped by hand inside one engine frame: the files arrived after 30, 36 and 42 stepped frames (wall time decides, not frames). Synchronous source: at stepped frame 1, every run. **Stepped frames never make navigation ready** (iteration id stayed 0 after 400); one awaited engine frame made it ready. One slice per engine frame with threaded files: 24, 28 and 31 frames. After `abandon()` (requests collected, RIDs freed, nodes freed) the ray missed; 2 of 8 files were still in the cache until the task object was dropped and one frame passed, then 0 of 8 |
| P6 `p6_exit.gd` | Quit with four threaded requests in progress, never collected | No crash (3 of 3); `WARNING: 4 ObjectDB instances were leaked at exit`. Under `--fixed-fps 60`, two frames were not enough for three of the four files to finish: frames there take almost no wall time |
| P7 `p7_quit.gd` | A node holding a server body, its shape and a region, freed at quit with the tree | Not freed by hand: two `RID allocations ... leaked at exit` errors, no crash. Freed in `_exit_tree`: no message, 3 of 3 |

The 4.7.2 class reference (`godot --doctool`) was searched for every engine name used here.
Not measured: mesh and texture upload, material compile and the picture (headless); a cold or slow
disk; the owner's machine; Windows and macOS; any timing on the reference machine (none is named).

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

A whole place loads behind the Loading screen; nothing streams during play until a real machine
has measured the render side. World structure owns `PlaceRoot` and swaps one `Place` node under it,
built from ADR-0001's baked files, never by `change_scene_to_*`. It hands Game flow two kinds of
Loading task: `LeavePlaceTask` (run once: tell travellers, collect, `area_left`, then free every
body, region and node by hand in one slice) and `LoadPlaceTask` (re-run by "try again": threaded
requests, then one main-thread step a slice: collision chunks built in a scratch space, moved to the
world and proved by the cell's probe ray, scenes instanced, navigation regions added, and the task
ends only when every class map has synced). A cell answers queries only when its probe has hit its
own body; its navigation answers only after its map's iteration id has moved. Every RID World
structure makes is in one ledger and freed by hand, before its shape is dropped.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (scene tree, resource loading), Physics, Navigation |
| **Layer** | Core (World structure, system 3) |
| **Knowledge Risk** | HIGH (4.5 to 4.7 are past the model's knowledge, `VERSION.md`; Jolt default from 4.6) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/physics.md`, `modules/navigation.md`. None covers `ResourceLoader.load_threaded_*`, freeing server RIDs, tree callback order or navigation map sync timing: NOT SOURCEABLE there, so each is from the spike or probed (Last Verified) |
| **Post-Cutoff APIs Used** | `NavigationServer3D.map_set_use_async_iterations`, `region_set_use_async_iterations` and the project settings `navigation/world/map_use_async_iterations`, `navigation/world/region_use_async_iterations` (present in the 4.7.2 class reference; behaviour MEASURED by the spike and P1); Jolt as the 3D engine (`modules/physics.md`; MEASURED). `@abstract` (4.5) for `PlaceFiles` |
| **Avoided** | `NavigationServer3D.map_force_update` (deprecated in 4.7, the spike); `use_sub_threads = true` (dependencies stay cached, the spike); `change_scene_to_file` / `change_scene_to_packed`; `queue_free` for place content (P2); `StaticBody3D` and `NavigationRegion3D` nodes for cells and parts (P2, the spike's slicing); `PhysicsServer3D` calls from a worker thread (the spike); `load_threaded_get` before `LOADED` (it blocks) |
| **Verification Required** | On a real machine: the render side of a cell's arrival (Validation 15); a cold disk (Validation 16). On every engine upgrade: P1 to P7 and the spike's Q2, Q5, Q6 again |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Proposed): the `LoadingTask` contract, `request_loading` with its run-once and retried lists, F0's order, closing. ADR-0007 (Proposed): the `ValidationReport` and the data loader for this record's one knobs file. ADR-0001 (Proposed): what a baked place is on disk. ADR-0003 (Proposed): `WorldState`, its cell and place calls, the `place` field |
| **Enables** | The design document of system 3 (World structure); the place-loading stories; Movement's `place_at` task (arrival points); the navigation and query stories, which read cell states; the combat room's launch |
| **Blocks** | Every story that loads, leaves or queries a place; the combat room harness |
| **Ordering Note** | ADR-0005 (state and dependency injection, Proposed) was committed while this record was written; it is not a dependency here (it depends on ADR-0004 and ADR-0003, as this record does). This record follows its Decisions 2 and 11 and its `CollectStep`, `bind_places` and teardown rules, and names the base `bind_places` takes (`PlaceTasks`). Where it was read before it was final, the assumptions are listed under "What this record assumes". ADR-0010 (collision and navigation) is written after this one: what this record needs from it is stated as asks, never as a dependency. ADR-0004 is newer than the architecture document's § 6.5 and § 13.2 on who runs the loading step: Game flow does, and this record follows ADR-0004 |

## Context

### Problem Statement

The game is first-person and party-based, made of a fixed set of baked places (ADR-0001). The
player crosses from one place to another, loads saved games, and in the combat room starts again
after a defeat. Each of these tears down one place and builds another while every service lives on.
Four things can go wrong silently: a query that sees a cell that is not there yet (or no longer);
a creature that paths into a cell whose navigation has not synced; a body or region that outlives
its place (it answers rays for good, or crashes the engine at exit, P3); and values of things in the
old place that are never written to the store before it is freed. The architecture (§ 6.3, § 6.6,
§ 6.7, § 6.8, § 10.1) drew the frame; ADR-0004 made a place change a Loading task. This record
decides the loader, the place's tasks, readiness, and the test harness, so a programmer can build
all three from it alone.

### Current State

No code. ADR-0001 fixes the baked files: per cell `cell.scn` (meshes only), `collision.res` (one
`ConcavePolygonShape3D`, `backface_collision` on), one `nav_<class>.res` per size class, a probe;
per part a picture scene and a shape; a typed `PlaceManifest`. ADR-0003 gives `WorldState` with
`cell_loaded`, `cell_unloaded`, `unload_place`, `set_place`. ADR-0004 gives `LoadingTask` (`begin`,
`run_slice`, `abandon`, `failure_text_key`, `task_id`) and `request_loading(leave_tasks, tasks,
then_mode, asker)`. The threaded-load spike has reported (Last Verified).

### Constraints

- Godot 4.7.2, Jolt, physics on the main thread; queries from `_process` see static changes in the
  same call (architecture § 6.6).
- One `_process` in game code (FrameLoop). Loading runs in F0, one slice a frame, one task at a
  time; a slice never waits on a thread (ADR-0004 Decision 4).
- No machine time in game code (ADR-0004 Guideline 4): a slice cannot be bounded by milliseconds
  measured at run time, only by a count of steps from data.
- No autoloads; dependencies by `_init` or `setup`; injected objects refilled in place (§ 6.8).
- Tests run under `--fixed-fps 60`, where a frame takes almost no wall time (P6): anything that
  waits on wall time (a threaded file) is not deterministic in frames.

### Requirements

- A place is fully queryable and its navigation answers before Exploring is entered.
- No query ever sees a body of a cell marked not ready, nor misses a cell marked ready.
- Continuous values of the place left are in the store before anything of it is freed (TD-S1).
- Leaving a place happens once per Loading, whatever retries follow.
- Nothing World structure makes outlives its place, an abandoned Loading, or the game.
- Shots spent, creature conditions dropped and creatures stopped when the party leaves an area.
- A test can load one place with fakes around it and count frames.

## Decision

### Decision 1: the tree, and one `Place` node swapped under `PlaceRoot`

```
WorldViewport (SubViewport)
 +- PlaceRoot (WorldStructure, a Node3D) made by App at Boot stage 10: World structure itself
     +- Place (Node3D)                    one at a time; none at Title or before the first load
     |   +- Sun (DirectionalLight3D)      made by the loader from the manifest's sun_direction
     |   +- Cells (Node3D)                cell_<x>_<z>: an instance of cell.scn, meshes only
     |   +- Parts (Node3D)                parts/<file>.scn pictures, one per part
     +- Figures (Node3D)                  made at Boot; creature figures (31 draws, 13 owns)
     +- PartyView (Node3D)                made at Boot; camera and party light (2, 4)
     +- Effects (Node3D)                  made at Boot; effect pieces, fx light pool (31)
```

`Place` holds only what the bake made; `Figures`, `PartyView` and `Effects` are made once at Boot by
their owners and live across places. A place change frees one `Place` and adds another. Cell and
part collision are server static bodies and navigation regions are server regions: none is a node
(Decision 6). There is no `change_scene_to_*` anywhere in game code. Why: App and every service
survive a place change (§ 6.3); P1 measured the swap in one call, with queries seeing old, nothing,
then new, in that order; keeping the camera and the light pool out of `Place` means no owner
rebuilds them per place.

World structure is a `Node3D` named `PlaceRoot` (ADR-0005 lists it among the Nodes built with
`setup` before `add_child`): the place root and the loader are one object, so nothing else holds
the tree's place. Its tasks reach Save and load through a narrow base, `PlaceTasks` (Decision 4).

A fight is not a mode and changes nothing in the tree (Game flow rule 13). The Sun's settings
beyond its direction are ADR-0002's; RenderBridge sets them when it hears `place_loaded`.

### Decision 2: a whole place loads behind Loading; nothing streams in play yet

Every cell and part of a place is built inside one `LoadPlaceTask`, while Loading is the base mode
and the world is stopped. No cell loads or unloads during Exploring. Why: the spike measured that
the physics and file side of a cell's arrival can be sliced to 3.5 ms on this container, but the
costs most likely to be large (mesh and texture upload, material compile on instance and first
draw) cannot be seen headless. The floor the architecture fixed holds until a real machine measures
them (Validation 15).

The loader is built so that streaming is an addition, not a change: the unit of work is a
`CellJob` (one cell's files and steps), and `LoadPlaceTask` only runs a list of them. Streaming,
if Validation 15 passes, adds a step registered in `f0_modes` between `apply_pending` and
`step_loading` (ADR-0004 Decision 3 names that slot) that runs the same jobs for cells near the
party, within the same per-frame step count; `LoadPlaceTask`, `LeavePlaceTask`, the cell states and
every caller stay as they are.

### Decision 3: the bake cuts each cell's collision into chunks (an ask of ADR-0001)

Each cell's collision is written as several `ConcavePolygonShape3D` files of at most
`collision_chunk_max` triangles (2,500 to start; ADR-0001's bake data), each with its own ground-kind
face ranges. The loader builds one server static body per chunk. One chunk is also accepted (a
bake made before this ask lands loads correctly, with longer slices).

Why the bake and not the loader: the cost being sliced is the Jolt build, which the engine does per
shape when its body enters a space; to split it the loader would have to make new shapes from the
faces on the main thread (GDScript over every triangle, not measured) or on a thread (server and
shape calls from a thread are not documented as safe, and the spike's worker build failed 13 times
in 100). The bake is offline and deterministic, already cuts triangles at cell borders by rule
(ADR-0001 Decision 6), already writes the ground-kind face table that the ray's `face_index` needs,
and that table must follow the cut: a face index is per shape. Measured gain: a cell's worst slice
fell from 8 ms (one shape) to 3.3 ms (chunks), and from 35 to 3.5 ms for a cell four times larger.

### Decision 4: the place's Loading tasks

World structure writes two task classes. Whoever asks for a Loading builds the lists:

| Case (asker) | `leave_tasks` (run once) | `tasks` (re-run by "try again") | `then_mode` |
|---|---|---|---|
| Crossing to another place in play (World structure, from Crossing) | `leave_place_task(to)` | `load_place_task(to)`; creatures made (47, or 12 until then); `Movement.place_at(arrival)`; ADR-0002's warm-up | Exploring |
| Load a saved game (Save and load) | `leave_place_task(&"")` | read the save; `ChanceStreams.reseed`; H&P building; Conditions rebuild; `load_place_task(&"")`; creatures made; `place_at(saved)`; warm-up | Exploring |
| New game (Title's owner, 35) | `leave_place_task(&"")` | new-game store; reseed; build party; `load_place_task(start)`; creatures; `place_at(start arrival)`; warm-up | Exploring |
| Combat room launch (App at Boot stage 13) | none | build party; `load_place_task(room)`; creatures; `place_at(room arrival)`; warm-up | Exploring |
| Combat room "Try again" from Defeat (Game flow's stand-in) | `leave_place_task(&"")` | as the launch | Exploring |

`load_place_task(&"")` reads the place to load from the store at `begin()` (Decision 9), so a load
can be asked for before the save is read. Save and load gets both task makers through the narrow
base `PlaceTasks` (`@abstract`, `RefCounted`: `leave_place_task`, `load_place_task`), an adapter
World structure makes once (`place_tasks()`); App passes it to `SaveAndLoad.bind_places(places:
PlaceTasks)` at Boot stage 10 (ADR-0005 Decision 2 asks this record to name the base). Title's owner
and App's launch use the same base. `leave_place_task` does nothing and reports `DONE` in its
first slice when no place is held, so an asker may always pass it.

**`LeavePlaceTask`** (`task_id` `&"leave_place"`), in `leave_tasks`:

| | What it does |
|---|---|
| `begin()` | Notes the place held (or none) and the destination; touches nothing |
| Slice 1 | No place held: `DONE`. Else: announces `place_change_began(from, to)`; returns `PROGRESSED`. F0's drain then runs the answers (owners of things that cross with the party set their record's `place`, Decision 9) |
| Slice 2 | In this order, in one call, with no query between: `CollectStep.collect()`; announces `area_left(from)`; marks every cell `NOT_LOADED` in `CellStates` (queries and paths are closed from here); for each cell and part: `body_set_collision_layer(body, 0)`, `free_rid(body)`, then its shapes are dropped; `MoverRegistry.remove_part` for each part; `NavigationServer3D.free_rid` for each region; `PlaceRoot.remove_child(Place)`, `Place.free()`; `WorldState.cell_unloaded(place, cell)` for each cell (the last one unloads the place, ADR-0003 Decision 3); announces `cell_unloaded` per cell; returns `DONE` |
| `abandon()` | Nothing to let go: it holds no request or half-made thing. If abandoned between slices 1 and 2 (closing), the place stays held and is freed by teardown |
| `failure_text_key()` | Never `FAILED` (every call it makes is to memory it owns) |

Why one slice for the unload: a cell must never be half in the space while marked not ready (§ 6.6,
TD-R3), and the whole unload is cheap: 0.13 to 0.22 ms per cell of four chunk bodies (spike, MEASURED
on the container), so 5 ms for 25 cells. Why a separate first slice: answers to an announcement are
deferred to the drain after the step (§ 7.3), so the travellers' `set_place` must land a frame before
the collect and the unload, or the unload would clear their lost-on-unload state.

**`LoadPlaceTask`** (`task_id` `&"load_place"`), in `tasks`:

| | What it does |
|---|---|
| `begin()` | If World structure still holds a place (a place this run loaded, before a retry): frees it as slice 2 above does, but without collect (that place was never played: no Exploring has been entered since it was made). Then: resolves the place name (`&""`: the store's `game/world` field `place`); finds its manifest in the `PlaceCatalog` (none: `FAILED` at the first slice with `sys.loading.place_unknown`); makes a new `Place` node (not yet in the tree), the Sun from the manifest, and one `CellJob` per cell and one `PartJob` per part; creates the scratch space (`PhysicsServer3D.space_create()`, never made active); asks `PlaceFiles.request` for every file of the place, chunks first, then scenes, navigation, parts; sets every cell `LOADING` |
| Each slice | 1. Polls every open request once: `FAILED` fails the task naming the file (`sys.loading.file_failed`); `LOADED` counts one unit. 2. Runs at most `load_steps_per_slice` main-thread steps (1 to start) whose files are in, in this order per cell: (a) per chunk: take the shape, check `is ConcavePolygonShape3D`, make the body shape first in the scratch space (the Jolt build, one chunk a step); (b) every chunk body to the world space, then the cell's probe ray with every part's body excluded: it must hit one of this cell's bodies within 0.01 m of the expected point, else `FAILED` naming the cell (`sys.loading.cell_probe_failed`); the cell becomes `QUERYABLE`, `WorldState.cell_loaded`, `cell_loaded` announced; (c) take the scene, check `is PackedScene`, `instantiate()`, add under `Place/Cells`; (d) per size class: take the navigation mesh, check `is NavigationMesh`, `region_create`, async off, transform, mesh, map; record the map's iteration id. Per part, after every cell: shape body in the scratch space, then to the world at its rest transform with `MoverRegistry.add_part`, picture instanced under `Place/Parts`. Then `Place` (with the Sun) is added under `PlaceRoot`. 3. Once every step is done: when each class map's `map_get_iteration_id` has moved past the largest id recorded for it, every cell is marked navigation-ready for that class. 4. Returns `PROGRESSED` when any unit was done this slice, `WORKING` when none, `DONE` when all are: the scratch space is freed, `game/world.place` is written (write-through), `place_loaded(place)` is announced |
| `abandon()` | Lets go of what is in hand: every open request is collected if it has finished (`LOADED` or `FAILED`), the rest are handed to World structure's stray list (Decision 7); bodies still in the scratch space are freed, their shapes dropped, the scratch space freed. Cells that are already `QUERYABLE` stay, as part of the place World structure holds; the next `leave_place_task` or `LoadPlaceTask.begin()` frees them. Half-made cells (chunks built, probe not passed) are freed and set `NOT_LOADED` |
| `failure_text_key()` | The key of the first failure: `sys.loading.place_unknown`, `sys.loading.file_failed`, `sys.loading.wrong_type`, `sys.loading.cell_probe_failed` (Text's `sys` group, ADR-0007) |

Progress units are files done, steps done and one per class map synced (the spike's count: on a
nine-cell place it moved every frame and never went back). The task also exposes `units_done()`
and `units_total()` for logs and a later bar.

Why these steps and this order: it is the order the spike measured best (chunk builds alone carry
the Jolt cost; the move, the probe, instancing, adding and regions each cost 0.1 ms or less). Why a
step count from data: a slice cannot be timed in game code; the count is the knob ADR-0013 tunes on
the reference machine (the spike: one step a slice, 74 to 77 frames for nine cells; a 4 ms budget,
15 to 18 frames). Why the place goes into the tree last: nothing is drawn until every cell is in,
and the warm-up (ADR-0002) sees the whole place.

### Decision 5: when a cell may be queried, and when its navigation answers

`CellStates` (`src/world/cell_states.gd`) holds, per cell of the held place: `WorldQuery.CellState`
(`NOT_LOADED`, `LOADING`, `QUERYABLE`) and one navigation-ready flag per size class. Only World
structure writes it. `PhysicsWorldQuery` and `ServerNavQuery` read it.

- **Queries.** A cell is `QUERYABLE` from the call in which its probe ray hit one of its own bodies
  (§ 6.6's guard, now with chunk bodies), and stops being so in the call its bodies leave. The
  probe is ADR-0001's per cell. **A cell with no collision** (no probe) becomes `QUERYABLE` when its
  scene is added: a ray passes through it, which is its truth; `ground_at` over it finds no ground,
  which Movement and creatures read as a fall, so the bake must not leave walkable floor without
  collision (ADR-0001 already fails a lit triangle outside a room; this is an ask, below).
- **Navigation.** The project sets `navigation/world/map_use_async_iterations` and
  `navigation/world/region_use_async_iterations` to false, and World structure also sets async off
  on each class map and region it makes. A cell's navigation for a class is ready when that class
  map's iteration id has moved past the id recorded when the cell's region was added: with async
  off that is the next physics tick (the spike: every run; P1). Until then, and from the call it is
  marked `NOT_LOADED`, **NavQuery rejects any path that ends in or passes through a cell not ready
  for its class**, whatever the engine returns: the engine was measured answering on a freed region
  for one tick (P1, the spike) and giving an empty or cut path before sync. `map_force_update` is not
  used (deprecated).
- **Before Exploring.** `LoadPlaceTask` ends only when every class map has synced, so in a whole-place
  load every cell is queryable and every cell's navigation answers before Movement's `place_at`
  and before the world runs. § 6.6's rule "`place_at` only after the arrival cell is `QUERYABLE`"
  holds by order.

### Decision 6: cells and parts as server bodies; every RID in one ledger

Cell chunks and parts are static bodies made through `PhysicsServer3D` (shape first, transform,
then space), and regions through `NavigationServer3D`. None is a node. World structure keeps, per
held place, a `LoadedPlace` record: for each cell its bodies and the shapes those bodies use, its
regions, its scene node; for each part its body, shape and picture node. Every body, region and
scratch space it makes is in this record (the ledger) from the call that makes it until the call
that frees it.

Rules, each from a measurement:
- **Free by hand, never with the node.** P2: freeing or queue-freeing the nodes leaves server bodies
  answering rays and regions on the map, for good. Every RID is freed with `free_rid` by the code
  that made it.
- **Hold the shape while the body lives; free the body first.** P2: when a server body's only shape
  reference was released, the body lost its collision silently. P3: a body left at exit while its
  shape lived on in a script object crashed the engine (3 of 3). The ledger holds the shapes, and
  every free is: collision layer 0, `free_rid(body)`, then drop the shape.
- **`free()`, never `queue_free()`, for place content.** P2: queue-freed node content still answered
  in the same call; `free()` is seen at once (world-query spike). The `Place` is removed from
  `PlaceRoot` and freed in the same call as its bodies.
- **No work in tree callbacks under `Place`.** P4: `_exit_tree` runs children first, last child
  first, and a subtree freed in the tree gets its root's predelete before its children's
  `_exit_tree`. ADR-0001 already puts no script in a cell scene; part pictures carry none either.
  All tear-down is World structure's explicit order.
- **Teardown.** `WorldStructure.teardown()` frees the held place as `LeavePlaceTask` slice 2 does
  (no collect, no announcement), every scratch space, the class maps, and collects every stray
  request that has finished; it is safe to call twice. App calls it in reverse Boot order from its
  `_exit_tree()` (ADR-0005 Decision 11), while the tree and the servers still exist. P7: freed so,
  no leak message; not freed, `RID allocations ... leaked at exit`.
  `live_rid_count()` returns the ledger's size, for tests.

Parts: the loader makes each part's body at the manifest's rest transform and registers it with
`MoverRegistry.add_part(part_id, body, rest_transform)`. The part's owner (system 14) moves it to its
saved transform with `move_part` in its answer to `place_loaded`, which runs in F0's drain while the
world is stopped, before Exploring.

### Decision 7: threaded files, and what happens to a request nobody wants

`PlaceFiles` (`@abstract`) is how the loader gets files: `request(path)`, `status(path)`,
`take(path)`. Two implementations:

- `ThreadedPlaceFiles` (the game): `ResourceLoader.load_threaded_request(path, "", false)`
  (`use_sub_threads` always false), `load_threaded_get_status`, and `load_threaded_get` only after
  the status is `LOADED` (earlier it blocks). It counts requests per path, because a second request of
  a path in flight joins it and then needs its own `take` (the spike).
- `SyncPlaceFiles` (tests and tools): `ResourceLoader.load` at `request`; the status is `LOADED` or
  `FAILED` at once. P5: with it, a hand-stepped place load takes the same number of frames every run;
  with threaded files it took 30 to 42 stepped frames, decided by wall time.

The loader checks every taken resource's class itself (the type hint is not checked, the spike).
There is no cancel. `WorldStructure` keeps a **stray list**: requests that an abandoned task left in
flight. At every `LoadPlaceTask.begin()` and slice, and at teardown, World structure polls each stray
once and takes it when it has finished, dropping the result. A path requested again while it is a
stray is simply counted twice and taken twice. At exit, a stray still in flight leaves only an engine
warning (P6: no crash).

### Decision 8: collect, then `area_left`, then free

The collect of continuous values before a place unloads is `LeavePlaceTask` slice 2's first call:
`CollectStep.collect()` (Save and load's, handed to World structure at Boot, § 3.3). It runs in F0
with Loading in force and the world stopped (ADR-0004 Decision 3), so nothing moves between collect
and free. Then `area_left(place)` is announced, then the place is freed in the same call. Listeners
of `area_left` record and defer (§ 7.3); their answers run at F0's drain, after the free: Hits
spends every shot in flight (rule 29), Conditions drops the conditions of the place's creatures (rule
27), Creature behaviour stops their thinking (rule 40), Roster removes their bodies and figures.
None of those answers may query the world: every cell of the old place is `NOT_LOADED` by then.

`LoadPlaceTask.begin()` freeing a place left by a failed run announces `area_left` too, so the same
listeners clear what that run made, but does not collect: that place was never played. On LOAD, the
collect of `leave_place_task` writes values that the read then replaces (TD-S1, § 5.3): harmless, and
it is what keeps a failed read from losing them (ADR-0003 Decision 12).

### Decision 9: when a place unloads, and who moves a record's `place`

- **A place unloads only inside a Loading**, in `LeavePlaceTask` slice 2 (or in `LoadPlaceTask.begin()`
  for a place a failed run left, or at teardown). With no streaming, every cell of a place leaves in
  that one call, so the store's "last cell out" (ADR-0003 Decision 3) is that call, and lost-on-unload
  state of records whose `place` is the place left is cleared then.
- **A record's `place` is moved by the system that owns the thing**, with `WorldState.set_place(id,
  place)`, written through at the moment the thing changes place. A thing that crosses with the party
  (a follower, 47; anything else a later design names) is moved by its owner in its deferred answer to
  `place_change_began(from, to)`, so before the next frame's collect and unload. World structure moves
  no other system's record. Why: ADR-0003 says the field is set by the owning system; only the owner
  knows whether its thing goes along.
- **Which place the party is in** is World structure's own game-wide record, `game/world` (kind
  `world`), kept field `place` (`StringName`), written through when a `LoadPlaceTask` is `DONE`. A
  save therefore names its place, and `load_place_task(&"")` reads it after the read.

### Decision 10: a displaced Loading request

ADR-0004 keeps nothing for a displaced request. World structure asks for a crossing as Crossing (an
overlay, priority 80), then Loading from Crossing (Game flow rule 11's notes). Its rule:

- When its `request_loading` is answered `NO`, or it is told `displaced` for it, it keeps the
  crossing pending and asks again, by a deferred call, the next time `top_changed` shows Crossing on
  top with World structure as its owner. It never asks in the frame it was refused or displaced.
- When it is told `closed_from_outside` for Crossing (a base change, such as a load or Title), or the
  game begins closing, it drops the pending crossing. Nothing else is kept.

Why: what can displace it is a Notice (95), a Defeat (90) or closing, all of higher priority. After a
Notice the party still stands at the crossing with the world stopped under Crossing, and nobody else
would end it. After a Defeat, closing or a base change, the crossing no longer applies.

### Decision 11: manifests are read once at Boot

`PlaceCatalog` reads every `assets/baked/<place>/manifest.res` at Boot (a stage after ADR-0007's data,
before Save and load needs the manifests and before stage 10). For each it checks: the file is a
`PlaceManifest`; every path it names exists (`ResourceLoader.exists`); cell ids are unique; every
manifest's `nav_classes` are equal, by name and figures, in the same order (the class maps are made
from them, Decision 5). A manifest that fails is `REFUSED` in ADR-0007's `ValidationReport`, naming
the file and the check; its place cannot be loaded (`sys.loading.place_unknown`). A refused
launch place is a `STOP`. Manifests are kept until quit and handed to `SaveFile.read` (ADR-0003). Why
at Boot: ADR-0003's load check reads every manifest whether its place is loaded or not; a broken
place is then found at start, not on arrival. ADR-0007 leaves manifests to World structure (its
Decision 1).

### Decision 12: the harness and how tests drive a place

`tests/harness/place_harness.tscn` with `place_harness.gd`: a root that builds, under the test's
`scene_root`, a `SubViewport` with its own `World3D`, a `WorldStructure` (set up, then added under it), a real `MoverRegistry`,
`CellStates`, `PhysicsWorldQuery`, `ServerNavQuery` (or `FakeNavQuery`), a real `WorldState`, a
`RecordingCollectStep`, `SyncPlaceFiles`, a `PlaceCatalog` over a test place, a `FrameLoop` with
`driven_by_engine` false and a real `GameFlow` (or a `RecordingModeRequests` when only a task is under
test). It exposes `step(n)`: for each frame, `frame_loop.run_frames(1, 1.0 / 60.0)` then
`await physics_frames(1)`. Why the await: P5 measured that hand-stepped frames never sync navigation;
one engine physics tick does. Without navigation in the test, `run_frames(n)` alone is enough.

Test places are written by `tests/support/factories/test_place_maker.gd` into `user://test_places/`
at the suite's `before_each` (a manifest, cells with chunked collision, navigation per class, a part),
as P5's generator did. Baked game places are build output and are not used by tests.

A test that must use `ThreadedPlaceFiles` awaits engine frames until the task is `DONE`, within its
frame limit, and asserts nothing about how many frames it took (P5, P6).

### Architecture Diagram

```
 Boot:  PlaceCatalog <- assets/baked/*/manifest.res (checked; ValidationReport)
        NavMaps (one map per class, async off) ; CellStates ; PlaceRoot under WorldViewport

 asker -> ModeRequests.request_loading([leave_place_task], [... load_place_task ...], Exploring)

 F0  GameFlow.step_loading -> current task:
     LeavePlaceTask   s1: place_change_began -> [drain: owners set_place]
                      s2: collect -> area_left -> cells NOT_LOADED -> bodies layer 0, free_rid,
                          drop shapes -> parts out of MoverRegistry -> regions free_rid
                          -> Place freed -> WorldState.cell_unloaded x N -> [drain: shots spent,
                          conditions dropped, creatures removed]
     LoadPlaceTask    begin: requests (PlaceFiles), scratch space, jobs
                      slice: poll -> 1 step: chunk build (scratch) | move + probe -> QUERYABLE,
                             cell_loaded | instance | add | regions -> ... -> parts -> Place added
                             -> class maps synced -> nav ready -> DONE: game/world.place,
                             place_loaded
 Queries:  PhysicsWorldQuery --reads--> CellStates (NOT_LOADED is a wall)
           ServerNavQuery   --reads--> CellStates (path through a not-ready cell is rejected)
```

### Key Interfaces

```gdscript
# src/world/place_tasks.gd
## The narrow base Save and load, Title's owner and App's launch are given (bind_places).
@abstract class_name PlaceTasks extends RefCounted
## Always safe to pass in leave_tasks: does nothing when no place is held.
## to_place is told to place_change_began; &"" when not known yet (a load).
@abstract func leave_place_task(to_place: StringName) -> LoadingTask
## &"" means the place named by the store's game/world record, read at begin().
@abstract func load_place_task(place_name: StringName) -> LoadingTask

# src/world/place_files.gd
## How the loader gets baked files. The game uses ThreadedPlaceFiles; tests SyncPlaceFiles.
@abstract class_name PlaceFiles extends RefCounted
enum Status { IN_FLIGHT, LOADED, FAILED }
## Starts loading path. A path asked twice must be taken twice.
@abstract func request(path: String) -> void
## One poll; never blocks.
@abstract func status(path: String) -> PlaceFiles.Status
## Only after status() said LOADED or FAILED; null when FAILED. Ends one request of path.
@abstract func take(path: String) -> Resource
## Requests made and not yet taken, all paths together (tests and teardown).
@abstract func open_count() -> int

# src/world/threaded_place_files.gd: ResourceLoader.load_threaded_*, use_sub_threads false
class_name ThreadedPlaceFiles extends PlaceFiles
# src/world/sync_place_files.gd: ResourceLoader.load at request; deterministic in frames
class_name SyncPlaceFiles extends PlaceFiles

# src/world/place_catalog.gd
## Every place's manifest, read and checked once at Boot (Decision 11). Read-only after.
class_name PlaceCatalog extends RefCounted
func _init(logger: Log) -> void
## Reads every <root>/<place>/manifest.res; a failed check adds a REFUSED entry naming the file.
func load_all(root: String, report: ValidationReport) -> void
func has_place(place_name: StringName) -> bool
## null when the place is unknown or was refused.
func manifest_of(place_name: StringName) -> PlaceManifest
## For SaveFile.read (ADR-0003).
func manifests() -> Array[PlaceManifest]
## The size classes every manifest shares, in order.
func nav_classes() -> Array[NavClass]

# src/world/cell_states.gd
## Per cell of the held place: its query state and its navigation readiness per class.
## Written only by World structure; read by PhysicsWorldQuery and ServerNavQuery.
class_name CellStates extends RefCounted
func _init(cell_size: float, class_count: int) -> void
## NOT_LOADED for a point in no cell of the held place.
func state_at(point: Vector3) -> WorldQuery.CellState
## True only when the cell holding point is QUERYABLE and its navigation for the class synced.
func nav_ready_at(point: Vector3, size_class: int) -> bool
## World structure only.
func set_state(cell_id: String, square: Rect2, state: WorldQuery.CellState) -> void
func set_nav_ready(cell_id: String, size_class: int, nav_ready: bool) -> void
## Every cell NOT_LOADED and forgotten, in place (refilled, never replaced: § 6.8).
func clear_all() -> void

# src/world/nav_maps.gd
## One NavigationServer3D map per size class, async iterations off, made at Boot.
class_name NavMaps extends RefCounted
func _init(classes: Array[NavClass], cell_size: float, cell_height: float) -> void
func map_of(size_class: int) -> RID
func class_count() -> int
## Frees every map. Called by World structure's teardown.
func teardown() -> void

# src/world/world_tuning.gd: assets/data/world/world_knobs.json (ADR-0007's form)
class_name WorldTuning extends RefCounted
var load_steps_per_slice: int     # whole, 1 to 64; main-thread steps per LoadPlaceTask slice

# src/world/world_structure.gd
## System 3: the PlaceRoot node and its loader. Holds the place, writes CellStates, makes and
## frees every body and region. Built by App at Boot stage 10: setup, then add_child under the
## WorldViewport.
class_name WorldStructure extends Node3D
## Announced in LeavePlaceTask's first slice; owners of things that cross set their place here.
signal place_change_began(from_place: StringName, to_place: StringName)
## Hits rule 29, Conditions rule 27, Creature behaviour rule 40. After collect, before the free.
signal area_left(place_name: StringName)
signal cell_loaded(place_name: StringName, cell_id: String)
signal cell_unloaded(place_name: StringName, cell_id: String)
## Every cell queryable and its navigation ready; parts' owners move parts to saved transforms.
signal place_loaded(place_name: StringName)
## Before add_child; stores references only (ADR-0005 Decision 2). space is the world's
## physics space; figures, party_view and effects are made by their owners and added as children.
func setup(catalog: PlaceCatalog, files: PlaceFiles, space: RID, nav_maps: NavMaps,
    cells: CellStates, registry: MoverRegistry, store: WorldState, collect_step: CollectStep,
    modes: ModeRequests, asker: ModeAsker, deferrer: Deferrer, tuning: WorldTuning,
    figures: Node3D, party_view: Node3D, effects: Node3D, logger: Log) -> void
## The adapter made once; App hands it to SaveAndLoad.bind_places and to the launch.
func place_tasks() -> PlaceTasks
## A crossing in play (Decision 10): asks for Crossing, then Loading, as World structure.
func cross_to(place_name: StringName, arrival_id: String) -> void
## The transform of an arrival placement of the held place; false when it has none of that id.
func arrival(arrival_id: String, out: Array[Transform3D]) -> bool
## &"" when none is held.
func held_place_name() -> StringName
## Bodies, regions and scratch spaces now made and not freed (tests: 0 after teardown).
func live_rid_count() -> int
## Frees the held place, scratch spaces, class maps; takes finished strays; disconnects.
func teardown() -> void

# src/world/leave_place_task.gd and load_place_task.gd: LoadingTask (ADR-0004)
class_name LeavePlaceTask extends LoadingTask
class_name LoadPlaceTask extends LoadingTask
## Progress units for logs and a later bar.
func units_done() -> int
func units_total() -> int
```

ADR-0004 names relied on: `LoadingTask` (`Status`, `begin`, `run_slice`, `abandon`,
`failure_text_key`, `task_id`), `ModeRequests.request_loading(leave_tasks, tasks, then_mode,
asker)`, `request`, `leave`, `top_changed`, `asker_told` (`&"displaced"`, `&"closed_from_outside"`),
`closing_began`, `RequestAnswer`, `ModeAsker`, `ClockView`, `GameFlow.start(boot_mode, launch_tasks,
then_mode, refusal_text_key)`, `GameFlow.step_loading`, `apply_pending`, the phase `f0_modes`, the
`Deferrer`. ADR-0001 names: `PlaceManifest`, `PlaceCell`, `PlacePart`, `CellProbe`, `NavClass`,
`Placement`. ADR-0003: `WorldState.cell_loaded`, `cell_unloaded`, `set_place`, `set_field`,
`get_field`, `register`. ADR-0005: `CollectStep.collect`, `SaveAndLoad.bind_places`, `setup`
before `add_child`, `teardown()` from App's `_exit_tree()`, `Services`. Architecture § 13:
`WorldQuery.CellState`, `MoverRegistry.add_part`, `remove_part`, `move_part`, `PhysicsWorldQuery`,
`ServerNavQuery`.

No public name above shadows a method or property of `Object`, `RefCounted`, `Node`, `Node3D` or
`Resource` (checked by eye against the 4.7.2 class reference: `held_place_name`, not `get_place`;
`teardown`, not `free`; `place_name`, not `name`; `setup` is the house's own Node convention).

### Implementation Guidelines

1. Game code **must never** call `change_scene_to_file` or `change_scene_to_packed` (CI grep in `src/`).
2. Every body, region and space World structure makes **must** be entered in the ledger in the call
   that makes it and freed with `free_rid` by World structure; freeing a node is never how a server
   RID goes. A body **must** be freed before its shape is dropped, and its collision layer set to 0
   first.
3. A cell's bodies **must** leave the space in the same call as its state becomes `NOT_LOADED`, with
   no query between. `queue_free` **must not** be used for anything under `PlaceRoot`; `remove_child`
   then `free()` in the call.
4. No script under `Place` may do work in `_ready`, `_enter_tree`, `_exit_tree` or on predelete.
5. `load_threaded_request` **must** pass `use_sub_threads` false; `load_threaded_get` **must** be
   called only after the status is `LOADED` or `FAILED`; every request **must** be taken exactly
   once, by the task or through the stray list. Every taken resource's class **must** be checked.
6. `PhysicsServer3D` and `NavigationServer3D` calls **must** be made on the main thread only.
7. A slice **must** do at most `load_steps_per_slice` main-thread steps and poll each open request
   once. It **must never** read machine time.
8. Navigation maps and regions **must** have async iterations off; `map_force_update` **must not** be
   used. NavQuery **must** reject a path through a cell that `CellStates` does not mark ready for the
   class.
9. `CollectStep.collect()` **must** be the first call of `LeavePlaceTask` slice 2, before `area_left`;
   `area_left` **must** be announced before the free, in the same call. Answers to `area_left` **must
   not** query the world.
10. A record's `place` **must** be set only by the thing's owning system (`game/world.place` is World
    structure's own).
11. `WorldStructure.teardown()` **must** run before the tree is freed at quit, and **must** leave
    `live_rid_count()` at 0.
12. Tests **must** use `SyncPlaceFiles` when they count frames, and **must** await one engine physics
    tick per stepped frame when navigation is in the test.

## Alternatives Considered

### Alternative 1: a packed scene per place, swapped with `change_scene_to_packed`

- **Description**: each place a scene with `StaticBody3D` and `NavigationRegion3D` nodes; the
  engine's scene change swaps it.
- **Pros**: the engine's own path; least code.
- **Cons**: replaces the whole tree, so App and every service would have to live outside it, against
  § 6.1 and § 6.3. Node bodies build their Jolt shape inside `add_child`, so a cell cannot be sliced
  (spike: `full.scn` worst slice 12.6 ms; one whole shape 8 to 35 ms in a frame). Navigation nodes
  still need a sync. The scene change happens at the end of the frame, outside F0.
- **Rejection Reason**: breaks the composition root and the slicing the spike measured.

### Alternative 2: stream cells during play from the start

- **Description**: load cells near the party in the background while Exploring.
- **Pros**: no loading screen inside a large place; the spike measured the physics and file side
  feasible (worst slice 3.5 ms).
- **Cons**: the render side (mesh upload, texture upload, first draw and shader compile) is not
  measured and is the likeliest large cost; a hitch in play is a player-facing failure the loading
  screen hides. It also brings cell-level unloads within a place, and creatures at cell borders.
- **Rejection Reason**: not rejected for good; deferred to Validation 15. Decision 2 keeps the door
  open without changing callers.

### Alternative 3: the loader cuts collision into chunks at run time

- **Description**: keep one collision file per cell; the loader splits its faces into chunk shapes.
- **Pros**: no change to ADR-0001.
- **Cons**: the split runs in GDScript over every triangle on the main thread (not measured), or on a
  thread where shape calls are not documented safe; the ground-kind face table would be rebuilt at
  run time; the probe's expected triangle moves between shapes.
- **Rejection Reason**: the bake does it once, offline, deterministic, beside the face table it
  already writes (Decision 3).

### Alternative 4: navigation with async iterations on, readiness by waiting frames

- **Description**: keep the 4.7.2 default and wait some frames, or call `map_force_update`.
- **Cons**: with async on, readiness counts wall time on a thread (spike: 2 to 4 frames paced, 0 to
  over 30 unpaced), so tests cannot count it; `map_force_update` does not help with async on and is
  deprecated.
- **Rejection Reason**: async off gives the next physics tick, every time (Decision 5).

### Alternative 5: unload by `queue_free` of the place and let the engine tidy up

- **Cons**: P2: queue-freed content answers queries for the rest of the call; server bodies and
  regions are not freed with nodes at all; P3: a body left at exit crashed the engine.
- **Rejection Reason**: Decision 6.

## Consequences

### Positive

- One unload path, run once per Loading; retries cannot repeat it (ADR-0004's two lists).
- Queries and paths are closed by one table at the same call as bodies and regions come and go.
- Loading is sliced to the spike's best order; a nine-cell place loaded in about 1.2 s on the
  container at one step a slice, worst slice 3.3 to 8.9 ms.
- Tests load a real place deterministically, with no wall-time waits.
- Streaming can be added as one step in `f0_modes`, with no caller changed.

### Negative

- Every place change shows the loading screen, even inside one large region.
- The loader holds a ledger and frees everything by hand: more code than nodes would need.
- A partial place left by a failure that goes to Title stays in memory, unseen, until the next
  Loading's `leave_place_task` (an ask of system 35: always pass it).
- One extra frame per place change (the travellers' slice).

### Neutral

- The bake writes more, smaller collision files per cell (ADR-0001 ask).
- Manifests are held for the whole game (small: placements, rooms, cells).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Mesh upload or shader compile makes a cell's `instantiate` or `add_child` long on a real card | Validation 15: a slice over about 8 ms that stays on a second run | Behind Loading it only lengthens the load; split instancing (one surface a step) or warm materials earlier (ADR-0002). Streaming stays off |
| A slow or cold disk makes files arrive over many frames | Validation 16: `frames_longest_without_progress` large | Progress counts files; the stall notice (30 s) is the floor; the bar moves on steps |
| An engine upgrade changes when a region syncs or when a body is queryable | P1, the spike's Q6, the cell probe failing the load | The probe fails loudly; navigation readiness is a table the engine cannot bypass |
| A system leaves a server RID unfreed (World structure is not the only maker: the Boot check, ADR-0010) | `RID allocations ... leaked at exit` in a test run; a crash at exit (P3) | Ask of `tests/run.sh`'s owner to fail a run on that line; `live_rid_count()` tests |
| A stray request still in flight at exit | `ObjectDB instances were leaked at exit` warning | Harmless (P6: no crash); a release build may wait for strays in teardown with a cap |
| Chunk seams inside a cell stop the party's sweep | ADR-0010's sweep tests across chunk seams | The world-query spike found none across cell seams (same kind of seam); fewer, larger chunks |
| A follower's owner sets `place` too late | A follower's lost-on-unload state cleared on crossing | The travellers' slice is a frame before the unload; a test (Validation 9) |
| The architecture's § 5.3 and § 6.5 still describe the unload as World structure's own F0 step | A reader follows the older text | This record and ADR-0004 are the newer word; an ask of the architecture document |

## GDD Requirements Addressed

| TR id | GDD rule | How this record satisfies it |
|---|---|---|
| TR-flow-012 | `game-flow.md` rules 15 to 17, 19: starting again, pause menu, fatal stop, closing | Rule 19 during Loading: `abandon()` lets go of every request and half-made cell (Decisions 4, 7), and teardown frees every RID before quit, measured without leak or crash (Decision 6, P6, P7). Rule 17's failed load: every place failure is a `FAILED` with a text key (Decision 4). Rules 15 and 16 change no scene and are ADR-0004's |
| TR-flow-013 | `game-flow.md` rule 18, formula 5: Loading as tasks with progress and a result; stall after `loading_stall_time` | `LeavePlaceTask` and `LoadPlaceTask` report `PROGRESSED` for every file, step and synced map, `WORKING` only while waiting, `FAILED` with a key, `DONE` at the end; the leave runs once and the load is safe to re-run (Decision 4) |
| TR-movement-013 | `party-movement-and-camera.md` rule 18: placing the party at a point on arriving, on loading, after defeat | Arrival points are manifest placements read by `WorldStructure.arrival` (Decision 4); `place_at` is a task after `LoadPlaceTask`, which ends only when every cell is queryable and its navigation ready (Decision 5) |
| TR-hits-018 | `hits-damage-and-defence.md` rules 28, 29: shots not saved; leaving an area spends shots | `area_left` is announced in `LeavePlaceTask` after the collect and before the free, and on a failed run's place in `LoadPlaceTask.begin()`; Hits spends shots in its answer (Decision 8) |
| TR-conditions-016 | `conditions.md` rules 26, 27: roster bearers; a creature's conditions go with it when unloaded | `area_left` precedes the unload; Conditions drops the place's creatures' conditions in its answer; heroes' conditions are untouched (Decision 8) |
| TR-behaviour-017 | `creature-behaviour.md` rule 40: nothing saved this pass; at home on load; stop thinking on leaving | Creatures are made by a task after `LoadPlaceTask` (Decision 4), so a loaded place starts them at home; on `area_left` Creature behaviour stops their thinking (Decision 8) |

## Performance Implications

- **CPU, loading**: one main-thread step a slice (data). Worst step: a chunk build, 2.1 ms median,
  3.3 ms worst (3.5 ms for a four-times-larger cell); others 0.1 ms or less (spike, MEASURED on the
  container). A nine-cell place: 74 to 77 frames, 1.2 s (MEASURED). On the reference machine:
  not measured (ADR-0013).
- **CPU, leaving**: 0.13 to 0.22 ms per cell with four chunk bodies (spike, MEASURED); a small place
  swapped whole in 165 µs (P1, MEASURED). A 25-cell place about 5 ms in one slice (GUESSED from the
  per-cell figure).
- **CPU, play**: one `CellStates` lookup per query and per path (GUESSED: a dictionary read, well
  under 1 µs); no streaming cost.
- **Memory**: one place at a time; resources leave the cache once the ledger and the nodes drop
  them (spike Q4, MEASURED; P5: one frame after the task is dropped).
- **Load Time**: see above; the render side (upload, compile, warm-up) is NOT MEASURED.
- **Network**: none.

## Migration Plan

None: no code exists. The first stories, in order: `PlaceCatalog` with its Boot checks and the test
place maker; `CellStates`, `NavMaps` and `PlaceFiles` (both forms); `LoadPlaceTask` on the place
harness with `SyncPlaceFiles`; `LeavePlaceTask` with a `RecordingCollectStep`; the combat room's
launch list. Until ADR-0001's chunk ask lands, a cell's single collision file is loaded as one chunk.

## Validation Criteria

Unit tests (project runner, no tree unless stated):

1. `CellStates`: a point in no cell is `NOT_LOADED`; `nav_ready_at` is false for a `LOADING` cell and
   for a cell whose class is not marked; `clear_all` keeps the same object.
2. `LeavePlaceTask` with no place held: `DONE` in the first slice, no collect, no announcement.
3. `PlaceCatalog`: a manifest of the wrong class, a missing cell file, a duplicate cell id and
   unequal `nav_classes` each add one `REFUSED` entry naming the file; a refused launch place is a
   `STOP`.

Integration tests (place harness, `SyncPlaceFiles`, `--fixed-fps 60`):

4. A two-cell test place loads: frame count the same on three runs; before `DONE` no cell answers a
   ray; each cell's ray hits in the slice its probe passed; `place_loaded` once; Exploring entered.
5. Navigation: a path across both cells is rejected by NavQuery until `DONE`, and found after it;
   with stepped frames and no engine tick, `DONE` never comes (P5).
6. Leaving: `RecordingCollectStep` counts one collect before `area_left`; `area_left` once; in the
   same call every ray into the old place misses and every cell is `NOT_LOADED`; `live_rid_count()`
   is 0 after, and `WorldState` has cleared the place's lost-on-unload fields.
7. Try again: a `FAILED` third task, then "try again": the collect ran once in all, the place was
   loaded twice, `live_rid_count()` equals one place's count, `area_left` was announced for the first
   load's place.
8. Abandon: closing in the frame after `begin()` (requests in flight): `abandon()` once; no ray hits;
   `PlaceFiles.open_count()` is 0 once every stray has been taken; no cached file of the place one
   frame later.
9. Travellers: a test owner that sets a record's `place` in answer to `place_change_began` keeps its
   lost-on-unload field across the crossing; one that does not, loses it.
10. Displaced: a crossing's Loading displaced by a Notice is asked again when the Notice is left, once;
    dropped when Crossing is closed from outside.
11. Failures: a missing file, a texture where a shape is expected, and a probe moved off its triangle
    each give `FAILED` with their key and leave `live_rid_count()` at the count of cells already
    queryable.
12. Teardown at quit: the harness quits with a place held; the engine prints no `RID allocations`
    line (P7).
13. Threaded files: `ThreadedPlaceFiles` loads the test place within the frame limit and gives the same
    cell states as `SyncPlaceFiles`; no frame count asserted.
14. Lifecycle: a CI grep finds no `change_scene_to`, no `queue_free` in `src/world/`, and no
    `_exit_tree`/`_ready` in any script a cell or part scene uses.

On a real machine (owner's or the reference machine, by hand):

15. **The render side of a cell's arrival** (the streaming decision): in `prototypes/threaded-load-spike/`,
    after `godot --headless --path . -s res://gen.gd`, run `godot --path . -s res://main.gd --
    --suite=q3 --paced` with a window, then `--suite=q7 --paced`; read `step_instantiate`,
    `step_add_child` and `worst_interval_from_request`. Streaming may be proposed (an amendment) only
    if no slice or frame interval stays over about 8 ms on a second run, and no hitch is seen when a
    cell appears. Use the render thread model the game ships.
16. A cold disk: after a reboot, `--suite=q7 --paced` first; compare `total_wall` and
    `frames_longest_without_progress` with the spike's report.
17. The first place change in a real build: no hitch over 50 ms in the first 10 s after Exploring
    (with ADR-0002's warm-up in the task list).

## Related

- ADR-0001 (the baked place), ADR-0003 (the store, the `place` field), ADR-0004 (Loading and F0),
  ADR-0007 (the report and the knobs file); ADR-0002 (the warm-up task), ADR-0010 (navigation queries,
  collision layers, the sweep), ADR-0005 (injection, `CollectStep`, teardown).
- Architecture § 5.3, § 6.3, § 6.5 to § 6.8, § 10, § 11, § 13.3, § 19 rows 6 and 26.
- `prototypes/threaded-load-spike/README.md`.

### Asks of other records

| Record | Ask |
|---|---|
| ADR-0001 | Decision 7, Key Interfaces: per cell, `collision_paths` (or `chunks: Array[CellChunk]` with `path`, `ground_kinds`, `ground_face_ends`), each chunk at most `collision_chunk_max` triangles (2,500 to start), cut by a deterministic rule; the probe stays per cell and may hit any chunk. A walkable floor must have collision (a cell with none is crossed by rays and is a fall). Arrivals as placements of a kind the manifest marks. "What a cell without collision is" and "far versions and streaming": answered here (Decisions 2, 5) |
| ADR-0003 | "When a place unloads; who moves a record's `place`": answered (Decision 9). The game-wide record `game/world`, kind `world`, field `place` (kept, `StringName`) |
| ADR-0004 | None needed; this record uses Decisions 3, 4 and 8 as written. A progress fraction on `LoadingTask` only if ADR-0011 shows a bar |
| ADR-0005 | `bind_places(places: PlaceTasks)` in place of `RefCounted` (its Key Interfaces ask). Its "collect in the first slice of the place-change task" should read "in the slice that frees the place, before `area_left`": `LeavePlaceTask`'s first slice only announces `place_change_began` (Decision 4). Build `PlaceCatalog` in a Boot stage after the data (stage 2) and before `SaveAndLoad` (stage 10); add `nav_maps`, `cells` and `place_catalog` to `Services` |
| ADR-0010 | Collision layers of cell chunks and parts; the sweep across chunk seams; `ServerNavQuery` reads `CellStates` and rejects paths through cells not ready; whether it, not World structure, makes the class maps (`NavMaps` can move) |
| ADR-0002 | The warm-up as a `LoadingTask` placed after the creatures in every list (Decision 4) |
| Architecture document | § 5.3 PLACE CHANGE and § 6.5 F0 item 2, § 13.2's "World structure's one loading step": replace with ADR-0004's two lists and this record's tasks; § 6.3's tree with Decision 1 (`Place` under `PlaceRoot`); § 6.7's "not measured" with Decision 5; § 10.1's streaming line with Decision 2; § 19 rows 6 and 26 closed |
| System 35 (Title) | Always pass `leave_place_task` when asking for a Loading (a failed load to Title leaves a partial place held) |
| `tests/run.sh` owner | Fail a run whose engine output holds `RID allocations of type` (a leaked server RID, P3, P7) |

### What this record assumes of systems 3, 26 and 27, and of ADR-0005

Added to ADR-0001's list and the architecture's § 10.3:

| Who | Assumed | If decided otherwise |
|---|---|---|
| 3 World structure | A place change in play goes Exploring, Crossing, Loading (Game flow rule 11's notes); no seamless crossing | A seamless crossing needs streaming (Decision 2) and removes Decision 10 |
| 3 | The party is in one place at a time; a place is loaded whole | Two places drawn at once revise Decisions 1 and 9 |
| 3 | Arrival points are placements of the manifest | Another source adds a manifest field and changes `arrival` only |
| 26 World state | `game/world` may be registered as a game-wide record by World structure | Another owner of "where the party is" takes the field |
| 27 Save and load | A save is refused during Loading; a load's request passes `leave_place_task(&"")` then reads | If a save may happen mid-load, the collect order changes |
| ADR-0005 | As committed: `CollectStep.collect()`; World structure a Node set up before `add_child`; App's `_exit_tree()` calls `teardown()` in reverse Boot order; `ModeAsker` tokens made at Boot by App; `SaveAndLoad.bind_places` once at stage 10 | `setup`'s parameter list changes; the loader does not |

## Review record

Written 2026-12-12; not yet reviewed.
