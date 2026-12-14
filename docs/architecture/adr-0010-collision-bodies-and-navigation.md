# ADR-0010: Collision, bodies and navigation

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), headless, `--fixed-fps 60`, Jolt set
explicitly, physics on the main thread, query edge removal on, navigation async iterations off,
every shape `backface_collision` on, agents' cloud container (4 shared cores, no graphics card).
The probes of this record are kept under
`prototypes/adr-probes/adr-0010/` (P1 to P13, one project). Measured ground before them: the
world-query spike (`prototypes/world-query-spike/`) and the creature-cost spike
(`prototypes/creature-cost-spike/`, whose `REPORT.md` holds its report). All MEASURED:

| Probe | What it showed |
|---|---|
| P1 move | Decision 3's body at steps 1/240 to 0.2 s. 0.4 m stairs at 7 and 9 m/s: no fall or block, ends within 0.1 mm. 40 degree ramp walked; 45 a wall (one piece short at most); 50 Sliding. Wall at 30 degrees, inner corner: slides, ends within 0.2 mm. 17 m/s at a 0.05 m wall in 0.2 s: no tunnel |
| P2 parts | A lift moved with `body_set_state`, up at 6 m/s, held, down: feet on its top within 0.0 mm every frame. Platforms sliding 6 m and turning 90 degrees: carried within 0.1 mm. A lift into a roof, and a block pushing the body into a wall: blocked reported, the part put back, never an overlap |
| P3 seams | Four chunk bodies: across, along and diagonally through their corner: 0 blocked pieces, 0 falls |
| P4 falls | A 5 m ledge: height 5.0000 to 5.0001 m and speed 14.833 to 14.834 m/s at every step length (formula 5: 14.832). 20 m: 20.0000 m, 29.665 m/s. Ends within 0.054 m from 1/240 to 1/30 s, 0.18 m with 0.1 and 0.2 s. Gaps: 0.3 m walked over as ground; 0.5 and 1.0 m crossed at 5 m/s |
| P5 nav | One map per class, one region per cell, 12 x 13 cells of 64 m (the gorge's 156), 512 and 584 polygons a cell. `query_path` on the whole map: 1.9 to 2.5 ms for 10 to 150 m; one-cell map 11 to 13 µs; 25 cells 0.28 to 0.68 ms. A goal off the mesh: a path to the nearest point, no flag. A region added answers after 1 or 2 ticks |
| P6 bodies | 24 creatures clipped by our own arithmetic, all pairs: 131 µs |
| P7 shots | A ray tells a door from a cell by RID. 64 shots with the cylinders: all pairs 573 µs, 4 m grid 53 to 77 µs. A ray starting on a surface hits at its start; one inside a closed part box hits its exit face |
| P8 face index | 98,000 triangles: ray 1.57 µs off, 1.63 µs on; every ray has an index when on; build time and Godot's memory counter unchanged |
| P9 water | A closed `deep_water` solid (top at the surface, skirt from the surface down to the bed) **does not stop a body wading down a shelving bed** (run kept, `water_skirt`): the lift clears the skirt, the body is set down overlapping the top, and every later cast starts inside it and passes. With an edge wall on a body-only layer from the bed to 2 m above the surface (Decision 7): stopped at the edge at wade depths 0.5 and 0.3, ends within 0.2 mm; pressed along the edge at 27 degrees, slides, never in; a fall onto the surface: no landing, returned with `cannot_stand` at every step length (the probe walks off again after each return: 2 returns in 4 s at steps to 1/30 s, 1 at 0.1 and 0.2 s, ends 4.6 m apart; the first return's time is not yet shown independent of step length). **Bridges (N1's fix)**: decks 0.5 and 1.8 m above deep water across the edge line, the wall cut 0.01 m under each: walked, no block; a part carrying the body across (`MASK_WORLD`): never blocked; wading under the 1.8 m deck: stopped at the edge |
| P10 window | 3 x 3 cells on their own map: a path 85 to 157 µs up to 60 m, 0.46 to 0.60 ms for 120 m. **Moving that window one cell (3 regions off, 3 on) costs one physics tick of 48 to 88 ms on the main thread** (a tick with no change: under 0.1 ms); with async iterations on, no slow tick, but the iteration id had not moved after 300 ticks (not understood). The whole 156-cell map with `included_regions` = the 3 x 3 round an inner cell: 0.41 to 0.54 ms up to 60 m, 0.92 to 1.09 ms for 120 m; a goal outside those cells gives a path stopping 172 m short, no flag |
| P11 legs | The whole map with `included_regions` = the 3 x 3 round an inner cell, goals outside it (two cells east, two diagonally, 600 m west): **the path ends within 0.25 m of the window's point nearest the goal, and every polygon on it is in the included regions**, at both radii. Cost 0.49 to 0.64 ms (1.03 to 1.24 ms for the diagonal, a 190 m path inside the window), the same as a path of that length to a goal inside (0.44 to 0.52 ms) |
| P12 wall seams | A wall of coplanar quads with a seam every 0.5 m, slid along at 30 degrees from 10 start places at 6 step lengths: **without a retry 46 of 60 runs ended more than 0.5 m short (worst 15.2 m), stopped at a seam** (a ghost contact: the rest info gives a tilted normal and the slid cast moves 0); with the walker's one 2 mm step back off the wall (Decision 3), 0 of 60 (the retry taken 108 times; into an inner corner it raises a move's mean from 13.7 to 25.3 queries at 0.1 s, and from 21.1 to 43.0 at 0.2 s). The P1, P9 and seam scenarios with the retry: every end within 1.1 mm of before |
| P13 lunge | A creature's lunge of 2.5 m in 0.2 s under the 12-piece cap, the cut-off rest carried: ends at the same place on a floor and up 0.4 m stairs at 1/60, 1/30, 0.1 and 0.2 s steps (spread 0.0 mm); capped in 2 frames at 0.1 and 0.2 s, done after 0.3 and 0.6 s |

Not measured: a place from the real bake; the reference machine; GodotPhysics3D; creatures pushed
by parts, pushed and lunging (they run the same code, Decision 9); the creature-top slide; the
grid broadphase for creature clipping; Jolt's memory outside Godot's counter; async navigation
iterations (with them on, the iteration id had not moved after 300 ticks: not understood, P10); the path queue (Decision 13); readiness at 144 fps, where 1 or 2 ticks are more
frames; edge walls under real baked bridges and parts crossing them on a real place. The cause of the whole map's path cost (the engine's nearest-point search over every
polygon) is ASSERTED, not measured.

## Decision Makers

The architecture coordinator and this record's author (lead programmer, with physics and AI
lenses). The owner may overrule any.

## Summary

