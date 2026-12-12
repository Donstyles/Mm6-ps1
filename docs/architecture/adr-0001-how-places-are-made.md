# ADR-0001: How places are made

## Status

Proposed, fourth form (revised 2026-12-12; see Revision History at the end)

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container (no graphics card), and only in
part. Measured:

- saving and loading a built place, and a hand-edited layout (`prototypes/look-test-room/README.md`,
  findings 28 and 29);
- mesh saving and the two packing flags with no display (the Godot specialist's review, on
  made-up meshes);
- when a ray sees a static body, under Jolt with physics on the main thread (the world-query
  spike, `prototypes/world-query-spike/`, its report's Q1, Q2, Q6 and Q8);
- for this form (probe-0001, run in the scratch folder, not kept in the repository; Jolt set
  explicitly, `--headless --fixed-fps 60 -s`): a `ConcavePolygonShape3D` saved with
  `ResourceSaver.FLAG_COMPRESS` and loaded back keeps its faces and its metadata; given to a
  server static body it is hit by a ray in the same call, the ray's result carries a `rid` equal
  to that body, and a move by `body_set_state` is seen in the same call; `CUSTOM0` costs 4 bytes
  a vertex as R float, 8 as RGBA half and 16 as RGBA float (counted from the surface arrays the
  engine packs); a navigation mesh baked for one cell alone stops `agent_radius` short of the
  cell's edge, and baked with the neighbour's ground inside a border it reaches the edge (radii
  0.3, 0.4, 0.6 and 1.5 m, flat floor); with `backface_collision` off a ray and a cylinder cast
  from below a floor pass through it, and with it on both are stopped, the normal toward the
  caster.

Not measured: everything else under Verification Required below.

## Decision Makers

The agent team (producer's roadmap, 2026-12-12), answering two things the owner said that day:

- "How will levels be build?"
- "Building levels as scipts mean I will have a hard time giving you input and won't be able to
  hand place or designate spots. Are you sure this is a good base?"

Reviewed by `technical-director` on 2026-12-12: sound with changes, seven blocking findings.
The second form answers each. The third form takes in what ADR-0002 (the rendering path) first
asked of the bake. The fourth form takes in ADR-0002's later asks, ADR-0003's ten asks and the
master architecture's three (Revision History). The owner may overrule any of it.

## Summary

Every place in the game (a region, a dungeon, a room) is made from two committed sources. A
**layout** says where things are: it is an ordinary scene of marks that the owner can move, add
and annotate by hand. A **script** says what the ground and the masonry are made of, which room
each piece belongs to, and builds them on the layout's marks. A tool bakes the two into files
the game loads: meshes with their light and haze colour in the vertices, collision shapes,
navigation meshes for each body size, and a manifest. The owner's hands are on the layout; the
baked files are build output.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering, Physics and Navigation (all three at bake time; physics and navigation also at load) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `modules/physics.md`, `modules/navigation.md`, `breaking-changes.md`, `deprecated-apis.md`; the 4.7.2 class reference written by `godot --doctool` (names only: it carries no descriptions); the world-query spike's report |
| **Post-Cutoff APIs Used** | None known. The APIs used are pre-4.4, but the pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**` (its navigation page covers agents and path queries, not baking). Names checked against the 4.7.2 class reference: `ResourceSaver.FLAG_COMPRESS`, `Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES`, `Mesh.ARRAY_CUSTOM_RGBA_FLOAT` (7) and `Mesh.ARRAY_CUSTOM_RGBA_HALF` (3) shifted by `Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT` (13); `ConcavePolygonShape3D.set_faces` and `backface_collision` (default false); `PhysicsServer3D.body_create`, `body_set_mode` with `BODY_MODE_STATIC`, `body_add_shape`, `body_set_space`, `body_set_state` with `BODY_STATE_TRANSFORM`; `PhysicsRayQueryParameters3D.exclude`; `NavigationMesh.agent_radius`, `agent_height`, `agent_max_climb`, `agent_max_slope`, `cell_size`, `cell_height`, `border_size`, `filter_baking_aabb`; `NavigationMeshSourceGeometryData3D.add_faces`; `NavigationServer3D.bake_from_source_geometry_data`. Behaviour is taken from the measurements in Last Verified, not from these names. `TriangleMesh` (for the light rays) and `Resource.set_scene_unique_id` were reported usable by the technical director's review and are not confirmed by a second run |
| **Verification Required** | (1) the whole bake runs under `--headless` with no display: in part (meshes save and load; rays answer static bodies as Decision 14 states; the whole bake has not been run); (2) a saved cell loads on a thread without a hitch, with its collision, on a real graphics card; (3) size of a place and of a cell after packing, with textures held once outside the cells; (4) the same sources baked twice, and on two machines, give the same pictures; (5) navigation at a cell border for each body-size class: the reach to the border is measured on a flat floor only; slopes, steps and two meshes joined on one navigation map are not; (6) no step in light at a cell border (the gorge baked as one piece and as two cells); (7) whether vertex packing rounds a shared edge vertex the same way in two cells, and whether the packing flags keep `CUSTOM0` and the normals (ADR-0002, Validation Criterion 20); (8) the owner opens a layout in the Godot editor, moves a mark, and sees it in the next build; (9) frame time of a loaded region on the reference machine, which is not named yet; (10) the haze colour baked by Decision 13 against `haze_colour_at()` (ADR-0002, Validation Criterion 21); (11) the cost of the extra triangles near openings and of splitting meshes by room |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (the rendering path), Proposed. It fixes the picture the bake serves and states what the bake must write for it. ADR-0002 must be Accepted before this record is |
| **Enables** | ADR-0003 (what a save can identify), which builds on the ids, the parts, `ids.txt` and the bake check; ADR-0008 (scene management and area loading); ADR-0010 (collision, bodies and navigation); ADR-0014 (figures: baked light and animation) |
| **Blocks** | Milestone 2 (the walk): epics for the place tool, the layout and the owner's marking mode, the first real place and the mountain grey-box |
| **Ordering Note** | What this record needs from records written after it is stated as an ask of them, not as a dependency ("Asks of later records", under Decision). Not decided here: what a figure is lit by (ADR-0014); which cells are in memory and when, far versions of cells (ADR-0008); the sweep, the navigation queries and how many body-size classes there are (ADR-0010); the kinds of saved state (ADR-0003 and system 26) |

## Context

### Problem Statement

The look tests built two places (a court, a gorge) from script and photographed them. The game
needs thirty or more places of that quality, loaded fast enough to cross a region. The agents
who build them cannot work a hand editor. The owner can, and must be able to say where things
go without writing code. How a place is made decides every level-facing system.

### Current State

`prototypes/look-test-room/` builds a place at start-up: a script describes the geometry into a
builder (`soup.gd`), a bake casts rays through the physics engine for sun and sky light into the
vertices, and nodes are created. The gorge takes 11 to 12 s to build (98,382 triangles) in the
agents' container. Prototype code is never migrated; it is rewritten to production standards
(`.claude/rules/prototype-code.md`).

Measured on 2026-12-12, software GL, agents' container:

- **Saving and loading (finding 28).** The gorge saved as one binary scene is 21.4 MB: 21 meshes,
  and 24 textures (12.4 MiB before packing) held inside the file. It loads in 34 to 37 ms over
  three runs. The nine views from it match the built place to a mean of 0.9 to 1.2 in 255 with no
  pixel off by more than 12. An earlier figure of 23.9 MB and 192 ms is withdrawn: that file
  still held the bake's physics bodies.
- **A hand-edited layout (finding 29).** With positions read from a scene of named marks: the
  same layout built twice gives identical pictures; one tree mark moved 5 m changes 0.2 to 0.7%
  of the pixels in the views that see it and nothing elsewhere; the keep's mark moved 28 m moves
  the keep, the rise under it and its road. This held only once each part drew its random
  numbers from a seed of its own name.
- **Packing (the Godot specialist's measurement, on a made-up mesh of 33,282 triangles, not on
  the gorge).** Unpacked, a triangle costs 96 bytes. `FLAG_COMPRESS` on the file made it 2.3
  times smaller, `ARRAY_FLAG_COMPRESS_ATTRIBUTES` on the mesh 37% smaller, both together 2.85
  times. The made-up mesh had random colours, so real places will differ. A mesh packed with
  the second flag and no normals cannot be read back as vertices.
- **Size of the place (the technical director's measurement, not repeated).** With its far
  ground the gorge spans 1200 by 768 by 185 m. Cut into 64 m squares that is 156 cells with
  something in them; the middle one holds 68 triangles and the busiest 24,613.
- **When a ray sees a body (the world-query spike, Jolt, physics on the main thread).** A static
  body added while the scene tree runs, by node or through the server, is hit by a ray in the
  same call; a server static body moved with `body_set_state` is seen in the same call; a
  kinematic body is seen only after a physics step. In a script run with `-s`, bodies added in
  `_init` or `_initialize` are not yet in the tree during `_initialize` and are first hit in the
  first tick's `_physics_process`, before any step (its Q6). This is what the Godot
  specialist's earlier "one physics frame after the body is added" saw; the spike measured both
  cases and Decision 14 uses them.

### Constraints

- The agents have no hand-editing editor session; what they make is made by script or tool.
- The owner can run the Godot editor and the game on their own machine. Which machine is not
  known, and nothing has been tried there.
- The look is baked light on the project's own shaders (art bible; ADR-0002). Grounded surfaces
  are shaded: they take the place's sun, which carries the bake, the haze, a mover's shadow and
  the shade patch, and the dynamic lights of ADR-0002 Decision 4. Plain surfaces are unshaded.
  A place without the bake looks wrong.
- Saves must recognise an object after a place is re-baked (`design/gdd/systems-index.md`,
  system 26; ADR-0003).
- Ground the party walks is bound by Party movement and camera's rule 25 (widths, heights,
  steps, slopes); creatures path over ground walkable for a body of their size (Creature
  behaviour, rule 23).
- A hobby project: build time and disk are cheap, the owner's attention is not.
- The pinned engine reference has no page on resource saving, streaming or navigation baking.

### Requirements

- The owner can move, add, remove and annotate things in a place by hand, without code.
- A hand edit changes what it touches and nothing else.
- A place can be changed by changing its script or its layout and baking again.
- A baked place loads in well under a second and does not hitch the frame.
- Collision and navigation come from the same geometry as the picture.
- Creatures, shrines, doors and pickups are not part of the baked picture and have stable ids.
- The bake is repeatable: same sources, same result.
- The bake writes everything the picture of ADR-0002 reads: `s`, the haze colour, rooms and
  their layers, normals.

## Decision

1. **A place has two sources.** The layout says where; the script says what. Both are committed
   text, with the place's id list (Decision 9). Nothing else is a source.

2. **The layout is a scene the owner edits by hand.** `assets/places/<place_name>/layout.tscn`
   is an ordinary Godot scene. It holds:
   - **anchors**: a named mark for every landmark (a bridge foot, a gate, a tower, a stair, a
     room's corner, a doorway);
   - **lines**: a drawn path for anything long (a road, a wall, a stream);
   - **placements**: a mark for each creature, shrine, door, pickup and trigger, with its kind,
     its id and its settings;
   - **notes**: a mark with words on it, for "something should happen here". The bake builds
     nothing from a note and lists every note in its report, so nothing asked for is lost;
   - **knobs**: the numbers of the place that a person may want to change (how high, how wide,
     how ruined), shown as fields on the layout's root.
   In the editor the baked place is shown under the marks, and that preview is never saved into
   the layout. A note that must survive is a note mark or a node's `editor_description`, never a
   `;` comment line: the engine drops a layout's comment lines when it saves it (ADR-0003's
   spike, finding 3).

3. **The script builds on the layout.** Each place is `tools/places/<place_name>/place.gd`. It
   fills a production builder (rewritten from the prototype's `soup.gd`) with terrain, walls,
   arches, trees and water, each under a room (Decision 12). It asks the layout for every
   position a person may want to move, room boxes and opening rectangles included, and holds no
   such number itself. A mark the script needs and cannot find fails the bake by name. Marks are
   set on the ground by the bake; a mark over nothing fails the bake by name.

4. **The owner has three ways in, and all three end in the layout.**
   - **In the editor.** Open the layout, drag a mark, save.
   - **In the game.** Every build that is not a release has a marking mode: free flight, a line
     that says where the eye is (place, map square, nearest anchor), a key that marks the spot
     looked at with a typed note and a picture, and a key that puts a thing of a chosen kind
     there. Marks go to a file and to the clipboard. `tools/apply_marks.gd` writes them into the
     layout as notes and placements. Each new placement it writes, and each the marking mode's
     key makes, gets the id `<place_name>/<kind>/<name>`, and `apply_marks` adds that id to the
     place's `ids.txt` as `live` with its kind, so the next bake accepts it.
   - **On the map.** Every bake writes a picture of the place from straight above with a
     lettered grid and the marks drawn on it. The owner names a square, or draws on the picture,
     and the team moves the mark.

5. **Chance is keyed by name.** Every part of a place, and every thing placed by hand, draws
   its random numbers from a seed made of the place's seed and its own name. No stream of
   random numbers runs through a whole script.

6. **Light is baked over the whole place, then the place is cut into cells.** Sun and sky light
   and the smoothing of normals see every occluder within the longest ray (90 m in the
   prototype), whatever cell or room it is in. The cell is the unit of output, loading,
   collision and navigation. It is not the unit of light. The size of a cell (64 m to start) and
   whether far ground is kept as cells at all are settled in Milestone 2 from measurement.

   The bake runs in this order:
   1. The script builds the builder's triangles, each under a room and with the shader that
      draws it. These are the **builder triangles**. Collision and navigation are made from them
      and from nothing later in this list.
   2. Triangles near openings are cut for the haze colour (Decision 13).
   3. Light and `s` are baked at every vertex, over the whole place.
   4. Edges across which `s` changes are split (below), and light and `s` baked at the new
      vertices.
   5. The haze colour is written at every vertex (Decision 13).
   6. Each builder triangle goes to the cell its middle lies in, and every piece cut or split
      from it goes with it, so the picture of a cell and its collision hold the same ground.
      Within a cell, triangles are gathered into one mesh per room and shader. All cells pack
      their vertices from one origin.

   Every split in steps 2 and 4 splits an edge, once, for every triangle that shares it, and
   computes the new vertex from the edge's two ends taken in a fixed order (the lesser vertex
   index first), so two triangles on one edge get the same vertex and no crack opens.

   For the picture ADR-0002 fixes, the bake also does this:
   - Every surface is marked with the shader that draws it, one of the rows of ADR-0002's
     table of grounded and plain shaders. The builder's calls say which; the bake fails on a
     surface with none.
   - On every vertex of a grounded surface it writes `s`, the baked share of sun: the share of
     its bundle of sun rays that reached the vertex, from 0 to 1, and 0 where the surface faces
     away from the sun. Where no sun reaches (indoors, under ground) `s` is 0 on every vertex.
   - `CUSTOM0` is RGBA float on every world mesh, plain and grounded, and on every part:
     `r` is `s` (0 on plain surfaces), `g`, `b` and `a` the haze colour (Decision 13). Vertex
     colour keeps the baked light and, in its alpha, the weight of the sun flecks; `UV2` keeps
     what the blend and sprite shaders use it for.
   - Grounded meshes carry normals (dynamic lights read the normal, the shade patch its height).
   - Where `s` differs between the two ends of an edge of a grounded triangle, the bake splits
     that edge until it is no longer than `sun_share_edge` (0.5 m to start, settled in
     Milestone 2). A split does not move the surface.
   - The `sprite` call is grounded (`spatial_env_sprite`): the bake writes `s` on a sprite's
     vertices like any grounded surface, and the builder winds each sprite quad with its front
     face toward the eye (the face whose view-space normal is (0, 0, 1)). Wound the other way it
     draws the same but takes no light (ADR-0002, light spike L3).
   - Every mesh it makes has shadow casting off.
   - A place's fires, braziers and lit windows are baked into its light, with plain glow cards
     where they show. The bake never puts an engine light into a cell.
   - Packing flags are chosen by ADR-0002's picture test with `CUSTOM0` and the normals in
     place: a flag that changes the picture, or leaves a mesh that cannot be read back, is not
     used on grounded meshes. RGBA half for `CUSTOM0` is the first saving to try, by the same
     test.
   - The bake writes no `MultiMesh`. If one is added later for lit world things, it is kept per
     cell and room, and a thing standing where Decision 13's fade gives a colour other than its
     room's is baked as ordinary triangles instead, since one mesh shared by every instance
     cannot carry two colours in its vertices.

7. **A tool bakes it.** `tools/bake_place.gd`, run headless by `tools/bake_all.sh`, one process
   per place, writes to `assets/baked/<place_name>/`:
   - for each cell: `cell.scn` (its meshes), `collision.res` (a `ConcavePolygonShape3D` of the
     cell's builder triangles that collide), and one navigation mesh per body-size class,
     `nav_<class>.res` (Decision 15);
   - for each part: `parts/<file>.scn` and `parts/<file>.shape.res` (Decision 8);
   - `manifest.res`, the place's manifest (below);
   - the map picture, and a report.

   A cell scene holds no script, no physics body, no texture and no engine light: materials and
   textures are shared files held once.

   **The manifest** is a `Resource` of the class `PlaceManifest`, saved with `ResourceSaver`,
   so that vectors, boxes and colours reach the loader as they are. It holds:

   | Field | What | For |
   |---|---|---|
   | `engine_version`, `tool_version`, `source_hashes` | the engine and tool that baked it; a hash of the layout, the script and `ids.txt` | repeatability; a stale bake is seen |
   | `sun_direction` | the sun's direction as the bake used it, written for every place, indoors and under ground too. There is no switch for the sun or its shadow: both are always on | ADR-0002 Decision 4 |
   | `shadow_keep`, the haze distance figures, `haze_colour` | one set of haze distances and one haze colour for the place | ADR-0002 Decisions 7 and 9 |
   | `rooms` | each room: name, light layer, boxes, its own haze colour or none (Decision 12) | `room_at()`, `haze_colour_at()`, light masks |
   | `openings` | each opening: its two rooms, its rectangle, its door's placement id or "" | `haze_colour_at()`, light masks |
   | `cells` | each cell: id, bounds, files, room extents (Decision 12), probe (Decision 14), and whether it has collision | loading; `room_at()`; the readiness check |
   | `nav_classes` | the body-size classes it baked, with the figures it was told (Decision 15) | the loader checks they match the game's |
   | `parts` | each part: id, kind, style, `travels`, rest transform, starting room, files (Decision 8) | the parts' owner; `MoverRegistry` |
   | `id_list` | every line of `ids.txt`: id, `live` or `retired`, kind | ADR-0003 Decisions 4 and 6 |
   | `ids_present` | every id in the place, marks and parts, with its kind | ADR-0003 Decisions 4 and 6 |
   | `placements` | the layout's placements: id, kind, transform, settings | the game, which never reads a layout |

   The report lists: triangles before and after the cuts; light samples; vertices added by
   splitting for `s` and for the haze; the longest edge left across which `s` changes; the
   longest edge left beside or above an opening; rooms and the layers used; every overlap of
   two rooms' boxes larger than `room_overlap_warn`; size and time per cell; navigation
   triangles per class per cell; places narrower or lower than Party movement and camera's
   rule 25 (Decision 15); every note.

8. **What moves or changes is a part.** The builder has
   `part(id, kind, shades := false, travels := false)` and `end_part()`. Geometry made between
   them (a lift, a gate, a wall that opens) is baked where it stands, saved as its own scene with
   its own collision shape, and left out of the cell's mesh, collision and navigation.
   - **Its id** is a placement id (Decision 9), written in the script as a string literal, or as
     a mark's id plus a literal suffix; never built from a counter, a format string or a list.
     A CI text check over `tools/places/` fails when the first argument of `part(` is anything
     else. `kind` is the lasting-thing kind listed for the id in `ids.txt`; the bake checks it.
   - **Its style** is one of two, never both (ADR-0002, Decision 6). `shades = false` makes a
     *mover* part: it takes its own baked light where it stands, is left out of the rays that
     light everything else, and casts the engine's shadow, so its shadow moves with it.
     `shades = true` makes a *baked* part: it shades the bake like any wall, casts no engine
     shadow, and leaves its baked shade behind when it moves. Baked is for a part the sun never
     reaches or whose shade nobody will see move (a door deep in a doorway); mover is the
     default.
   - **Its rooms.** A part that stays in its room has `travels = false`: it is baked with its
     room's haze colour, and its meshes take its room's light layer like any baked mesh, whichever
     its style. A part that moves between rooms (a lift, a gate swinging from a dark room into a
     lit one) has `travels = true`: the bake writes no haze colour into it (`CUSTOM0.gba` is 0),
     marks its surfaces with the shader variant that reads the haze colour from the instance
     uniform (ADR-0002 names the `#define`), and records its starting room. At run time its
     owner sets its `haze_colour` from `haze_colour_at()` and its light layer from the room it
     stands in, as for any mover. Its instances count against `instance_uniform_max`.
   - **Its collision** is written to `parts/<file>.shape.res` as a `ConcavePolygonShape3D` of
     the part's own builder triangles, at the full baked shape, in the part's own space, with
     the part's id in the resource's metadata (`part_id`). The manifest gives the same id with
     the file. A simpler shape (convex pieces) is written instead only if the bake checks it
     against the full one: rays on a 0.1 m grid from each of the six sides of the part's box,
     cast at both shapes, must hit both or neither, and where they hit, within
     `part_shape_tolerance` (0.02 m to start); otherwise the bake fails, naming the part. The
     loader makes each part its own static body in the place's physics space (Decision 14).
   - `<file>` is the id after its place's name, with each `/` written as `__`; the bake fails if
     two ids give one file name.

9. **Ids are written in the layout and kept by a list.** A placement's id is a string a person
   or the team writes once (`"gorge/shrine/head_of_the_fall"`), never an index and never the
   mark's position. A place name is one path segment, without `/` or `#`, and no place is named
   `game` (`game/` is the root of game-wide ids, ADR-0003 Decision 1). Every id starts with its
   place's name and `/`, and contains no `#` (`#` marks things made while playing).

   `assets/places/<place_name>/ids.txt` is committed. Each line gives an id, its status (`live`
   or `retired`) and its kind: every id ever used in the place, marks and parts alike. The bake
   counts the id of every `part()` call as present, with its kind, as it does every mark's. The
   bake fails, naming the id, when:
   - a mark has no id;
   - two marks or parts share an id;
   - an id is not in the list;
   - an id in the list is retired;
   - a kind differs from the list's;
   - a live id has neither a mark nor a part (removed without being retired);
   - an id does not start with `<place_name>/`;
   - an id contains `#`.

   An id is never changed in place. A mistyped id is changed by retiring the old one and listing
   the new, together with a save format step that rewrites it (ADR-0003, Decision 10); retiring
   alone drops the old id's state. A place is renamed, split or merged only together with such a
   step. Things made while playing (drops, summoned creatures) take ids derived from what made
   them (ADR-0003, Decision 5).

10. **Baked output is build output, not source.** `assets/baked/` is git-ignored. The bake runs
    in the export, in CI and once on a fresh checkout. Nobody edits a baked file by hand.

11. **The runtime never runs a place script and never reads a layout.** The game loads cells,
    parts and the manifest's placements. ADR-0008 decides which are in memory and when.

12. **Rooms and openings are declared by the script.** Rooms are not guessed from the geometry.
    - `room(name, boxes, haze_colour)` declares a room the first time a name is used, with one or
      more axis-aligned boxes and, if it has one, its own haze colour; called again with the same
      name and no boxes it makes that room current again. Every triangle belongs to the room
      that is current when it is built. A wall between two rooms is built once from each side,
      so each room has its own face of it.
    - The open air of a place is a room like any other, named `outdoors`, declared with boxes
      over its open ground. It cannot have its own haze colour: it takes the place's. The bake
      fails on a lit triangle built with no room current.
    - Where boxes of two rooms overlap, the room declared first owns the overlap, and the bake
      reports every overlap larger than `room_overlap_warn` (render data, 0.5 cubic metres).
    - `opening(room_a, room_b, rect, door)` declares an opening between two rooms, or between a
      room and `outdoors`. `rect` is its rectangle: centre c, unit normal n pointing into
      `room_a`, unit axes u and v in its plane, half-sizes a (along u) and b (along v). The bake
      fails when n, u and v are not unit and at right angles within 1e-4. `door` is the
      placement id of the part that closes it, or "".
    - **Light layers.** The bake gives each room one of the 18 room layers (2 to 19; layers 1 and
      20 are held back) by ADR-0002 Decision 12's rule: rooms X and Z share a layer only if every
      room in X's group (X and every room joined to it by an opening) is at least R from every
      room in Z's group, through walls, where R is `room_light_reach_max` from the render data,
      the distance taken between the rooms' boxes and every door counted open. It colours the
      rooms in the order they are declared, each with the lowest layer the rule allows, so the
      same sources give the same layers. It sets each lit mesh's layers to its room's. It fails
      a place that needs more than 18 and reports how many it used.
    - **Room extents per cell.** A cell wholly inside one room holds that room's number. A cell
      shared by rooms holds a list of axis-aligned boxes, each with its room (the room boxes
      clipped to the cell), and an index of 8 m columns listing the boxes that touch each column.
      The game's `room_at(point) -> int` reads them (ADR-0002, Key Interfaces).

13. **The haze colour is baked per vertex, fading behind each opening.** Each room has its own
    haze colour or takes the place's. On every vertex of every lit world mesh, plain surface and
    part that does not travel, the bake writes into `CUSTOM0.gba` the colour given by ADR-0002
    Decision 7's formula, for the room the triangle belongs to:

    ```
    for each opening o of X leading to a room Y whose colour is lighter (by luminance):
      d = dot(p - c, n)          (n turned to point into X)    if d < 0: w_o = 0
      x = max(0, |dot(p - c, u)| - a)
      y = max(0, |dot(p - c, v)| - b)
      w_o = (1 - clamp(d / hb, 0, 1)) x (1 - clamp(x / hs, 0, 1)) x (1 - clamp(y / hs, 0, 1))
    colour(p) = X's colour + sum_o w_o x (Y_o's colour - X's colour) / max(1, sum_o w_o)
    ```

    with hb = `haze_blend` (4 m) and hs = `haze_blend_side` (4 m to start), both read from the
    render data. Equal colours give no fade; a point in the lighter room takes its room's colour.
    - **The cuts.** Before light is baked (Decision 6, step 2), the bake cuts every triangle of X
      that lies within reach of an opening (0 ≤ d < hb, x < hs, y < hs) along the planes d = hb,
      |u| = a, |u| = a + hs, |v| = b and |v| = b + hs, and along d = 0 where a mesh crosses the
      opening's plane. Beside or above the opening (where x > 0 or y > 0, within reach) it then
      splits edges until none is longer than `haze_fade_edge` (0.7 m, render data). Straight
      behind the opening (x = y = 0) the fade is linear, so the planes alone make it exact.
    - **One piece of code.** The formula is one function, `HazeFade.colour_at()` in the game's
      code root, called by the bake and by the game's `haze_colour_at()`. The bake keeps no copy.
    - Collision and navigation keep the builder triangles: a cut does not move the surface.

14. **Collision answers queries from the engine's physics space, and each cell proves it.** The
    master architecture (§ 6.6, as corrected) holds the engine's space to static bodies under
    Jolt with physics on the main thread. What the bake gives it:
    - **A cell's collision** is one `ConcavePolygonShape3D` of the builder triangles of the cell
      that collide (ground, walls, every solid surface; not water, falls, glows or sky). The
      loader makes it one server static body, the cell's own.
    - **Every baked shape collides on both faces.** The bake sets `backface_collision = true` on
      every cell's and every part's `ConcavePolygonShape3D` (the engine's default is false), and
      does not build closed meshes. Why: the engine's trimesh is single-sided, so a ray or a
      sweep from behind a face passes through it (world-query spike, Q7; probe-0001: from below
      a floor, a ray and a cylinder cast pass through with the default and are stopped with it
      on). The cases that need it are ordinary in these places: a parapet or a thin ruin wall
      built as one face, reached from its back; the underside of a bridge deck the party walks
      under, struck by a stone thrown up or crossed by a creature's line of sight; a floor seen
      from a pit below. Closed meshes would answer only by adding triangles that are not in the
      picture, which breaks "the same triangles as the picture" (Implementation Guidelines), and
      cannot be had at all at a cell's edge, since cells are cut through open ground by the
      middle of each triangle. A wall between two rooms keeps its two faces, one from each side
      (Decision 12); both collide both ways, which changes nothing a body can reach. Measured
      with it on: a ray from behind hits with the normal turned toward the caster, (0, -1, 0)
      from below a floor, and `get_rest_info` gives the same normal; a cylinder of 0.4 by 1.8 m
      cast up under the floor stops where it touches (0.3662 safe, 0.3667 unsafe, against 0.3667
      worked). Not measured: Jolt's query edge removal with back faces on, and a sweep that
      starts between the two faces of a thin wall (a start inside is not reported either way;
      ADR-0010's `intersect_shape` check covers it).
    - **A part's collision** is its own shape resource (Decision 8). The loader makes each part
      its own server static body at the part's rest transform (or the transform its saved state
      gives), shape added before the body enters the space, and records the body's RID against
      the part's id in the `MoverRegistry`. A ray's result carries `rid` (measured), so the id of
      what was hit is found from that table. The part is moved only with `body_set_state` in its
      owner's step: never a kinematic body, never a node moved by its transform. Measured: such a
      move is seen by a ray in the same call; a kinematic body is seen only after a physics step.
    - **A probe point per cell.** For every cell with collision the bake writes a probe: a start
      point, a unit direction, a length and the point the ray must hit. It is chosen thus: take
      the cell's collision triangles in their output order; for each, start 1 m out from its
      middle along its normal and cast back along the normal for 2 m against the whole place's
      collision (every cell, and every part at its rest transform); the first triangle whose ray
      hits that same triangle first, at least 0.05 m inside its edges, and whose backward ray from
      the middle to the start hits nothing, gives the probe. The bake fails a cell with collision
      that has no such triangle. The loader casts the probe with every part's body in the query's
      `exclude`, and the check passes only if the ray hits and the hit body is the cell's own,
      within 0.01 m of the recorded point. A cell without collision says so in the manifest and
      has no probe; how the loader treats it is ADR-0008's.
    - **The bake's own rays.** The bake runs as a script with `-s`, Jolt set explicitly, physics
      on the main thread and `--fixed-fps 60`. Measured there (world-query spike, Q6): bodies
      added in `_init` or `_initialize` are first hit in the first tick's `_physics_process`, so
      the bake adds its bodies from its first `_process` call or later, while the tree runs,
      where a ray hits them in the same call (measured for a trimesh added while running). After
      adding them it casts one probe ray at a known triangle and fails if it misses. The report
      names the physics engine that answered. If the bake casts its light rays against a
      `TriangleMesh` instead, none of this applies to them.

15. **Navigation is baked per body-size class.** For each cell and each class the game names,
    the bake writes one navigation mesh from the cell's builder triangles that are ground.
    - **What the bake is told.** A list of classes from the game's data (owned by ADR-0010), each
      with a name, `agent_radius`, `agent_height`, `agent_max_climb` and `agent_max_slope`, and
      one navigation `cell_size` and `cell_height` for all. The engine rounds `agent_max_climb`
      down to whole `cell_height` steps and `border_size` up to whole `cell_size` steps, with a
      warning (measured), so the bake fails on any figure that is not a whole number of steps.
      The bake knows no class of its own: the number of classes and their sizes are not fixed
      here (see below).
    - **What the design documents say.** Creature behaviour rule 1 makes every creature an upright
      cylinder with radius and height in its data; rule 23 has it path over "ground the place
      marks as walkable for a body of its size", never climbing a drop higher than
      `creature_step` (0.4 m). The roster's Body row allows radius 0.1 to 3 m and height 0.3 to
      8 m; its first kinds are 0.3 by 0.9, 0.35 by 1.6, 0.6 by 2.0 and 1.5 by 3.2 m. The party is a
      cylinder of 0.4 by 1.8 m (ruling R96) and does not use navigation. Neither document fixes
      classes, a slope limit for creatures, or which class a creature of a given radius uses.
    - **At a cell border.** Each cell's mesh for a class is baked from its own ground and its
      neighbours' ground within a border of the class's `agent_radius` plus one `cell_size`, at
      least; `filter_baking_aabb` is the cell's box grown by that border and `border_size` is
      that border. Measured on a flat floor: baked alone, the mesh stops `agent_radius` short of
      the cell's edge (0.3, 0.4, 0.6 and 1.5 m for those radii); baked so, it reaches the edge
      where ground goes on, and still stops `agent_radius` short of a real edge. So the risk at a
      border grows with the class: a class of radius r loses a band r wide on each side of every
      border if this rule is broken, and needs a border of at least r. Not measured: two cells'
      meshes joined on one navigation map, slopes and steps across a border.
    - Parts are left out of every navigation mesh; a closed door is a blocked step for creatures
      (architecture § 6.7). Navigation links are system 3's (systems index) and are not baked here.
    - **The party's widths (rule 25).** The bake also bakes, for its report only, one mesh with
      `agent_radius` 0.5 m (half of rule 25's 1.0 m passage), `agent_height` 2.0 m,
      `agent_max_climb` 0.4 m (`step_height`) and `agent_max_slope` 40° (`max_slope`), and
      reports every walkable floor of the builder that it leaves out. It is a warning to whoever
      lays out the place, never a failure, and it is not written to the cells.

### Asks of later records

| Record | Ask |
|---|---|
| ADR-0010 (collision, bodies and navigation) | Name the body-size classes (how many, and each one's radius, height, climb and slope), the navigation cell size and height, and which class a creature of a given radius and height paths with. Decide the collision layers of cells and parts. Confirm that the sweep's normals and edge removal hold with back faces on (Decision 14). Confirm, on a real place, the border rule of Decision 15 with two cells joined on one map |
| ADR-0008 (scene management and area loading) | Use each cell's probe as the readiness check; say what a cell without collision is; decide far versions of cells and streaming |
| ADR-0014 (figures) | Decide what a figure, and a see-through fight card, is lit by: a grid of light samples or the light of the nearest ground, and whether a figure takes other movers' shadows. If it needs the bake to write something, it asks this record |

### Architecture Diagram

```
 the owner                                the team
    |  editor / marking mode / map           |  writes
    v                                        v
assets/places/<name>/layout.tscn      tools/places/<name>/place.gd
 (anchors, lines, placements,          (rooms, openings, terrain, walls,
  notes, knobs)     assets/places/<name>/ids.txt   parts; no positions of its own)
                        \                  |               /
                         v                 v              v
                     tools/bake_place.gd (headless, -s, Jolt, --fixed-fps 60)
                      id check; rooms and layers; cuts near openings;
                      light over the whole place; splits for s; haze colour;
                      then cut into cells
                                  |
                                  v
                     assets/baked/<name>/        (build output, not committed)
                       <cell>/cell.scn  collision.res  nav_<class>.res
                       parts/<file>.scn  parts/<file>.shape.res
                       manifest.res   map.jpg   report
                                  |
                                  v
                               the game  (loads cells, parts and placements;
                                          one static body per cell and per part;
                                          probe ray per cell)
```

### Key Interfaces

The names and types are the shape of the work, written for the place tool and its loader.

```gdscript
## The one method a place script implements.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void

class_name PlaceLayout extends RefCounted
func anchor(name: StringName) -> Transform3D
func line(name: StringName) -> PackedVector3Array
func knob(name: StringName) -> float
func placements() -> Array[Placement]
func notes() -> Array[Note]

class_name PlaceBuilder extends RefCounted
# The prototype Soup's calls (quad, wall, lump, tube_path, card, sprite and the rest),
# rewritten typed and documented, each naming the shader that draws what it makes.
func seed_for(name: StringName) -> int
## Declares a room (first call: boxes required) or makes it current again (later calls: no boxes).
## haze_colour with alpha 0 means "the place's colour"; alpha 1 gives the room its own.
func room(name: StringName, boxes: Array[AABB] = [], haze_colour: Color = Color(0, 0, 0, 0)) -> void
func opening(room_a: StringName, room_b: StringName, rect: OpeningRect, door: String = "") -> void
## Geometry until end_part() belongs to the part. shades: baked style; travels: moves between rooms.
func part(id: String, kind: StringName, shades: bool = false, travels: bool = false) -> void
func end_part() -> void

class_name OpeningRect extends RefCounted
var centre: Vector3
var normal: Vector3      # unit, pointing into room_a
var axis_u: Vector3      # unit, in the opening's plane
var axis_v: Vector3      # unit, in the plane, at right angles to axis_u
var half_u: float        # a
var half_v: float        # b

class_name HazeFade extends RefCounted
## ADR-0002 Decision 7's formula. Called by the bake and by the game's haze_colour_at().
static func colour_at(point: Vector3, room: int, rooms: Array[RoomInfo],
		openings: Array[OpeningInfo], haze_blend: float, haze_blend_side: float,
		place_colour: Color) -> Color

class_name RoomInfo extends Resource
@export var name: StringName
@export var layer: int                 # 2 to 19
@export var boxes: Array[AABB]
@export var own_haze: bool
@export var haze_colour: Color         # meaningful only when own_haze

class_name OpeningInfo extends Resource
@export var room_a: int
@export var room_b: int
@export var centre: Vector3
@export var normal: Vector3
@export var axis_u: Vector3
@export var axis_v: Vector3
@export var half_u: float
@export var half_v: float
@export var door: String               # a part's placement id, or ""

class_name CellRooms extends Resource
@export var single_room: int           # the room number, or -1 when shared
@export var boxes: Array[AABB]
@export var box_rooms: PackedInt32Array
@export var column_origin: Vector2     # x and z of the first 8 m column
@export var column_count: Vector2i
@export var column_starts: PackedInt32Array   # per column, an index into column_boxes
@export var column_boxes: PackedInt32Array

class_name CellProbe extends Resource
@export var from: Vector3
@export var direction: Vector3         # unit
@export var length: float
@export var expected_hit: Vector3

class_name NavClass extends Resource   # given to the bake; owned by ADR-0010's data
@export var name: StringName
@export var agent_radius: float
@export var agent_height: float
@export var agent_max_climb: float
@export var agent_max_slope: float     # degrees

class_name PlaceCell extends Resource
@export var cell_id: String
@export var bounds: AABB
@export var scene_path: String
@export var collision_path: String     # "" when the cell has no collision
@export var nav_paths: Dictionary[StringName, String]   # class name -> nav_<class>.res
@export var rooms: CellRooms
@export var probe: CellProbe           # null when the cell has no collision

enum PartStyle { MOVER, BAKED }

class_name PlacePart extends Resource
@export var id: String
@export var kind: StringName
@export var style: PartStyle
@export var travels: bool
@export var rest_transform: Transform3D
@export var start_room: int
@export var scene_path: String
@export var shape_path: String         # a ConcavePolygonShape3D, or the checked simpler shape

class_name Placement extends Resource
@export var id: String
@export var kind: StringName
@export var transform: Transform3D
@export var data: Dictionary

class_name PlaceManifest extends Resource   # the fields of Decision 7's table
```

The loader's body for a part (or a cell), as measured in probe-0001:

```gdscript
var body := PhysicsServer3D.body_create()
PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
PhysicsServer3D.body_add_shape(body, shape.get_rid())       # shape before the body enters the space
PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, transform)
PhysicsServer3D.body_set_space(body, space)
```

### Implementation Guidelines

- A place script **must not** hold a position for anything listed in its layout, room boxes and
  opening rectangles included, and **must** take every random number from `seed_for`.
- The bake **must** be deterministic: no `randf()` without a keyed seed, no dependence on frame
  time or on the order files are found in; rooms are coloured in declared order.
- A cell scene **must** carry no script, no physics body, no texture, no engine light and no node
  that the runtime has to build.
- Ground the party can stand on **must** appear in the collision shape with the same triangles
  as the builder made, so a fall's height is measured against what the player sees.
- Collision and navigation **must** be made from the builder triangles, never read back from a
  saved mesh (a packed mesh without normals gives no vertices back), and never from triangles
  cut or split for the haze or for `s`.
- A cut or split **must** be made per edge, shared by every triangle on that edge, with the new
  vertex computed from the edge's ends in a fixed order. No cut may leave a vertex on another
  triangle's edge.
- A placement id **must never** be reused for a different object, and **must never** change when
  a place is re-baked or a mark is moved. A part's id **must** be a literal, or a mark's id plus
  a literal suffix.
- The bake **must not** write to a layout. Only a person, or `apply_marks` at a person's word,
  changes one. Notes that must survive **must** be marks or `editor_description`, never `;`
  comment lines.
- Baking **must** print its report, so growth is seen and no note is dropped.
- The bake tool **must** end with a failing exit code on any error, and `bake_all.sh` **must**
  run each bake under a time limit: a script error in a headless Godot script leaves the
  process running.
- If the bake casts rays through the physics server, it **must** run with Jolt set explicitly,
  physics on the main thread and `--fixed-fps 60`, **must** add its bodies while the tree runs
  (not in `_init` or `_initialize`), **must** check one known ray hits before baking, and **must**
  name the physics engine in its report.
- A cell's shaders **must** be warmed before the cell is shown (ADR-0002 says how).
- Every baked mesh **must** have shadow casting off, and every baked surface **must** name its
  shader from ADR-0002's table. A grounded mesh **must** carry normals.
- Every world mesh and part **must** carry `CUSTOM0` as RGBA float (`s` in `r`, the haze colour in
  `gba`, 0 there on a travelling part); a grounded surface **must** hold `sun_share_edge` wherever
  `s` changes, and every surface within an opening's reach **must** hold `haze_fade_edge` beside
  and above it.
- The bake and `haze_colour_at()` **must** call the same `HazeFade.colour_at()`.
- The sun's direction, `shadow_keep`, the haze figures, the rooms and the openings **must** be
  written to the manifest by the bake and read from it by the loader. They **must never** be
  typed into a scene.
- A place's fires, braziers and lit windows **must** be baked into its light, with plain glow
  cards where they show. The bake **must never** put an engine light into a cell.
- A part **must** have one style, mover or baked, never both: a mover is left out of the bake's
  rays, and a baked part casts no engine shadow. A part that moves between rooms **must** be
  declared with `travels = true`.
- Every baked `ConcavePolygonShape3D`, cell's and part's, **must** have `backface_collision` on.
  The bake **must not** add collision triangles that are not in the picture to close a mesh.
- A part's collision **must** be its full baked shape unless the bake has checked a simpler one
  against it. A part's body **must** be a server static body moved only with `body_set_state`.

## Alternatives Considered

### Alternative 1: Places written only as scripts (this record's first form)
- **Description**: Positions are numbers in the place script; placements are a data file with
  ids written by the script.
- **Pros**: One source; least to build.
- **Cons**: The owner has no way to move or place anything, and can only describe a spot in
  words. One stream of random numbers means any change reshuffles the place.
- **Rejection Reason**: The owner's objection of 2026-12-12, which is right.

### Alternative 2: Hand-made scenes in the Godot editor
- **Description**: Model each place by hand in the editor, from a kit or from scratch.
- **Pros**: Direct; the engine's own tools; the owner sees exactly what they make.
- **Cons**: The agents cannot work the editor, so the owner would model thirty places alone;
  the baked vertex light would still need a tool; the look tests' quality comes from the
  script's control of every vertex.
- **Estimated Effort**: Lower to start, far higher per place, and all of it the owner's.
- **Rejection Reason**: Rejected for the shapes. Adopted for the layout: where things stand is
  edited by hand in the editor.

### Alternative 3: Build every place at run time, as the look test does
- **Description**: Run the place script when the player arrives.
- **Pros**: No tool, no saved files.
- **Cons**: 12 s per place measured, much more for a region; a stall at every crossing.
- **Rejection Reason**: Fails the load-time requirement by two orders of magnitude.

### Alternative 4: A modular kit of hand-modelled pieces placed by script or by hand
- **Description**: Model walls, arches and towers once as scenes; a place only places them.
- **Pros**: Cheap per place; consistent; a person can place a piece like any other mark.
- **Cons**: Kit pieces need an art source that does not exist yet (models are an open question
  in the concept); repeated pieces read as repeated (the ivy decal verdict, the cliff tile
  repeat); the look tests' walls grow out of the rock at every point, which a kit cannot do.
- **Rejection Reason**: Cannot make the look for ground and masonry. Kept open for props
  (doors, chests, banners, statues): a modelled piece is placed through a placement.

### Alternative 5: Godot's own lightmap baking over hand-built geometry
- **Description**: Use `LightmapGI` for the light.
- **Pros**: Built in; supports bounce light.
- **Cons**: Needs lightmap atlases and an editor bake; the look is vertex light drawn through
  the project's grounded and plain shaders, which the prototype and ADR-0002 proved; not
  covered by the pinned reference.
- **Rejection Reason**: Not needed for the chosen look. Revisit if a place needs bounce the
  vertex bake cannot give.

### Alternative 6: Rooms guessed from the geometry
- **Description**: The bake finds rooms as enclosed spaces and openings as holes between them.
- **Pros**: Nothing for the script to declare.
- **Cons**: Outdoor places with walls, arches and overhangs have no clear inside; a guess that
  changes when a wall moves changes the light layers and the haze across the place.
- **Rejection Reason**: ADR-0002 asks that rooms be declared, and the declared form is
  repeatable.

### Alternative 7: Parts' collision held only in the game's own registry
- **Description**: Parts are tested by our own code over their triangles, outside the engine's
  space (the master architecture's earlier text).
- **Pros**: No query depends on when the engine sees a moved body.
- **Cons**: Two kinds of query for one world; our own triangle tests in GDScript. The spike then
  measured that a server static body moved with `body_set_state` is seen in the same call.
- **Rejection Reason**: The architecture's corrected decision keeps every part in the engine's
  space as its own static body. Our own queries over the baked triangles stay the fallback if an
  engine upgrade breaks the measured behaviour (architecture § 6.6).

## Consequences

### Positive
- The owner can move, add, remove and annotate by hand, in the editor or from inside the game,
  and a hand edit stays where it was made.
- A place is still text: both sources and the id list are reviewable and diffable.
- The picture, the collision and the navigation cannot disagree, since the builder triangles
  make all three.
- Placements and parts with stable ids and kinds give saving something to hold on to, and the
  manifest lets a save be reconciled with places not loaded.
- A request about a place can be pinned to a spot, with a picture, where before it was a sentence.
- Every cell proves it answers queries before anything walks on it.

### Negative
- The owner still cannot sculpt. The shape of a cliff or a wall is changed by asking, or by a
  knob where it is a number. What the owner does by hand is place and point.
- More to build: a builder, a bake tool, the layout's mark types, the marking mode, the map,
  `apply_marks`, rooms and their colouring, the haze cuts, the probe and navigation per class.
  Milestone 2 carries them.
- Every place script must declare rooms and openings, even an outdoor place (one `outdoors`
  room at least).
- Using the editor or the marking mode needs the project and Godot, or a build, on the owner's
  machine, and a way for the changed file to come back. Neither has been tried.
- A fresh checkout must bake before it can run.
- Two sources can fall out of step: a script that asks for a mark the layout has lost. The
  bake fails by name when it happens.

### Neutral
- Baked scenes are ordinary Godot scenes and open in the editor for inspection.
- Things that the place cannot do by design: felled trees, ground that collapses, light that
  changes with the hour. The art bible's fixed light agrees with this.

## Risks
- **The owner does not take to the editor.** Mitigation: the marking mode and the map need no
  editor, and are built first.
- **The round trip is clumsy** (the owner's file must reach the repository). Mitigation: marks
  are plain text that can be pasted into a conversation; decided with "how the owner runs a
  build" in the roadmap.
- **Size.** 21.4 MB for the gorge with its textures inside. `CUSTOM0` as RGBA float adds 12 bytes
  a vertex. Mitigation: textures held once outside; packing measured in Milestone 2; RGBA half
  tried by the picture test; size reported by every bake.
- **The whole bake may not run headless.** Rays through the physics server are measured to work
  in a `-s` script (Decision 14). Mitigation: verification item 1, first task of Milestone 2;
  casting the light rays against a `TriangleMesh` needs no physics server (reported at 1.9
  million 90 m rays in 4.4 s headless; to be confirmed).
- **Two machines may bake different light.** Mitigation: keyed seeds; compare mesh data, not
  files (saved scenes carry random ids inside them); a picture comparison in CI.
- **Light steps at cell borders.** Mitigation: decision 6 and verification item 6.
- **Streaming hitches.** Loading on a thread has not been tried at all, and figures from
  software GL in the Compatibility renderer say nothing about a real card. Mitigation: ADR-0008;
  measured first, on a real graphics card.
- **Packing costs precision.** Packed texture coordinates lose precision as their values grow,
  and packed positions may round a shared edge differently in two cells. Mitigation:
  verification item 7; keep texture coordinates small per surface.
- **The baked folder may be left out of an export**, since it is git-ignored. Not checked.
  Mitigation: checked when the first build is exported in Milestone 1.
- **Script growth.** Place scripts of 1000 lines (the gorge is about 1100) are hard to review.
  Mitigation: the builder gains named parts (a bridge, a tower) used across places.
- **Navigation at borders, per class.** A mesh baked from one cell alone stops `agent_radius`
  short of every border (measured), so a large class loses a band up to 3 m wide. Mitigation:
  Decision 15's border rule, measured on a flat floor only; verification item 5 on a real place
  with two cells on one map. Ground kinds, water, links and blockers stay ADR-0010's and
  system 3's.
- **More than 18 rooms that cannot share a layer.** The bake fails the place. Mitigation: ADR-0002
  owns the rule; the place is split, or rooms are merged.
- **Draw calls grow with rooms.** A cell's meshes are split per room and shader. Mitigation:
  counted per cell by the report (Performance).
- **A probe ray blocked at load.** A part that has moved could stand in a probe's path; the
  loader excludes every part's body from the probe ray. A neighbouring cell not yet loaded
  cannot block it. A cell loaded with geometry that a later re-bake moved under the probe fails
  loudly, which is the purpose.
- **A travelling part of the baked style.** ADR-0002 asks (row 5) that a baked part take its
  room's layer like any baked mesh, and (row 9) that a part may travel between rooms. For a part
  that is both, this record decides that it takes the layer of the room it stands in, set at run
  time like a mover's, and keeps its baked shade where it was baked (Decision 8). If
  `art-director` finds a lit part that leaves its shade in one room and carries none into the
  next reads wrong, such a part is made a mover.
- **A name in ADR-0002.** ADR-0002 writes the format as `ARRAY_FORMAT_CUSTOM_RGBA_FLOAT`; the
  4.7.2 constant is `Mesh.ARRAY_CUSTOM_RGBA_FLOAT`, shifted by `ARRAY_FORMAT_CUSTOM0_SHIFT`. The
  format is the same; this record uses the engine's name.
- **Where the style is marked.** ADR-0002 Decision 6 says "ADR-0001 says how a layout marks"
  mover or baked; this record marks it in the place script (`part(..., shades)`), as ADR-0002's
  row 9 does for `travels`. No layout field is added.
- **The dependency check reports a cycle that is not one.** `adr-dep-graph.sh` reads every ADR
  named on a Depends On row as an edge. ADR-0002's row reads "None. ... ADR-0001 depends on this
  record", so the script reports ADR-0002 depending on this record. This record's row names only
  ADR-0002. The wording of ADR-0002's row is ADR-0002's to change.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| design/art/art-bible.md | The place owns the light; baked light, grounded and plain surfaces | Light is baked into the vertices over the whole place; every surface names its shader (Decision 6) |
| game-flow.md | A Loading mode that blocks the world until a place is ready | Cells are the unit of loading; each cell's probe shows it answers queries (Decision 14). Whether a crossing is seamless is system 3's and ADR-0008's |
| party-movement-and-camera.md, rule 1 (by ruling R96) | The party's body is a cylinder, 0.4 m by 1.8 m | Collision is the builder's own triangles in the engine's space (Decisions 7 and 14); the sweep is ADR-0010's |
| party-movement-and-camera.md, rule 25 | Passages at least 1.0 m wide and 2.0 m high; risers at or under `step_height` 0.4 m; slopes at or under `max_slope` 40° | The bake reports every walkable floor a body of those figures cannot reach (Decision 15). A report, not a failure: the place's designer answers it |
| party-movement-and-camera.md | Ground the party stands on, falls measured by height; rides lifts | Collision comes from the visible triangles; a lift is a part with its own static body and id (Decisions 8 and 14). Ground kind for footfalls is ADR-0010's |
| hits-damage-and-defence.md | Fall damage from height | The same collision gives the height under the party |
| creature-behaviour.md, rules 1 and 23 | Creatures are cylinders and path over ground walkable for a body of their size, stepping down no more than `creature_step` | One navigation mesh per body-size class per cell, from the same geometry, with the border rule (Decision 15). The classes are ADR-0010's |
| creature-roster-and-threat-reading.md, Body row | Radius 0.1 to 3 m, height 0.3 to 8 m | The bake takes any class in that range; a border at least the class's radius (Decision 15) |
| systems-index.md, systems 26 and 27 | Objects keep identity through an edit of the world; saves survive it | Ids with kinds, listed, never reused, checked by the bake, and carried in the manifest (Decision 9; ADR-0003) |
| game-concept.md, Milestone 4 content | A lift, a far-side gate, shortcuts that open | Parts: geometry baked where it stands, kept out of the cell, with its own collision body (Decisions 8 and 14) |

## Performance Implications
- **CPU**: building happens in the tool, not in the game. At load: one static body per cell and
  per part, and one probe ray per cell (about 1.5 µs a ray on the container, world-query spike
  Q8; measured).
- **Memory and size**: no figure is promised here. Milestone 2 sets a budget per place and per
  cell from the first real bake, with textures counted once.
  - `CUSTOM0` as RGBA float is 16 bytes a vertex against 4 for `s` alone: 12 more bytes a vertex
    (measured in probe-0001; ADR-0002 states the same). Worked: about 1.2 MB more per 100,000
    vertices before packing. RGBA half would make it 4 more bytes (8 against 4; measured).
  - Navigation: one mesh per class per cell. Size grows with the number of classes (worked);
    not measured on a real place.
- **The cuts near openings** (guessed, not measured): for a door 1 m by 2 m in a wall, with both
  reaches 4 m, the zone beside and above the opening on the darker side holds about 100 to
  150 square metres of wall, floor and ceiling; at edges of 0.7 m that is about 4 triangles a
  square metre, so 400 to 600 more triangles an opening. A dungeon of 50 openings adds 20,000 to
  30,000, against 98,382 for the whole gorge. The report counts them.
- **Load Time**: 34 to 37 ms for the whole gorge as one file on software GL, with no collision.
  The cost of collision and navigation per cell is not measured.
- **Draw calls**: one mesh per room and shader in a cell. The gorge has 21 material surfaces;
  with rooms a cell may hold up to 21 times the rooms in it. Worked as a bound, counted in
  Milestone 2.
- **Bake Time**: 11 to 12 s for the gorge today. The haze cuts, the fade, the probe search and
  one navigation bake per class add to it; not measured. Each bake reports its time per place.
- **Network**: not applicable.

## Migration Plan

The prototype is not migrated: `soup.gd` and `gorge.gd` are rewritten to production standards
under `tools/` when Milestone 2 begins. Order of proof in Milestone 2:

1. the headless bake with light over the whole place, the cut into cells and the two-cell seam test;
2. the layout, the map and the marking mode, with the gorge's landmarks on anchors;
3. shared materials and the manifest; the id check;
4. rooms, openings, layers and the haze colour, on the first place with a covered part;
5. one part (a lift), with its static body and id;
6. a cell loaded on a thread with its collision and its probe, on a real graphics card;
7. navigation per class across a cell border;
8. size and packing.

The gorge is the first place made through the real tool, compared against the kept pictures.

**Rollback plan**: if baking on every checkout proves unreliable, bake once per release and keep
the baked cells with the release's files. There is no store for them in the repository (Git LFS
is not available here), so this would need one.

## Validation Criteria
- The owner moves a landmark and places a thing by each of the three ways, and sees both in the
  next build; a placement made by `apply_marks` has an id `<place_name>/<kind>/<name>` and is
  listed in `ids.txt`.
- A mark moved changes only the views that see it; the same sources baked twice match exactly
  (mesh data, layers and manifest).
- The gorge, made through the real tool, matches the kept views (mean difference under 2 in 255).
- The gorge baked as one piece and as two cells shows no step in light at the border.
- A cell loads without dropping a frame when loaded on a thread.
- A fall from the bridge deck costs what the visible height says.
- A placement id survives a moved mark, a changed script and a re-bake. The bake fails, naming
  the id, on each of Decision 9's eight faults, one test fixture each. The CI check fails a
  `part(` whose first argument is a counter or a format string.
- In a baked place no mesh casts a shadow, every surface names a shader of ADR-0002's table, every
  grounded mesh has normals, and the report's longest edge across which `s` changes is no more
  than `sun_share_edge`.
- A test mover on the gorge's bridge deck changes no pixel on the ground under the deck where
  `s` is 0, and darkens the sunlit deck (ADR-0002, Validation Criteria 4).
- A mover part's shadow moves with it and leaves no shade behind; a baked part casts nothing.
- Rooms: the bake fails a lit triangle built with no room, and a place that needs more than 18
  layers; on a fixture of rooms, no two rooms sharing a layer break ADR-0002 Decision 12's rule.
- Haze, a headless unit test in `tests/unit/places/`: every vertex's `CUSTOM0.gba` equals
  `HazeFade.colour_at()` at that vertex; no edge beside or above an opening within its reach is
  longer than `haze_fade_edge`; the cuts add no edge used by only one triangle that was not such
  an edge before; and ADR-0002's Validation Criterion 21 (d) passes on the bake's triangles.
- A travelling part's vertices carry 0 in `CUSTOM0.gba`, its surfaces use the instance-uniform
  variant, and the manifest names its starting room.
- Parts' collision, a headless test: a part's shape loaded and made a server static body is hit
  by rays from six sides in the same call, and each hit's `rid` gives the part's id through the
  table; after `body_set_state`, a ray hits it at its new place in the same call. A simpler shape
  made 0.05 m too small fails the bake.
- Both faces, a headless test: every shape the bake writes, loaded back, has
  `backface_collision` on; on a fixture of a floor, a wall built as one face and a bridge deck
  with no underside, a ray and a 0.4 by 1.8 m cylinder cast from behind each face are stopped at
  the face, and the ray's normal points toward the caster. With the flag off the same test
  fails.
- Probes, a headless test: every cell's probe hits that cell's own body within 0.01 m; with the
  cell's body left out the check fails, and with a part's body moved across the probe's path the
  check still passes.
- Navigation: for each class, at a border where ground goes on, each cell's mesh reaches within
  one `cell_size` of the border; a path is found across the border on one map (not measured yet).
  A class figure that is not a whole number of navigation steps fails the bake.
- The `CUSTOM0` format and the packing flags pass ADR-0002's Validation Criterion 20.

## Related
- `prototypes/look-test-room/README.md`, findings 28 and 29; `main.gd` (`--export`, `--load`,
  `--layout`); `layouts/gorge.tscn`; `shots/20_layout_before_after.jpg`, `shots/21_map_gorge_grid.jpg`
- `prototypes/world-query-spike/` and its report (Q1, Q2, Q6, Q8)
- `design/art/art-bible.md`; `design/gdd/systems-index.md` (systems 3, 26, 27, 47)
- `design/gdd/party-movement-and-camera.md` (rules 1 and 25); `design/gdd/creature-behaviour.md`
  (rules 1 and 23); `design/gdd/creature-roster-and-threat-reading.md` (the Body row);
  `design/gdd/reviews/cross-document-rulings-2026-12-12.md` (R96)
- `production/roadmap.md`, Milestones 1 and 2
- `docs/architecture/adr-0002-rendering-path.md`: this record depends on it
- `docs/architecture/adr-0003-what-a-save-can-identify.md`: depends on this record
- `docs/architecture/architecture.md`: § 6.6, § 6.7, § 10, § 14.1, § 15

## What this record answers

### ADR-0002, "What this record asks of ADR-0001"

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | Grounded surfaces shaded, plain unshaded, in Constraints, GDD Requirements and Alternative 5 | Constraints; GDD Requirements; Alternative 5 | Met |
| 2 | The sun's direction in every place's manifest; no switch for sun or shadow | Decision 7 (manifest); Decision 6 (`s` 0 where no sun reaches) | Met |
| 3 | `room()` and `opening()`, rooms declared, one room a mesh, 18 layers by the rule, rooms in the manifest | Decisions 3, 6, 7 and 12 | Met. The open air is a declared room, `outdoors` (decided here) |
| 4 | Room boxes with `room()`; overlap warning; room extents per cell with the 8 m column index | Decisions 7 and 12; Key Interfaces (`CellRooms`) | Met |
| 5 | A mover part takes the layer of the room it stands in; a baked part its room's | Decision 8 | Met. For a baked part that travels, this record decides it takes the layer of the room it stands in (Risks) |
| 6 | No change for the shade patch | Decision 6 | Met: nothing asked |
| 7 | `spatial_env_sprite` grounded, with `s`; quads wound toward the eye | Decision 6 | Met |
| 8 | Grounded meshes carry normals; packing flags checked by the picture test | Decision 6; Validation Criteria | Met in part: the rule is written; the picture test itself is ADR-0002's Criterion 20 and is not run (verification item 7) |
| 9 | Haze colour per room, per vertex in `CUSTOM0.gba`, RGBA float; opening rectangles; the fade, cuts and `haze_fade_edge`; one shared function; travelling parts | Decisions 6, 8, 12 and 13; Key Interfaces (`HazeFade`, `OpeningRect`) | Met in part: all written; the bake's values against `haze_colour_at()` (ADR-0002 Criterion 21) are not run, and the fallback if the look fails stays ADR-0002's |
| 10 | How a figure and a see-through card get their baked light | Asks of later records | Not met: the master architecture gives it to ADR-0014. This record bakes nothing for it until ADR-0014 asks |
| 11 | Fires and lit windows baked; no engine light in a cell | Decision 6; Implementation Guidelines | Met |

### ADR-0003, "What this record asks of ADR-0001"

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | `ids.txt` gives status and kind for every id ever used | Decision 9 | Met |
| 2 | Four more bake failures | Decision 9 (its list of eight) | Met |
| 3 | A place name is one segment, no `/` or `#`, never `game`; renamed, split or merged only with a format step | Decision 9 | Met |
| 4 | `part(id, kind, shades := false)`; mover and baked are "styles" | Decision 8; Key Interfaces; Implementation Guidelines; Validation Criteria | Met. `travels` is added after `shades` for ADR-0002 row 9 |
| 5 | A part's id is a literal or a mark's id plus a literal suffix; a CI text check | Decision 8; Validation Criteria | Met |
| 6 | Each `part()` id counted as present, with its kind | Decision 9 | Met |
| 7 | The manifest holds the id list and the ids present, with kinds | Decision 7 (manifest) | Met |
| 8 | `apply_marks` and the marking mode write `<place_name>/<kind>/<name>` and list it as `live` | Decision 4 | Met |
| 9 | Notes that must survive are marks or `editor_description`, never `;` comments | Decision 2; Implementation Guidelines | Met |
| 10 | An id is changed only by retiring it and listing the new, with a format step | Decision 9 | Met |

### The master architecture (`architecture.md`, § 6.6, § 6.7, § 14.1)

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | Navigation per body-size class, with the cell-border risk per class | Decision 15; Risks | Met in part: the bake takes any classes and states the risk per class (measured on a flat floor); the number and sizes of the classes are not in any design document and are asked of ADR-0010 |
| 2 | Each part's collision as a shape resource the loader makes its own static body, at the full shape (simpler only if checked), the id recoverable from the body | Decisions 8 and 14; Key Interfaces | Met. The id is recovered through the `MoverRegistry`'s table from the ray result's `rid` (measured), and the shape also carries it as metadata |
| 3 | A probe point per cell in the manifest; passes only if the hit body is the cell's own | Decisions 7 and 14 | Met. What a cell without collision is stays ADR-0008's |
| 4 | Trimeshes are single-sided: `backface_collision` on, or closed meshes | Decision 14; Implementation Guidelines; Validation Criteria | Met: `backface_collision` on for every cell and part shape, measured from below a floor. Edge removal with back faces on is left for ADR-0010 to confirm |

The architecture's fifth note on its row (carry ADR-0002's and ADR-0003's asks) is the two tables
above.

## What this record assumes of systems 3, 26 and 27

None of the three has a design document yet. This record builds on the following, and says what
in it changes if that document decides otherwise.

| System | Assumed | Rests on it | If its document decides otherwise |
|---|---|---|---|
| 3 World structure and area loading | The world is a fixed set of named places, each baked offline from its two sources; places are separate areas joined by passages (systems index, owner's words of 2026-12-08) | Decisions 1, 7, 9, 10 and 11 | If places are made at run time, the bake and the manifest do not cover them and Decisions 7 and 11 are revised |
| 3 | A place is cut into cells, the unit of loading; which cells are loaded, and when, is 3's and ADR-0008's | Decisions 6, 7 and 14 | If the unit of loading is the whole place, cells stay the unit of output and the probe runs once per cell at the place's load; nothing else changes |
| 3 | One sun, one set of haze figures and one set of rooms per place; no room and no opening spans two places | Decisions 7, 12 and 13 | If two places are drawn together (a far landmark from another region seen in full), the light and haze of the far one are 45's and ADR-0008's, and an opening between places needs a manifest field naming the other place |
| 3 | Arrival points are layout placements of a kind 3 names, carried in the manifest's placements | Decision 7 | If arrivals come from elsewhere, the manifest gains a field; nothing else changes |
| 3 | Navigation links are 3's (systems index) and are not baked here; ground kinds and room sounds are not written by this bake | Decision 15 | If 3 wants links, ground kinds or room sounds from the bake, the builder gains a call and the manifest a field for each |
| 26 World state and object identity | ADR-0003's id forms and store: placed ids `<place>/<rest>` with a kind from `ids.txt`; a part is a lasting thing with a kind; the bake bakes no state | Decisions 8 and 9 | A fourth id form, or parts that are not lasting things, revise Decisions 8 and 9 with ADR-0003 |
| 26, 27 and 3 | Where a part stands (a lift stopped half way, a gate open) is lasting state kept by the part's owner in the store, keyed by its id, and reaches the store before its place unloads (the architecture runs the collect step before a place unloads; when, is 27's and ADR-0008's); the bake gives only the rest transform, used when the store has none | Decisions 8 and 14 | If a part's position is not collected before its place unloads, the part comes back at its rest transform; nothing in the bake changes. If a place itself must change for good (a wall broken down), a part is the only way; ground that changes is not possible by design (Consequences) |
| 27 Save and load | A save holds no baked data; a save made before a re-bake loads into the new bake through the ids and the manifests (ADR-0003) | Decisions 7, 9 and 10 | If 27 wants to tell the player the world changed, the manifest's source hashes serve; nothing changes here |
| 27 | Every place's manifest ships with the build and can be read whether the place is loaded or not | Decision 7 | If places arrive later (downloads, add-ons), the load check covers only the places present (ADR-0003's assumption, the same) |

## Revision History

**2026-12-12, second form.** Two inputs on the day the record was written.

The owner objected that places written only as scripts leave them unable to give input, place by
hand or designate spots. Decisions 1 to 4 are the answer: a hand-edited layout, and three ways
into it. Tried in the prototype first (finding 29).

The technical director's review found seven blocking faults. Where each is answered:

| Finding | Answer |
|---|---|
| Light was baked per cell, so shadows and edge colours would break at borders | Decision 6; verification item 6 |
| "Cells share edge vertices" did not follow from the builder | Decision 6: triangles go to a cell whole; one origin for packing; verification item 7 |
| Sizes and times mixed up a place and a cell | Current State and Performance: figures restated per place, the per-cell target withdrawn |
| The saved scene held its textures and the bake's physics bodies | Finding 28 corrected and re-measured; decision 7 |
| Ids had no owner and no check; one random stream reshuffled a place on any change | Decisions 5 and 9 |
| Nothing for geometry that moves or changes | Decision 8 |
| The owner's objection | Decisions 1 to 4 |

Its advisory findings are taken into Risks, Verification Required, Performance and the ordering
note. The Godot specialist's review (same day) tested physics rays and mesh packing with no
display. Taken in: the real names of the packing flags and what they saved on a made-up mesh;
that a packed mesh cannot be read back, so collision is made from the builder's triangles; a wait
after adding physics bodies (replaced in the fourth form); that a failed headless script does not
quit; and that Last Verified claimed more than was measured.

**2026-12-12, third form.** ADR-0002 (the rendering path) was written and reviewed the same
day. Taken in: grounded and plain surfaces in Constraints; the manifest's sun direction,
`shadow_keep` and haze figures (Decision 7); `s` and `sun_share_edge` (Decision 6); a shader named
on every surface and no baked mesh casting (Decision 6); mover and baked parts (Decision 8); one
direction between the two records (ADR Dependencies).

**2026-12-12, fourth form.** Three documents asked more of the record: ADR-0002's later rows
(rooms, the haze colour by room, sprites, normals, baked fires), ADR-0003's ten asks (ids, kinds,
the bake check, the manifest's id list) and the master architecture's three (navigation per
body-size class, parts as static bodies, a probe per cell, collision on both faces). Each is answered in the Decision text;
"What this record answers" gives one row per ask. What changed:

| Change | Where | Why |
|---|---|---|
| The bake's order, with cuts and splits per edge, pieces following their builder triangle to a cell | Decision 6 | Haze cuts (ADR-0002 row 9); cell picture and collision must hold the same ground |
| `CUSTOM0` RGBA float; normals on grounded meshes; sprites grounded and wound; fires baked; no `MultiMesh` | Decision 6 | ADR-0002 rows 7, 8, 9 and 11 |
| The manifest as a typed resource, with rooms, openings, cells' room extents and probes, navigation classes, parts, the id list and ids present, placements | Decision 7 | ADR-0002 rows 2 to 4 and 9; ADR-0003 ask 7; the architecture's ask 3 |
| `part(id, kind, shades, travels)`; styles; part ids as literals; collision as a shape resource | Decision 8 | ADR-0003 asks 4 and 5; ADR-0002 rows 5 and 9; the architecture's ask 2 |
| Ids with status and kind, eight bake failures, place names, changing an id | Decision 9 | ADR-0003 asks 1 to 3, 6 and 10 |
| `apply_marks` writes ids and lists them; notes never as comment lines | Decisions 2 and 4 | ADR-0003 asks 8 and 9 |
| Rooms, openings, layers, room extents (new) | Decision 12 | ADR-0002 rows 3 and 4 |
| Haze colour per vertex and its cuts (new) | Decision 13 | ADR-0002 row 9 |
| Collision in the engine's space; parts as static bodies; probe per cell; every shape collides on both faces; the bake's own rays (new) | Decision 14 | The architecture's asks 2 to 4; the world-query spike |
| Navigation per body-size class with a border rule; rule 25 reported (new) | Decision 15 | The architecture's ask 1; Party movement rule 25 |
| "Wait two physics frames" replaced | Decision 14; Implementation Guidelines | The world-query spike's Q1 and Q6: bodies added while the tree runs are hit in the same call; bodies added in `_init` or `_initialize` are hit from the first tick, which is what the earlier review saw |
| ADR Dependencies: Enables names ADR-0003, ADR-0008, ADR-0010 and ADR-0014; needs from them are asks, not dependencies | ADR Dependencies; Asks of later records | No cycle |
| What a figure is lit by moved from this record's open questions to ADR-0014 | Ordering Note; Asks of later records | Architecture § 15 |

Decided here without a document telling it: the open air as a declared room named `outdoors`;
rooms coloured in declared order; the probe's choice rule and its 0.05 m and 0.01 m figures;
`part_shape_tolerance` 0.02 m and the 0.1 m ray grid; the navigation border of the class's radius
plus one cell; `backface_collision` on rather than closed meshes; the rule-25 report mesh; the manifest as a `Resource`; no `MultiMesh`; a
travelling baked part's layer; `__` in part file names. Measured for this form: probe-0001 (Last
Verified). Nothing in this form has been run through a real bake: the bake tool does not exist
yet.
