# ADR-0008: Scene management and area loading

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-12 (revised 2026-12-13 after the technical director's review)

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), agents' cloud container, Linux, headless,
no graphics card. Sources: the threaded-load spike (`prototypes/threaded-load-spike/README.md`);
its full report `prototypes/threaded-load-spike/REPORT.md`; this record's probes in
`prototypes/adr-probes/adr-0008/` (Jolt on the main thread, edge removal on, navigation async off,
`--fixed-fps 60`); the reviewer's map probe in `prototypes/adr-probes/adr-0008/review/`, re-run by
this record's author.

From the spike, taken as given: files load on threads at no visible main-thread cost; the Jolt
trimesh is built on the main thread when a body first enters a space (7.7 ms for 10,082 triangles,
35 ms for 40,328), node or server body alike; a worker-thread build failed 13 in 100; chunks of about
2,500 triangles built one a frame in a scratch space, then moved, gave a worst slice of 3.3 to 3.5
ms; a region is ready at the next physics tick with async off; `map_force_update` is marked deprecated in the online 4.7 class
reference (REPORT 6c; not in the pinned reference);
`use_sub_threads` leaves dependencies cached; no cancel call; the type hint is not checked.

| Probe | What it showed (MEASURED) |
|---|---|
| P1 swap in one call | Ray hits A's floor, misses after the free, hits B's after the add; 165 µs. A path in that call still used A's freed region; B's from the next frame |
| P2 `queue_free` vs `free` | Queue-freed node body still answers in the same call; `free` removes it at once. Either way server bodies and regions stay, frames later. A body whose only shape reference was node metadata lost its collision silently when the node went |
| P3 leaks at exit | Region left: a `11NavRegion3D` leak line. Body left while its shape lived in a late-freed script object: signal 11 crash, 3 of 3. Body left with the shape released first: a leak line, no crash |
| P4 tree order | `_ready` and `_exit_tree` children first; a subtree freed in the tree gets its root's predelete before its children's `_exit_tree` |
| P5 hand-stepped harness | Threaded files arrived at stepped frames 30, 36, 42; synchronous at frame 1 every run. Hand-stepped frames never sync navigation (id 0 after 400); one engine tick does. After `abandon()` no ray hit; cache empty a frame after the task was dropped |
| P6 quit, requests in flight | No crash, 3 of 3; a `4 ObjectDB instances` warning |
| P7 node holding body, shape, region at quit | Not freed: two leak lines, no crash. Freed in `_exit_tree`: clean, 3 of 3 |
| P8 `begin()` cost, progress | 200 `load_threaded_request` calls: 386, 403, 436 µs. Shapes, navigation meshes and a scene without external files report progress 0.00 then 1.00 only |
| Q class maps, async off | A map never made active: id 0 at every tick, region or not. Active, empty or with an empty region: 0, then 1 at the second physics tick |

Every engine name used was found in the 4.7.2 class reference (`godot --doctool`). Not measured: the
render side, a cold disk, the owner's machine, Windows, macOS.

## Decision Makers

The architecture coordinator and this record's author (lead-programmer role), under the owner's
delegation; the owner may overrule.

## Summary

A whole place loads behind the Loading screen; nothing streams in play. World structure is the `PlaceRoot` node and swaps one `Place` node under
it, never by `change_scene_to_*`. It hands Loading two tasks: `LeavePlaceTask` (run once: tell
travellers, collect, `area_left`, free everything by hand in one slice) and `LoadPlaceTask` (re-run by
"try again": threaded requests, then one main-thread step a slice: collision chunks built in a
scratch space, moved and proved by the cell's probe, scenes instanced, regions added; done when every
active class map's `map_get_iteration_id` has moved). Every RID World structure makes is in one ledger and freed by hand.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (scene tree, resource loading), Physics, Navigation |
| **Layer** | Core (World structure, system 3) |
| **Knowledge Risk** | HIGH (4.5 to 4.7 are past the model's knowledge, `VERSION.md`; Jolt default from 4.6) |
| **References Consulted** | `docs/engine-reference/godot/`: `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/physics.md`, `modules/navigation.md`. None covers threaded loading, freeing server RIDs, tree order or map sync, so each is measured |
| **Post-Cutoff APIs Used** | `NavigationServer3D.map_set_use_async_iterations`, `region_set_use_async_iterations`, the settings `navigation/world/map_use_async_iterations` and `region_use_async_iterations` (in the 4.7.2 class reference; behaviour MEASURED: spike, P1, Q); Jolt (`modules/physics.md`; MEASURED). `@abstract` (4.5) |
| **Avoided** | `map_force_update` (marked deprecated in the online 4.7 class reference; threaded-load spike REPORT 6c; not in the pinned reference); `use_sub_threads = true`; `change_scene_to_*`; `queue_free` for place content; `StaticBody3D` and `NavigationRegion3D` nodes for cells and parts; server calls from a worker thread; `load_threaded_get` before the status has left `IN_PROGRESS` (it blocks) |
| **Verification Required** | On a real machine: the render side of a cell's arrival and a cold disk (Validation 16, 17). On every engine upgrade: P1 to P8, Q and the spike's Q2, Q5, Q6 again |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001, ADR-0002 (the `WarmUpTask` in every list; the render bridge on `place_loaded`), ADR-0003, ADR-0004, ADR-0005, ADR-0006 (the catalogue rows of its five signals; R and D listeners), ADR-0007. ADR-0001, ADR-0002 and ADR-0003 are Proposed; The others named are Accepted (2026-12-13). The parts resting on a record still Proposed stay blocked until that record is accepted. |
| **Enables** | ADR-0017 (`PlaceRoot`, `setup`'s `party_view`); ADR-0018 (Decision 4's lists, the creature task); System 3's design document; the place-loading stories; Movement's `place_at` task; the query and navigation stories, which read cell states; the combat room's launch |
| **Blocks** | Every story that loads, leaves or queries a place; the place harness |
| **Ordering Note** | What each gives: ADR-0001 the baked place (manifest, cells, parts, probes); ADR-0003 `WorldState` and its cell, place and `set_place` calls; ADR-0004 the `LoadingTask` contract, `request_loading(leave_tasks, tasks, then_mode, asker)`, F0's order and closing; ADR-0005 `CollectStep`, `setup` before `add_child`, `teardown()`, `ModeAsker` tokens handed at Boot, and the narrow base `PlaceTasks` that `SaveAndLoad.bind_places` is typed on (ADR-0005 owns the base; this record writes the class that implements it); ADR-0007 `ValidationReport` and the knobs file form. Records written later (ADR-0010 collision and navigation, ADR-0002's warm-up) get asks, never a dependency |

## Context

### Problem Statement

Crossing between baked places (ADR-0001), loading a save and the combat room's "try again" each
tear one place down and build another while every service lives on. Four failures are silent: a
query seeing a cell not yet or no longer there; a path into a cell whose navigation has not synced;
a body or region outliving its place (P2, P3); the old place's values never written to the store.
This record decides the loader, the place's Loading tasks, readiness and the test harness.

### Current State

No code. The records in the Ordering Note give the pieces; the threaded-load spike has reported.

### Constraints

- Jolt, physics on the main thread; queries from `_process` see static changes in the same call (§ 6.6).
- Loading runs in F0, one slice a frame, one task at a time; a slice never waits on a thread; a
  deferred call pending when `step_loading` starts is a fault (ADR-0004 Decisions 3, 4).
- No machine time in game code (ADR-0004): a slice is bounded by a step count from data.
- The world clock stopped in Loading does not stop the engine's physics ticks (ADR-0004 pins 60 a
  second); navigation sync happens on those ticks (P5, Q).
- Tests run under `--fixed-fps 60`, where a frame takes almost no wall time (P5, P6).

### Requirements

- Every cell of the place is queryable and its navigation answers before Exploring.
- No query sees a body of a cell marked not ready, nor misses a cell marked ready.
- Continuous values of the place left are in the store before anything of it is freed (TD-S1).
- Leaving happens once per Loading; a retry never clears state it should keep.
- Nothing World structure makes outlives its place, an abandoned Loading or the game.
- A test loads one place, with no file on disk, and counts frames.