The engine's space holds only static bodies: cell chunks (layer 1), parts (layer 2) and
body-only walls at deep water's edge (layer 3). Parts are moved only by their owner through one
`PartMover` capability with `body_set_state`. Bodies (the party, creatures) and shots live in the
`MoverRegistry`, tested by our own cylinder arithmetic over a 4 m grid. Every world question goes
through `WorldQuery` (`ray`, `sweep`, `overlap`, `ground_at`, `cell_state`). One `CylinderWalker`
moves the party and every pushed, lunging or falling creature: parts first; then the move in
pieces of at most `ground_probe_step`, each an up cast, a lifted sweep with up to 3 slides and a
ground ray on the middle line; or the air step with an exact fall. Navigation has one map per
size class with every cell's region on it; a path is searched only in the 3 x 3 cells round the
creature's cell, from a first-in first-out queue served `paths_per_frame_max` a frame.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Physics, navigation |
| **Layer** | Core (`WorldQuery`, `NavQuery`, `MoverRegistry`, `CylinderWalker`, `PathQueue`) and Feature (Movement's body) |
| **Knowledge Risk** | HIGH (`VERSION.md`: 4.6 made Jolt the default, 4.7 changed Jolt soft bodies and world boundaries). `modules/physics.md` and `modules/navigation.md` say nothing of shape casts against trimeshes, edge removal, face indices, bodies seen in the same call, maps per agent size, region moves or readiness: NOT SOURCEABLE, so measured |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/physics.md`, `modules/navigation.md`; 4.7.2's class reference from `godot --doctool` for every method and setting named here |
| **Post-Cutoff APIs Used** | Jolt as a built-in engine (4.4, default 4.6) and `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal` and `enable_ray_cast_face_index` (both default false; P8); `navigation/world/map_use_async_iterations`, `region_use_async_iterations` and their per-map and per-region setters (4.4+; P5, P10); `NavigationPathQueryParameters3D.included_regions` (P5, P10); `@abstract` (4.5) |
| **Avoided** | `CharacterBody3D` and `move_and_slide`; kinematic bodies and `AnimatableBody3D` (one tick late, world-query spike); `_physics_process`; physics on its own thread; `queue_free` of any body; `NavigationAgent3D` and avoidance; `map_get_path`; async path queries; capsules (ride 0.14 m into a riser, creature-cost spike) |
| **Verification Required** | Validation 20 to 23; P1 to P13 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (cells, chunks, parts, `PartShape`, `NavClass`, ground kinds by face range), ADR-0003 (the `FieldWriter` Movement saves through), ADR-0004 (phases, `ClockView`, `max_world_step`), ADR-0005 (narrow bases, fakes, capabilities, `setup`), ADR-0006 (bursts, directed tells), ADR-0007 (data forms), ADR-0008 (`CellStates`, `NavMaps`, `GroundKinds`, `LoadedPlace`, chunk bodies). ADR-0001 and ADR-0003 are Proposed; The others named are Accepted (2026-12-13). The parts resting on a record still Proposed stay blocked until that record is accepted. |
| **Enables** | ADR-0012 (Sound's walls ray: mask and cost); ADR-0013 (query, path and creature figures); ADR-0014 (figures' light from the body's last ground hit); ADR-0017 (`WalkerState.facing`, rays); ADR-0018 (bodies, `Strike` shape fields, `StrikeIssuer`, `PushSink`, `BodyGroundView`, rays); the stories of Movement (2), Hits (9), Creature behaviour (12), Hero actions' aim (8), the roster's read (13), Shortcuts and mechanisms (14, provisional) |
| **Blocks** | Movement's body story, Hits' first story (the reply path), Creature behaviour's path and walking stories, Sound's walls story |
| **Ordering Note** | No record this one depends on depends on it: no cycle. What it needs from records written before it is an ask, each with what this record stands on if refused (Asks of other records). ADR-0003's `register(...) -> FieldWriter` is used as committed |

## Context

### Problem Statement

Six systems ask the world where bodies may go and what lines meet. The architecture (§ 6.6, § 6.7, § 13.3) fixed the frame (static bodies only, queried from `_process`,
seen in the same call) and left this record the body's algorithm, the registry, the query and
navigation interfaces, and the costs.

### Current State

No code; two spikes and P1 to P13.

### Constraints

- Movement rule 24: one step a drawn frame; AC-26: end places within 0.17 m at 30, 60 and 144 fps.
  `world_step` is at most `max_world_step` (Game flow formula 2; ADR-0004 Decision 2): **0.10 s**,
  the starting value every figure here uses; its data range reaches 0.20 s.
- Gameplay modules touch no engine API but through `WorldQuery`, `NavQuery` and the registry
  (§ 16 principle 9), so their unit tests run without a tree.
- Data outside code (ADR-0007); no autoloads; capabilities are handed objects (ADR-0005).
- **Determinism assumption**: same machine, same build, bodies added to the space in a fixed
  order give the same answers (P1's logs repeat byte for byte). Nothing here depends on the
  engine's order of contacts: overlapping parts are taken in `part_id` order.

### Requirements

The 25 ids in "GDD Requirements Addressed", and the asks of ADR-0001, 0005, 0006, 0008, 0012, 0013
and 0014.

## Decision

### Decision 1: three collision layers, three masks

Layer 1: cell chunks (with deep water's surface). Layer 2: parts. Layer 3: body-only walls
(deep water's edge, Decision 7). Masks: `MASK_WORLD` (1 | 2) for every ray: sight, sound's walls,
shots, the read, aim; `MASK_BODY` (1 | 2 | 3) for every body move, but `MASK_WORLD` for a body on a part (Decision 7); `MASK_PARTS` (2) for a
creature's path walk (Decision 9). Why: a closed door stops sight, sound and shots alike, and
water's edge stops bodies but not sight or shots. A part is told by its body's RID, never by layer.

### Decision 2: `WorldQuery`, the one way to ask the world

The base and records are in Key Interfaces. Engine queries per call:

| Call | Engine queries |
|---|---|
| `ray` | 1; 2 when the start rule re-casts |
| `sweep` | 1 cast; plus 1 rest info (margin `rest_margin`) when it hits |
| `overlap` | 1 `intersect_shape` |
| `ground_at` | 1 ray down the middle line, layers 1 and 2 only (an edge wall is never ground; a body resting on a wall's top edge is a foot on a lip, Decision 4); on a miss with `gap_radius > 0`, up to 4 more (Decision 5) |
| `cell_state` | none (`CellStates.state_at`) |

**The start rule** (ADR-0012's ask; P7 shows a ray hits at its own start). When the first hit is
within `ray_start_skin` (1 mm) of `from`: if the ray points into the surface
(`dir.dot(normal) < -0.01`) the hit stands, at fraction 0; otherwise (pointing away, or grazing)
one re-cast is made from `from + normal * ray_recast_offset` (2 mm, data), and a hit again within
the skin of that start is ignored. Intended results: a sound or shot starting on a floor or wall
and pointing away is clear; one starting on a one-quad wall (a fence, a door leaf) and pointing
through it is blocked; a grazing line along a surface is clear; a ray starting inside a part's
closed box hits that box (an eye or a sound inside a part is a placement fault, ADR-0001's bake
check). Validation 1 checks each case, and checks the hit normal's side with back faces on.

**Not loaded.** A cell that is not `QUERYABLE` is closed: each call walks the place's `cell_size` grid (64 m to start) along its
segment or swept box and cuts at the first such cell, answering `NOT_LOADED` there if nothing
nearer hit. `NOT_LOADED` is a wall to every body and a blocking hit to every ray. **It is a fault
path only**: a whole place loads behind Loading, so in play every cell of the place is
`QUERYABLE` (ADR-0008 Decision 5), and only the place's outer bound, which ADR-0001's builder
closes with plain geometry, lies beyond. Touching `NOT_LOADED` logs one fault per body per cell. A
fall into a cell not loaded below cannot start: cells are columns in plan.

`PhysicsWorldQuery` implements the base (Key Interfaces: one `setup`). `FakeWorldQuery`
(`tests/support/fakes/`) answers from scripted planes, boxes and parts in plain arithmetic and
counts calls by kind.

### Decision 3: the party's body, moved by `CylinderWalker` in pieces

The party is the cylinder of Movement rule 1 (r 0.4, h 1.8, flat ends; ruling R96). Movement's
step in `w4_bodies`, for one `world_step`:

1. **Parts first** (Decision 6).
2. **On ground or Sliding: the walk.** The flat motion is cut into
   `n = clamp(ceil(length / ground_probe_step), 1, pieces_max)` pieces of at most
   `ground_probe_step`. Each piece:
   a. **Up cast**: a `sweep` straight up by `step_height` from the feet plus `skin`; its safe
      fraction gives the **lift** (less under a roof).
   b. **Lifted sweep** along the piece with **at most 3 slides**: a contact walkable by its
      normal (`normal.y >= cos(max_slope)`) turns the rest along the slope keeping its flat
      length; any other turns it along the wall. A piece whose lifted sweep (slides included)
      leaves the body less than `progress_min` (0.1 mm, data) flat from the piece's start is tried
      once more, for a ghost contact at a seam (P12): a cast of `ray_recast_offset` (2 mm) back off
      the last contact along its flat normal, taken only when that cast is clear its whole length,
      then the same lifted sweep with up to 3 slides from there. If the body's end is still less
      than `progress_min` flat from **the piece's start**, the piece is undone and the walk ends.
      One retry a piece at most; a retry is never retried.
   c. **Ground**: `ground_at` on the middle line from the lifted bottom to the old feet less
      `step_height` less 0.01 m, `gap_radius` = the radius. Walkable: the feet are set on it. Of a
      `cannot_stand` kind: a wall, the piece is undone and the walk ends. Steep and more than
      0.01 m above the feet: a wall, likewise. Steep and not above: set down, Sliding. None: In
      the air from this piece; the step's remaining time goes to the air step.
3. **In the air: the air step** (Decision 4). A step runs at most 4 walk or air rounds.
4. **Creatures**: before the pieces the flat motion is clipped against other bodies (Decision 8).
5. One burst (ADR-0006) after the state is final, events in the order they happened along the move.

**`pieces_max`** (party 20, data), counted across all of a step's walk rounds (a walk after an air round has only the pieces the earlier walks left): 17 m/s (run 9 plus push 8) over 0.10 s is 17 pieces, so the cap
is never reached at the starting `max_world_step`. Above 0.118 s it can be: a move cut by the cap
ends at its last piece and the rest of the distance is carried into the next step's motion, so the
player sees the party fall behind its speed for that one long frame and catch up in the next.

**Sliding** (rule 10) is the walk with the motion replaced: down the fall line at `slide_speed`
times `normal.y`, plus the across-slope part of the move at `air_control`.

**Stuck test** (rule 17's `stuck`): `overlap` of the body lifted by this step's up-cast lift, at
the step's start. The unlifted flat cylinder overlaps stair noses on every stair (P1), which the
lift clears; a low roof shortens the lift and so does not count.

**Queries.** Per move: 2 fixed (stuck overlap, push overlap), 3 on a mover (plus the carry sweep), plus 2 per pushing part.
Per piece: typically 3 (up cast, sweep, ground ray), worst 32 (up cast, a cast with no rest info: only its safe fraction is used; 3 casts and 3 rest infos;
the seam retry's back-off cast and 3 more casts and rest infos; under a roof's front face the same lifted sweep once more unlifted, 13; ground ray and 4 gap rays).
`pieces_max` counts the pieces of all of a step's walk rounds. Per air round: worst 25 (3 casts and 3 rest infos; one step-up try a round, at its first wall cast:
up cast 1, forward cast and rest info 2, ground 5, and a second ground 5 when it holds; a floor contact's ground 5; a lip or creature-top carry's 3 casts and rest
infos). **Worst per frame: 3 + 2 per pushing part + 32 x 20 + 3 x 25 = 718 + 2 per pushing part** (20 pieces across the walk rounds and an air round in each of
the other 3 of the 4 rounds). **Measured: 5 walking at 60 fps (7 to 21 µs); 23 to 29 at 7 to 9 m/s in 0.1 s (61 to 73 µs).**

Why pieces with an up cast: one sweep per whole move snagged on stairs (creature-cost spike); a
fixed lift of `step_height` blocks every 2.0 m passage of rule 25. Why the middle line: rule 9.

### Decision 4: falling and the landing

The fall is integrated exactly within the step: with `v0` the fall speed at its start,
`t1 = clamp((fall_speed_max - v0) / fall_accel, 0, dt)`, the drop is
`v0 t1 + fall_accel t1^2 / 2 + fall_speed_max (dt - t1)` and the speed after is
`min(v0 + fall_accel dt, fall_speed_max)`. The flat part keeps the speed it left with, steered at
`air_control`. The motion is one `sweep` with up to 3 slides. A contact is a **floor contact**
when its normal's y is above 0.05 (P1's figure, `FLOOR_NORMAL_Y`); any other contact is a **wall
contact**:

- **Floor contact with ground on the middle line** (`ground_at` down the middle line to the
  contact less the landing depth, gap rule on: 0.05 m on a walkable face, 0.05 m + `radius x
  tan(slope)` on a steeper one, since the rim touches that far above the middle's ground): the
  landing; on a steep face it is `landed` once, at the first touch, and the body is Sliding. `landed(height, speed)`: `height` = highest feet since leaving the ground less the
  landing feet; `speed` = `min(sqrt(v0^2 + 2 fall_accel d), fall_speed_max)` with `d` the drop in
  this step to the touch, less a mover's own downward speed when landing on one. Both exact (P4).
  **On ground of a `cannot_stand` kind there is no landing**: no `landed`, so no fall harm; the
  body is returned with `cannot_stand` (rule 17; P9). End to end, the party's fall onto deep
  water: no `landed`, `returned(cannot_stand)`, and Movement rule 17 takes it back to safe ground.
- **Floor contact with nothing under the middle** (the foot on a lip). **Design change, accepted
  by the coordinator**: once the middle is past the edge the body has left the ground; it is
  carried outward, away from where it last stood, at `slide_speed`, until its foot is clear of the
  lip (at most `body_radius`, so within 0.1 s), and then falls. Its height counts from where the
  fall began. Why: a flat cylinder dropped at once sinks into the ledge.
- **Wall contact**: first a step-up try (Edge Cases, "Gaps": the far side within `step_height`
  above the feet, with room, and not `cannot_stand`), one a round at its first wall cast. Its
  forward cast reaches the middle at least `radius` past the wall contact (`(contact - at)` along
  the motion plus `radius`), whatever the remaining motion; the reach only finds far ground and
  costs no time. **No free move**: the body moves forward only by the step's remaining flat
  motion. Walkable ground under the middle there is a landing; else the body is lifted onto the
  far ground's height In the air with no fall speed, resting on the far side's lip, and the lip
  carry (outward from `last_ground`, at `slide_speed`) takes it on in the following rounds, the
  landing reported when it comes down past the edge. With no far ground, the motion slides along
  the wall.
- **A creature's top** (rule 14): the feet stop on that top, the body stays In the air and is
  carried toward where it last stood on ground; if that motion is stopped while the creature is
  still under the middle, the body is returned with `stuck` (ruling R71). NOT MEASURED
  (Validation 6).

Hits hears `landed` in `w4_bodies` and charges in `w4_landings` (ADR-0004).

### Decision 5: ground on the middle line, and the gap rule

`ground_at` casts one ray down the middle line. On a miss with `gap_radius > 0` it casts two pairs
at `+-gap_radius`, one along the move and one across; when both rays of a pair hit, that is
ground (the higher hit, its normal, `by_gap` true). So a gap under `radius / sqrt(2)` (0.28 m) is
always ground, one of `radius` or wider walked onto from its edge never is (P4: 0.3 m ground,
0.5 m not). Rule 9's "a gap narrower than `body_radius` counts as ground", in four rays used only
where the middle misses.

### Decision 6: parts, riding, pushing, and who decides a block

A part is a server static body on layer 2, its id a `StringName` in play code (ADR-0001's
`PlacePart.id`), shape from `PartShape`, made by World structure's
loader and entered through `PartRegistrar.add_part`. **Only its owner moves it, through the one
`PartMover`** (`move_part` records the transform and calls `body_set_state` in the same call).
The registry keeps per part its transform at the frame's start and now; `PartMotion.moved` is true
only when the last move's frame index is this frame's.

**`w4_bodies`, in order** (an ask of ADR-0004):

1. **The parts' owner moves its parts** (system 14, provisional).
2. **Movement.** Riding: the feet go to `now * before.inverse() * feet` and the facing turns by
   the part's turn about up (rule 16; the facing convention is `WalkerState.facing`'s: radians in
   [0, 2π), 0 looking along -Z, positive turning left, so the part's yaw is added and wrapped), by a `sweep` excluding that part. Pushing: an `overlap` of
   the unlifted body lists parts that moved into it, **taken in `part_id` order**; each pushes the
   body by its flat displacement at the body's middle plus 2 mm, swept excluding it. **The
   narrower reading of rule 16, listed for Movement's owner**: a part moving up or down onto the
   body is blocked, and a sideways push is tried only along the part's flat displacement. **Any
   block (a carry, a push, or a part moving up or down onto the body) ends Movement's step that
   frame, before the walk**; a blocked carry leaves the body where it was. Every block is
   told through `BlockReporter.report_blocked(part_id)`. **The part ridden is never a pusher in
   the same step**: its motion is the carry. A body On a mover at the step's start keeps
   `MASK_WORLD` for the whole step, even after it walks off onto ground; a body that walks onto a
   part within a step keeps the mask it was handed until the next step.
3. **Creatures pushed by parts.** For each part that moved this frame (none: no work, no query),
   the registry lists every creature (awake or not) whose cylinder meets the part's bounding box,
   in bearer order. **The part's bounding box** is the `local_box` handed to
   `PartRegistrar.add_part(part_id, body, xform, local_box)`, in the part's frame, moved by its
   transform now and grown by merging it with the same box at its frame-start transform; a part
   added without a box (`AABB()`, the default) sends every creature on to the `overlap`. Each
   creature listed is tested
   with `overlap` and pushed as in step 2 with its own size (`CylinderWalker.push_by_part`), its push then clipped by `clip_move` against other bodies, **taking
   `clip_move`'s fraction only** (no slide: `slid_motion` is not swept against the world); a
   creature that cannot be pushed clear of both is reported through `BlockReporter`. With any push
   made, one `overlap` after: **when a pushing part is still met, the creature is not moved at all
   and only that part is reported** (a second part that pushed it cleanly is not reported). Parts never pass through creatures.
   Cost when parts move: one box test per creature near a moved part (every creature, for a part
   with no box), then 3 queries (overlap, sweep, overlap) per creature touched.
4. **The parts' owner settles**: each part reported blocked goes back to its frame-start transform
   (`PartMover.take_blocked`, `frame_start_xform`), and the owner stops it or turns it back.
5. **Creatures walk** (ADR-0004).

So Movement and the creature push decide that a body is blocked, the part's owner decides what
the part does, and no frame ends with a body inside a part or a wall (P2). A blocked part stops
up to one frame's travel short (`platform_speed_max` x `max_world_step`, 0.6 m). A body on a part
faster than `platform_speed_max` stays on it; Movement logs one fault. Creatures do not ride.

### Decision 7: ground kinds and deep water

**Fields, fixed here** (sealed `GroundKind`, ADR-0007): `id` (an `ident`), `footfall` (a `ref` to the sound
table's `dotted_key`), `wade` and `cannot_stand` (`flag`s). **The list is design data** in `assets/data/world/world_ground_kinds.json`
(Movement's and ADR-0001's); it holds at least one `wade` kind and `deep_water` with
`cannot_stand`. The kind is read from `GroundHit.ground_kind` through
`GroundKinds.ground_kind(body, face_index)`; `enable_ray_cast_face_index` is on (P8). `wade`
applies `wade_factor` (rule 13).

**Deep water** (Movement rule 13: "Deeper water is closed. Its edge is a wall"), from an ask of
ADR-0001: (a) top faces at the surface on layer 1, kind `deep_water`; (b) **edge walls on layer 3**
along the line where the depth passes `wade_depth`, from the bed to 2 m above the surface, loaded
from chunks marked `body_only: bool` (ADR-0001, ADR-0008). **Where walkable ground spans the edge
line** (a bridge, baked), the wall's top over that stretch is the lower of 2 m above the surface
and that ground's lowest face less 0.01 m (an ask of ADR-0001), so a body wading under a bridge is
still stopped and one walking its deck meets nothing. **A body on a part** (`Where.ON_MOVER`) is
carried, pushed and walks with `MASK_WORLD`, not `MASK_BODY`: a part never meets an edge wall, and
stepping off a part onto deep water is still refused by the `cannot_stand` rule (Decision 3 step
2c). P9 shows
the coordinator's first shape (a skirt from the surface down to the bed) fails: the body wades
under it. With the edge wall the body stops at the edge, at any `wade_depth`. The navigation bake
leaves out `deep_water` faces, the layer 3 walls and the bed under deep water. `MASK_WORLD` rays stop at the surface and pass the
edge walls. The walker never steps onto `cannot_stand` ground, walking, pushed or from the air;
landing on it is no landing (Decision 4). A creature's path walk treats it as unwalkable; a pushed
creature meets the edge wall. **A creature that comes to rest on deep water anyway** (a fall from
above): it dies, as "a creature that falls out of the bottom of the area" (creature-behaviour.md,
rule 37); ruled by the coordinator, carried into R98.

### Decision 8: bodies in the registry, and their arithmetic

The party and every creature are `set_body` entries, written only by their owners in `w4_bodies`,
held in a uniform grid of `registry_grid` (4 m). Calls (Key Interfaces):

- `clip_move(id, feet, motion, ignore, grow_party_by, out: ClipResult)`: a flat circle sweep against
  every body whose heights overlap, then one slide along the touched circle's tangent; `out` holds
  the fraction, the slid motion and the body touched. A barring creature against the party uses
  `grow_party_by` = `bar_gap`. Rule 1 ("solid to one another", "never walks into the party") and
  rule 14 ("solid at first"; pressing through uses `shove_factor` and `ignore`).
- `bodies_along(from, to, pad, exclude, out_ids, out_fractions)`: every body whose cylinder grown
  by `pad` the segment meets, but `exclude` (the shooter), sorted by fraction, ties by bearer order.
- `bodies_near(centre, reach, out)`; `nearest_point(id, to)` (Hits rule 26's place of a hit).

Bodies never block rays: no body is in the engine (Hits rule 11). Each body's last ground hit is
kept (`set_last_ground`), and read through the narrow `BodyGroundView` (ADR-0014's ask).

### Decision 9: creatures' bodies, moves and probes

- **A path walk** (rules 22, 23): per piece of at most `ground_probe_step`, one `ground_at` from
  `creature_step` above the feet to `creature_step` below, gap radius its own; plus one lifted
  `sweep` per move with `MASK_PARTS` (a closed door across a path); then `clip_move`. The walk ends
  before a piece with no walkable ground or ground of a `cannot_stand` kind (rule 37).
- **A push or a lunge** (rules 30, 36): `CylinderWalker` with the creature's size and `MASK_BODY`:
  walls and water's edge stop it, edges do not.
- **The cap counts rays**: at most `probe_rays_max` (12) ground rays a creature a frame, gap rays
  included. A path walk past it ends at its last probed piece and the rest is dropped (at frames
  over about 0.096 s a creature may walk slower). **A push or lunge past it is carried**: the cut-off
  rest goes into the next frame's move (`WalkerState.carry_over`) until the whole distance is done,
  so its distance never depends on the frame rate and only its end comes later (P13: a 2.5 m lunge
  ends at the same place at every step, done after 0.3 s in 0.1 s frames, 0.6 s in 0.2 s frames).
- **Falls**: the air step, no steering; the height to Creature behaviour (rule 37).
- **Figures' light**: no extra ray; `BodyGroundView` gives each body's last ground hit (ADR-0014),
  including the ground kind under a creature's feet that a footfall's sound uses.
- **Falling out**: the walker reads `WorldQuery.fall_out_height()` (`PhysicsWorldQuery` answers from
  its `GroundKinds`, ADR-0008; `FakeWorldQuery` is scripted); a body whose feet go
  below it reports `FELL_OUT`: the party is returned (Movement rule 17), a creature dies (rule 37).

### Decision 10: shots, aim, sight and the read

- **A shot** steps once a frame in `w4_shots`: its segment (with drop) is one `ray` with
  `MASK_WORLD` and one `bodies_along` with `pad` = its radius and `exclude` = its issuer. Hits takes
  the first by fraction of the world's hit, a receiver it may harm, the range's end. Shots run
  after `w4_bodies`, so a shot sees parts where they settled this frame. The radius widens it
  against bodies only.
- **Sight** (Hits rule 11, Creature behaviour rule 6), **aim** (Hero actions rule 14: one `ray`
  plus `bodies_along`), **the read** (roster rule 18: one `ray` per candidate in the rule's order,
  stopping at the first clear one; at most 24 a frame, last in `w4_bodies`, ADR-0018 Decision 13) and **sound's walls** (ADR-0012 Decision 10: a ray at every
  start, up to 32 in a frame, and at most 8 rechecks): each one `ray` with `MASK_WORLD`. A ray costs
  1.5 to 1.7 µs on 98,000 triangles here (P8); ADR-0012's 5 µs holds on this container. A ray
  aimed at or from the party's eyes starts from Movement's `EyePoseSource.eye_pose(out: ViewPose)`
  (ADR-0017 Decision 5), never from the shown pose or the camera.

### Decision 11: the strike's shape fields and the one reply path

`Strike`'s shape fields are fixed here (Key Interfaces); its harm fields are Hits'. The reply path
is ADR-0006's ask of this record: every issuer hands Hits an adapter, `StrikeIssuer.answered(
answer)`, carried on the `Strike` with the issuer's `ticket`. Hits calls it once per strike after
`strike_resolved` or `whiffed`: inside `strike()` for a reach, burst or direct strike, in
`w4_shots` for a shot. **The adapter only records** (like ADR-0006's R handlers): it is entered
from inside the issuer's own call to `strike()`. A shot whose issuer's place has unloaded is spent
with no call. A recorded answer is applied at the issuing module's next step whether or not the
issuing hero or creature still stands or lives (Hits Edge Cases: "If a shot is in flight when its
striker goes down: it flies on"); nothing is laid on a creature that has died (R97 point 10). A push is a directed tell: `PushSink.push(bearer, direction, speed)`, recorded and
applied at the owner's next `w4_bodies` step.

### Decision 12: navigation per size class, and the path window

- **Classes** (data `assets/data/world/world_nav_classes.json`, ADR-0001's `NavClass`): `small` r 0.375
  h 2.0; `medium` 0.625 / 2.5; `large` 1.0 / 3.5; `huge` 1.5 / 4.5; every class climb 0.375, slope
  40. Radius and height are whole multiples of 0.125 (the creature-cost spike: otherwise cells do
  not join): a row check, `x / 0.125 == floor(x / 0.125)`, that refuses the file (ADR-0007). A creature paths with the smallest class at least
  its radius and height; one larger than every class is refused at data read unless it never
  paths.
- **Maps**: World structure's `NavMaps` keeps one map per class with every cell's region on it
  (ADR-0008 as written). **A path is searched only in the 3 x 3 cells round the creature's cell**
  (`included_regions`, `nav_window` 1, data). Why, P10: a path on the whole map costs 1.9 to 3.3
  ms (P5, P10); a 3 x 3 map costs 0.09 to 0.16 ms but moving it costs a 48 to 88 ms tick; the whole map
  limited to the 3 x 3 costs 0.41 to 0.54 ms (to 60 m) with no slow tick.
- **`ServerNavQuery.path`** checks every grid square the start, the goal and each returned
  segment touch against `CellStates.nav_ready_at(point, class)`, then answers:
  - `NOT_READY` when a square is not ready, whatever the engine returned (ADR-0008's ask).
  - `REACHED` when the path ends within `path_goal_tolerance` (0.5 m flat, `creature_step` up or
    down) of the goal; `NEAREST` when it does not; `NONE` when the path is empty.
- **A goal outside the 3 x 3 cells is not refused** (coordinator's ruling). The query is made as
  for any goal; P11 shows the engine returns the path to the window's point nearest the goal,
  through included regions only, at the cost of a path of that length. It is answered `NEAREST`;
  the creature walks it, asks again at its end, and its window has moved with it. A far walk is
  made of window-sized legs. No goal is clamped by our own code.
- **No progress, for every state**: a creature walking a `NEAREST` leg asks again only at the leg's
  end or when its goal moves to another cell; and a `NEAREST` path whose end is not nearer the goal,
  by more than `path_goal_tolerance`, than the nearest end any earlier leg toward the same goal
  reached counts as no path. The GDD's rules then cover it, and
  nothing new is designed: Hunting, rule 17's no-way timer runs ("because it has no path");
  Returning, creature-behaviour.md Edge Cases: "If a Returning creature finds no path home: it
  stands where it is, Wary and then Unaware, and looks for the path again each `stay_wary`. Its
  home does not move." No creature is ever put at its home.
- **Ruled by the coordinator, carried into R98**: `NOT_READY` is a wait (rule 17's no-way timer
  does not run); in play it happens only while a place loads, because every cell is ready before
  Exploring. Every creature's window goes with it, so no bound on where creatures wake is needed.

### Decision 13: how thinks are spread, and the path queue

ADR-0013 Decision 8 fixes the numbers; this record fixes the layout (its ask; kept here by the
coordinator's ruling).

- **Thinks**: Creature behaviour keeps the awake creatures in a ring, in waking order, with a
  cursor and a carried fraction `due`. Each `w2_creatures` step adds
  `awake x world_step / think_interval` to `due`, runs `floor(due)` thinks from the cursor, and
  keeps the rest: no frame runs more than `ceil(awake x world_step / think_interval) + 1`. A creature
  woken joins just behind the cursor; one put to sleep or killed leaves, the cursor kept.
- **Paths: a first-in first-out `PathQueue`.** A think that wants a path asks the queue (one
  request a creature; a newer request replaces the older and keeps its place in line). At the start
  of each `w2_creatures` step, before any think, the queue serves up to `paths_per_frame_max` from
  its head through `NavQuery.path`; each answer is held for its creature and read at its next think.
  Order is by time of asking, then ring position, so it is the same on every run. **A queued
  request is a wait**: rule 17's timer does not run. A creature that leaves the ring (put to sleep, killed,
  unloaded) is forgotten in the same step (`PathQueue.forget`), so no path is spent on it;
  `area_left` empties the queue. So every creature is served within
  `ceil(waiting / paths_per_frame_max)` frames of asking. **ADR-0013 fixes `paths_per_frame_max` at
  1 to start** (range 1 to 3; 2 is a tuning step): with 24 hunting each is answered within 24
  frames (0.4 s at 60 fps, 0.8 s at 30, 2.4 s in 0.1 s frames) and walks its present path meanwhile.
- **Probes**: `probe_rays_max` (Decision 9).

### Decision 14: data, and what is fixed

Design knobs stay in their documents' data (`body_radius`, `body_height`, `step_height`,
`max_slope`, `ground_probe_step`, `slide_speed`, the fall figures, `creature_step`, `bar_gap`,
`wade_depth`). This record's knobs are in `assets/data/world/world_collision_knobs.json` (sealed
`CollisionKnobs`, Key Interfaces), with ADR-0013's three numbers. **Fixed in code**: 3 slides; 4
rounds a step; the order of Decision 6; a blocked piece undone whole; the `progress_min` no-progress stop and its one retry;
the gap rule's two pairs; the exact fall.

### Decision 15: engine settings and Boot's behaviour check

`project.godot` sets, besides § 6.6's (`physics/3d/physics_engine = "Jolt Physics"` among them): `enable_ray_cast_face_index` on, both navigation async
iterations off. Every shape has `backface_collision` on (ADR-0001). Boot's check (§ 6.6) adds: a
ray at the floor carries a `face_index` of 0 or more. With back faces on the normals were right at
walls, risers and ramps (creature-cost spike, 165 contacts; P1).

### Architecture Diagram

```
w2_creatures: PathQueue.serve --NavQuery.path (included 3x3)--> NavMaps class map ; thinks read answers
w4_bodies:  PartOwner.step_parts --PartMover--> MoverRegistry --body_set_state--> Jolt
            Movement.step --CylinderWalker--> WorldQuery ; --clip_move, report_blocked--> registry
            CreatureBehaviour.push_by_parts (same) ; PartOwner.settle_parts ; creatures walk
w4_shots:   Hits.step_shots --ray(MASK_WORLD)--> WorldQuery ; --bodies_along--> MoverRegistry
            --StrikeIssuer.answered--> issuer's adapter (records)
```

### Key Interfaces

```gdscript
# src/core/world_query/world_query.gd
## The one way to ask the world (Decision 2). No state, no _init params (ADR-0005).
@abstract class_name WorldQuery extends RefCounted
enum HitKind { STATIC, PART, NOT_LOADED }
enum CellState { NOT_LOADED, LOADING, QUERYABLE }
const MASK_PARTS := 2
const MASK_WORLD := 3
const MASK_BODY := 7
## Nearest hit on the line from `from` to `to` in `mask`, with the start rule (Decision 2).
@abstract func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool
## An upright cylinder standing at `feet` swept by `motion`; `exclude_part` (&"" none) is left out.
@abstract func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
		exclude_part: StringName, out: SweepHit) -> bool
