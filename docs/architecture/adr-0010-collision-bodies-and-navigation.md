# ADR-0010: Collision, bodies and navigation

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation. Until then stories that rest on it are `Blocked`.

## Date

2026-12-13

## Last Verified

2026-12-13, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), headless, `--fixed-fps 60`, Jolt set
explicitly, physics on the main thread, query edge removal on, navigation async iterations off,
every shape `backface_collision` on, agents' cloud container (4 shared cores, no graphics card).
Timings are for comparing choices, not budgets. The eight probes of this record are kept under
`prototypes/adr-probes/adr-0010/` (P1 to P8, one project, `--suite=<name>`). The measured ground
before them: the world-query spike (`prototypes/world-query-spike/`) and the creature-cost spike
(`prototypes/creature-cost-spike/`, whose `REPORT.md` holds its report in full). All MEASURED:

| Probe | What it showed |
|---|---|
| P1 move | The party's body as Decision 3 builds it, at step lengths 1/240, 1/144, 1/60, 1/30, 0.1 and 0.2 s. Stairs of 0.4 m risers up and down at 7 and 9 m/s: no fall, no block, end places within **0.1 mm** of each other. 40 degree ramp: walked, ends within 0.0 mm. 45 degree ramp: a wall at every step length, the body stopping 0.003 to 0.083 m short of its foot (one piece at most). 50 degree slope walked onto from above: Sliding to its foot, no landing; ends within 0.057 m. Into a wall at 30 degrees and into an inner corner: slides, never sticks, ends within **0.2 mm**. 17 m/s into a 0.05 m wall in a 0.2 s step: no tunnel, stops at 4.600 m |
| P2 parts | A lift (server static body moved with `body_set_state`) up at 6 m/s, held, down: the feet on its top within **0.0 mm** every frame, no fall or landing announced, at every step length. A platform sliding 6 m and a platform turning 90 degrees: the body ends at the carried place within 0.1 mm. A lift carrying the body into a roof: blocked reported, the body stays, the owner's settle puts the part back; the body never overlaps the roof; the lift stops up to one frame's travel short (2.175 m at 1/240 s, 1.4 m at 0.2 s). A block pushing the body into a wall at 2 m/s: pushed until it touches (0.600 m), then blocked; never inside the wall, the part never left overlapping it |
| P3 seams | Four chunk bodies (two cells, each cut in two): across the cell seam, along the chunk seam, diagonally through the four-body corner and along the cell seam, feet exactly on the floor: **0 blocked pieces, 0 falls** at all six step lengths; ends within 0.6 mm |
| P4 falls | A 5 m ledge: one `left_ground`, one landing, **height 5.0000 to 5.0001 m and speed 14.833 to 14.834 m/s at every step length** (formula 5 gives 14.832). A 20 m ledge: 20.0000 m, 29.665 m/s (the 30 m/s cap not yet reached). End places within 0.054 m from 1/240 to 1/30 s, 0.18 m with 0.1 and 0.2 s steps. A 0.3 m gap: walked over as ground. A 0.5 m and a 1.0 m gap at 5 m/s: crossed (the GDD's 1.35 m figure), with a landing of 0.000 to 0.093 m announced |
| P5 nav | One map per class, one region per cell, a 12 x 13 grid of 64 m cells (the gorge's 156), 512 and 584 polygons a cell. A path across one or two cell seams: reached. **`query_path` on the 156-cell map: 1.9 to 2.5 ms for 10 to 150 m; on a one-cell map 11 to 13 µs; on 25 cells 0.28 to 0.68 ms; with `included_regions` (4 cells) 0.26 to 0.33 ms; `map_get_closest_point` 1.3 to 1.6 ms.** A goal off the mesh (inside a pillar, on a roof): a path to the nearest reachable point, no error, no flag. A goal 600 m away or off the map: a path that stops far short (377 to 2,623 m), no flag. A region added: an empty path in that call; the map's iteration id moved after 1 or 2 physics ticks. A region removed: the old path still answered in that call, a new one two ticks later |
| P6 bodies | 24 creatures each clipped against 24 other cylinders by our own arithmetic, all pairs: 131 µs median |
| P7 shots | One ray, mask cells and parts: a closed door (part) is hit and told PART by its RID; mask cells only passes it. 64 shots, one ray each plus the registry's cylinders: all pairs 573 µs; through a 4 m grid 53 µs (1/60 s step) and 77 µs (0.1 s). A ray that starts exactly on a surface **hits at its own start**; a ray starting inside a closed part box hits that box's face where it leaves it |
| P8 face index | 98,000 triangles in 40 chunks (the gorge has 98,382): ray 1.57 µs with `enable_ray_cast_face_index` off, 1.63 µs on; 0 of 5,000 rays had an index off, 5,000 of 5,000 on; build time and the engine's static memory counter (4.2 MB) the same either way |

Not measured: a place from the real bake (overhangs, roofs over slopes, water, T-junctions on
slopes beyond the creature-cost spike); the reference machine; GodotPhysics3D; creatures pushed
and lunging over the same scenarios (they run the same code, Decision 9); the creature-top slide
(Decision 4); the cost of moving regions on and off a map (Decision 12); the grid broadphase for
creature clipping (P6 measured all pairs only); Jolt's own memory outside Godot's counter.

## Decision Makers

The architecture coordinator and this record's author (lead programmer, with physics and AI
lenses). The owner has delegated these decisions and may overrule any. Reviews: Review record.

## Summary

The engine's space holds only static bodies: cell chunks on layer 1 and parts on layer 2, every
part moved only by its owner through one `PartMover` capability with `body_set_state`. Bodies
(the party, creatures) and shots live in the `MoverRegistry` and are tested by our own cylinder
arithmetic through a 4 m grid. Every world question goes through `WorldQuery` (`ray`, `sweep`,
`overlap`, `ground_at`, `cell_state`); the party and every creature push or lunge are moved by one
`CylinderWalker` in core: parts first, then the move cut into pieces of at most `ground_probe_step`,
each an up cast for headroom, a sweep lifted by the step height with up to 3 slides, and a ground
ray on the middle line; or the air step with an exact fall and a swept landing. Navigation has one
map per size class (four classes, radii on the 0.125 m grid), holding only the regions of a 3 x 3
window of cells round the party, because a path on the whole gorge costs 2 ms; `ServerNavQuery`
answers `NOT_READY` for a path through a cell whose region has not answered, and tells a reached
path from a nearest one.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Physics, navigation |
| **Layer** | Core (`WorldQuery`, `NavQuery`, `MoverRegistry`, `CylinderWalker`) and Feature (Movement's body) |
| **Knowledge Risk** | HIGH (`VERSION.md`: 4.6 made Jolt the default, 4.7 changed Jolt soft bodies and world boundaries). `modules/physics.md` and `modules/navigation.md` say nothing of shape casts against trimeshes, edge removal, face indices, server static bodies seen in the same call, map per agent size or readiness: NOT SOURCEABLE, so measured (Last Verified) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/physics.md`, `modules/navigation.md`; 4.7.2's class reference from `godot --doctool` for every method and setting named here |
| **Post-Cutoff APIs Used** | Jolt as a built-in engine (4.4, default 4.6) and its project settings `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal` and `enable_ray_cast_face_index` (both default false; world-query spike, ADR-0001 probes, P8); `navigation/world/map_use_async_iterations`, `region_use_async_iterations` and the per-map and per-region setters (4.4+; creature-cost spike, P5); `NavigationPathQueryParameters3D.included_regions` and `PATH_METADATA_INCLUDE_RIDS` (P5); `@abstract` (4.5) |
| **Avoided** | `CharacterBody3D` and `move_and_slide` (they step on the physics tick and are not ours to order); kinematic bodies and `AnimatableBody3D` (one tick late, world-query spike Q2); `_physics_process`; physics on a separate thread; `queue_free` of any body; `NavigationAgent3D` and avoidance; `map_get_path` (same cost, older form); async path queries; capsules (P1 of the creature-cost spike: rides 0.14 m into a riser) |
| **Verification Required** | Validation 20 to 23 on the reference machine and on a place from the real bake; P1 to P8 again on every engine upgrade (Boot's behaviour check catches the settings, Decision 14) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (cells, chunks, parts, `PartShape`, `NavClass`, ground kinds by face range, the border rule), ADR-0003 (the `FieldWriter` Movement saves through), ADR-0004 (phases, `ClockView`, `max_world_step`), ADR-0005 (narrow bases and fakes, capabilities, `setup`), ADR-0006 (bursts, directed tells), ADR-0007 (data forms), ADR-0008 (`CellStates`, `NavMaps`, `GroundKinds`, `LoadedPlace`, chunk bodies). All Proposed |
| **Enables** | ADR-0012 (Sound's walls ray, Decision 10 there: the mask and the cost are given here); ADR-0013 (the creature and query budgets, from this record's measurements); ADR-0014 (figures' light from the ground hit's chunk and face); the stories of Movement (2), Hits (9), Creature behaviour (12), Hero actions' aim (8), the roster's read (13), Shortcuts and mechanisms (14, provisional) |
| **Blocks** | Movement's body story, Hits' first story (the reply path, Decision 11), Creature behaviour's path and walking stories, the walls story of Sound |
| **Ordering Note** | No record this one depends on depends on it, so no cycle. ADR-0012 depends on this record and is not depended on. What this record needs from records written before it (ADR-0001, 0004, 0006, 0008) is an ask (Asks of other records). ADR-0003's `register(...) -> FieldWriter` is used as committed in `15f742d`, while its technical-director check runs |

## Context

### Problem Statement

Movement, Hits, Creature behaviour, Hero actions, the roster's read and Sound all ask the world
questions: may a body go there, what is underfoot, what does this line or this shot meet. The
architecture (§ 6.6, § 6.7, § 13.3) fixed the frame (static bodies only, queried from `_process`,
seen in the same call) and left this record the body's algorithm, the registry, the query
interfaces, navigation per size, and the costs. Twenty-three requirements rest on it.

### Current State

No code. Two spikes measured the engine's answers (world-query spike: timing, cylinder against
capsule, edge removal, skin; creature-cost spike: the lifted sweep in pieces, ground probes,
thinks, nav classes, shots). Neither measured falls, slides, riding, pushing parts, the gorge's
navigation size or the face index; P1 to P8 did.

### Constraints

- Movement rule 24: one step a drawn frame, no fixed step; the same ground at 30, 60 and 144 fps
  (AC-26: end places within 0.17 m). `max_world_step` 0.05 to 0.20 s (Game flow formula 2).
- Gameplay modules touch no engine API but through `WorldQuery`, `NavQuery` and the registry
  (§ 16 principle 9), so they run without a tree in unit tests.
- Data outside code (ADR-0007); no autoloads; capabilities are handed objects (ADR-0005).

### Requirements

The 23 ids in "GDD Requirements Addressed", plus ADR-0001's, ADR-0005's, ADR-0006's, ADR-0008's
and ADR-0012's asks of this record.

## Decision

### Decision 1: two collision layers, three masks

Cell chunks are on layer 1, parts on layer 2; nothing else is in the space. Every query names a
mask: `MASK_CELLS` (1), `MASK_PARTS` (2) or `MASK_WORLD` (3). The world, solid and fixed, is
`MASK_WORLD`: sight lines, sound's walls, shots, the read, aim and every body move. `MASK_CELLS`
is for the loader's cell probe (ADR-0008) only. `MASK_PARTS` is for a creature's path walk
(Decision 9). Why: a closed door must stop sight, sound and shots alike (§ 6.6), and one mask for
"the world" leaves nothing to choose wrongly. A part's kind is told by its body's RID in the
registry, never by its layer.

### Decision 2: `WorldQuery`, the one way to ask the world

The base and its records are in Key Interfaces. What each call costs in engine queries:

| Call | Engine queries | Notes |
|---|---|---|
| `ray` | 1 (2 when the first hit is within `ray_start_skin`, 1 mm, of `from`) | P7: a ray starting on a surface hits its own start. The re-cast from 2 mm past that hit is the fix, for everyone (ADR-0012's ask). With `GroundKinds`, a hit on a cell carries its ground kind |
| `sweep` | 1 cast, plus 1 rest info when it hits (margin `rest_margin`, 0.02) | A cylinder from its feet. `normal` and `part_id` are the one contact `get_rest_info` gives (§ 6.6) |
| `overlap` | 1 `intersect_shape` | Part ids that overlap, and whether a cell does |
| `ground_at` | 1 ray on the middle line; on a miss and `gap_radius > 0`, up to 4 more | Decision 5's gap rule. Fills ground kind (`GroundKinds.ground_kind(body, face_index)`), part id, height, normal |
| `cell_state` | none | `CellStates.state_at` |

A cell that is not `QUERYABLE` is closed (§ 6.6, LP-S13): each call walks the cell grid along its
segment or swept box, cuts it at the first such cell, and returns `NOT_LOADED` at the border if
nothing nearer hit. `NOT_LOADED` is a wall to every body and never a fall.

`PhysicsWorldQuery` implements it over the `WorldViewport`'s space (§ 6.6: `find_world_3d()` on
its first query), holding the registry (to tell kinds), `CellStates` and the `GroundKinds` view.
`FakeWorldQuery` (`tests/support/fakes/`) answers from scripted planes, boxes and parts in plain
arithmetic and counts calls, so every module's unit tests run without an engine space.

### Decision 3: the party's body is moved by `CylinderWalker`, in pieces

The party is the cylinder of Movement rule 1 (r 0.4, h 1.8, flat ends; ruling R96). Movement's
step in `w4_bodies` runs, for one `world_step`:

1. **Parts first** (Decision 6): carried by the part it stands on, pushed by a part that moved into
   it, or blocked.
2. **On ground or Sliding: the walk.** The horizontal motion (walk plus push plus, on a mover,
   nothing: the carry was step 1) is cut into `n = max(1, ceil(length / ground_probe_step))` equal
   pieces. For each piece:
   a. **Up cast**: a `sweep` straight up by `step_height` from the feet plus `skin`; its safe
      fraction gives the **lift** (`step_height` under open sky, less under a roof).
   b. **Lifted sweep**: the cylinder at feet + `skin` + lift, swept along the piece, with **at most
      3 slide iterations** (fixed: § 6.6's "about 3" is 3). A contact walkable by its normal
      (`normal.y >= cos(max_slope)`) turns the rest along the slope, keeping its flat length; any
      other turns it along the wall (flat part of the normal removed). If the piece moved less than
      1 mm the walk ends there (a wall dead ahead: no more pieces are swept).
   c. **Ground** on the middle line: `ground_at` from the lifted bottom down to the old feet less
      `step_height` less 0.01 m, `gap_radius` = the body's radius, along the piece. Walkable: the
      feet are set on it (On ground, or On a mover when it names a part). Steeper and higher than
      the feet by more than 0.01 m: a wall, the piece is undone and the walk ends (P1: the body
      stops at most one piece short). Steeper and not higher: set down, Sliding. Kind
      `cannot_stand` (Decision 7): a wall to walking. None: In the air from this piece; the
      rest of the step's time goes to the air step.
3. **In the air: the air step** (Decision 4).
4. **Creatures**: before the pieces, the flat motion is clipped against the registry's other
   bodies (Decision 8); pressing through uses `shove_factor` and skips that creature.
5. One burst (ADR-0006 Decision 6) of what happened along the move, in the order it happened:
   `footfall`, `left_ground`, `landed`, `pressed_through`, then `returned` or `placed` on their own.

Sliding (rule 10) is the walk with its motion replaced: down the slope's fall line at
`slide_speed` times `normal.y` flat, plus the across-slope part of `move` at `air_control`.

The **stuck test** (rule 17's `stuck` cause) is `overlap` of the cylinder lifted by the step's
up-cast lift, at the step's start: a flat cylinder on stairs or a 40 degree slope always overlaps
the ground in front of its middle (P1: 145 frames of 336 on stairs), which the lift clears; a
low roof shortens the lift so it does not count as overlap.

Why pieces with an up cast: one sweep per whole move snagged on stairs (creature-cost spike); a
fixed lift of `step_height` blocks every 2.0 m passage of rule 25 (2.2 m needed). Why the middle
line: rule 9 and ruling R96. Measured cost (P1, this container): 5 engine queries and 7 to 21 µs a
move at 60 fps; 23 to 29 queries and 61 to 73 µs for 0.7 to 0.9 m in a 0.1 s frame; at most 56
queries, 136 µs, at 9 m/s in a 0.2 s frame. In general: 2 + 3 per piece + 1 per slide contact.

### Decision 4: falling and the landing

In the air the fall is integrated **exactly** within the step, not by the formula's Euler line:
with `v0` the fall speed at the step's start, `t1 = clamp((fall_speed_max - v0) / fall_accel, 0,
dt)`, the drop is `v0 t1 + fall_accel t1^2 / 2 + fall_speed_max (dt - t1)` and the speed after is
`min(v0 + fall_accel dt, fall_speed_max)` (formula 5's `fall_speed_next`, exactly). The flat part is
the speed it left with plus the carried mover speed, steered at `air_control`. The whole motion is
one `sweep` of the unlifted cylinder with up to 3 slides:

- **A floor contact with ground on the middle line** (`ground_at` 0.05 m down, gap rule on): the
  landing. **Movement gives Hits the height and the speed, both exactly**: `height = highest feet
  since leaving the ground - landing feet` (formula 5's `fall_height`), and `speed` = the downward
  speed at the touch, `min(sqrt(v0^2 + 2 fall_accel d), fall_speed_max)` with `d` the drop in this
  step to the touch, less the mover's own downward speed when it lands on a mover (Edge Cases,
  "lands on a mover"). P4: 5.0000 m and 14.833 m/s at every step length. The rest of the step's
  time goes on as a walk.
- **A floor contact with nothing under the middle** (the flat foot on a lip): the body stays In
  the air and slides flat, at `slide_speed`, away from where it last stood on ground, until its
  middle is over nothing and it drops, or over ground and it lands. The fall speed is 0 while it
  rests; its height still counts from where the fall began. Why: a flat cylinder otherwise rests
  on a lip until the whole foot is past (ruling R96's text), and dropping at once would sink it
  into the ledge. This is Movement rule 14's slide-off, used for a lip too. **A reading for
  Movement's owner**: the drop starts up to `body_radius / slide_speed` (0.1 s) after the middle
  passes the edge.
- **A wall contact**: first a step-up try (Edge Cases, "Gaps": the far side within `step_height`
  above the feet and with room): an up cast, the flat rest of the motion swept at that lift, and
  `ground_at` down to the feet less 0.05 m. Walkable ground there is a landing on the far side.
  Otherwise the motion slides along the wall.
- **A creature's top** (rule 14): after the sweep, the registry is asked whether the feet crossed
  a creature's top within its circle; if so the feet stop on that top, the body stays In the air,
  and it slides as above toward where it last stood on ground; if that slide's `sweep` is stopped
  while the creature is still under the middle, the body is returned with `stuck` (ruling R71).
  NOT MEASURED (Validation 6).

Hits hears `landed` in `w4_bodies` and records it; it charges in `w4_landings` (ADR-0004).

### Decision 5: ground on the middle line, and the gap rule

`ground_at(at, top, bottom, gap_radius, along, out)` casts one ray down the middle line from `top`
to `bottom`. On a miss with `gap_radius > 0` it casts two pairs of rays at `+-gap_radius` from the
middle, one pair along `along` and one across it; when both rays of one pair hit, that is ground
(the higher of the two, normal of that hit). So a gap narrower than `body_radius / sqrt(2)` (0.28
m) is always ground, one of `body_radius` (0.4 m) or wider walked onto from its edge never is, and
one between depends on the angle it is crossed at. P4: 0.3 m walked over; 0.5 m not ground. Why:
Movement rule 9's "a gap under the middle narrower than `body_radius` counts as ground", in four
rays used only where the middle ray misses.

### Decision 6: parts, riding, pushing, and who decides a crush

A part is a server static body of its own on layer 2, shape from `PartShape`, made by World
structure's loader (ADR-0008) and entered with `MoverRegistry.add_part`. **Only the part's owner
moves it, through the one `PartMover` capability** (ADR-0005's ask: one capability object rather
than a handle per part, since parts come and go with places): `move_part(part_id, xform)` records
the transform and calls `body_set_state(body, BODY_STATE_TRANSFORM, xform)` in the same call, so
the registry and the engine never differ. The registry keeps, per part, its transform at the
frame's start and now (`PartMotion`), reset at the first move of each frame (it reads
`ClockView.frame_index()`).

`w4_bodies` runs, in this order (an ask of ADR-0004's step table):

1. **The parts' owner moves its parts** (system 14, provisional; a test's scripted owner).
2. **Movement.** Riding: if the body stands on part P and P moved, the feet go to
   `now * before.inverse() * feet` and the facing turns by P's turn about up (rule 16), by a
   `sweep` that excludes P. Pushing: an `overlap` of the unlifted body lists parts that moved
   into it; for each, the body is swept by that part's flat displacement at the body's middle plus
   2 mm, excluding it; if it still overlaps, or the displacement is upright only, P is blocked. **A
   blocked carry leaves the body where it was and ends Movement's step for that frame.** Movement
   reports every block with `PartMover`'s registry, `report_blocked(part_id)`.
3. **The parts' owner settles**: each part reported blocked goes back to its frame-start
   transform with `move_part`, and then the owner stops it or turns it back (rule 16: "that owner
   must stop or turn the mover back"; its machine rule is system 14's).
4. Creature behaviour's walking (ADR-0004).

So **Movement decides that the body is blocked, the part's owner decides what the part does,
both inside `w4_bodies`**, and no frame ends with the body inside a part or a wall (P2). The cost:
a blocked part stops up to one frame's travel short of the body (`platform_speed_max` x
`max_world_step`, 0.6 m at the starting values). Walking off a mover keeps the mover's last
displacement over the step as carried speed until the next touch of ground (rule 16). A body on a
part going faster than `platform_speed_max` stays on it; Movement logs one fault naming the part.
Creatures do not ride (Creature behaviour, Edge Cases). A part that moves into a creature: the
design is silent; proposal, for Creature behaviour's owner, the same push and the same block.

### Decision 7: ground kinds

The list is data, `assets/data/world/ground_kinds.json` (ADR-0007's form, sealed `GroundKind`
records): `id`, `footfall` (a sound name, Combat presentation's), `wade` (bool), `cannot_stand`
(bool). The starting list: `stone`, `earth`, `grass`, `wood`, `sand`, `shallow_water` (wade),
`deep_water` (cannot_stand), `no_stand` (cannot_stand: the hollows rule 17 lets an area mark).
The bake refuses a kind not in the list (an ask of ADR-0001). Movement reads the kind from
`GroundHit.ground_kind`: `wade` applies `wade_factor` (rule 13); `cannot_stand` is a wall to a
walk, and a body that falls, slides or is carried onto it is returned with `cannot_stand` (rule
17). **Deep water is a collision surface at the water's level carrying `deep_water`** (an ask of
ADR-0001: the builder makes it; water deeper than `wade_depth` is built so).
`physics/jolt_physics_3d/queries/enable_ray_cast_face_index` is **on** (P8: 1.57 to 1.63 µs a ray,
no difference seen in memory on 98,000 triangles).

### Decision 8: bodies in the registry, and their arithmetic

The party and every creature are `set_body(id, feet, radius, height)` entries, written only by
their owners in `w4_bodies`; the registry keeps a uniform grid of `registry_grid` (4 m) squares.
Its calls:

- `clip_move(id, feet, motion, ignore, out)`: the fraction of a flat move before the body first
  touches another body whose heights overlap (a circle sweep), `ignore` naming bodies pressed
  through; for a barring creature against the party, the party's radius is grown by `bar_gap`. One
  slide along the touched circle's tangent follows. Creatures use it for "solid to one another"
  and "never walks into the party" (rule 1); Movement for rule 14's "solid at first".
- `bodies_along(from, to, pad, out_ids, out_fractions)`: every body whose cylinder, grown by `pad`,
  a segment meets, sorted by fraction, ties by bearer order. For shots, aim and the read.
- `bodies_near(centre, reach, out)`: for bursts, nearness, slots.
- `nearest_point(id, to)`: the point of a body nearest a point at its middle height (Hits rule 26's
  place of a hit).

Bodies never block sight (Hits rule 11): no body is in the engine. Measured (P6, P7): all pairs
131 µs for 24 creatures, 573 µs for 64 shots; through the grid 53 to 77 µs for 64 shots.

### Decision 9: creatures' bodies, moves and ground probes

A creature is a registry cylinder, never an engine body. Its moves:

- **A path walk** (rules 22, 23): per piece of at most `ground_probe_step`, one `ground_at` from
  `creature_step` above the feet to `creature_step` below (one ray from above the step to below it
  answers both the step-up and the drop, creature-cost spike), gap radius its own radius; plus one
  lifted `sweep` per move against `MASK_PARTS` only (a closed door across a path: § 6.7's blocked
  step); then `clip_move`. The nav mesh keeps it off walls; the walk ends before a piece with no
  walkable ground (rule 37).
- **A push or a lunge** (rules 30, 36): `CylinderWalker` with the creature's size and
  `MASK_WORLD`, the same code as the party's, so a wall stops it and an edge does not.
- **The cap**: at most `probe_pieces_max` (12, 1.2 m) pieces a creature a frame; past it the
  move ends at its last probed piece and the rest is dropped (creature-cost spike: 24 awake, 0.48
  ms in a 0.1 s frame, no creature at or under 12 m/s cut). ADR-0013 sets the final figure.
- **Falls**: `CylinderWalker`'s air step, no steering; the height to Creature behaviour, which
  issues its own strike (rule 37).
- **Figures' light** (ADR-0014's ask): no extra ray. Each body keeps its last ground hit's `body`,
  `kind` and `face_index` (Key Interfaces); `kind == STATIC` means a baked chunk, the RID says
  which, and anything else (a part, nothing, `NOT_LOADED`) is "not a chunk". The same hit gives
  `GroundKinds.ground_kind(body, face_index)` (ADR-0008).

### Decision 9a: how thinks are spread, and the path cap

ADR-0013 Decision 8 fixes the numbers; this record fixes the layout (its ask). Creature
behaviour keeps the awake creatures in a ring with a cursor and a carried fraction `due`. Each
`w2_creatures` step adds `awake x world_step / think_interval` to `due`, runs `floor(due)`
thinks from the cursor on, and keeps the rest. So no frame runs more than
`ceil(awake x world_step / think_interval) + 1` thinks, each creature thinks once in each
`think_interval` give or take one frame, and the count does not depend on the frame rate. A
creature woken joins the ring just behind the cursor (it thinks last in the round); one put to
sleep or killed leaves it, the cursor kept. The order inside the ring is waking order, so it is
the same on every machine. **Paths**: `ServerNavQuery` counts its paths a frame (by
`ClockView.frame_index()`); past `paths_per_frame_max` (3) it answers `BUSY` with no engine call,
and the think keeps its last path and asks again at its next think. **Probes**: past
`probe_pieces_max` (12) pieces in a frame a creature's move ends at its last probed piece. The
three numbers (`creatures_awake_max` 24, `paths_per_frame_max` 3, `probe_pieces_max` 12) are in
`collision_knobs.json`, so one file holds what ADR-0013 sets.

### Decision 10: shots, aim, sight and the read

- **A shot** steps once a frame in `w4_shots`: its segment for this step (with its drop) is one
  `ray` with `MASK_WORLD` and one `bodies_along` with `pad` = the shot's radius. Hits takes the
  first by fraction of: the world's hit, a receiver it may harm (rule 8), the range's end. The
  world test is the centre line: a shot's radius widens it against bodies only. Cost at
  `max_shots` 64: 64 rays, 53 to 77 µs (P7).
- **Sight** (Hits rule 11, Creature behaviour rule 6), **aim** (Hero actions rule 14: the view line,
  one `ray` plus `bodies_along`), **the read** (roster rule 18: one `ray` per candidate, candidates
  in the rule's order, stopping at the first clear one) and **sound's walls** (ADR-0012 Decision
  10: a ray at every start, up to 32 in one frame, and at most 8 rechecks a frame): each one
  `ray` with `MASK_WORLD`; Sound's worst frame, 40 rays, is about 65 µs here. A ray costs 1.5 to 1.7 µs here (P8,
  world-query spike); ADR-0012's 5 µs ceiling holds with room on this container.

### Decision 11: the strike's shape fields and the one reply path

`Strike`'s shape fields are fixed here; its harm fields are Hits' stories'. The **one reply path**
(ADR-0006's ask) is a narrow base every issuer implements as an adapter: `StrikeIssuer.answered(
answer: StrikeAnswer)`. Each `Strike` carries `issuer: StrikeIssuer` and `ticket: int` (the
issuer's own number). Hits calls it once per strike, after `strike_resolved` or `whiffed`: inside
`strike()` for a reach, burst or direct strike, and in `w4_shots` when a shot resolves or is
spent. A shot whose issuer's place has unloaded is spent on `area_left` with no call. Why: one
path for both kinds of strike, a call not a signal (ADR-0006 Decision 1), and no reference from
Hits to any issuer's class. A push is a directed tell too: `PushSink.push(bearer, direction, speed)`
recorded by Movement or Creature behaviour and applied at their next `w4_bodies` step (a shot's
push, resolved in `w4_shots`, is applied the next frame).

### Decision 12: navigation per size class, a window of cells, and readiness

- **Classes** (data, `assets/data/world/nav_classes.json`, ADR-0001's `NavClass`): `small` r 0.375
  h 2.0; `medium` r 0.625 h 2.5; `large` r 1.0 h 3.5; `huge` r 1.5 h 4.5. Every class:
  `agent_max_climb` 0.375 (`creature_step` 0.4 on the grid, so it errs strict), `agent_max_slope`
  40. **Radius and height must be whole multiples of the cell size** (the creature-cost spike: 0.4
  is ceiled and its cells do not join); Boot refuses the file otherwise. Navigation `cell_size`
  0.125, `cell_height` 0.125 (ADR-0001 Decision 15).
- **Which class a creature paths with**: the smallest whose radius and height are both at least the
  creature's. A creature larger than every class (radius over 1.5 or taller than 4.5) is refused
  when the roster's data is read, unless its profile never paths (`leash_range` 0, rule 25).
- **Maps**: World structure's `NavMaps` keeps one map per class (ADR-0008 Decision 5, its ask
  answered: World structure, not this record, makes them). **A map holds only the regions of the
  cells within `nav_window` (1: the party's cell and its 8 neighbours, a 192 m square)**. Why: P5,
  a path on all 156 cells of the gorge costs 1.9 to 2.5 ms whatever its length (the engine's
  nearest-point search walks every polygon), 11 µs on one cell, about 0.3 ms on 25. Regions of
  every cell are made at load (ADR-0008); a region outside the window is off its map. When the
  party's cell changes, World structure moves regions on and off (an ask of ADR-0008: a step last
  in `w4_bodies`), marking a cell's class not ready until the map's iteration id passes the one
  recorded at the change (1 or 2 ticks, P5).
- **`ServerNavQuery.path`** (Key Interfaces): checks the start's and goal's squares and every
  square each returned segment crosses (a 2D walk of the 64 m grid) against
  `CellStates.nav_ready_at(point, class)`; any not ready gives `NOT_READY` and an empty path,
  whatever the engine returned (ADR-0008's ask). Otherwise one `query_path` (corridor funnel, no
  simplify, async off). `REACHED` when the path's end is within `path_goal_tolerance` (0.5 m flat,
  `creature_step` up or down) of the goal; `NEAREST` when it is not (the engine's path to the
  nearest reachable point, P5); `NONE` when the path is empty.
- **What a creature does while navigation has not answered** (§ 19 row 26): it does not walk into
  a not-ready cell (`NOT_READY` is a closed way), keeps its last path while that path stays in
  ready cells, and otherwise stands. **A proposal for Creature behaviour's owner**: `NOT_READY`
  is a wait, like waiting for a slot, so rule 17's no-way timer does not count it. Every cell is
  ready before Exploring (ADR-0008 Decision 5), so in play this happens only for the 1 or 2 ticks
  after the window moves.
- A creature outside the window that wants a path gets `NOT_READY` and stands. Awake creatures
  are near the party; `nav_window` is data if a design needs more.

### Decision 13: data, and what is fixed

Knobs that are the designs' stay in their documents' data files (`body_radius`, `body_height`,
`step_height`, `max_slope`, `ground_probe_step`, `slide_speed`, the fall figures, `creature_step`,
`bar_gap`). This record's own knobs are in `assets/data/world/collision_knobs.json` (sealed
`CollisionKnobs`): `skin` 0.001 m, `rest_margin` 0.02 m, `ray_start_skin` 0.001 m,
`registry_grid` 4.0 m, `nav_window` 1, `path_goal_tolerance` 0.5 m, `probe_pieces_max` 12, `paths_per_frame_max` 3, `creatures_awake_max` 24; with
the classes and the ground kinds. **Fixed in code** (structural): 3 slide iterations; the order
parts, carry, push, walk or air; a blocked piece undone whole; the 1 mm no-progress stop; the
gap rule's two pairs; the exact fall integration.

### Decision 14: engine settings and Boot's behaviour check

`project.godot` sets, besides § 6.6's: `enable_ray_cast_face_index` on, both navigation async
iterations off. Every shape is written with `backface_collision` on (ADR-0001). Boot's behaviour
check (§ 6.6) runs with a backface shape and adds one test: a ray at the floor must carry a
`face_index` of 0 or more. Measured with back faces on: normals right at walls, risers, ramps and
the 45 degree ramp (creature-cost spike, 165 contacts; P1), which answers ADR-0001's ask.

### Architecture Diagram

```
w4_bodies:  PartOwner.step_parts --PartMover.move_part--> MoverRegistry --body_set_state--> Jolt space
            Movement.step --CylinderWalker--> WorldQuery (sweep, overlap, ground_at) --> Jolt (layers 1, 2)
                          --clip_move--> MoverRegistry (party, creatures; 4 m grid)
                          --report_blocked--> MoverRegistry ; one burst on PartyBodyView
            PartOwner.settle_parts (blocked parts back to their frame-start transform)
            CreatureBehaviour.walk --ground_at, sweep(MASK_PARTS), clip_move--> ...
            WorldStructure.step_nav_window --region_set_map--> NavMaps ; CellStates nav flags
w4_shots:   Hits.step_shots --ray(MASK_WORLD)--> WorldQuery ; --bodies_along--> MoverRegistry
            --StrikeIssuer.answered--> issuer
w2 thinks:  NavQuery.path --CellStates check, query_path on the class map (9 cells)-->
```

### Key Interfaces

```gdscript
# src/core/world_query/world_query.gd
@abstract class_name WorldQuery extends RefCounted
enum HitKind { STATIC, PART, NOT_LOADED }
enum CellState { NOT_LOADED, LOADING, QUERYABLE }
const MASK_CELLS := 1
const MASK_PARTS := 2
const MASK_WORLD := 3
## A line from `from` to `to` against cells and parts in `mask`; the nearest hit. A hit within
## ray_start_skin of `from` is skipped by one re-cast from 2 mm past it.
@abstract func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool
## An upright cylinder standing at `feet`, swept by `motion`. One cast; on a hit one rest info at
## the safe place. `exclude_part` (&"" for none) is left out (the ridden part during a carry).
@abstract func sweep(feet: Vector3, motion: Vector3, radius: float, height: float, mask: int,
	exclude_part: StringName, out: SweepHit) -> bool
## What overlaps the cylinder standing at `feet`: fills `out_parts` with part ids; returns true if
## anything overlaps (a cell included).
@abstract func overlap(feet: Vector3, radius: float, height: float, mask: int,
	out_parts: Array[StringName]) -> bool
## Ground on the vertical line through `at` from height `top` down to `bottom`; on a miss, the gap
## rule with `gap_radius` (0: none) along and across `along`. NOT_LOADED is a wall, never a fall.
@abstract func ground_at(at: Vector3, top: float, bottom: float, gap_radius: float, along: Vector3,
	out: GroundHit) -> bool
@abstract func cell_state(at: Vector3) -> CellState

# src/core/world_query/physics_world_query.gd
class_name PhysicsWorldQuery extends WorldQuery
func setup(viewport: SubViewport, registry: MoverRegistry, cells: CellStates, kinds: GroundKinds,
	knobs: CollisionKnobs, logger: Log) -> void

# Records (here, § 13.5), caller-owned and reused:
# RayHit: hit, kind, point, normal, part_id, fraction, body: RID, face_index: int (-1 unless
#   kind == STATIC), ground_kind (&"" unless a cell chunk)
# SweepHit: hit, kind, fraction (safe), point, normal, part_id
# GroundHit: found, kind, height, normal, ground_kind, part_id, body: RID, face_index: int,
#   by_gap (true when the gap rule found it). kind == STATIC means a baked chunk, `body` which
#   one (ADR-0014's light, ADR-0008's ground kind); any other kind is not a chunk
# PartMotion: moved (bool, this frame), before: Transform3D, now: Transform3D

# src/core/world_query/cylinder_walker.gd
## One body's move for one world step (Decisions 3 and 4). Pure over WorldQuery and MoverRegistry;
## used by Movement and, for pushes, lunges and falls, by Creature behaviour.
class_name CylinderWalker extends RefCounted
enum State { ON_GROUND, ON_MOVER, IN_AIR, SLIDING }
func _init(world: WorldQuery, registry: MoverRegistry, knobs: CollisionKnobs, body: BodyKnobs) -> void
## Moves `state` (feet, facing, fall speed, highest point, last ground, part under, carried speed)
## by the flat velocity for dt; appends what happened, in order, to `out_events`.
func step(state: WalkerState, flat_velocity: Vector3, dt: float, mask: int,
	out_events: Array[WalkEvent]) -> void
# BodyKnobs: radius, height, step_height, max_slope_deg, ground_probe_step, slide_speed,
#   air_control, fall_accel, fall_speed_max, steer_in_air (false for creatures), pieces_max (0: none)
# WalkEvent: kind (FOOTFALL, LEFT_GROUND, LANDED, BLOCKED_PART, ON_CREATURE_TOP, STUCK),
#   ground_kind, height, speed, part_id

# src/core/world_query/mover_registry.gd
class_name MoverRegistry extends RefCounted
func _init(clocks: ClockView, grid_size: float) -> void
func set_body(id: BearerId, feet: Vector3, radius: float, height: float) -> void
func remove_body(id: BearerId) -> void
func clip_move(id: BearerId, feet: Vector3, motion: Vector3, ignore: Array[BearerId],
	grow_party_by: float) -> float
func bodies_along(from: Vector3, to: Vector3, pad: float, out_ids: Array[BearerId],
	out_fractions: PackedFloat32Array) -> void
func bodies_near(centre: Vector3, reach: float, out: Array[BearerId]) -> void
func nearest_point(id: BearerId, to: Vector3) -> Vector3
## World structure only (ADR-0008's loader and free_all).
func add_part(part_id: StringName, body: RID, xform: Transform3D) -> void
func remove_part(part_id: StringName) -> void
func part_of(body: RID) -> StringName          # &"" when the RID is not a part's
func body_of_part(part_id: StringName) -> RID   # PhysicsWorldQuery only, for exclude
func part_motion(part_id: StringName, out: PartMotion) -> bool
## Movement's report (Decision 6); cleared when the owner takes it.
func report_blocked(part_id: StringName) -> void
## The one capability to move parts; the first call returns it, any later one null and a fault.
func take_part_mover() -> PartMover

# src/core/world_query/part_mover.gd: handed by App at Boot to the parts' owner only (ADR-0005 D4)
class_name PartMover extends RefCounted
## Records xform and sets it on the body with body_set_state in the same call.
func move_part(part_id: StringName, xform: Transform3D) -> void
## True once per report since the last take; the owner puts the part back (Decision 6).
func take_blocked(part_id: StringName) -> bool
func frame_start_xform(part_id: StringName) -> Transform3D

# src/core/nav_query/nav_query.gd
@abstract class_name NavQuery extends RefCounted
enum Answer { REACHED, NEAREST, NONE, NOT_READY, BUSY }  # BUSY: past paths_per_frame_max
## At most one per think (Creature behaviour rule 23). `out` is cleared, then filled.
@abstract func path(size_class: int, from: Vector3, to: Vector3, out: PackedVector3Array) -> NavQuery.Answer
## The class a body of this size paths with; -1 when none fits (Decision 12).
@abstract func class_for(radius: float, height: float) -> int

# src/core/nav_query/server_nav_query.gd
class_name ServerNavQuery extends NavQuery
func setup(maps: NavMaps, cells: CellStates, classes: Array[NavClass], knobs: CollisionKnobs) -> void

# src/gameplay/hits/strike_issuer.gd (Decision 11); every issuer hands out an adapter
@abstract class_name StrikeIssuer extends RefCounted
@abstract func answered(answer: StrikeAnswer) -> void
# StrikeAnswer: ticket: int, touched: bool, hits: Array[HitResult] (Hits rule 26's list)
# Strike shape fields: shape (REACH, SHOT, BURST, DIRECT); reach: feet, facing (flat unit),
#   striker_radius, reach_range, half_angle_deg, band_low, band_high; shot: start, direction,
#   speed, shot_radius, shot_range, drop; burst: centre, burst_radius; direct: receivers
#   (Array[BearerId]); and issuer: StrikeIssuer, ticket: int
# PushSink (Movement, Creature behaviour): push(bearer: BearerId, direction: Vector3, speed: float)
```

`FakeWorldQuery` and `FakeNavQuery` implement the two bases from scripted shapes and scripted
answers, count calls by kind, and are what every gameplay unit test holds. `MoverRegistry` is
real in tests (ADR-0005 Decision 3 rule 6) with no engine body for bodies; a test that moves
parts uses a scratch space.

### Implementation Guidelines

1. Build `PhysicsWorldQuery` and the records first, with the scratch-space tests of Validation 1
   to 3; then `CylinderWalker` against `FakeWorldQuery` (unit) and a real space (integration).
2. Never cache a `PhysicsDirectSpaceState3D` across frames; read it in the call (§ 6.6).
3. Every `cast_motion`, `get_rest_info` and `intersect_shape` reuses one
   `PhysicsShapeQueryParameters3D` per shape size; `exclude` is set and cleared in the same call.
4. A sweep that starts overlapping is not stopped by the engine (world-query spike): the walker's
   stuck test and the push test are the only overlap checks; never rely on `cast_motion` for them.
5. Movement emits only from its step, after its state is final, one burst a move (ADR-0006).
6. Movement's saved fields (rule 23: feet, facing, safe ground and its facing; the area is World
   structure's) are registered once with `WorldState.register(...)`, written only through the returned
   `FieldWriter` (`set_field`, `clear_field`, `set_place`, `remove`) in its `SaveWriter.write_to` (ADR-0003, ADR-0005). In the air, sliding or on a
   mover, the feet saved are safe ground (Movement Edge Cases).
7. `place_at` resolves the arrival, runs one `ground_at`, sets the window (`step_nav_window`'s
   first call) and refuses a point on a part (Edge Cases, "Movers").
8. No gameplay module names an engine class; a CI grep fails `PhysicsServer3D`,
   `NavigationServer3D` or `PhysicsDirectSpaceState3D` outside `src/core/world_query/`,
   `src/core/nav_query/` and `src/world/`.

## Alternatives Considered

### Alternative 1: `CharacterBody3D` with `move_and_slide`

Rejected: it moves on the physics tick and through its own floor snapping, not on our clock and
order (ADR-0004); its capsule-oriented step and floor rules are not rule 9's middle line; and a
node body would be a kinematic body in the space, seen a tick late (world-query spike Q2).

### Alternative 2: one sweep per whole move, lifted by a fixed `step_height`

Rejected: snagged on stairs at 0.5 m moves (creature-cost spike), and a fixed lift blocks every
2.0 m passage the body is meant to use (rule 25). The up cast costs about 1 µs a piece.

### Alternative 3: creatures and the party as engine bodies

Rejected: bodies would block sight rays (Hits rule 11 says they never do), an overlap query costs
about 1 µs per body it returns (world-query spike Q8), and moving them would need kinematic
bodies (a tick late) or static ones moved each frame. Our arithmetic over a grid costs 53 to 77
µs for 64 shots (P7).

### Alternative 4: every cell's region on one map per class

Rejected after P5: 1.9 to 2.5 ms a path on the gorge, against about 0.1 ms on 9 cells.
`included_regions` on the full map cut it only to 0.26 to 0.33 ms.

### Alternative 5: a crush decided by the part's owner before it moves

Rejected: the owner would need the party's body and the walker to test a move, which is
Movement's knowledge; Movement finding the block after the move and the owner putting the part
back in the same phase keeps each fact with its owner (P2: no overlap at a frame's end).

### Alternative 6: a handle per part for `move_part` (ADR-0005's suggestion)

Not taken: parts come and go with places, so handles would have to be handed out at every load;
one `PartMover` capability handed at Boot, checked by identity, gives the same guarantee.

## Consequences

### Positive

- One algorithm for every body move, measured the same at every step length (P1 to P4), with
  exact fall heights and speeds for Hits.
- Every world question has one call; every gameplay test runs on `FakeWorldQuery`.
- Paths cost a frame little (9-cell maps), and a path through a cell not ready is never used.

### Negative

- About 3 engine queries per 0.1 m of a move: a fast party in a long frame costs 0.1 to 0.14 ms.
- A blocked part stops up to one frame's travel short (Decision 6).
- A flat body slides off a lip for up to 0.1 s before it drops (Decision 4), a reading the owner
  of Movement must accept.
- The navigation window means a creature more than one cell from the party's cell cannot path.

### Neutral

- § 13.3's signatures change: `sweep` and `overlap` take a mask and a feet point, `ground_at` takes
  a top, a bottom and the gap rule, `NavQuery.path` returns an `Answer` (a note for the
  architecture document's owner).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Real baked trimeshes (slopes across seams, T-junctions on slopes, thin walls) give snags or wrong normals | Validation 20 on a baked place: any blocked piece on a walkable path | Weld seams in the bake; per-chunk overlap of one cell size; § 6.6 fallback 1 |
| The lip slide-off reads wrong to players | Playtest note on ledges | Drop at once with a 1 mm push out of the ledge's side (a horizontal sweep away from it before the fall) |
| Moving regions on and off maps costs a hitch, or creatures stall at the window's edge | Validation 22 (timing); creatures standing at a cell border | `nav_window` 2 (25 cells, about 0.3 to 0.7 ms a path) or `included_regions` |
| `query_path` cost scales worse on the reference machine | Validation 21 | ADR-0013 caps paths a frame; a think keeps its last path |
| Ground kinds by face index break in an engine upgrade | Boot's check (Decision 14) fails | Ground kinds by our own per-chunk table, as ADR-0001's risk names |
| The creature-top slide (Decision 4) or creature pushes by parts were never run | Validation 6 and 7 | Return to safe ground with `stuck` on any creature-top contact |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-movement-001 | party-movement-and-camera.md 1 | Decision 3: the plain cylinder r 0.4, h 1.8, moved by `CylinderWalker` |
| TR-movement-005 | 9, 10 | Decision 3: up cast and lifted sweep per piece of `ground_probe_step`, middle-line ground, `max_slope` by normal (P1: 0.4 m stairs walked, 40 degrees walked, 45 a wall) |
| TR-movement-006 | 11, F5 | Decision 4: exact fall, `landed(height, speed)` with both exact (P4), charged by Hits in `w4_landings` |
| TR-movement-007 | 12 | Decision 3: swept pieces, 3 slides, no-progress stop (P1: wall, corner, 17 m/s tunnel test, ends within 0.2 mm at every step length) |
| TR-movement-008 | 13 | Decision 7: `shallow_water` (wade) and `deep_water` (cannot_stand) kinds from the face index; deep water built as a surface is an ask of ADR-0001 |
| TR-movement-009 | 14 | Decision 8: creatures only in the registry; `clip_move` makes them solid at first, `shove_factor` and `ignore` let the body press through; barring ones always solid |
| TR-movement-010 | 15, F6 | Decision 11: `PushSink.push` recorded, applied in `w4_bodies` as a flat velocity added to the walk, faded by formula 6 in Movement's step |
| TR-movement-011 | 16 | Decision 6: carried and turned by the part's frame motion, blocked reported, owner settles (P2: lift, slider, turner, roof, pusher) |
| TR-movement-012 | 17 | Decision 3: stuck test with the lifted body; Decision 7: `cannot_stand`; safe ground kept by Movement from On ground pieces only |
| TR-hits-002 | hits-damage-and-defence.md 5, 6 | Decision 11: the four shapes' fields on `Strike` |
| TR-hits-003 | 7, F1 | Decision 8: reach is formula 1 on registry cylinders; the sight line one `ray` (Decision 10) |
| TR-hits-004 | 8 | Decision 10: one `ray` plus `bodies_along` per shot per step; 64 shots 53 to 77 µs (P7). **Partly**: the final figure is ADR-0013's |
| TR-hits-005 | 9, F9 | Decision 8: `bodies_near` and formula 9 on cylinders; sight from the centre (Decision 10) |
| TR-hits-007 | 11 | Decisions 1 and 8: `MASK_WORLD` rays; bodies are never in the engine, so never block |
| TR-hits-012 | 21, 22, F6 | Decision 11: pushes as `PushSink` directed tells to Movement or Creature behaviour, recorded for `w4_bodies`; jolt and footing are Hits' arithmetic, no world query |
| TR-behaviour-001 | creature-behaviour.md 1 | Decisions 8 and 9: one registry cylinder per creature, the bearer id its key |
| TR-behaviour-004 | 5 to 11, F1, F2 | Decision 10: one `MASK_WORLD` ray per think from eye point to view point; hearing's "line cut" is the same ray; nearness from `bodies_near` |
| TR-behaviour-007 | 22, 24, F4 | Decision 8: `clip_move` keeps bodies apart; slots are formula 4's arithmetic over registry radii (Creature behaviour's story) |
| TR-behaviour-008 | 23 | Decision 12: four classes, one map each, one `path` a think, `REACHED`/`NEAREST`/`NONE`/`NOT_READY`; the cost on 9 cells about 0.1 ms. **Partly**: the window's effect on far creatures waits on the owner's proposal |
| TR-behaviour-009 | 25 | Decision 8: `grow_party_by` = `bar_gap` for a barring creature; Decision 6 gives it no part pushing; closed parts are walls to paths by `MASK_PARTS` sweeps (Decision 9) |
| TR-behaviour-013 | 36, F7 | Decision 9: a push runs `CylinderWalker` with `MASK_WORLD`: walls stop it, edges do not |
| TR-behaviour-014 | 37 | Decision 9: one ray a piece of `ground_probe_step` with the gap rule, the 12-piece cap, falls by the air step. **Partly**: the cap's final figure is ADR-0013's |
| TR-actions-007 | hero-actions.md 14 | Decision 10: the view line is one `ray` plus `bodies_along`; the first of the world's hit and a harmable receiver within range |
| TR-roster-011 | creature-roster-and-threat-reading.md 18, F7 | Decision 10: `bodies_along` for "passes through its body first", one `ray` per candidate in the rule's order |
| TR-sound-008 | sound-playback-and-mix.md 12 | Decisions 1, 2 and 10: `MASK_WORLD` (a closed door blocks), `NOT_LOADED` a wall, no hit at a ray's own start, about 1.6 µs a ray here |

## Performance Implications

| What | Figure | Status |
|---|---|---|
| Party move, 60 fps | 5 engine queries, 7 to 21 µs | MEASURED (P1) |
| Party move, 0.1 s frame at 7 to 9 m/s | 23 to 29 queries, 61 to 73 µs | MEASURED (P1) |
| Party move, worst (0.2 s, into a corner or wall) | 52 to 108 queries, 73 to 136 µs (the no-progress stop keeps the wall case low) | MEASURED (P1) |
| Riding or pushed | 4 to 8 queries, 7 to 21 µs | MEASURED (P2) |
| Creature ground probes, 24 awake | 0.04 ms at 60 fps; 0.48 ms in a 0.1 s frame at 12 m/s, the cap at 12 pieces | MEASURED (creature-cost spike) |
| Creature clipping, 24 | 131 µs all pairs; through the grid less | MEASURED (P6); grid GUESSED |
| One path, 9-cell map | about 66 to 100 µs | MEASURED (creature-cost spike, 250 polygons a cell); 512 a cell GUESSED from P5's scaling |
| One path, 156-cell map | 1.9 to 2.5 ms | MEASURED (P5): why the window |
| 64 shots, one step | 53 to 77 µs | MEASURED (P7) |
| A ray | 1.5 to 1.7 µs; face index on +0.06 µs | MEASURED (P8, world-query spike) |

§ 17's query row should read, per piece: a party move is 2 + 3 per 0.1 m + 1 per slide contact
(5 at walking speed, up to about 30 in a 0.1 s frame). The final budgets are ADR-0013's.

## Migration Plan

None: no code exists. First stories, in order: (1) `WorldQuery`, `PhysicsWorldQuery`, the records,
`FakeWorldQuery`, the masks and the settings, with Boot's check extended (Decision 14); (2)
`MoverRegistry` with bodies, the grid and parts, `PartMover`; (3) `CylinderWalker` and Movement's
body; (4) `NavQuery`, `ServerNavQuery`, `FakeNavQuery` and the window (with ADR-0008's step); (5)
Hits' shot stepping and the reply path. ADR-0001's face-index measurement (its Migration step 1)
is done by P8.

## Validation Criteria

Unit tests run on the project's runner with `FakeWorldQuery`; integration tests build a scratch
space (or ADR-0008's harness) and run on the runner headless.

1. (Integration) Every `WorldQuery` call against a scratch space of two cells and one part:
   kinds by RID, masks, `NOT_LOADED` at a non-queryable border, a ray from a surface not hitting
   its own start, ground kind from a face range.
2. (Integration) P1's scenarios: stairs, 40 and 45 degree ramps, 50 degree slide, wall at 30
   degrees, inner corner, 17 m/s at a 0.05 m wall, at step lengths 1/240 to 0.2 s: no fall or
   block where none is expected; end places within 1 mm (walls, stairs, seams), 0.1 m (ramps,
   slides) of each other.
3. (Integration) P3: four chunk bodies; across, along and diagonally over seams: 0 blocked pieces,
   0 falls.
4. (Integration) P4: a 5 m and a 20 m ledge: landing height within 0.001 m, speed within 0.01 m/s
   of formula 5's exact value, at every step length; gaps of 0.3 (ground), 0.5 and 1.0 m (crossed
   at 5 m/s).
5. (Integration) P2: lift, slider, turner, a lift into a roof, a block into a wall: feet on the
   part within 1 mm; blocked reported; no frame ends with the body overlapping a cell or a part.
6. (Integration) A body falling onto a creature's top: no landing there; slides toward its last
   ground; one landing with the whole height; `stuck` when there is no room.
7. (Unit) `MoverRegistry`: `clip_move`, `bodies_along` order and ties, `bodies_near`, the grid
   across square borders, `take_part_mover` once, `report_blocked` and `take_blocked`.
8. (Unit) `CylinderWalker` on `FakeWorldQuery`: the gap rule's widths (0.25 ground; 0.45 not, when
   entered from an edge), a piece undone at a steep rise, `cannot_stand` as a wall.
9. (Integration) Navigation: a test place of two cells and two classes; a path across the seam is
   `REACHED`; a goal off the mesh is `NEAREST`; a region just moved onto the map gives `NOT_READY`
   until its iteration id passes, then `REACHED`; a cell marked not ready in `CellStates` gives
   `NOT_READY` whatever the engine returns.
10. (Unit) `class_for`: radii and heights on the boundaries; a creature too large is refused at
    data read.
11. (Unit) Hits with `FakeWorldQuery`: one reply per strike through `StrikeIssuer.answered`, for an
    immediate strike and a shot, after `strike_resolved` or `whiffed`.
12. (Integration) Boot's behaviour check with backface shapes fails when edge removal or the face
    index setting is off (run with an `override.cfg`).
13. (CI grep) No engine physics or navigation class named outside the three folders of
    Implementation Guideline 8.
14. (Integration) AC-26 of Movement: the recorded input at 30, 60 and 144 fps ends within 0.17 m.
20. (Reference machine, real bake) The creature-cost spike's walk and P1 to P4 on a baked place:
    0 blocked pieces on walkable paths, no fall through.
21. (Reference machine) P5's path costs on the gorge's real navigation meshes, for ADR-0013.
22. (Reference machine) The cost of moving 3 to 5 regions on and off a map, and the frames until
    they answer.
23. (Reference machine) P7 and the party's move costs, for ADR-0013's query row.

## Related

Architecture § 6.6, § 6.7, § 13.3, § 13.5, § 17, § 19 rows 2, 13, 15, 26, 27. ADR-0001 Decisions 8,
14, 15; ADR-0003 (`FieldWriter`); ADR-0004 (phases); ADR-0005 Decisions 3, 4; ADR-0006 Decisions 1,
6, 11 and its catalogue; ADR-0007; ADR-0008 Decisions 3, 5, 6; ADR-0012 Decision 10. Ruling R96.
Spikes: `prototypes/world-query-spike/`, `prototypes/creature-cost-spike/`. Probes:
`prototypes/adr-probes/adr-0010/`.

### Asks of other records

| Record | Ask |
|---|---|
| ADR-0001 | Refuse a ground kind not in `ground_kinds.json`; build deep water (deeper than `wade_depth`) as a collision surface at the water's level with kind `deep_water`; write the four classes of `nav_classes.json` (whole multiples of 0.125, refused otherwise); its asks of this record are answered in Decisions 1, 7, 12 and 14 (classes, cell size, which class, ground kinds, layers 1 and 2, chunk seams, normals with back faces on, the border rule joined on one map, the face index measured) |
| ADR-0004 | `w4_bodies` steps, in order: the parts' owner's `step_parts`, Movement, the parts' owner's `settle_parts`, Creature behaviour's walking, `WorldStructure.step_nav_window` |
| ADR-0005 | `PartMover` joins Decision 4's capabilities (made by `MoverRegistry.take_part_mover()` at the stage the registry is built, handed to the parts' owner); `StrikeIssuer` joins Decision 3's bases (fake: `RecordingStrikeIssuer`); `CollisionKnobs`, `NavClass` and `GroundKind` data at Boot |
| ADR-0006 | The reply path is `StrikeIssuer.answered` (Decision 11), and pushes are `PushSink.push`; Movement's burst order is Decision 3 step 5. Catalogue: no new signal; the six `PartyBodyView` rows stand, with `landed(height: float, speed: float)` meaning Decision 4's two exact figures |
| ADR-0008 | Keep only the window's regions on each class map and move them in `step_nav_window` (Decision 12); mark a cell's class not ready until the iteration id passes; `MoverRegistry.add_part` with layer 2 for parts, layer 1 for chunks; `NavMaps` stays World structure's. The registry saves nothing: a part's or door's state is its owner's (system 14), registered with its own `FieldWriter` (ADR-0003) |
| ADR-0013 | Decision 9a lays out its spread and the `BUSY` path answer; the three numbers are kept. Two figures in its Decision 8 to correct: the party's walking move is 5 queries, not 3 (the up cast and the ground ray per piece); 29 at 9 m/s in a 0.1 s frame (under its 37), but up to 56 (stairs) and 108 (a wall at 17 m/s) in a 0.2 s frame. Its path cost (79 µs) holds only on the window's 9 cells; on a whole 156-cell map a path is 1.9 to 2.5 ms (P5) |
| ADR-0014 | Met: `GroundHit.body`, `face_index` and `kind == STATIC` for a chunk; no extra ray a figure (Decision 9) |
| ADR-0012 | Its ask is met: `MASK_WORLD`, about 1.6 µs a ray here, no hit at a ray's own start (Decision 2) |
| Architecture document | § 13.3 signatures as Key Interfaces; § 17's query row per piece; § 19 rows 2, 13, 26, 27 answered here (row 15 by the creature-cost spike, for ADR-0013) |
| Movement's owner | The lip slide-off (Decision 4); a blocked part stops up to one frame short (Decision 6) |
| Creature behaviour's owner | `NOT_READY` is a wait, not "no path" (Decision 12); parts pushing creatures (Decision 6); far creatures outside the window |

## Review record

Written 2026-12-13; not yet reviewed.