## Decision

### Decision 1: the tree, and one `Place` node swapped under `PlaceRoot`

```
WorldViewport (SubViewport)
 +- PlaceRoot (WorldStructure, a Node3D)  set up and added by App at Boot stage 10 (e)
     +- Place (Node3D)                    one at a time; none at Title or before the first load
     |   +- Sun (DirectionalLight3D)      from the manifest's sun_direction
     |   +- Cells (Node3D)                cell_<x>_<z>: an instance of cell.scn, meshes only
     |   +- Parts (Node3D)                one picture per part
     +- Figures, PartyView, Effects       built first (PartyView by the render bridge, 10 (b));
                                          added here by setup; live across places
```

World structure is the `PlaceRoot` node itself (ADR-0005 lists it among the Nodes set up before
`add_child`). `Place` holds only what the bake made; cell and part collision are server bodies and
navigation regions are server regions, none a node (Decision 6). A place change frees one `Place` and
adds another; no `change_scene_to_*` in game code. Why: App and every service survive (§ 6.3); P1
measured the swap in one call, queries seeing old, nothing, then new. A fight changes nothing in the
tree (Game flow rule 13). The Sun's other settings are ADR-0002's, set by RenderBridge on
`place_loaded`.

### Decision 2: a whole place loads behind Loading

Every cell and part is built inside one `LoadPlaceTask`, with Loading the base mode. No cell loads or
unloads during Exploring. Why: the physics and file side of a cell's arrival slices to 3.5 ms (spike),
but mesh upload and material compile, the likeliest large costs, cannot be seen headless
(Validation 16). Streaming, if that check passes, is an amendment reusing `CellJob`.

### Decision 3: the bake cuts each cell's collision into chunks (a revision of ADR-0001)

Each cell's collision is written as several `ConcavePolygonShape3D` chunks of at most
`collision_chunk_max` triangles (2,500 to start, bake data), each with its own ground-kind face
table. The loader makes one server static body per chunk; a cell with one chunk still loads (longer
slice). Why: the cost sliced is the Jolt build, per shape; the bake already writes the face table,
which must follow the cut (Alternative 3). Measured: worst slice 8 ms to 3.3 ms, and 35 ms to 3.5
ms for a cell four times larger (spike). The exact fields are under Asks.

### Decision 4: the place's Loading tasks

The asker builds the lists; World structure makes the two tasks through `PlaceTasks`:

| Case (asker) | `leave_tasks` (run once) | `tasks` (re-run by "try again") | then |
|---|---|---|---|
| Crossing in play (World structure, from Crossing) | `leave_place_task(B)` | `load_place_task(B)`; creatures (Creature behaviour's `creature_task()`, ADR-0018 Decision 12); Movement's `place_at(arrival id)`; `figures_task`; `WarmUpTask` | Exploring |
| Load a save (Save and load) | `leave_place_task(&"")` | read; reseed; build party (`PartyBuildTask`, ADR-0018 Decision 9); `load_place_task(&"")`; creatures; `place_at(saved)`; `figures_task`; `WarmUpTask` | Exploring |
| New game (Title's owner, 35) | `leave_place_task(&"")` | new-game task (clear, master seed, reseed); build party (`PartyBuildTask`, ADR-0018 Decision 9); `load_place_task(start)`; creatures; `place_at(start arrival id)`; `figures_task`; `WarmUpTask` | Exploring |
| Combat room launch (App, `GameFlow.start(boot_mode, launch_tasks, then_mode)`) | none | new-game task (clear, master seed, reseed); build party (`PartyBuildTask`, ADR-0018 Decision 9); `load_place_task(room)`; creatures; `place_at(room arrival id)`; `figures_task`; `WarmUpTask` | Exploring |
| Combat room "Try again" (Game flow's stand-in Defeat) | `leave_place_task(&"")` | as the launch | Exploring |

`figures_task` (`&"figures"`) is ADR-0014's: it builds every figure of the place. `WarmUpTask`
(`&"render_warm_up"`) is ADR-0002's, from `RenderBridge.warm_up_task()`, last so it sees every figure.

Walk-throughs that follow from the lists: at launch and from Title no place is held, so the first
`leave_place_task` reports `DONE` in its first slice. Loading a save whose place is the one held frees
it and builds it again: deliberate, since the store is replaced and nothing in the old build is worth
reusing. `load_place_task(&"")` reads the place from the store at `begin()` (Decision 9), after the
read. **Movement's `place_at` task resolves its arrival at its own `begin()`**, by
`WorldStructure.arrival(arrival_id, out)`, which finds the `Placement` with `arrival = true` and that
id in B's `manifest.placements` (ADR-0001); an id B does not have is `FAILED` with
`sys.loading.arrival_unknown`, never the origin (an ask of Movement's stories).

**The played flag.** World structure marks the held place *played* when the level in force first
becomes Running with it held and its load `DONE` (heard from ADR-0004's `level_changed`; the handler
only records). A place never played has had nothing happen in it.

**`LeavePlaceTask`** (`task_id` `&"leave_place"`), in `leave_tasks`:

| | What it does |
|---|---|
| `begin()` | Notes the place held, if any, and the destination; touches nothing |
| Slice 1 | No place held: `DONE`. Held but not played: frees it as `free_held(silent)` does (Decision 6: no collect, no announcement, no store call); `DONE`. Played: announces `place_change_began(from, to)`; `PROGRESSED`. Owners of things that cross with the party answer at the drain after `step_loading` (ADR-0004 Decision 3 step 4), so before slice 2; they do nothing when `to` is `&""` (a load: the read replaces the store) |
| Slice 2 | In one call, no query between: `CollectStep.collect()`; announce `area_left(from)`; `free_held(told)`: every cell `NOT_LOADED` in `CellStates`, every body and region freed (Decision 6), parts out through `PartRegistrar.remove_part`, `Place` removed and freed, then `WorldState.cell_unloaded` per cell (the last unloads the place, ADR-0003 Decision 3) and `cell_unloaded` announced per cell; `DONE` |
| `abandon()` | Nothing: it holds no request or half-made thing. Abandoned between slices (closing), the place stays held and teardown frees it |
| `failure_text_key()` | Never `FAILED`: every call it makes is to memory it owns |

Why the unload in one slice: a cell must never be half in the space while marked not ready (§ 6.6),
and it is cheap: 0.13 to 0.22 ms a cell of four chunk bodies (spike), about 5 ms for 25 cells
(GUESSED from that). Why slice 1 apart: answers are deferred to the drain after the step (§ 7.3), so
the travellers' `set_place` must land before the collect and the unload.

**`LoadPlaceTask`** (`task_id` `&"load_place"`), in `tasks`:

| | What it does |
|---|---|
| `begin()` | If a place is held (only a place this run built, before a retry): `free_held(silent)`, since it was never played. Takes finished strays (Decision 7). Resolves the name (`&""`: the store's `game/world.place`); finds its manifest (none: the first slice fails with `sys.loading.place_unknown`); makes the `Place` node and Sun (not yet in the tree), one `CellJob` per cell and one `PartJob` per part, the scratch space (`space_create()`, never active); requests every file, chunks first (P8: 200 requests in 0.4 ms); sets every cell `LOADING` |
| Each slice | 1. Polls each open request once: `FAILED` fails the task (`sys.loading.file_failed`); `LOADED` is a unit of progress, and so is a rise of the file's progress fraction (P8: it rarely moves; it costs nothing to count). 2. Runs at most `load_steps_per_slice` main-thread steps whose files are in, per cell in this order: (a) per chunk: take the shape, check `is ConcavePolygonShape3D` (else `sys.loading.wrong_type`), make the body shape first in the scratch space (the Jolt build); (b) every chunk body to the world space, in `PlaceCell.chunks` order (cells in manifest order, so the commit order is stable), on layer 1 (a `body_only` chunk: layer 3; parts: layer 2; ADR-0010 Decision 1), then check each with `body_get_space` (else `sys.loading.cell_probe_failed`), then the probe ray with every part's body excluded: it must hit one of this cell's bodies within 0.01 m of the expected point (else the same key); the cell is `QUERYABLE`; (c) take the scene, check `is PackedScene`, `instantiate()`, add under `Place/Cells`; (d) per size class with a mesh in this cell: take it, check `is NavigationMesh`, make the region (async off, transform, mesh, the class map), `NavMaps.set_region`, record the map's id. Then per part: body built in the scratch space, moved to the world at its rest transform, `PartRegistrar.add_part` (with `PlacePart.id` as a `StringName`), picture under `Place/Parts`. Then `Place` goes under `PlaceRoot`. 3. When every step is done, for each class map: if no region of that class was added in this place, it counts as synced at once; else synced when `map_get_iteration_id(map)` has moved past the largest id recorded for it. 4. `PROGRESSED` if a unit was done, `WORKING` if none, `DONE` when all are: the scratch space freed, every cell marked navigation-ready, then **the store is told**: `WorldState.cell_loaded` and the `cell_loaded` announcement for every cell, `game/world`'s field `place` written through World structure's `FieldWriter.set_field`, `place_loaded(place)` announced |
| `abandon()` | Lets go of what is in hand: finished requests are taken, the rest go to the stray list; bodies in the scratch space are freed, then their shapes dropped, then the scratch space. Cells already `QUERYABLE` stay in the held place (finished work), freed by the next `leave_place_task` or `begin()`. Half-made cells are freed and set `NOT_LOADED`. After `DONE` it has nothing in hand |
| `failure_text_key()` | The first failure's key, as above (Text's `sys` group, ADR-0007) |

The store hears of a cell only at `DONE`, so a failed or retried load never makes the store unload a
place (which would clear a traveller's lost-on-unload state), and an unplayed place is freed with no
store call. ADR-0003's `cell_loaded` of a cell already counted is a no-op (ADR-0003 Key Interfaces;
a retry after a later task failed tells it twice). Why this step order: the spike's best (chunk builds carry
the Jolt cost; the other steps cost 0.1 ms or less). Why a count from data: a slice cannot be timed
in game code; ADR-0013 tunes it (spike: one step a slice, 74 to 77 frames for nine cells; a 4 ms
budget, 15 to 18). Why the place goes into the tree last: nothing is drawn until every cell is in,
and the warm-up sees the whole place.

### Decision 5: when a cell may be queried, and when its navigation answers

`CellStates` holds per cell of the held place a `WorldQuery.CellState` (`NOT_LOADED`, `LOADING`,
`QUERYABLE`) and one navigation-ready flag per size class. Only World structure writes it;
`PhysicsWorldQuery` and `ServerNavQuery` read it.

- **Queries.** A cell is `QUERYABLE` from the call in which every chunk body is in the world space
  and its probe hit one of them, and stops in the call its bodies leave. A cell with no collision (no
  chunk, no probe) is `QUERYABLE` once its scene is in: a ray passes through it, which is its truth.
- **Navigation.** The project sets both `navigation/world/*_use_async_iterations` to false. `NavMaps`
  makes one map per size class at Boot with `map_create()`, `map_set_active(map, true)`,
  `map_set_use_async_iterations(map, false)`, and the cell size and height the bake used; each region
  is made with async off. Q measured that a map never made active never syncs (its id stays 0). A
  cell's navigation for a class is ready when `map_get_iteration_id(map)` has moved past the id
  recorded when its region was added: the next physics tick (spike; P1). NavQuery's rule for a path
  through a cell not ready is ADR-0010's (an ask): the engine answered on a freed region for one tick
  (P1) and gave empty or cut paths before sync (spike).
- **Before Exploring** every cell is `QUERYABLE` and navigation-ready, since `LoadPlaceTask` ends only
  then and `place_at` runs after it (§ 6.6's "`place_at` after the arrival cell is queryable" holds by
  order).

### Decision 6: server bodies; every RID in one ledger; how a place is freed

Cell chunks and parts are static bodies made through `PhysicsServer3D` (shape, transform, then
space); regions through `NavigationServer3D`. World structure keeps one `LoadedPlace` record per held
place: per cell its bodies and the shapes they use, its regions, its scene node; per part its body,
shape and picture. Every body, region and scratch space is entered in it in the call that makes it
and leaves it in the call that frees it. `free_held(mode)` frees a held place: every cell
`NOT_LOADED`, then per body `free_rid` and then its shape dropped, per region `free_rid`, parts out
out through `PartRegistrar.remove_part`, `Place` removed and `free()`d, the record cleared; with `told` it then tells the
store and announces `cell_unloaded` (only for a place whose load reached `DONE`); with `silent` it
does neither. ADR-0003 has no call that un-counts cells without clearing state, so a silent free of
a `DONE` but unplayed place (a later task failed) leaves the store counting its cells and
`game/world.place` naming it. **Invariant:** this is harmless on every path today, because what
follows always re-tells or replaces the store: from Title only a new game or a read, and a good
read and `clear()` both empty the loaded-cell counts (ADR-0003); a failed read leads only to Title; a combat-room retry re-tells the same cells (a
repeated `cell_loaded` is a no-op, ADR-0003). A new path after such a failure must keep it.

`LeavePlaceTask` and `LoadPlaceTask` may hold World structure in a `var`: a task is not an
adapter, and ADR-0004 abandons every task before App's closing step.

What each rule rests on:
- **Free server RIDs by hand.** P2: freeing nodes leaves server bodies and regions in place.
- **Hold the shape while its body lives.** P2: a body whose only shape reference went lost its
  collision silently.
- **Free everything before the engine shuts down.** P3: a body left at exit while its shape lived in a
  late-freed script object crashed the engine; P7: freed in `_exit_tree`, no message; left, a leak
  line. These are exit-path effects only: a killed process frees nothing and needs nothing.
- **No layer change first.** P1: after `free_rid` a ray in the same call already misses, so a
  collision layer 0 step before it adds nothing; it is dropped.
- **`free()`, never `queue_free()`**, for place content. P2: queue-freed content still answered in
  the same call.
- **No work in tree callbacks under `Place`.** P4's order is not one to rely on; cell scenes and
  part pictures carry no script, and World structure frees in its own order.
- **Teardown.** `WorldStructure.teardown()` (safe twice) does `free_held(silent)`, frees scratch
  spaces and the class maps, takes finished strays, disconnects. App calls it in reverse Boot order
  from `close_if_asked`, the last `f7_between` step, never from a place task; `_exit_tree()` is the
  net (ADR-0005). `live_rid_count()` gives the ledger's size for tests.

**The ledger's four read views**, made once with it at stage 7 and answering for the held place:
`ground_view()` (WorldQuery), `room_sound_view()` (Sound), `chunk_light_view()` (Figures) and
`render_view()` (the render bridge, which never holds the world node). None allocates per call;
what they answer changes only inside `LeavePlaceTask` and `LoadPlaceTask`.

Parts are made at the manifest's rest transform; the part's owner (14) moves each to its saved
transform with `move_part` in its answer to `place_loaded`, in Loading, before Exploring.

### Decision 7: files, and requests nobody wants

`PlaceFiles` (`@abstract`) gives the loader files: `request`, `status`, `take`.
- `ThreadedPlaceFiles` (the game): `load_threaded_request(path, "", false)`, `load_threaded_get_status`
  with its progress array, and `load_threaded_get` only once the status has left `IN_PROGRESS`. It
  counts requests per path: a second request of a path in flight joins it and needs its own take.
- `MemoryPlaceFiles` (tests): a table from path to a resource built in memory; `LOADED` at once. P5:
  a synchronous source gives the same frame count every run; threaded files took 30 to 42 stepped
  frames.

The loader checks each resource's class itself. There is no cancel, so World structure keeps a
**stray list** of requests an abandoned task left in flight, polls each once in every later
`LoadPlaceTask.begin()` and slice and at teardown, and takes it when finished. At exit a stray in
flight leaves only an engine warning (P6).

### Decision 8: collect, then `area_left`, then free

The collect before a place unloads is the first call of `LeavePlaceTask` slice 2, the slice that
frees: `CollectStep.collect()` (ADR-0005), in F0 with Loading in force, so nothing moves between
collect and free. Then `area_left(place)`, then the free in the same call.

**What `area_left` may cause** (for ADR-0006's defer graph). Emitter: World structure, in F0,
`LeavePlaceTask` slice 2, between the collect and the free; played places only. R records only; D
defers its answer to the drain after `step_loading`.

| Listener | R or D | Its answer | May announce |
|---|---|---|---|
| Hits | D | Every shot in flight in that place is spent (rule 29): no hit, no harm | Nothing |
| Conditions | D | The place's creatures' conditions are gone with them (rule 27); not an ending of rule 16's list. Heroes' conditions travel, untouched | Nothing |
| Creature behaviour | D | Stops thinking (rule 40); removes the bodies and their stat bearers (ADR-0018 Decision 12) | Nothing |
| Roster | D | Drops its creatures' records | Nothing |
| Sound | R | Ends world and stage voices | Nothing |
| Figures | R | Frees its figures in its next step (ADR-0014) | Nothing |
| HUD | R | Drops its pieces of the place | Nothing |
| Combat presentation | R | Drops its pieces of the place | Nothing |

This record relies on no order among these answers: each drops only what it owns, by id.

No answer announces anything: nobody is left in the place to hear. A listener that must announce
on `area_left` needs an amendment here first, naming the signal.

The answers must not query the world: the old place is `NOT_LOADED`. A place never played gets
no collect and no `area_left`: nothing happened there, and what later tasks of a failed run made
(creatures) is theirs to clear in their own `begin()` (ADR-0004: `begin()` leaves a task safe to
run again). On a LOAD the collect writes values the read then replaces: harmless, and it keeps a
failed read from losing them (ADR-0003 Decision 12).

### Decision 9: when a place unloads, and who moves a record's `place`

- **A place unloads only inside a Loading** (`LeavePlaceTask` slice 1 or 2, `LoadPlaceTask.begin()`)
  or at teardown. Without streaming all its cells leave in one call, so the store's "last cell out"
  (ADR-0003 Decision 3) is that call.
- **A record's `place` is moved by the thing's owning system**, `set_place(id, kind, place)` on its own
  `FieldWriter` (ADR-0003 Key Interfaces),
  written through when the thing changes place. A thing that crosses with the party (a follower, 47)
  is moved in its owner's answer to `place_change_began(from, to)`, a frame before the collect and
  unload; nothing when `to` is `&""`. World structure moves no other system's record. Why: ADR-0003
  gives the field to the owner; only it knows whether its thing goes along.
- **Where the party is** is World structure's game-wide record `game/world` (kind `world`), kept field
  `place` (`StringName`), written through at `LoadPlaceTask` `DONE`; registered by World structure,
  which keeps the `FieldWriter` for kind `world`.

### Decision 10: a displaced crossing

World structure asks for Crossing (overlay, priority 80), then for Loading from it (Game flow rule
11's notes). If that request is answered `NO` or later told `displaced` (ADR-0004 keeps nothing), it
keeps the crossing pending and asks again by a deferred call the next time `top_changed` shows its
own Crossing on top; never in the frame it was refused. Told `closed_from_outside` for Crossing, or
on `closing_began`, it drops it. Why: after a Notice the party would stand under Crossing with
nobody to end it; after a Defeat, base change or closing the crossing no longer applies.

### Decision 11: manifests are read once at Boot

`PlaceCatalog.load_all` reads every `assets/baked/<place>/manifest.res` in a Boot stage after the
data and before Save and load. Per manifest it checks: the class is `PlaceManifest`; every path
exists; cell ids are unique; its `nav_classes` equal the data file's (ADR-0010's
`world_nav_classes.json`, read at stage 2: names, figures, order). `NavMaps` and `ServerNavQuery`
take that data list. A
failure is `REFUSED` in ADR-0007's `ValidationReport`, naming the file and the check; that place
cannot be loaded (`sys.loading.place_unknown`). A refused launch place is a `STOP`. `add_manifest`
runs the same checks but the paths' existence, for tests. Manifests are kept until quit and handed
to `SaveFile.read` (ADR-0003), whose load check reads every manifest.

### Decision 12: the harness, and how tests drive a place

`tests/harness/place_harness.gd` (a script; no scene file) builds under the test's `scene_root` a
`SubViewport` with its own `World3D`, and in it a set-up `WorldStructure` with: a `PlaceCatalog` given
one test place by `add_manifest`; `MemoryPlaceFiles`; `NavMaps`, `CellStates`, a real `MoverRegistry` (its `registrar()` handed to World structure),
`PhysicsWorldQuery`, a real `WorldState`, a `RecordingCollectStep`, a `RecordingModeRequests` (or
the real `GameFlow` with a `FrameLoop` set up with `driven_by_engine` false). The test place comes
from `tests/support/factories/test_place_maker.gd`: two cells with two chunk shapes each, one
navigation mesh per class, one part, two rooms (one with a sound id), built in memory, no file written. `step(n)` runs, per frame,
`frame_loop.run_frames(1, 1.0 / 60.0)` then `await physics_frames(1)`: P5 measured that hand-stepped
frames never sync navigation, and one engine tick does. A test of `ThreadedPlaceFiles` awaits engine
frames until `DONE` within its frame limit and asserts no frame count.

### Architecture Diagram

```
 Boot: PlaceCatalog <- manifests (checked) ; NavMaps (active, async off) ; CellStates ;
       stage 10 (e): world.setup ; register_fields ; add_child(world) ; bind_places(place_tasks())
 asker -> request_loading([leave_place_task], [... load_place_task ...], &"exploring", asker)
 F0: apply_pending | drain | step_loading -> current task's slice | drain
   LeavePlaceTask  s1: unplayed: free silent, DONE | played: place_change_began
                   [drain: owners set_place]
                   s2: collect -> area_left -> free_held(told) -> cell_unloaded x N
                   [drain: shots spent, conditions dropped, creatures removed]
   LoadPlaceTask   begin: free a failed run's place silently; requests; scratch space; jobs
                   slices: poll -> steps: chunk build | move, body_get_space, probe -> QUERYABLE
                           | instance | add | regions -> parts -> Place added -> maps synced
                   DONE: nav ready; store told of every cell; game/world.place; place_loaded
 Reads: PhysicsWorldQuery and ServerNavQuery -> CellStates
```

### Key Interfaces

```gdscript
# PlaceTasks: ADR-0005's narrow base (its Key Interfaces); SaveAndLoad.bind_places is typed on it.
#   @abstract func leave_place_task(to_place: StringName) -> LoadingTask
#   @abstract func load_place_task(place_name: StringName) -> LoadingTask

# src/world/world_place_tasks.gd
## World structure's adapter for PlaceTasks, made once in setup. Holds only Callables of World
## structure's methods, never World structure in a var (ADR-0005 Decision 3).
class_name WorldPlaceTasks extends PlaceTasks
func _init(make_leave: Callable, make_load: Callable) -> void
## Always safe in leave_tasks: DONE at once when no place is held. &"" when the destination is
## not known (a load); owners then do nothing.
func leave_place_task(to_place: StringName) -> LoadingTask
## &"" means the place the store's game/world record names, read at begin().
func load_place_task(place_name: StringName) -> LoadingTask

# src/world/place_files.gd
## How the loader gets baked files.
@abstract class_name PlaceFiles extends RefCounted
enum Status { IN_FLIGHT, LOADED, FAILED }
## Starts loading path. A path asked twice must be taken twice.
@abstract func request(path: String) -> void
## One poll; never blocks. progress_out[0] gets the fraction, 0 to 1.
@abstract func status(path: String, progress_out: Array[float]) -> PlaceFiles.Status
## Only after status() left IN_FLIGHT; null when FAILED. Ends one request of path.
@abstract func take(path: String) -> Resource
## Requests made and not yet taken.
@abstract func open_count() -> int
class_name ThreadedPlaceFiles extends PlaceFiles   # load_threaded_*, use_sub_threads false
class_name MemoryPlaceFiles extends PlaceFiles     # tests: path -> resource, LOADED at once
func add_resource(path: String, res: Resource) -> void   # MemoryPlaceFiles only

# src/world/place_catalog.gd
## Every place's manifest, read and checked once at Boot (Decision 11). Read-only after.
class_name PlaceCatalog extends RefCounted
func _init(nav_classes: Array[NavClass], logger: Log) -> void   # the data file's list
## Reads every <root>/<place>/manifest.res; a failed check adds a REFUSED entry.
func load_all(root: String, report: ValidationReport) -> void
## Tests: the same checks but the paths' existence.
func add_manifest(manifest: PlaceManifest, report: ValidationReport) -> void
func has_place(place_name: StringName) -> bool
func manifest_of(place_name: StringName) -> PlaceManifest   # null when unknown or refused
func manifests() -> Array[PlaceManifest]                   # for SaveFile.read (ADR-0003)

# src/world/cell_states.gd
## Per cell of the held place: query state and navigation readiness per class. Written by
## World structure only; read by PhysicsWorldQuery and ServerNavQuery. Refilled, never replaced.
class_name CellStates extends RefCounted
func _init(cell_size: float, class_count: int) -> void
func state_at(point: Vector3) -> WorldQuery.CellState   # NOT_LOADED outside every cell
func nav_ready_at(point: Vector3, size_class: int) -> bool
func set_state(cell_id: String, square: Rect2, state: WorldQuery.CellState) -> void
func set_nav_ready(cell_id: String, size_class: int, nav_ready: bool) -> void
func clear_all() -> void

# src/world/nav_maps.gd
## One active NavigationServer3D map per size class, async off, made at Boot (Decision 5).
class_name NavMaps extends RefCounted
func _init(classes: Array[NavClass], cell_size: float, cell_height: float) -> void   # the data list
func map_of(size_class: int) -> RID
func class_count() -> int
## The held place's region of cell_id for a class, for a path's included_regions (ADR-0010
## Decision 12); RID() when not loaded. Every region stays on its class's one map.
func region_of(cell_id: String, size_class: int) -> RID
## World structure only: entered as a region is made, cleared by free_held.
func set_region(cell_id: String, size_class: int, region: RID) -> void
func clear_regions() -> void
func teardown() -> void

# src/world/world_tuning.gd: assets/data/world/world_knobs.json (ADR-0007's form)
class_name WorldTuning extends RefCounted
var load_steps_per_slice: int     # whole, 1 to 64; starts at 1, raised only from a benchmark file (ADR-0013 Decision 6)

# src/world/cell_job.gd: one cell's files and steps; the unit streaming would reuse
class_name CellJob extends RefCounted
enum Step { CHUNK, MOVE_AND_PROBE, SCENE, NAV, DONE }
func _init(cell: PlaceCell, origin: Transform3D) -> void
## The cell's file paths, chunks first.
func paths() -> PackedStringArray
## The next step, or DONE; next_step_ready() is true when that step's file is in.
func next_step() -> CellJob.Step
func next_step_ready(files: PlaceFiles) -> bool
## Runs one step; false with fail_key set on a failure.
func run_step(files: PlaceFiles, ledger: LoadedPlace, space: RID, scratch: RID,
    maps: NavMaps, cells: CellStates, part_bodies: Array[RID]) -> bool
func fail_key() -> StringName
class_name PartJob extends RefCounted   # CellJob's methods, for one PlacePart
func _init(part: PlacePart) -> void

# src/world/loaded_place.gd: the ledger (Decision 6). Made at Boot stage 7, refilled in place,
# never replaced; written by World structure and its jobs only; read through its four views.
class_name LoadedPlace extends RefCounted
var place_name: StringName
var place_node: Node3D
var done: bool          # the load reached DONE (the store was told)
var played: bool        # Decision 4, the played flag
func add_body(cell_id: String, body: RID, shape: Shape3D, chunk: CellChunk) -> void
func add_region(cell_id: String, size_class: int, region: RID, iteration_id: int) -> void
func add_part(part: PlacePart, body: RID, shape: Shape3D, picture: Node3D) -> void   # keeps its kind tables
func cell_ids() -> PackedStringArray
func rid_count() -> int
## The read-only view handed to PhysicsWorldQuery; follows whichever place is held.
func ground_view() -> GroundKinds
## The read-only view handed to App for Sound's ListenerView (ADR-0012); same lifetime.
func room_sound_view() -> RoomSounds
## The read-only view for ADR-0014's GroundLightSource adapter; same lifetime.
func chunk_light_view() -> ChunkLightView
## The read-only view for ADR-0002's render bridge (stage 10 (b)); same lifetime.
func render_view() -> PlaceRenderView
## Frees every body (then its shape), region and node it holds, in Decision 6's order.
func free_all(cells: CellStates, parts: PartRegistrar) -> void

# src/world/ground_kinds.gd
## Read-only view of the ledger: a hit's ground kind from its body's chunk or part table (ADR-0001).
class_name GroundKinds extends RefCounted
## &"" when body is neither a chunk nor a part of the held place.
func ground_kind(body: RID, face_index: int) -> StringName
## The held place's PlaceManifest.fall_out_height; -INF when none is held.
func fall_out_height() -> float

# src/world/chunk_light.gd
## One per chunk, made once when its body is entered at load; never per frame.
class_name ChunkLight extends RefCounted
var faces: PackedVector3Array      # the shape's faces (get_faces()), 3 corners a face, local space
var face_light: PackedByteArray    # CellChunk.face_light, 12 bytes a face; empty when body_only
var to_local: Transform3D          # world to the shape's local space (identity today: built in place)

# src/world/chunk_light_view.gd
class_name ChunkLightView extends RefCounted
## null when body is not a chunk of the held place.
func chunk_light(body: RID) -> ChunkLight

# src/world/place_render_view.gd
## The held place for the render bridge (ADR-0002). Both answers change only inside LeavePlaceTask
## and LoadPlaceTask; neither allocates per call. Faked by FakePlaceRenderView.
@abstract class_name PlaceRenderView extends RefCounted
## The held place's PlaceManifest from its load's DONE (before place_loaded is announced) until it
## is freed; null when no place is held or its load is not DONE.
@abstract func manifest() -> PlaceManifest
## The room number at point over the held place's PlaceCell.rooms (ADR-0002 Decision 12's rule;
## 0.14 to 0.74 us measured there); -1 in no room box, outside every cell, or with no place held.
@abstract func room_at(point: Vector3) -> int

# src/world/room_sounds.gd
## Read-only view of the ledger: the room-sound id of the room at a point. Uses PlaceRenderView.room_at
## over the held place's PlaceCell.rooms, then manifest.rooms[room].sound (ADR-0001 Decisions 12,
## 14). Called once a frame for the listener. Cost: one room_at (0.14 to 0.74 us, ADR-0002) and one
## array read; no allocation.
class_name RoomSounds extends RefCounted
## &"" when no played place is held, when room_at gives -1 (in no box), or when the room declares
## no sound. The open air gives its own sound id only if the bake gave it one.
func room_sound_at(point: Vector3) -> StringName

# src/world/leave_place_task.gd and load_place_task.gd (ADR-0004's LoadingTask)
class_name LeavePlaceTask extends LoadingTask
func _init(world: WorldStructure, to_place: StringName) -> void
class_name LoadPlaceTask extends LoadingTask
func _init(world: WorldStructure, place_name: StringName) -> void
## LoadPlaceTask only: progress units, for logs and the harness (reached on the concrete class).
func units_done() -> int
func units_total() -> int

# src/world/world_structure.gd
## System 3: the PlaceRoot node and its loader.
class_name WorldStructure extends Node3D
## World structure listens to Game flow's level_changed (R), top_changed (D), closing_began (R).
## F0, LeavePlaceTask slice 1, played places only. Listeners: (none) today; Creature population 47 later.
signal place_change_began(from_place: StringName, to_place: StringName)
## F0, LeavePlaceTask slice 2, played places only. D: Hits 29, Conditions 27, Behaviour 40,
## Roster; R: Sound, Figures, HUD, Combat presentation. No answer announces anything (Decision 8).
signal area_left(place_name: StringName)
## F0, LoadPlaceTask's last slice (DONE), per cell. Listeners: (none) today.
signal cell_loaded(place_name: StringName, cell_id: String)
## F0, LeavePlaceTask slice 2, per cell, after the free; played places only. Listeners: (none) today.
signal cell_unloaded(place_name: StringName, cell_id: String)
## F0, LoadPlaceTask's last slice (DONE), after cell_loaded. D: the parts' owner 14; R: the render
## bridge (points the sun in its own f6_present step of that frame).
signal place_loaded(place_name: StringName)
## Before add_child; stores references only (ADR-0005). The parameters travel in these groups:
## the place source (catalog, files), the engine world (space, nav_maps, cells, ledger, parts),
## the store (store, collect_step), the flow (modes, asker, deferrer), the standing children
## (figures, party_view, effects), then tuning and logger. What a test may pre-fill is ADR-0005's.
## Boot stage 10 (e), ruling 21: setup, then register_fields, add_child(world), bind_places. The
## three standing nodes come built, not in the tree; setup adds them under PlaceRoot. The ledger comes from stage 7 (made once, refilled in place, never replaced).
func setup(catalog: PlaceCatalog, files: PlaceFiles, space: RID, nav_maps: NavMaps,
    cells: CellStates, ledger: LoadedPlace, parts: PartRegistrar, store: WorldState,
    collect_step: CollectStep,
    modes: ModeRequests, asker: ModeAsker, deferrer: Deferrer, tuning: WorldTuning,
    figures: Node3D, party_view: Node3D, effects: Node3D, logger: Log) -> void
## party_view: render_bridge.party_view_node(), the Node3D the render bridge made at stage 10 (b).
## World structure adds it under PlaceRoot; it never makes it and never moves it. Who writes its
## pose: ADR-0017 Decision 6.
## Registers kind world (field place: StringName, kept); keeps the FieldWriter. Called by App right
## after setup, before add_child(world), at stage 10 (e).
func register_fields(store: WorldState) -> void
func place_tasks() -> PlaceTasks
## A crossing in play (Decision 10).
func cross_to(place_name: StringName, arrival_id: String) -> void
## An arrival placement of the held place; false when it has none of that id.
func arrival(arrival_id: String, out: Array[Transform3D]) -> bool
func held_place_name() -> StringName     # &"" when none
func live_rid_count() -> int
func teardown() -> void

# tests/harness/place_harness.gd
class_name PlaceHarness extends RefCounted
func _init(scene_root: Node, place: TestPlace) -> void
func world() -> WorldStructure
func cells() -> CellStates
func collect_calls() -> int              # from the RecordingCollectStep
func load_task() -> LoadPlaceTask        # the concrete task, for units_done()
## Per frame: run_frames(1, 1.0 / 60.0), then await physics_frames(1). A coroutine: callers
## must `await harness.step(n)`.
func step(n: int) -> void
func teardown() -> void
```

Names this record relies on, beyond the Ordering Note's: ADR-0004 `request`, `level_changed`,
`top_changed`, `asker_told` (`&"displaced"`, `&"closed_from_outside"`), `closing_began`,
`RequestAnswer.Answer`, `step_loading`, `FrameLoop.run_frames`, `Deferrer`; ADR-0003
`WorldState.register` (returns `FieldWriter`), `FieldWriter.set_field`,
`FieldWriter.set_place(id, kind, place)`,
`WorldState.get_field`, `cell_loaded`, `cell_unloaded`; ADR-0002 `room_at`; § 13 `WorldQuery.CellState`; ADR-0010 `PartRegistrar.add_part`, `remove_part`, `PartMover.move_part`, `PhysicsWorldQuery`, `ServerNavQuery`, `RecordingCollectStep`, `RecordingModeRequests`.

No public name shadows a member of `Object`, `RefCounted`, `Node`, `Node3D` or `Resource` (checked by
eye against the 4.7.2 class reference; `place_name`, not `name`; `teardown`, not `free`).

### Implementation Guidelines

1. Game code **must never** call `change_scene_to_file` or `change_scene_to_packed` (CI grep).
2. Every body, region and space World structure makes **must** be in the ledger from the call that
   makes it, and freed with `free_rid` by World structure; a shape **must** be dropped only after its
   body is freed.
3. A cell's bodies **must** leave the space in the call its state becomes `NOT_LOADED`, with no query
   between. Nothing under `PlaceRoot` is `queue_free`d.
4. No script under `Place` may do work in `_ready`, `_enter_tree`, `_exit_tree` or on predelete.
5. `use_sub_threads` **must** be false; `load_threaded_get` only after the status left
   `IN_PROGRESS`; every request taken exactly once; every taken resource's class checked.
6. Server calls **must** be on the main thread.
7. A slice **must** do at most `load_steps_per_slice` main-thread steps, poll each open request once,
   and never read machine time.
8. Class maps **must** be active with async off; regions async off; `map_force_update` never used.
9. `collect()` **must** come first in the freeing slice, before `area_left`; `area_left` before the
   free, in the same call; answers to `area_left` **must not** query the world.
10. The store **must** hear of a cell only at `LoadPlaceTask` `DONE`; an unplayed place **must** be
    freed with no collect, no announcement and no store call.
11. A record's `place` **must** be set only by its owner, through its own `FieldWriter`
    (`game/world.place` is World structure's).
12. `teardown()` **must** leave `live_rid_count()` at 0.
13. Tests that count frames **must** use `MemoryPlaceFiles`, and **must** await one physics tick per
    stepped frame when navigation is in the test.

## Alternatives Considered

| Alternative | Rejection reason |
|---|---|
| 1. A packed scene per place, `change_scene_to_packed` | Replaces the whole tree (§ 6.1, § 6.3); node bodies build their Jolt shape inside `add_child`, so a cell cannot be sliced (spike: 12.6 ms worst); lands outside F0 |
| 2. Stream cells in play now | The render side is unmeasured and the likeliest large cost; a hitch in play is a player-facing failure. Deferred to Validation 16 |
| 3. The loader cuts collision at run time | GDScript over every triangle on the main thread, or shape calls on a thread; the face table rebuilt. The bake does it once (Decision 3) |
| 4. Navigation async on, wait for readiness | Readiness counts wall time (spike: 2 to over 30 frames); `map_force_update` marked deprecated online. Async off gives the next tick (Decision 5) |
| 5. `queue_free` and let the engine tidy up | Queue-freed content answers in the same call; server RIDs outlive nodes; a body left at exit crashed (P2, P3) |

## Consequences

### Positive

- One unload path, run once per Loading; a retry never unloads in the store.
- Queries and paths close through one table in the call bodies and regions come and go.
- Loading is sliced in the spike's best order: a nine-cell place in about 1.2 s on the container at
  one step a slice, worst step 3.3 ms (3.5 ms for a cell four times larger).
- Tests load a place from memory, deterministic in frames.

### Negative

- Every place change shows the loading screen.
- The loader frees everything by hand: more code than nodes would need.
- A partial place left by a failure that goes to Title stays in memory, unseen, until the next
  Loading's `leave_place_task` frees it silently.
- One more frame per played place change (the travellers' slice).

### Neutral

- The bake writes more, smaller collision files (ADR-0001 revision).
- Manifests are held for the whole game (small).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Mesh upload or shader compile makes `instantiate` or `add_child` long on a real card | Validation 16 | Behind Loading it only lengthens the load; split instancing per surface; warm earlier (ADR-0002) |
| A cold disk makes one file take many seconds; a shape's progress fraction does not move (P8) | Validation 17; the stall notice during real work | Chunks keep files small; the notice offers "keep waiting" |
| An engine upgrade changes sync or query timing | P1, Q, the spike's Q6; the cell probe fails the load | The probe fails loudly; readiness is a table the engine cannot bypass |
| A server RID left by any system | A `RID allocations` line at exit (P3, P7) | Ask of `tests/run.sh`'s owner; `live_rid_count()` tests |
| Chunk seams stop the party's sweep | ADR-0010's sweep tests | None found across cell seams (same kind of seam); fewer chunks |

## GDD Requirements Addressed

| TR id | GDD rule | How this record satisfies it |
|---|---|---|
| TR-flow-012 | `game-flow.md` rules 15 to 17, 19 | Rule 19 in Loading: `abandon()` lets go of requests and half-made cells and teardown frees every RID (Decisions 4, 6, 7; P6, P7). Closing between the leave's two slices skips the collect: harmless on the assumption that Save and load writes nothing on the way out (system 27's rule). Rule 17's failed load: every failure is `FAILED` with a key; a failed crossing goes to Title (rule 18) with A already left and collected. Rules 15 and 16 are ADR-0004's |
| TR-flow-013 | `game-flow.md` rule 18, formula 5 | Each task reports `PROGRESSED` per file, step and synced map, `WORKING` only while waiting, `FAILED` with a key; the leave is run once and the load is safe to re-run (Decision 4) |
| TR-movement-013 | `party-movement-and-camera.md` rule 18 | Enabled: arrivals are manifest placements read by `arrival()` when B is held; `place_at` runs after `LoadPlaceTask`, when every cell is ready (Decisions 4, 5); the placing is Movement's |
| TR-hits-018 | `hits-damage-and-defence.md` rule 29 (rule 28 is ADR-0003's) | `area_left` is announced after the collect and before the free of a played place; Hits spends shots in its answer (Decision 8) |
| TR-conditions-016 | `conditions.md` rules 26, 27 | `area_left` precedes the unload; Conditions drops the place's creatures' conditions in its answer (Decision 8) |
| TR-behaviour-017 | `creature-behaviour.md` rule 40 | Enabled: creatures are made by a task after `LoadPlaceTask` (47, 12), so they start at home; `area_left` stops their thinking (Decisions 4, 8) |

## Performance Implications

- **Loading**: one main-thread step a slice (data). Worst step a chunk build, 2.1 ms median, 3.3 ms
  worst; others 0.1 ms or less (spike, MEASURED on the container). Nine cells: 74 to 77 frames, 1.2 s
  (MEASURED). `begin()` issuing 200 requests: 0.4 ms (P8, MEASURED). Target: a place within 5 s on
  the reference class from an SSD, warm-up included (ADR-0013 Decision 6). Reference class: not measured.
- **Leaving**: 0.13 to 0.22 ms a cell (spike); a small place swapped in 165 µs (P1); 25 cells about
  5 ms in one slice (GUESSED).
- **Play**: one `CellStates` read per query and path (GUESSED: well under 1 µs).
- **Memory**: one place at a time; the cache empties a frame after the ledger lets go (P5).
- **Render side**: NOT MEASURED. **Network**: none.

## Migration Plan

None: no code exists. Until ADR-0001's revision lands, a cell's one collision file loads as one chunk.

## Validation Criteria

Unit tests (project runner):

1. `CellStates`: `NOT_LOADED` outside every cell; `nav_ready_at` false for a `LOADING` cell and an
   unmarked class; `clear_all` keeps the object.
2. `NavMaps`: each map is active; with a region added, `map_get_iteration_id` moves within two physics
   ticks (in the tree, awaiting ticks).
3. `LeavePlaceTask`: no place held, `DONE` in slice 1; an unplayed place, `DONE` in slice 1 with no
   collect, no announcement, no store call.
4. `PlaceCatalog`: wrong class, missing file, duplicate cell id, `nav_classes` unequal to the data list each add one
   `REFUSED`; a refused launch place is a `STOP`.

Integration tests (place harness, `MemoryPlaceFiles`, `--fixed-fps 60`):

5. The test place loads in the same frame count on three runs; no cell answers a ray before its
   probe step; `cell_loaded` and `place_loaded` only at `DONE`; Exploring follows.
6. A class with no region in the place does not hold `DONE` back.
7. Leaving a played place: one collect before `area_left`; in that call every ray into it misses and
   every cell is `NOT_LOADED`; `live_rid_count()` 0; the store has cleared the place's lost-on-unload
   fields.
8. Try again: a later task `FAILED`, then "try again": one collect in all, the place loaded twice,
   `live_rid_count()` one place's worth, no `cell_unloaded` reached the store. Also: the load
   `DONE`, `place_at` `FAILED` on an unknown arrival, then "try again": the store counts the cells
   once and `game/world.place` names the place (Decision 6's invariant).
9. Travellers: an owner that sets `place` in answer to `place_change_began` keeps its lost-on-unload
   field across a crossing, and across a crossing whose load fails once and is retried; one that does
   not, loses it.
10. Abandon at closing, requests in flight: no ray hits after; `open_count()` 0 once strays are taken;
    nothing of the place cached a frame later.
11. Displaced: a crossing's Loading displaced by a Notice is asked again once when the Notice is left;
    dropped when Crossing is closed from outside.
12. Failures: a missing file, a texture where a shape is expected, a chunk body not in the world, a
    probe off its triangle, an unknown arrival id in `place_at`: each `FAILED` with its key.
13. Teardown at quit with a place held: no `RID allocations` line (P7).
14. `ThreadedPlaceFiles` loads the test place (written to disk for this one test) within the frame
    limit, with the same cell states as `MemoryPlaceFiles`.
15. CI grep: no `change_scene_to`; no `queue_free` in `src/world/`; no tree callback in a script a
    cell or part scene uses.
15b. `RoomSounds` on the test place (two rooms, one with a sound id): a point in that room gives
    the baked id; a point in the other room, in no box, or before the place is played gives `&""`;
    1,000 calls allocate nothing.

On a real machine (by hand):

16. The render side of a cell's arrival, by the manual check in `prototypes/threaded-load-spike/README.md`
    (suites `q3` and `q7`, windowed, paced). Streaming may be proposed only if no slice or frame
    interval stays over about 8 ms on a second run and no hitch is seen.
17. A cold disk: the same README's `q7` after a reboot; compare `total_wall` and
    `frames_longest_without_progress` with the spike.
18. Real machine, real build: the first place change, with ADR-0002's warm-up in the list, shows no
    frame over 50 ms in the first 10 s after Exploring begins (Decision 2's premise). This 50 ms is
    the loading gate (ADR-0013 Decision 6); ADR-0002 Validation 7's stricter 33 ms on the gorge walk
    governs the warm-up's acceptance, and both stand.
19. Reference machine: while the gorge loads, the physics tick after each region is added is timed
    and logged; the longest goes into ADR-0013's loading figures.

## Related

ADR-0002 (warm-up), ADR-0010 (navigation queries), ADR-0017 (the party view), ADR-0018 (build and
creature tasks); architecture § 6.3 to § 6.8, § 10, § 19. Rulings: `docs/architecture/review-rulings-2026-12-13.md`.

### Asks of other records

| Record | Ask |
|---|---|
| ADR-0001 | **A revision of `PlaceCell`**: remove `collision_path: String`, `ground_kinds` and `ground_face_ends`; add `chunks: Array[CellChunk]` (empty when the cell has no collision). New resource `CellChunk`: `path: String` (`<cell>/collision_<n>.res`), `triangle_count: int`, `ground_kinds: Array[StringName]`, `ground_face_ends: PackedInt32Array` (one past each kind's last face, within this chunk). Each chunk at most `collision_chunk_max` triangles (2,500 to start); `probe` per cell, hitting any chunk. Also: walkable floor has collision; arrivals are marked placements. **Met** by ADR-0001 (`5cbed6e`): `chunks: Array[CellChunk]` with these four fields, cut by median halving; a bake check that every navigation polygon has collision under it; `Placement.arrival: bool` |
| ADR-0003 | **Met (ADR-0003, 15f742d and 23e23b8).** Its open item "when a place unloads; who moves a record's `place`" is closed by Decision 9. `cell_loaded` of a cell already counted is a no-op. The record `game/world` (kind `world`, kept `place: StringName`) |
| ADR-0005 | `FakePlaceRenderView` among the faked bases. (`PlaceTasks` and `bind_places(places: PlaceTasks)` are now in its Key Interfaces.) Its "collect in the first slice of the place-change task" reads "in the slice that frees the place, before `area_left`". `PlaceCatalog` built after stage 2 and before `SaveAndLoad`; `place_catalog`, `nav_maps`, `cells` in `Services` |
| ADR-0010 | **Its asks met**: every cell `QUERYABLE` and navigation-ready before Exploring (Decision 5); `NavMaps.region_of` (Key Interfaces); stable main-thread commit order and layers 1, 2, 3 (Decision 4 (b)). WorldQuery tells a hit's ground kind through the `GroundKinds` view (`ground_kind(body, face_index)`). `ServerNavQuery` rejects a path that ends in or crosses a cell `CellStates` does not mark ready for its class, whatever the engine returns; collision layers of chunks and parts; the sweep across chunk seams; whether it, not World structure, makes the class maps |
| ADR-0002 | **Met**: `WarmUpTask` in every list after the creatures and `figures_task` (Decision 4) |
| ADR-0014 | **Met**: `figures_task` in every list after the creatures, before the warm-up; Figures R on `area_left` (Decision 8) |
| ADR-0013 | **Met**: `load_steps_per_slice` starts at 1 (`WorldTuning`); a place in 5 s (Performance). **Refused**: the fault past `creatures_awake_max`. World structure makes no creature and cannot tell a creature placement or a living one; the creature task (12, 47), which makes them, logs it |
| ADR-0001 | **Met**: `CellChunk.body_only` (layer 3), `face_light`, `PlaceManifest.fall_out_height`, `PlacePart.id: StringName` |
| Movement's stories | `place_at` resolves its arrival at its own `begin()`; an unknown id is `FAILED` (`sys.loading.arrival_unknown`) |
| ADR-0006 | **Met here.** `area_left`'s emitter, step, listeners (R or D) and what each answer may announce (nothing) are in Decision 8's table |
| ADR-0002 | **Met**: `render_view() -> PlaceRenderView`. `manifest()` is non-null from the load's DONE, before `place_loaded`, so the bridge's `_on_place_loaded` can read the sun |
| ADR-0012 | Sound reads the room at the listener through `RoomSounds.room_sound_at(point)`, wrapped by App's `ListenerView`. Nothing new is asked of ADR-0001: room boxes, cell room extents and `RoomInfo.sound` are baked |
| Architecture document | § 5.3, § 6.5 F0 item 2 and § 13.2: ADR-0004's two lists and these tasks; § 6.3: Decision 1; § 6.6's removal text names `free_rid` for server bodies; § 6.7: Decision 5; § 10.1: Decision 2; § 19 rows 6 and 26 closed |
| System 35 (Title) | Pass `leave_place_task` in every Loading it asks for |
| `tests/run.sh` owner | Fail a run whose output holds `RID allocations of type` |

### What this record assumes of systems 3, 26, 27 and ADR-0005

Added to ADR-0001's list and the architecture's § 10.3:

| Who | Assumed | If decided otherwise |
|---|---|---|
| 3 World structure | A place change in play is Exploring, Crossing, Loading; the party is in one place, loaded whole; arrivals are manifest placements | Seamless crossing needs streaming and removes Decision 10; another arrival source changes `arrival` only |
| 26 World state | World structure registers `game/world` and keeps its `FieldWriter` | Another owner takes the field |
| 27 Save and load | A save is refused during Loading; nothing is written on the way out of a closing Loading | A save mid-load changes the collect's place; a write on close needs the collect run first |
| ADR-0005 | Owns `PlaceTasks`; `WorldPlaceTasks` holds Callables only; teardown from `close_if_asked` | The adapter follows the base |

## Review record

Written 2026-12-12. Technical director's review, 2026-12-12: CONCERNS, 2 blocking, 15 advisory.
Every finding is closed in this revision (2026-12-13):

| Finding | Answer |
|---|---|
| B1 Inactive class map never syncs | Maps made active with async off; `map_get_iteration_id` named; a class with no region counts as synced; the reviewer's probe re-run |
| B2 ADR-0005 used but not declared; mutual types | ADR-0005 owns `PlaceTasks`; listed under Depends On; this record writes `WorldPlaceTasks`; the harness reaches the concrete task |
| A3 Arrival not resolvable when the list is built | `place_at` resolves at its own `begin()`; unknown id `FAILED` |
| A4 Leave collects an unplayed place | Played flag; unplayed freed silently |
| A5 Retry can clear a traveller's state | Store told only at `DONE`; no store call for an unplayed place |
| A6 Empty destination on a load | Owners do nothing when `to` is `&""` |
| A7 Probe proves one chunk | Every chunk's space checked after the move |
| A8 Stall against one long read | A rise of the fraction counts; P8 found it rarely moves; cold-disk check kept |
| A9 `begin()` unmeasured | 200 requests in 0.4 ms (P8) |
| A10 8.9 ms against 3.3 ms | The 8.9 ms (a whole place's worst slice with loader threads busy) dropped; worst step stated |
| A11 Interfaces not enough | Task constructors, `LoadedPlace`, `CellJob`, `PartJob`, `PlaceHarness`; `setup`'s groups named |
| A12 Test place on disk | `MemoryPlaceFiles`, `add_manifest`, a harness script |
| A13 Implicit walk-throughs | Same place reloaded; first launch |
| A14 Engine-claim wording | Each rule tied to its probe; a killed process; layer step dropped; ticks run in Loading |
| A15 Requirements over-claimed | "Enabled" rows; rule 28 is ADR-0003's; the on-exit assumption; Title after a failed crossing |
| A16 Asks | ADR-0001 as a revision with exact fields; ADR-0003 open item closed; § 6.6 `free_rid` |
| A17 Length and scope | Path rule moved to ADR-0010; streaming one sentence; hand procedures point at the spike README |
| Later asks (2026-12-13) | ADR-0002, ADR-0010, ADR-0014 taken; ADR-0013 taken but the creature fault, refused to the creature task; a `body_only` chunk flag asked of ADR-0001 |

2026-12-13: amended after the architecture review (items B1-1 to B1-7, B1-10, B1-15, B1-17, B3-1,
B3-7; Names 4, 5, 7, 8, 9, 10).

2026-12-13, second pass: ruling 21 (e) Boot order and `party_view` (ADR-0017's ask); ruling 30's
`PartyBuildTask` in Decision 4 (ADR-0018's ask); Creature behaviour's creature task and `area_left`
rows (ADR-0018 Decision 12); ADR-0017 and ADR-0018 under Enables. Also ADR-0002's fourth view, `render_view() -> PlaceRenderView`.

## Amendment 2026-12-14: pieces in the ledger, far forms, and the size of a place (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs.

- **`PlaceRenderView`** gains, filled at each cell's scene step (Decision 4 step 2 (c)), the
  instance RIDs of each piece's meshes and of each part's picture, in packed arrays made once per
  place; and the `PieceTable` view (ADR-0020 Key Interfaces), made at Boot stage 7 with the ledger
  and refilled per place. Both are read-only to the render bridge and to Creature behaviour.
- **`LoadPlaceTask`** adds, after the parts, the world-layer far forms under `Place` and the far
  picture's far forms in its own `World3D` (one step each, no collision, no navigation); the
  ledger frees them with the place.
- **Decision 2 stands.** A held place is bounded by ADR-0020 Decision 8's counts (collision
  triangles, pieces, textures); a region beyond them is several places joined by crossings, each
  showing the others as far forms. Streaming stays this record's amendment to make after
  Validation 16; ADR-0020's pieces, far forms and tiers are built so that it can reuse them.