## True when anything overlaps the cylinder at `feet`; `out_parts` gets overlapping part ids,
## sorted by part_id.
@abstract func overlap(feet: Vector3, radius: float, height: float, mask: int,
		out_parts: Array[StringName]) -> bool
## Decision 3 step 2a's up cast: the safe fraction (1.0 when clear) of the cylinder at `feet`
## swept straight up by `rise`. One engine motion cast, no rest info (counted 1).
@abstract func up_cast_fraction(feet: Vector3, rise: float, radius: float, height: float,
		mask: int) -> float
## Ground on the vertical through `at` from `top` down to `bottom`; the gap rule when
## `gap_radius` > 0, along and across `along`. NOT_LOADED is a wall, never a fall.
@abstract func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float,
		along: Vector3, out: GroundHit) -> bool
## The state of the cell holding `at`.
@abstract func cell_state(at: Vector3) -> CellState
## The height below which a body has fallen out of the place (ADR-0001's manifest less its
## margin); -INF when no place is loaded.
@abstract func fall_out_height() -> float

# Records: caller-owned, reused, every field typed (src/core/world_query/).
class_name RayHit extends RefCounted
var hit: bool
var kind: WorldQuery.HitKind
var point: Vector3
var normal: Vector3
var fraction: float
var part_id: StringName        # &"" unless kind == PART
var body: RID
var face_index: int = -1       # set when kind == STATIC or PART
var ground_kind: StringName    # for STATIC and PART hits (a part's baked kinds, through GroundKinds)
var started_inside: bool       # true when the start rule kept a hit at fraction 0

class_name SweepHit extends RefCounted
var hit: bool
var kind: WorldQuery.HitKind
var fraction: float            # safe: the cylinder stops short of the contact
var point: Vector3
var normal: Vector3
var part_id: StringName
# § 13.5's SweepHit.started_inside is dropped: a cast that starts inside passes (world-query
# spike), so overlap is asked with overlap(), never read from a sweep.

class_name GroundHit extends RefCounted
var found: bool
var kind: WorldQuery.HitKind   # STATIC means a baked chunk, `body` says which; any other: not a chunk
var point: Vector3             # where the hit was (off the middle line when by_gap)
var height: float
var normal: Vector3
var ground_kind: StringName
var part_id: StringName
var body: RID
var face_index: int = -1       # set when kind == STATIC or PART
var by_gap: bool
## Copies every field of `other` into this record; allocates nothing (BodyGroundView's `out`).
func copy_from(other: GroundHit) -> void

class_name CollisionKnobs extends RefCounted   # sealed data, world_collision_knobs.json
var skin: float                  # 0.001 m
var rest_margin: float           # 0.02 m
var ray_start_skin: float        # 0.001 m
var ray_recast_offset: float     # 0.002 m
var progress_min: float          # 0.0001 m (P1 to P4, P12)
var registry_grid: float         # 4.0 m
var nav_window: int              # 1: the 3 x 3 cells round the creature's cell
var path_goal_tolerance: float   # 0.5 m
var creatures_awake_max: int     # 24 (ADR-0013)
var paths_per_frame_max: int     # ADR-0013's figure
var probe_rays_max: int          # 12 (ADR-0013)

# src/core/world_query/physics_world_query.gd
class_name PhysicsWorldQuery extends WorldQuery
## Takes the WorldViewport's World3D (§ 13.3) and reads its direct space state in each call.
func setup(world: World3D, registry: MoverRegistry, cells: CellStates, kinds: GroundKinds,
		knobs: CollisionKnobs, logger: Log) -> void

# src/core/world_query/cylinder_walker.gd
## One body's move for one world step (Decisions 3, 4, 6). Pure over WorldQuery and the registry.
class_name CylinderWalker extends RefCounted
enum Where { ON_GROUND, ON_MOVER, IN_AIR, SLIDING }
func _init(world: WorldQuery, registry: MoverRegistry, blocks: BlockReporter,
		knobs: CollisionKnobs, body: BodyKnobs) -> void
## Moves `state` by `flat_velocity` for `dt` with `mask`; appends events in order to `out_events`.
func step(state: WalkerState, flat_velocity: Vector3, dt: float, mask: int,
		out_events: Array[WalkEvent]) -> void
## Decision 6 step 3: pushes a creature's body out of the parts that moved into it.
func push_by_part(state: WalkerState, out_events: Array[WalkEvent]) -> void

class_name BodyKnobs extends RefCounted
var radius: float
var height: float
var step_height: float
var max_slope_deg: float
var ground_probe_step: float
var slide_speed: float
var air_control: float
var fall_accel: float
var fall_speed_max: float
var steer_in_air: bool         # false for creatures
var pieces_max: int            # party 20; creatures use probe_rays_max instead

class_name WalkerState extends RefCounted
var id: BearerId
var feet: Vector3
## Radians in [0, 2π): 0 looks along -Z, positive turns left (counter-clockwise seen from above,
## as a Node3D's rotation.y). ADR-0017 Decision 1 builds the eye pose from it.
var facing: float
var where: CylinderWalker.Where
var fall_speed: float
var highest_feet: float
var last_ground: Vector3
var part_under: StringName
var carried: Vector3           # m/s kept after leaving a mover
var carry_over: Vector3        # motion cut by pieces_max (party) or the ray cap (a creature's
                               # push or lunge), added to the next step
var ground: GroundHit          # the last ground hit (BodyGroundView)

class_name WalkEvent extends RefCounted
enum Kind { FOOTFALL, LEFT_GROUND, LANDED, BLOCKED_PART, ON_CREATURE_TOP, STUCK, CANNOT_STAND, FELL_OUT }
var kind: Kind
var ground_kind: StringName
var height: float
var speed: float
var part_id: StringName

# src/core/world_query/mover_registry.gd: held as its concrete class, real in tests
class_name MoverRegistry extends RefCounted
func _init(clocks: ClockView, grid_size: float) -> void
func set_body(id: BearerId, feet: Vector3, radius: float, height: float) -> void
func remove_body(id: BearerId) -> void
func clip_move(id: BearerId, feet: Vector3, motion: Vector3, ignore: Array[BearerId],
		grow_party_by: float, out: ClipResult) -> void
func bodies_along(from: Vector3, to: Vector3, pad: float, exclude: BearerId,
		out_ids: Array[BearerId], out_fractions: PackedFloat32Array) -> void
func bodies_near(centre: Vector3, reach: float, out: Array[BearerId]) -> void
func bodies_in_box(box: AABB, out: Array[BearerId]) -> void
func nearest_point(id: BearerId, to: Vector3) -> Vector3
func part_of(body: RID) -> StringName            # &"" when the RID is not a part's
func part_motion(part_id: StringName, out: PartMotion) -> bool
func moved_parts(out: Array[StringName]) -> void  # parts moved this frame, by part_id
func set_last_ground(id: BearerId, hit: GroundHit) -> void
## Narrow views, each made once and handed by App at Boot (ADR-0005 Decisions 3, 4).
func registrar() -> PartRegistrar
func block_reporter() -> BlockReporter
func ground_view() -> BodyGroundView
## The one capability to move parts: App takes it at the stage the registry is built.
func take_part_mover() -> PartMover

class_name ClipResult extends RefCounted
var fraction: float
var slid_motion: Vector3
var touched: BearerId          # null when nothing was touched

class_name PartMotion extends RefCounted
var moved: bool                # true only when the last move was in this frame (frame index)
var before: Transform3D
var now: Transform3D

## World structure's loader and free_all only.
@abstract class_name PartRegistrar extends RefCounted
## `local_box`: the part's box in its own frame (Decision 6 step 3); AABB() means no box.
@abstract func add_part(part_id: StringName, body: RID, xform: Transform3D, local_box: AABB = AABB()) -> void
@abstract func remove_part(part_id: StringName) -> void
## Movement and the creature push only; cleared when the owner takes it.
@abstract class_name BlockReporter extends RefCounted
@abstract func report_blocked(part_id: StringName) -> void
## Presentation's read view of each body's last ground hit (ADR-0014).
@abstract class_name BodyGroundView extends RefCounted
@abstract func last_ground_of(id: BearerId, out: GroundHit) -> bool

# src/core/world_query/part_mover.gd: handed to the parts' owner only
class_name PartMover extends RefCounted
## Records xform and sets it on the body with body_set_state in the same call.
func move_part(part_id: StringName, xform: Transform3D) -> void
## True once per report since the last take.
func take_blocked(part_id: StringName) -> bool
func frame_start_xform(part_id: StringName) -> Transform3D

# src/core/nav_query/nav_query.gd
@abstract class_name NavQuery extends RefCounted
enum Answer { REACHED, NEAREST, NONE, NOT_READY }
## One path in the 3 x 3 cells round `from`; a goal outside them gives NEAREST (Decision 12). `out` is cleared, then filled.
@abstract func path(size_class: int, from: Vector3, to: Vector3, out: PackedVector3Array) -> NavQuery.Answer
## The class a body of this size paths with; -1 when none fits.
@abstract func class_for(radius: float, height: float) -> int

class_name ServerNavQuery extends NavQuery
func setup(maps: NavMaps, cells: CellStates, classes: Array[NavClass], knobs: CollisionKnobs) -> void

# src/core/nav_query/path_queue.gd (Decision 13)
## Built by App at Boot stage 9 and held in `Services` (ADR-0005); serve registered first in w2_creatures.
class_name PathQueue extends RefCounted
func _init(nav: NavQuery, per_frame: int) -> void
## Queues or replaces this creature's request, keeping its place in line.
func ask(id: BearerId, size_class: int, from: Vector3, to: Vector3) -> void
## Serves up to per_frame requests from the head; first in w2_creatures.
func serve() -> void
## The held answer for `id`, if any; clears it. False while still queued or never asked.
func take(id: BearerId, out: PackedVector3Array) -> bool
func answer_of(id: BearerId) -> NavQuery.Answer
func is_waiting(id: BearerId) -> bool
func forget(id: BearerId) -> void

# src/gameplay/hits/strike_issuer.gd (Decision 11)
@abstract class_name StrikeIssuer extends RefCounted
## Records only; called from inside the issuer's own strike() for immediate strikes. The
## StrikeAnswer is made new for each strike and belongs to the issuer from this call on
## (ADR-0018 Decision 2).
@abstract func answered(answer: StrikeAnswer) -> void
# StrikeAnswer: ticket: int, touched: bool, hits: Array[HitResult] (HitResult is ADR-0018's)
# Strike shape fields: shape (REACH, SHOT, BURST, DIRECT); reach: feet, facing, striker_radius,
#   reach_range, half_angle_deg, band_low, band_high; shot: start, direction, speed, shot_radius,
#   shot_range, drop; burst: centre, burst_radius; direct: receivers (Array[BearerId]);
#   issuer: StrikeIssuer; ticket: int
# PushSink (Movement, Creature behaviour): push(bearer: BearerId, direction: Vector3, speed: float)
```

`FakeWorldQuery` and `FakeNavQuery` implement the two bases from scripted shapes and answers and
count calls by kind. `MoverRegistry` and `PathQueue` are real in tests.

### Implementation Guidelines

1. Build `PhysicsWorldQuery` and the records first with Validation 1 to 3, then `CylinderWalker`
   on `FakeWorldQuery` (unit) and a real space (integration).
2. Never keep a `PhysicsDirectSpaceState3D` across frames. One `PhysicsShapeQueryParameters3D` per
   shape size; `exclude` set and cleared in the same call.
3. A cast that starts overlapping passes (world-query spike, P9): only `overlap` tests overlap.
4. Movement emits only after its state is final, one burst a move (ADR-0006).
5. Movement registers its saved fields (rule 23: feet, facing, safe ground and its facing) once
   with `WorldState.register(...)` and writes them only through the returned `FieldWriter`
   (`set_field`, `clear_field`, `set_place`, `remove`; ADR-0003). In the air, sliding or on a
   mover, safe ground is saved. The registry saves nothing; a part's state is its owner's.
6. `place_at` runs one `ground_at` per point it tries and refuses a point on a part (Edge Cases,
   "Movers"). Its search out to `place_search` tries up to 160 points (10 rings x 16 turns), each
   with a `ground_at`, an up sweep and an overlap. Counted by Decision 3's rule (`ground_at` up
   to 5, a sweep that hits 2, an overlap 1: 8 a point), a refusal or a return to blocked safe
   ground costs up to 160 x 8 = 1,280 queries in one call. Accepted: a placing or a return is rare
   and is not a per-step cost.
7. A CI grep fails `PhysicsServer3D`, `NavigationServer3D` or `PhysicsDirectSpaceState3D` outside
   `src/core/world_query/`, `src/core/nav_query/` and `src/world/`.
8. **Movement's first story may start on test geometry** before the real-bake check; the first
   story that runs on a real place waits for Validation 20 (§ 19 row 2).
9. **Level design**: a part that carries bodies over deep water is boarded from ground or a dock on
   the land side of the edge line, or the part itself reaches the bank by at least a body's radius,
   because a body still on the ground meets the edge wall.

## Alternatives Considered

1. **`CharacterBody3D`**: rejected; its own tick and floor rules.
2. **One sweep per whole move with a fixed lift**: rejected; snags on stairs, blocks 2.0 m ways.
3. **Bodies as engine bodies**: rejected; they would block sight (Hits rule 11) and be a tick late.
4. **A navigation window map round the party**: rejected by P10 (a 48 to 88 ms tick a move).
5. **The whole class map with no limit**: rejected; 1.9 to 3.3 ms a path (P5, P10).
6. **Deep water as a solid with a skirt to the bed**: rejected by P9; the body wades under.
7. **Parts pass through creatures**: rejected; a door would close inside one.
8. **A handle per part** (ADR-0005's suggestion): one `PartMover` gives the same guarantee.

## Consequences

### Positive

- One algorithm for every body move, the same at every step length, exact fall figures.
- Every world and path question has one call; every gameplay test runs on fakes.
- No slow tick from navigation in play; no frame ends with a body inside a part, wall or water.

### Negative

- About 3 engine queries per 0.1 m of a move.
- A path costs 0.41 to 0.54 ms on this container (1.1 ms at 120 m): ADR-0013 must pay for
  `paths_per_frame_max` of them.
- A blocked part stops up to one frame's travel short; the lip carry is up to 0.1 s.
- Water needs layer 3 walls from the builder.
- **Accepted cost**: a far walk is made of window-sized legs, and a leg can end in a dead end that
  a whole-map search would have avoided; the creature then has no path (Decision 12). Mitigation:
  the bake warns when a `leash_range` exceeds one cell size (ask of ADR-0001).

### Neutral

- § 13.3's signatures change (Key Interfaces).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Real baked trimeshes snag | Validation 20 | Weld seams in the bake; § 6.6 fallback 1 |
| Paths too dear on the reference machine | Validation 21 | `paths_per_frame_max` 1; the window maps with async iterations once Validation 22 shows they answer |
| The lip carry reads wrong to players | Playtest | Drop at once after a 1 mm flat sweep off the ledge |
| Face indices break in an upgrade | Boot's check | Our own per-chunk kind table |
| Creature-top slide, part pushes on creatures, the queue never run | Validation 6, 7, 11 | Return to safe ground with `stuck` on any creature-top contact; parts stop at any creature |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-movement-001 | party-movement-and-camera.md 1 | Decision 3: one cylinder r 0.4, h 1.8 |
| TR-movement-005 | 9, 10 | Decision 3: up cast, lifted sweep and middle-line ground per piece; `max_slope` by normal (P1) |
| TR-movement-006 | 11, F5 | Decision 4: exact fall; `landed(height, speed)` exact (P4) |
| TR-movement-007 | 12 | Decision 3: swept pieces, 3 slides, no-progress stop (P1) |
| TR-movement-008 | 13 | Decision 7: wade kinds; deep water a wall by layer 3 (P9) |
| TR-movement-009 | 14 | Decision 8: `clip_move` solid at first, pressed through with `ignore`; barring always solid |
| TR-movement-010 | 15, F6 | Decision 11: `PushSink.push`, applied in `w4_bodies`, faded by formula 6 in Movement |
| TR-movement-011 | 16 | Decision 6: carried and turned; blocked reported; owner settles (P2). Narrower push reading listed |
| TR-movement-012 | 17 | Decisions 3, 4, 7: stuck test lifted; `cannot_stand` returns; safe ground from On ground pieces |
| TR-hits-002 | hits-damage-and-defence.md 5, 6 | Decision 11: the four shapes' fields |
| TR-hits-003 | 7, F1 | Decision 8: formula 1 on registry cylinders; sight one `ray` |
| TR-hits-004 | 8 | Decision 10: one `ray` plus `bodies_along` per shot per step (P7). **Partly**: the figure is ADR-0013's |
| TR-hits-005 | 9, F9 | Decision 8: `bodies_near`, formula 9; sight from the centre |
| TR-hits-007 | 11 | Decisions 1, 8: `MASK_WORLD`; bodies never in the engine |
| TR-hits-012 | 21, 22, F6 | Decision 11: pushes as directed tells recorded for `w4_bodies` |
| TR-behaviour-001 | creature-behaviour.md 1 | Decisions 8, 9: one registry cylinder per creature |
| TR-behaviour-004 | 5 to 11 | Decision 10: one `MASK_WORLD` ray a think; nearness from `bodies_near` |
| TR-behaviour-007 | 22, 24, F4 | Decision 8: `clip_move`; slots by formula 4 over registry radii |
| TR-behaviour-008 | 23 | Decisions 12, 13: classes, the 3 x 3 path window walked in legs, the queue, four answers. **Partly**: R98 is to be carried into the GDD by the coordinator, and the path cost on the real bake and reference machine is Validation 21 for ADR-0013 |
| TR-behaviour-009 | 25 | Decision 8: `grow_party_by` = `bar_gap`; closed parts are walls to paths (Decision 9) |
| TR-behaviour-013 | 36, F7 | Decision 9: a push runs `CylinderWalker` with `MASK_BODY` |
| TR-behaviour-014 | 37 | Decision 9: ground rays a piece with the gap rule, capped by rays; falls by the air step; out of the bottom at `WorldQuery.fall_out_height()` and at rest on deep water it dies (Decisions 7, 9). The cap's figure, `probe_rays_max` 12 a creature a frame, is ADR-0013 Decision 8's |
| TR-actions-007 | hero-actions.md 14 | Decision 10: one `ray` plus `bodies_along` |
| TR-roster-011 | creature-roster-and-threat-reading.md 18, F7 | Decision 10: `bodies_along`, one `ray` per candidate in order |
| TR-sound-008 | sound-playback-and-mix.md 12 | Decisions 1, 2, 10: `MASK_WORLD`, `NOT_LOADED` a wall, the start rule |

## Performance Implications

**The one set of numbers for ADR-0013** (this container; `max_world_step` 0.10 s, 24 awake):

| What | Figure |
|---|---|
| Party move | typical 2 + 3 a piece: 5 queries at 60 fps (7 to 21 µs), 29 at 9 m/s in 0.1 s (73 µs); worst 3 + 32 a piece x 20 (`pieces_max`, across the step's walk rounds) + 25 an air round x 3: 718 + 2 a pushing part (revised 2026-12-14 from 419) |
| Creature rays | `probe_rays_max` 12 a creature, gap rays included: 288; plus 2 a creature for the parts sweep: 48; sight 1 a think: at most 13 |
| Creatures pushed by parts | 0 when no part moved; 3 queries per creature touched |
| Creature pushes and lunges (the walker) | pieces bounded by `probe_rays_max` 12 a creature, worst 32 queries a piece (Decision 3, revised 2026-12-14 from 19): 12 x 32 = 384, about 380 a creature pushed in one frame, **provisional** (this row's own arithmetic until Creature behaviour names the creature walker's bound, world-queries story 024 ruling 3; was 12 x 19 = 228, about 230) (typically 5: one piece at 60 fps). Ruled by the coordinator: the ray cap stands and the cut-off rest is carried into the next frames' moves, so a push's distance never depends on the frame rate and only its end may come a frame or two late, in frames over about 0.096 s; ADR-0013 lists a blast that pushes many creatures as a named worst frame |
| Paths | one path 0.41 to 0.54 ms to 60 m, 0.92 to 1.09 ms at 120 m (P10); a goal outside the window costs the same (P11: 0.49 to 0.64 ms). worst of 25 per query 0.99 to 1.56 ms (P10, P11), so 2 a frame could reach about 3.1 ms. **ADR-0013 holds the number and fixes 1 to start; this record holds the layout** |
| Rays | 1.5 to 1.7 µs each on 98,000 triangles (P8); sweeps 0.7 µs, 6 at a wall, 11 skimming (creature-cost spike) |
| Shots | 64 rays plus the grid: 53 to 77 µs |
| Clipping | 131 µs all pairs (P6) |

**Worst frame of queries, not Hits'**: creature rays 288 + parts sweeps 48 + sight 13 + party 29
(bound 718) + sound 40 + shots 64 = **482 queries, about 0.8 ms (bound 288 + 48 + 13 + 718 + 40 + 64 =
1171 + 2 a pushing part, about 2.3 ms at 2 µs; 872 and about 1.8 ms before the 2026-12-14 revision)**, not counting the roster's read (at most 24 rays, which ADR-0013
Decision 8's table carries); plus 1 path 0.41 to 0.54 ms (worst 1.56 ms), clipping 0.13 ms, shots' bodies 0.08 ms. Hits AC-47's 512 sight rays
(about 0.8 ms) are Hits'. The final budgets are ADR-0013's.

## Migration Plan

None: no code exists. Stories: (1) `WorldQuery` and its records, fake, masks and Boot's check;
(2) `MoverRegistry` and `PartMover`; (3) `CylinderWalker` and Movement's body (Guideline 8);
(4) navigation and `PathQueue`; (5) Hits' shots and the reply path.

## Validation Criteria

Unit tests use `FakeWorldQuery`; integration tests build a scratch space or ADR-0008's harness.

1. (Integration) Every `WorldQuery` call on two cells and one part: kinds by RID, masks,
   `NOT_LOADED` at a border (and its fault logged), ground kind from a face range, and each start
   rule case of Decision 2 (floor away, floor into, one-quad wall through, grazing, inside a part).
2. (Integration) P1 and P12 (sliding along a many-seamed wall) at step lengths 1/240 to 0.2 s: no fall or block where none is expected; ends
   within 1 mm (walls, stairs) or 0.1 m (ramps, slides); **run twice, identical logs**; P12 prints its end
   spread across step lengths, and the retry is not taken when a second wall lies within 2 mm behind.
3. (Integration) P3 seams: 0 blocked pieces, 0 falls.
4. (Integration) P4: landing height within 0.001 m and speed within 0.01 m/s of formula 5; gaps of
   0.3 (ground), 0.5 and 1.0 m (crossed at 5 m/s).
5. (Integration) P2: lift, slider, turner, lift into a roof, block into a wall, two parts pushing
   at once (taken in `part_id` order): no frame ends with an overlap; **run twice, identical**.
6. (Integration) A body falling onto a creature's top: no landing there; carried toward its last
   ground; `stuck` with no room.
7. (Integration) **A door closing on a creature** (pushed, or blocked and put back) and **a lift
   rising under one** (blocked and put back): no frame ends with a creature inside a part; no
   queries in a frame where no part moved.
8. (Integration) P9: wading in at wade depths 0.5 and 0.3 stops at the edge; pressed along the
   edge, never in; a fall onto the surface: no `landed`, returned `cannot_stand`; a pushed creature
   stops at the edge; a party walking a baked bridge 0.5 m above deep water across the edge line:
   no block; a part carrying the party across the edge line: not blocked; a body wading under that
   bridge: stopped at the edge; the first `returned(cannot_stand)` falls in the same
   step-length-independent time within one step.
9. (Unit) `MoverRegistry`: `clip_move`, `bodies_along` order, ties and exclude, `bodies_near`,
   grid borders, `take_part_mover` once, the views, `report_blocked` and `take_blocked`,
   `PartMotion.moved` false the frame after a move.
10. (Unit) `CylinderWalker` on `FakeWorldQuery`: gap widths, a piece undone at a steep rise,
    `cannot_stand` as a wall, the `pieces_max` carry-over.
11. (Unit) `PathQueue`: **24 creatures at a 0.1 s step all wanting paths: every one served within
    `ceil(24 / paths_per_frame_max)` frames of asking**; a newer request keeps its place; same
    order on every run; a creature killed while queued: no path served for it.
12. (Integration) Navigation on two cells and two classes: `REACHED` across the seam; `NEAREST` for
    a goal off the mesh; `NEAREST` ending at the window's edge for a goal two cells away, then a second leg from there; a leg that gains less than `path_goal_tolerance` counted as no path; two corridors either side of a cell border, each ending at a window's edge: the creature does not cross the border more than twice; `NOT_READY` for a cell not
    ready in `CellStates`, whatever the engine returns.
13. (Unit) `class_for` boundaries; a creature too large refused at data read.
14. (Unit) Hits: one `StrikeIssuer.answered` per strike, immediate and shot.
15. (Integration) Boot's check fails with edge removal or the face index off (`override.cfg`).
16. (CI grep) Guideline 7.
17. (Integration) Movement AC-26: recorded input at 30, 60 and 144 fps ends within 0.17 m.
20. (Reference machine, real bake) P1 to P4 and P9 on a baked place: 0 blocked pieces on walkable
    paths. Before the first story on a real place.
21. (Reference machine) P10's path costs on the real meshes, for ADR-0013.
22. (Reference machine) Async navigation iterations: whether a region move answers, and in how
    many ticks (the Risks fallback).
23. (Reference machine) P7 and the party's move costs, for ADR-0013; and a frame with the largest
    designed count of parts moving at once under Jolt (moves, the creature push and settle), timed.

## Related

Architecture § 6.6, § 6.7, § 13.3, § 13.5, § 17, § 19. ADR-0001, 0003 to 0008, 0012 Decision 10,
0013 Decision 8, 0014. Ruling R96. Spikes: `prototypes/world-query-spike/`, `prototypes/creature-cost-spike/`. Probes:
`prototypes/adr-probes/adr-0010/`.

### Asks of other records

| Record | Ask | If refused |
|---|---|---|
| ADR-0001 | **Met** (d68382b): the `leash_range` warning; deep water's top faces and `body_only` edge walls, left out of navigation with the bed under them; unknown ground kinds refused; the classes; the outer bound | None needed |
| ADR-0001 | **Met** (8ef2605, its Decision 14): each edge wall cut to 0.01 m under any walkable face over its line | None needed |
| ADR-0004 | `w4_bodies` in the order of Decision 6 (owner steps, Movement, creature push, owner settles, creature walk); `PathQueue.serve` first in `w2_creatures`. Until system 14 exists, a test-only owner steps parts and parts are frozen in play | Parts stay frozen in play; the creature push runs inside Creature behaviour's walk, and a part reported there is put back the next frame |
| ADR-0005 | `PartMover` (taken by App at the stage the registry is built), `PartRegistrar`, `BlockReporter`, `BodyGroundView` and `StrikeIssuer` join its capabilities and bases; `CollisionKnobs`, `NavClass`, `GroundKind` data at Boot | The registry keeps the calls and checks the first caller, logging a fault on any other |
| ADR-0006 | The reply path is `StrikeIssuer.answered`; pushes are `PushSink.push`; Movement's burst order is Decision 3 step 5 | Hits holds a Callable per issuer, same timing |
| ADR-0008 | **Met** (d54063f): every cell `QUERYABLE` and nav-ready before Exploring; `NavMaps.region_of`; chunk bodies in a stable order on the main thread; `body_only` chunks on layer 3 | If cells ever stream: neighbours `QUERYABLE` before the party can reach the border at 17 m/s |
| ADR-0012 | Met | None needed |
| ADR-0013 | **Met**: Decision 13's spread and `PathQueue`, Decision 9's `probe_rays_max` 12 with gap rays, the Performance table, `paths_per_frame_max` 1 to start. the party's bound 718 + 2 a pushing part (419 at 177a8df; revised 2026-12-14, world-queries story 024b) | None needed |
| ADR-0014 | Met (`BodyGroundView`) | None needed |
| Architecture | § 13.3 signatures as Key Interfaces; § 17's query row as the Performance table; § 19 row 15 to ADR-0013 | Key Interfaces here govern |

### Design changes and readings for the design documents

- **Movement**: the lip carry (Decision 4, accepted by the coordinator); the narrower push reading
  (Decision 6); deep water's edge built as a body-only wall; a blocked part stops up to one frame
  short.
- **Creature behaviour (R98, ruled by the coordinator, adapted)**: `NOT_READY` a wait;
  a goal outside the creature's 3 x 3 cells is walked in legs (a reading, not a change); a
  queued path request is a wait; parts push creatures and stop at them; a creature at rest on deep
  water dies as one fallen out of the bottom of the area (ruled).

## Review record

Written 2026-12-13. Technical director review, 2026-12-13: CONCERNS, 4 blocking and 15 advisory;
the query surface, the piece-wise lifted sweep and static bodies with our own arithmetic held.
Revised the same day on the coordinator's rulings: the path queue (finding 1), the creature push
step (2), deep water (3; the coordinator's skirt shape failed in P9, so the edge is a body-only
wall), `NOT_READY` (4; P10's slow window move moved the window to each creature), and findings 5
to 19. New probes P9 and P10. Second pass, same day, on the coordinator's rulings: no creature is
put at its home; a far goal is walked in legs (P11 shows the engine ends the path at the window's
nearest point); `OUT_OF_WINDOW` dropped; a creature at rest on deep water dies (ruled).
Confirming look, 2026-12-13: CONCERNS (N1 blocking: the edge wall across bridges). Third pass:
N1 to N11 and four follow-ups taken; N1 proved by a probe (bridges, a ferry part); the skirt run
kept; a new probe P12 found walls of coplanar quads stop a slide, fixed by a 2 mm back-off retry
(the party's bound rises to 419; 718 since the revision of 2026-12-14); `paths_per_frame_max` 1 as ADR-0013 fixed it. Closing look,
2026-12-13: no blocking finding left; its six replacement texts C1 to C6 applied as written by the
coordinator (the retry's threshold is `progress_min` 0.1 mm as the probes ran it, measured from the
piece's start; the retry is taken only when its back-off is clear), which the director said makes
it APPROVE with no further look.
2026-12-13: amended after the architecture review (items Names 5, 7, 8, 12; S2 conflict 2; S4
TR-feedback-024; B3-5, B3-7, B3-8; B1-9); probe P13 for Name 12.
2026-12-13, second pass: the facing convention named (ADR-0017); `StrikeAnswer.hits` typed with
ADR-0018's `HitResult`; sight and aim from `EyePoseSource` (ruling 26 of
`docs/architecture/review-rulings-2026-12-13.md`); the roster's read counted; `GroundHit.copy_from`;
ADR-0017 and ADR-0018 in Enables.
2026-12-13, the review's re-grade: TR-behaviour-014's row no longer reads "Partly"; it names
ADR-0013 Decision 8 for the ray cap's figure.

## Amendment 2026-12-13: the `World3D` that `PhysicsWorldQuery` is handed

Ruled by the technical director on 2026-12-13, on ADR-0002's acceptance the same day (owed to
world-queries story 014, "App hands the physics world query", and its epic's open question 3).
Key Interfaces stand; this says where `setup`'s `world` comes from. Where this section and the
text above differ, this section is the later word.

- `PhysicsWorldQuery.setup(world, ...)` is handed `WorldViewport.find_world_3d()`: the world of
  ADR-0002's `WorldViewport`, the `SubViewport` under `WorldDisplay` (ADR-0002 Decision 8, Key
  Interfaces). App reads it once at Boot stage 9, after `WorldDisplay` and `WorldViewport` are in
  the tree and before `world_query` is built (ADR-0005 Decision 9, stage 9; architecture § 6.6,
  LP-S6: `SubViewport.world_3d` is null for a viewport with no world of its own, and
  `find_world_3d()` answers once the viewport is in the tree). The rule holds whether or not the
  viewport has a world of its own; ADR-0002 does not set one, and this ruling does not either.
- The `space` of that same `World3D` is the `space` App hands `WorldStructure.setup` at stage
  10 (e) (ADR-0008), so the chunk bodies the loader enters and the space this query reads are one
  space; and `PlaceRoot` sits under `WorldViewport` (architecture § 6.3), so the place is drawn in
  the world its bodies stand in. App takes the world once and hands the same object to both;
  neither looks it up. The query holds that `World3D` for the run and still reads its direct space
  state in each call (Guideline 2); no record swaps the viewport's world after stage 9.
- Story 014's stand-in ("the `World3D` the loader enters chunk bodies into") is the same object,
  and the wait ends: with ADR-0002 accepted, `WorldDisplay` and `WorldViewport` are no longer
  blocked, so stage 9 adds them and the query takes the world from the viewport as above.
- The place harness (ADR-0008 Decision 12) is unchanged: its own `SubViewport` with its own
  `World3D` stands in for `WorldViewport`, and its `PhysicsWorldQuery` takes that viewport's world
  by the same rule.

## Amendment 2026-12-13 (second): `MoverRegistry` takes a logger

Found by world queries story 005: the part mover may be taken once, and a second take logs one
fault, which needs a logger. `MoverRegistry._init(clocks: ClockView, grid_size: float, logger: Log = null)`;
a null logger discards (tests that do not count faults). App passes its logger when it builds the
registry at stage 9 (world queries story 007). Nothing else in Key Interfaces changes.

## Amendment 2026-12-13 (third): the start rule on 4.7.2 Jolt, and what was probed

Found by world queries stories 009 and 010, probed headless on 4.7.2 with Jolt named:

- **Jolt was not running.** With `physics/3d/physics_engine` left at DEFAULT the project ran
  GodotPhysics3D. `project.godot` now names "Jolt Physics" with the other Decision 15 lines (main
  thread, enhanced internal edge removal, ray face index, navigation async iterations off).
- **The start rule's dot test cannot be read on 4.7.2.** A ray starting exactly on a mesh face reports
  a normal facing back along the ray whichever way it points (zero with `hit_from_inside`). Ruling:
  at an exact start, "into the surface" is read from the face's front by one re-cast with back faces
  off. A ray against a face's front is blocked; a ray leaving by its front is clear. The rule stays
  within two engine queries. In the leaving case a one-sided face met from behind further along the
  same line is missed; accepted (one-sided faces are walls seen from inside rooms). A ray starting
  exactly on a convex shape's face counts as inside, blocked at fraction 0.
- **Rest info** reports the nearest thing within `rest_margin`, which can be the floor under the feet or
  a part still overlapped at the stop, ahead of what stopped the sweep. The walker stories test both.
- **Freeing a space or a `World3D` with bodies still in it crashes the engine** (signal 11). Every owner
  frees bodies, then shapes, then the space; tests use `ScratchSpace`.
- `intersect_shape` answers one result per triangle in no stable order: overlap de-duplicates and sorts
  part ids as `String` (`StringName` order is not string order).
- Key Interfaces gains `MoverRegistry.body_of_part(part_id) -> RID` (sweep's `exclude_part`).
  `PhysicsWorldQuery.setup` types `cells` and `kinds` as `RefCounted` until `CellStates` and
  `GroundKinds` are built, then they are retyped.

## Amendment 2026-12-13 (fourth): reading a body back

Hits story 010 (AC-09, the reach gather) and story 027 (a hit's place) read a receiver's cylinder.
Key Interfaces gains, on `MoverRegistry`: `has_body(id) -> bool`, `feet_of(id) -> Vector3`,
`radius_of(id) -> float`, `height_of(id) -> float`, each as last given to `set_body` (zero with no
body). Reads only; `set_body` stays the body owner's alone.

## Amendment 2026-12-14 (fifth): a body's shape in one read

World-queries story 035, from the cost Hits story 037 measured. Key Interfaces gains, on
`MoverRegistry`, `body_shape(id: BearerId, out: BodyShape) -> bool`. It fills the caller's own
`BodyShape` record (`feet: Vector3`, `radius: float`, `height: float`) from one lookup, makes
nothing per call, and with no body returns false and writes zero to every field. The three single
reads of the fourth amendment stay, for callers that want one field. `bodies_near` keeps its
answers and its order (bearer order, ties never reordered); only its cost changed, and
`tests/unit/world_query/world_query_bodies_near_same_answers_test.gd` holds it to the old
meaning over a varied set of bodies.

## Amendment 2026-12-14 (sixth): who is in the ring (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs.

- **Decision 13's ring holds Active creatures only** (ADR-0020 Decision 5). "One put to sleep or
  killed leaves" now also covers a creature moved down to Still or Dormant by
  `CreatureActivity.step_activity`, which runs first in `w2_creatures`, before the path queue
  serves; such a creature is forgotten by `PathQueue.forget` in the same step. A woken creature
  joins just behind the cursor, as any creature woken.
- **The `MoverRegistry`** holds the bodies of Active and Still creatures only (at most 24 plus 24,
  up to 32 Active when harm or a cry wakes past the cap). A Still body stands; it is not walked,
  probed, swept or clipped. A Dormant creature has no body there.
- **Decision 12 is unchanged**: paths stay in the 3 x 3 window. The bake's route graph (ADR-0020
  Decision 6) is a separate, coarser answer, "is there any way from this piece to that one", used
  only to rank creatures, never to path.

## Revision (2026-12-14)

Owed revisions written in by the technical director from the lead's rulings in the stories named.
Where the text above was changed, the change is made in place; this list says what moved.

- **Decision 3, Queries**: worst piece 19 to 32 (the roof front face's unlifted re-sweep, 13),
  worst air round 18 to 25 (one step-up try a round, its up cast 1, forward cast and rest info 2,
  ground 5 and a second ground 5 when it holds), worst per frame 3 + 2 a pushing part + 32 x 20 +
  3 x 25 = 718 + 2 a pushing part (was 3 + 19 x 20 + 2 x 18 = 419); the old air-round line's "step-up
  try 3 plus ground 4" is gone. World-queries story 024b (wording), story 024 lead rulings 1 and 2,
  story 018 lead ruling 7 (the re-sweep).
- **Decision 3, `pieces_max`**: counted across all of a step's walk rounds. Story 024b; story 024
  lead ruling 1.
- **Decision 4**: a contact in the air is a floor contact when its normal's y is above 0.05, else a
  wall contact. World-queries story 019 lead ruling 9.
- **Decision 6 step 2**: any block (carry, push, or a part moving up or down onto the body) ends
  Movement's step before the walk, not only a blocked carry. World-queries story 022 lead ruling 1.
- **Decision 6 step 3 and Key Interfaces**: the part's box is `PartRegistrar.add_part`'s new
  `local_box: AABB = AABB()`, in the part's frame, moved by its transform now and merged with its
  frame-start box; a part with no box sends every creature to the `overlap`; the push takes
  `clip_move`'s fraction only; with a pushing part still met after, the creature is not moved and
  only that part is reported. World-queries story 023 lead rulings 1 to 4 (and the epic's lead
  ruling 1 of 2026-12-14).
- **Guideline 6**: `place_at` runs one `ground_at` per point tried, up to 160 points (10 rings x 16
  turns to `place_search`); counted by Decision 3's rule, 160 x 8 = 1,280 queries in one call,
  accepted as rare. Party-movement story 011 lead ruling 5; the count by the coordinator's lead
  ruling of 2026-12-14.
- **Decision 4, steep landing and the step-up**: the landing depth is 0.05 m on a walkable face and
  0.05 m + `radius x tan(slope)` on a steeper one; the step-up's forward cast reaches the middle at
  least `radius` past the wall contact at no time cost; no free move, the far lip taken on by the
  lip carry. World-queries story 018 lead rulings 8 to 10, written in by the lead's ruling of
  2026-12-14.
- **Decision 6 step 2**: the part ridden is never a pusher in the same step; `MASK_WORLD` holds for
  the whole step of a body On a mover at its start. World-queries story 022 lead rulings 2 and 3.
- **Key Interfaces**: `WorldQuery.up_cast_fraction(feet, rise, radius, height, mask) -> float`, the
  motion-only up cast (one engine cast, no rest info), so an up cast costs 1 query on the real
  space as Decision 3 counts it. World-queries EPIC lead ruling 2 (2026-12-14); the name is the
  technical director's.
- **Performance Implications**: the party row reads 718; the creature walker row reads 32 a piece
  (12 x 32 = 384, about 380, by the row's own arithmetic, provisional until Creature behaviour names
  the creature walker's bound); the worst frame of queries' bound is
  288 + 48 + 13 + 718 + 40 + 64 = 1171 + 2 a pushing part, about 2.3 ms at 2 µs (was 872, about
  1.8 ms). The ADR-0013 row of Asks of other records and the Review record's 419 note the new figure.
  ADR-0013's figures built on 419 are revised the same day.

## Amendment 2026-12-14 (seventh): a stop leaves the body a skin clear (place-pipeline story 085)

Ruled by the technical director on 2026-12-14, from place-pipeline story 085's second-pass
findings (the gate court's east wall walked through with 0 blocked pieces). Where this section and
the text above differ, this section is the later word.

**What was found.** Jolt's `cast_motion` leaves out any body the shape overlaps at its start
(Guideline 3; `world_query_sweep_overlap_test` pins it), and a baked chunk is one body holding a
wall and the paving under it. The safe fraction is the last clear sample of a stepped search, and
`overlap` can still read that place as touching (seen on a leaning, warped face: up cast fraction
0.99994, `overlap` true at the lifted place). A walker that ends a lift or a slide at the exact safe
fraction can leave the body touching. Every later cast from there passes the whole chunk, wall and
paving, and the body walks into the wall. Guideline 3 says only `overlap` tests overlap; the
missing corollary is that **the walker never hands a cast a start that it left touching**.

**Decision: the stop rule.** Every stop in the walk made at a cast's safe fraction ends one `skin`
(1 mm, `world_collision_knobs.json`, value unchanged) clear of what stopped it. The body gets there
by retracing a path a cast has already found clear, except for a bounded remainder.

1. **Lift** (Decision 3 step 2a). Clear up cast: the lift is `step_height`. Blocked: the lift is
   `max(fraction x step_height - skin, 0)`, a set-back down the up cast's own path.
2. **Wall contact in the lifted sweep** (step 2b). This applies to each opposing contact whose
   normal is not walkable. Name its flat normal `n` (normalised), the cast's direction `u`, and the
   length it travelled `t = fraction x |rest|`. Let `into = -u . n`. The body is set back along the
   cast by `back = min(skin / into, t)`. When that falls short (`back x into < skin`, so the cast
   began within a skin of the face), the remainder `skin - back x into` is taken along `n`. The
   set-back `u x back` is added to the rest before the rest is turned. Net: the body ends `skin`
   off the face along `n`, and the distance along the wall is the exact-contact walker's at every
   step length. The set-back's along-wall part is given back, and the remainder has none. A
   contact with `into <= 0` or no flat normal gets no set-back.
3. **Seam retry, unchanged in form.** The back-off cast of `ray_recast_offset` (2 mm) runs along
   the last contact's flat normal from the body's end, and is taken only when it is clear its whole
   length. One retry a piece, never retried. Because the end is now a skin off the face, the retry
   starts `skin + ray_recast_offset` (3 mm) off it. Validation 2's "second wall within 2 mm behind"
   is measured from the body's end, so it means within 3 mm of the contact face.
4. **The stuck overlap is the detector; no new query.** Rule 17's stuck overlap at each step's
   start tests the body that the step's casts start from. A residual touching start shows there as
   STUCK, and route tests assert none.

**Rejected.**

- *A set-back along the flat normal alone* (the story's first patch). It moves the body sideways
  out of the swept-clear path by up to a skin. At the 0.75 m gap, both corners are met at once and
  the rest info names only one. The set-back put the body inside the other box, and
  `movement_walk_test`'s 0.75 m gap test caught the party walking through. That is the story's own
  fault in another place.
- *A set-back along the cast without giving the length back.* Each contact loses up to a skin of
  along-wall distance, so the end depends on how many contacts a run has:
  `movement_step_rate_test` spread 2.4 m (ADR-0013; party-movement story 014).
- *A start-overlap guard in `PhysicsWorldQuery.sweep` and `up_cast_fraction`* (a start that
  overlaps answers blocked). It costs one `overlap` a cast. Open ground goes from 2 + 3 a piece to
  2 + 5, the worst piece from 32 to about 43, and the frame bound passes 718 (TR-movement-018).
  Worse, the flat cylinder overlaps stair noses on every stair (Decision 3, stuck test), so every
  lift on stairs would be blocked, and a body touching a wall could never slide along it
  (Movement rule 12). Walk-through would become stuck.
- *One overlap at each step's end, with a pull out.* It finds the fault a step late, after the
  body has been drawn inside the wall. A pull back to the step's start costs a whole step's travel,
  which differs by step length (0.9 m at 0.1 s, 2 cm at 1/240 s). It also adds a fixed query a step.

**Figures restated** (only the clearance is new).

- Queries: unchanged. Open ground 2 + 3 a piece; worst piece 32; worst frame 718 + 2 a pushing
  part (TR-movement-018). The stop rule is arithmetic on answers the walker already has.
- `skin` 1 mm: the clearance after a blocked lift and after a wall contact. A body stopped by a
  wall ends at the face, less the radius, less one skin, to within the engine's slack. P1's "at the
  wall" bound of 3 mm stands.
- `ray_recast_offset` 2 mm and `progress_min` 0.1 mm: unchanged. Progress is still measured from
  the piece's start, so a set-back toward the start counts against it.
- Validation 2's agreements: unchanged. Walls and stairs 1 mm, the 30 degree wall and the inner
  corner 0.2 mm, ramps and slides 0.1 m. They are not loosened for this change. A failure is
  reported with its ends at each step length.

**What the tests must now pin.**

- A blocked lift is `fraction x step_height - skin`, not below 0. A clear lift is `step_height`.
- After a wall contact the body is a skin off the face along its flat normal and has the exact
  walker's along-wall distance. A cast that began within a skin of its face is set out along the
  normal by the remainder.
- Jolt's start rule on `FakeWorldQuery`. Shapes may share a body, and a sweep or up cast that
  starts inside, or within `start_touch` of, any shape of a body passes that whole body. With the
  fake's `skin` at 0 (stopping at the exact contact, as Jolt does), a wall and its floor in one body
  slid along at 45 degrees are never walked into; this test is seen failing on the walker before
  this rule. A 45 degree inner corner and a gap narrower than the body, each in one body, are never
  passed, and no step ends overlapping.
- The seam retry's unit tests script a ghost that stops the piece outright (normal facing back
  along the motion). A ghost at 30 degrees is now slid along with no retry.
- P12's second wall 1.5 mm behind the body: more than a skin and within the back-off, so the retry
  is blocked. On the real space this is pinned while some step at the wall still takes a retry. If
  none does under the stop rule, P12 asserts and prints 0 retries, and the block is pinned on the
  fake alone.
- Story 085's route on the gate court bake: no STUCK event, and the face held within 0.02 m of the
  warped face less the radius.

**Not covered; a world-queries follow-up.** Three cases are in the same fault class, and none has
been seen in play:

- the rule for a walkable contact in the lifted sweep;
- the rule for the air step's wall contacts;
- the up cast that starts with the flat cylinder in a stair nose or a slope. That cast passes the
  chunk, so a roof in the same chunk may be missed.

**Accepted residual.** The remainder along the normal is not swept. In a passage within a skin of
the body's width it can touch the far side. The stuck overlap shows it.

**Addendum (lead, 2026-12-14, story 085 lead ruling 10).** The set-back along the cast is measured from the face, not from the safe point: Jolt's safe fraction already leaves the body a gap off the face (0.15 to 0.72 mm on a 30 degree cast started a skin off, depending on the cast's length), and setting back a whole skin on top of it spread P1's ends by 0.32 to 0.76 mm against Validation 2's 0.2 mm. The wall branch takes `gap = clamp((at - hit.point) . flat_normal - radius, 0, skin)` from the cast's own contact, sets back `(skin - gap) / into` (at most what it travelled), and takes any remainder `skin - gap - back * into` along the flat normal. No query is added, and Validation 2's figures stand.

**Addendum (lead, 2026-12-14, world-queries story 036 case 4).** The face-measured gap above holds only when the rest point is the contact that stopped the cast. Jolt's rest info (margin 0.02) can name another point of the same body, here a point on a wall quad's inner diagonal 2.7 to 9 mm off the cylinder, with a normal 1.1 degrees off the face's. A cast stops within a skin of what stopped it, so a rest point that reads more than `skin` plus a float32 slack (`REST_POINT_SLACK`, 1e-5 m) off the body's side is not that contact: its gap is taken as 0, and the whole skin is set back along the cast (at most what it travelled), any remainder along the normal. A reading of a skin or less follows the formula above unchanged. Still uncovered (story 036): a wrong rest point that reads under a skin sets back too little, and a reported normal tilted toward the face still drifts the slide into it. With the rule, P12's seamed wall takes no seam retry in its 60 runs (its one retry came from this fault), so P12 pins 0 retries, as the seventh amendment rules, and the blocked retry stays pinned on the fake.
