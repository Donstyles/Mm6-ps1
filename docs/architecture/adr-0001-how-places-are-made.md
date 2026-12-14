# ADR-0001: How places are made

## Status

Accepted (2026-12-14), by the owner's word: "I want you to build a pipeline so you will build
environments like ico or dark souls 1 or shadows of the coloosus yourself" and "I approve
everything that leads to these goals" (2026-12-14). The owner named the script route this record
takes (the agents build the places; the owner places, points and asks) and asked for it to be
built. The fourth form, after the technical director's review of 2026-12-12, is what is
accepted; see Revision History and Review record at the end

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container (headless, no graphics card),
and only in part. Measured:

- a built place saved and loaded, a hand-edited layout (look test, findings 28 and 29); the
  packing flags (on made-up meshes); when a ray sees a static body under Jolt
  (`prototypes/world-query-spike/`, Q1, Q2, Q6 to Q8);
- `prototypes/adr-0001-probes/` (Jolt set explicitly; every result reproduced by the technical
  director): a `ConcavePolygonShape3D` saved with `FLAG_COMPRESS` and loaded keeps its faces, its
  metadata and `backface_collision`; as a server static body it is hit by a ray in the same call,
  with the transform set before or after the body enters the space, and the ray's `rid` is that
  body; a `body_set_state` move is seen in the same call; `CUSTOM0` costs 4 bytes a vertex as R
  float, 8 as RGBA half, 16 as RGBA float; a navigation mesh baked for a cell alone stops
  `agent_radius` short of the edge, and with the neighbour's ground inside a border of radius
  plus one `cell_size` (0.125) it reaches the edge (radii 0.25 to 1.5 m, flat floor); with
  `backface_collision` on, a ray and a cylinder cast from behind a face are stopped, the normal
  toward the caster; a ray's `face_index` is -1 under Jolt by default and right on 128 of 128
  rays with `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` on.

Not measured: everything else under Verification Required below.

## Decision Makers

The agent team (producer's roadmap, 2026-12-12), answering two things the owner said that day:

- "How will levels be build?"
- "Building levels as scipts mean I will have a hard time giving you input and won't be able to
  hand place or designate spots. Are you sure this is a good base?"

Reviewed twice by `technical-director` on 2026-12-12 (the first form and the fourth). The owner
may overrule any of it.

## Summary

Every place in the game (a region, a dungeon, a room) is made from two committed sources. A
**layout** says where things are: an ordinary Godot scene of marks that the owner moves, adds
and annotates by hand in the editor. A **script** says what the ground and the masonry are made
of, which room each piece belongs to, and builds them on the layout's marks. A tool bakes the
two into files the game loads: meshes with their light and haze colour in the vertices,
collision shapes, navigation meshes for each body size, and a manifest. The owner's hands are on
the layout, and nothing the owner places is ever moved without being reported; the baked files
are build output.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering, Physics and Navigation (all three at bake time; physics and navigation also at load); Editor (the layout's `@tool` root) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `modules/physics.md`, `modules/navigation.md`, `breaking-changes.md`, `deprecated-apis.md`; the 4.7.2 class reference from `godot --doctool` (names only, no descriptions); the world-query spike's report |
| **Post-Cutoff APIs Used** | `@export_tool_button` (new in 4.4, near the cutoff): measured on 4.7.2 by the technical director, the callable is valid, calls through and carries the hint "Bake this place". `OS.create_process` and `OS.kill` (with `is_process_running`, `get_process_exit_code`): pre-4.4, names checked in the 4.7.2 reference, behaviour not yet measured. Typed `Array[...]` exports are 4.4 or older. The rest is pre-4.4 and NOT SOURCEABLE from `docs/engine-reference/**`. Every engine name in this record was checked in the 4.7.2 reference; behaviour is taken only from the measurements in Last Verified. `TriangleMesh` exists in 4.7.2; its speed is reported, not confirmed |
| **Verification Required** | (1) the whole bake headless; (2) a cell loaded on a thread, with collision, on a real card; (3) sizes after packing; (4) the same pictures from two bakes and two machines; (5) navigation across a border on one map, slopes and steps; (6) no light step at a border; (7) packing keeps border vertices, `CUSTOM0` and normals (ADR-0002 Criterion 20); (8) frame time on the reference machine; (9) baked haze against `haze_colour_at()` (Criterion 21); (10) the cost of the cuts and of meshes split by room; (11) the face index setting's memory and query time on the gorge (ADR-0010's author, Migration step 1; the setting joins the physics settings Boot's check confirms); (12) the `@tool` root, preview and buttons in the editor. The owner's loop is a Validation Criterion |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (the rendering path), Proposed. It fixes the picture the bake serves and states what the bake must write for it. ADR-0002 must be Accepted before this record is |
| **Enables** | ADR-0003 (what a save can identify), which builds on the ids, the parts, `ids.txt` and the bake check; ADR-0008 (scene management and area loading); ADR-0010 (collision, bodies and navigation); ADR-0014 (figures: baked light and animation) |
| **Blocks** | Milestone 2 (the walk): epics for the place tool, the layout and the owner's editor and marking mode, the first real place and the mountain grey-box |
| **Ordering Note** | What this record needs from records written after it is an ask of them ("Asks of other records"), not a dependency. Not decided here: what a figure is lit by (ADR-0014); which cells are in memory and when, far versions of cells (ADR-0008); the sweep, the navigation queries and the body-size classes (ADR-0010); the kinds of saved state (ADR-0003 and system 26) |

## Context

### Problem Statement

The look tests built two places (a court, a gorge) from script and photographed them. The game
needs thirty or more places of that quality, loaded fast enough to cross a region. The agents
who build them cannot work a hand editor. The owner can, and must be able to say where things
go without writing code. How a place is made decides every level-facing system.

### Current State

`prototypes/look-test-room/` builds a place at start-up: a script describes the geometry into a
builder (`soup.gd`, a triangle soup), a bake casts rays through the physics engine for sun and
sky light into the vertices, and nodes are created. The gorge takes 11 to 12 s to build (98,382
triangles). Prototype code is rewritten, never migrated (`.claude/rules/prototype-code.md`).
Measured, software GL:

- **Saving and loading (finding 28).** The gorge as one binary scene is 21.4 MB (21 meshes, 24
  textures held inside) and loads in 34 to 37 ms; its views match the built place to a mean of
  0.9 to 1.2 in 255.
- **A hand-edited layout (finding 29).** The same layout built twice gives identical pictures; a
  tree mark moved 5 m changes 0.2 to 0.7% of the pixels in the views that see it and nothing
  else; the keep's mark moved 28 m moves the keep, the rise under it and its road (once each part
  seeded by its own name).
- **Packing (a made-up mesh).** Unpacked, 96 bytes a triangle; both flags together 2.85 times
  smaller. A mesh packed with `ARRAY_FLAG_COMPRESS_ATTRIBUTES` and no normals cannot be read back.
- **Size.** The gorge with its far ground: 156 squares of 64 m, from 68 to 24,613 triangles.
- **Rays.** With `-s`, bodies added in `_initialize` are first hit in the first physics tick;
  bodies added while the tree runs, in the same call (spike Q6).

### Constraints

- The agents have no hand-editing editor session; what they make is made by script or tool.
- The owner can run the Godot editor and the game on their own machine. Which machine and
  operating system is not known, and nothing has been tried there. Nothing the owner runs may
  need bash.
- The look is baked light on the project's own shaders (art bible; ADR-0002). Grounded surfaces
  are shaded: they take the place's sun, which carries the bake, the haze, a mover's shadow and
  the shade patch, and the dynamic lights of ADR-0002 Decision 4. Plain surfaces are unshaded.
- Saves must recognise an object after a place is re-baked (systems index, system 26; ADR-0003).
- Walked ground is bound by Party movement and camera's rule 25; creatures path over ground
  walkable for a body of their size (Creature behaviour, rule 23).
- A hobby project: build time and disk are cheap, the owner's attention is not.

### Requirements

- The owner can move, add, remove and annotate things in a place by hand, without code, and
  rebake without help.
- A hand edit changes what it touches and nothing else; a spot the owner sets is kept, or the
  bake says why it moved it.
- A baked place loads in well under a second and does not hitch the frame.
- Collision and navigation come from the same geometry as the picture.
- Creatures, shrines, doors and pickups are not part of the baked picture and have stable ids.
- The bake is repeatable, and writes everything ADR-0002's picture reads.

## Decision

1. **A place has two sources.** The layout says where; the script says what. Both are committed
   text, with the place's id list (Decision 9). Nothing else is a source.

2. **The layout is a scene the owner edits by hand.** `assets/places/<place_name>/layout.tscn`
   is an ordinary Godot scene whose root runs `PlaceLayoutRoot` (a `@tool` script) and whose
   marks are nodes of three classes (Key Interfaces):
   - **anchors** (`PlaceMark`, role `ANCHOR`): a named mark for every landmark (a bridge foot, a
     gate, a tower, a stair, a room's corner, a doorway);
   - **lines** (`PlaceLine`, a `Path3D`): a drawn path for anything long (a road, a wall, a
     stream);
   - **placements** (`PlaceMark`, role `PLACEMENT`): each creature, shrine, door, pickup and
     trigger, with its id, kind and settings;
   - **notes** (`PlaceMark`, role `NOTE`): words for "something should happen here". The bake
     builds nothing from a note and lists every note in its report;
   - **knobs**: the place's numbers a person may want to change (how high, how wide, how
     ruined), as a list of `PlaceKnob` on the root, shown in the inspector.

   **The preview.** `PlaceLayoutRoot`, in the editor only, instances the baked cells of its place
   under itself without setting their `owner`, so they are drawn under the marks and never saved
   into the layout. Its first story is part of Milestone 2's layout epic. A note that must
   survive is a note mark or a node's `editor_description`, never a `;` comment line: the engine
   drops comment lines when it saves (ADR-0003's spike, finding 3).

3. **The script builds on the layout, and the bake sets marks on the ground by a stated rule.**
   Each place is `tools/places/<place_name>/place.gd`. It fills a production builder (rewritten
   from `soup.gd`) with terrain, walls, arches, trees and water, each under a room (Decision 12).
   It asks the layout for every position a person may want to move, room boxes and opening
   rectangles included, and holds no such number itself. A mark the script needs and cannot find
   fails the bake by name.

   **Snapping.** A `PlaceMark` with `snap` on is set on the ground: the bake casts a ray straight
   down from `snap_lift` (0.25 m) above the mark's own position, `snap_reach` long (3 m) below
   the mark, against the place's collision (every cell, and every part at its rest transform),
   and puts the mark at the first **up-facing** surface it hits, keeping its rotation. Every
   shape is two-sided (Decision 14), so the ray could hit a deck's underside from inside; the
   lift sets a mark that sank a little into a deck on its top, and the bake skips any face whose
   own winding normal points down, looked up by the hit's `face_index` in the triangles the bake
   already holds (one lookup a hit), casting on from just below it. Nothing within reach fails
   the bake, naming the mark.
   `snap` is on by default for placements and off for anchors and notes; the owner turns it off
   for anything hung on a wall, set on a ledge, lit under a bridge or meant to float. The bake
   reports every mark it moved by more than `snap_report` (0.25 m). The snapped position goes
   into the manifest only: **the bake never writes a layout.** The place script reads anchors as
   the owner left them.

4. **The owner has three ways in, all ending in the layout, and bakes without help.**
   - **In the editor.** Open the layout, drag, add or delete a mark, save, then press **Bake this
     place** on the layout root (an `@export_tool_button`), which runs the bake as a separate
     headless process and reloads the preview. The same bake from a terminal on any operating
     system, from the project folder:
     `godot --headless --path . -s res://tools/bake_place.gd -- --place <place_name>`.
     `godot --headless --path . -s res://tools/bake_all.gd` bakes every place, one process each,
     started with `OS.create_process` and stopped with `OS.kill` past its time limit. No step
     needs bash.
   - **In the game.** Every build that is not a release has a marking mode: free flight, a line
     that says where the eye is (place, map square, nearest anchor), a key that marks the spot
     looked at with a typed note and a picture, and a key that puts a thing of a chosen kind
     there. Marks go to a file and to the clipboard. **Apply marks**, a second button on the
     layout root, writes them into the open layout through the editor, so no second writer can
     lose an edit; `tools/apply_marks.gd` does the same from a terminal and is only run with the
     layout closed in the editor. A new placement's id is `<place_name>/<kind>/<name>`, where
     `<name>` is the typed note's first words, lower case, with spaces as `_` and anything
     outside `a-z`, `0-9` and `_` dropped (`thing` when nothing is left); if that id is already in
     `ids.txt`, live or retired, `_2`, `_3` and so on are added until it is free. The new id is
     added to `ids.txt` as `live` with its kind, and printed.
   - **On the map.** Every bake writes a picture of the place from straight above with a
     lettered grid and the marks drawn on it. The owner names a square, or draws on the picture,
     and the team moves the mark.

5. **Chance is keyed by name.** Every part of a place, and every thing placed by hand, draws
   its random numbers from a seed made of the place's seed and its own name.

6. **Light is baked over the whole place, then the place is cut into cells.** Sun and sky light
   and the smoothing of normals see every occluder within the longest ray (90 m in the
   prototype), whatever cell or room it is in. A **cell** is a square of the place's grid, `cell_size`
   on a side (64 m to start, settled in Milestone 2; an exact binary fraction of a metre), counted
   from the place's origin, holding every height. "The cell's box" means that square. The cell is
   the unit of output, loading, collision and navigation, not of light.

   The bake runs in this order:
   1. The script builds the builder's triangles, each with its room, shader and ground kind.
   2. **Weld.** Every vertex is put into one vertex table; corners from separate builder calls
      closer than the **weld tolerance** are one vertex. A vertex closer than it to another
      triangle's edge, and not one of its ends, splits that edge there; the report counts them.
      Positions are float32 in the standard build and the gorge spans 1200 m, where one float32
      step is about 6e-5 m (measured by the technical director), so the tolerance is relative:
      the larger of 1e-5 m and 4 float32 steps at the largest coordinate involved.
   3. **Cut at cell borders.** Every triangle that crosses a square's border is cut along it.
   4. Light and `s` are baked at every vertex, over the whole place.
   5. On walkable ground (normal y above 0.5) edges across which `s` changes are split to
      `sun_share_edge`, and deep water is cut at its edge line (Decision 14); light and `s` are
      baked at the new vertices (ADR-0014's ask (b)). These are the **builder triangles**.
      Collision and navigation are made from them and from nothing later in this list, so each
      cell's picture, collision and navigation hold exactly what lies in its square, and every
      collision corner is a picture vertex with its light.
   6. Triangles near openings are cut for the haze colour (Decision 13).
   7. The other edges across which `s` changes are split, with light and `s` at new vertices.
   8. The haze colour is written at every vertex (Decision 13).
   9. Each triangle goes to the square it lies in. Squares are half-open, [k x size,
      (k+1) x size) on x and on z; a triangle lying in a border plane (a wall on x = 64 m) goes
      by its middle, to one cell only. While only that side is loaded the wall is there; while
      only the other side is, the `NOT_LOADED` border (architecture § 6.6) guards it. Within a
      cell, triangles are gathered into one mesh per room and shader. All cells pack their
      vertices from one origin.

   Every cut and split, in steps 2 to 7, splits an edge, once, for every triangle on it, and
   computes the new vertex from the edge's two ends taken in the order of their ids in the vertex
   table. A border edge is therefore cut at the same point for the cells on both sides, and no
   cut leaves a vertex on another triangle's edge.

   **Two tones from the bake** (ADR-0014's asks (c) and (d), ADR-0002 row 12; revised
   2026-12-14, see the revision note under Revision History). The bake's light at a vertex is
   its sky part plus `s` times its sun part, so it knows both. The sun part is the sun's colour
   times the corner's facing toward the sun, whether or not a sun ray reaches it (0 on a face
   turned away). A sky ray below the horizon that hits a surface brings back `bounce_albedo` of
   open ground's full-sun light, as part of the sky part; a mover's shadow therefore never takes
   the bounce.
   - **`sun_keep`, one per corner.** At every corner of a grounded triangle the bake takes, per
     channel, `to_light(min(sky, 1)) / to_light(min(sky + sun, 1))`, the share of light a mover's
     full shadow keeps there. It is worked in the space the shader multiplies: the baked light
     is drawn as a display value (`tex x bake x 2`, the vertex colour holding half the light) and
     the sun's call scales `to_light()` of it. It is rounded up to the next 1/255 and is never
     below 1/255; a corner with no sun part takes 1. So, with a texture of 1, a mover's full
     shadow at a corner draws that corner's own sky part, the light it would have had if the
     bake had found no sun there: never darker than the baked shadow, and within one 1/255 step
     of it in the shader's light space. A wall's baked shadow beside it differs only by the sky
     the wall itself hides. `sun_keep` goes in `CUSTOM1` (below).
   - **`shadow_keep`, one per place**: per channel, the median `sun_keep` over open ground (the
     open air, normal y at least 0.9, `s` = 1), the lower middle on a tie. It is the place's
     shadow tone wherever no corner's value applies: the shade patch under cover (ADR-0002
     Decision 7), a figure's form term (ADR-0014 Decision 4), and a mesh written without
     `CUSTOM1`. The report gives `sun_keep`'s range over open ground and counts the grounded
     corners whose light was over 1 in a channel (clamped; there the keep is exact only for a
     texture of 1, and a lighter texture's shadow comes out lighter, never darker).
   - `shade_light` is the median light of open ground with `s` = 0. A place with no open ground
     in full sun, or none in shade, takes ADR-0002's render-data default for `shadow_keep` or
     `shade_light` and the report says so.

   For the picture ADR-0002 fixes:
   - Every surface names the shader that draws it, one of ADR-0002's table of grounded and plain
     shaders. The bake fails on a surface with none. **Lit** means grounded in this record.
   - On every vertex of a grounded surface the bake writes `s`, the baked share of sun (0 to 1; 0
     where the surface faces away and wherever no sun reaches). `CUSTOM0` is RGBA float on every
     world mesh and part: `r` is `s` (0 on plain surfaces), `g`, `b`, `a` the haze colour. Vertex
     colour keeps the baked light and, in its alpha, the weight of the sun flecks; `UV2` keeps
     what the blend and sprite shaders use it for. Grounded meshes carry normals.
   - `CUSTOM1` is R float on every grounded mesh (cells and baked parts): the corner's
     `sun_keep` as three 1/255 steps packed into one whole number, r + 256 g + 65536 b, exact in
     float32 and unpacked in `vertex()`. 0 means none was written, and the shader takes
     `shadow_keep`; a travelling part writes 0, as it writes 0 for its haze colour. Plain
     surfaces carry no `CUSTOM1`. Packed byte and half formats are not used for any custom
     channel: on 4.7.2 under Compatibility an RGBA8 custom channel reaches the shader with its
     first component only and an RGBA half one with its first two, while R, RGB and RGBA float
     arrive whole (technical director's probe, 2026-12-14, llvmpipe; the same RGBA8 mesh reads
     whole under Mobile). The same finding rules out RGBA half as a saving for `CUSTOM0` until a
     probe shows otherwise.
   - Where `s` differs between the ends of an edge of a grounded triangle, the edge is split until
     it is no longer than `sun_share_edge` (0.5 m to start).
   - The `sprite` call is grounded (`spatial_env_sprite`): `s` on its vertices, each quad wound
     with its front face toward the eye (view-space normal (0, 0, 1)).
   - **Shadow casting.** Every cell mesh and every baked-style part is written with
     `cast_shadow = SHADOW_CASTING_SETTING_OFF`; every mover-style part is written with
     `SHADOW_CASTING_SETTING_ON`. The bake sets both; the loader changes neither.
   - Fires, braziers and lit windows are baked into the light, with plain glow cards where they
     show. The bake never puts an engine light into a cell.
   - Packing flags are chosen by ADR-0002's picture test with `CUSTOM0` and the normals in place;
     a flag that changes the picture, or leaves a mesh that cannot be read back, is not used on
     grounded meshes. RGBA half for `CUSTOM0` is the first saving tried by the same test.
   - The bake writes no `MultiMesh`. If one is added for lit world things, it is kept per cell and
     room, and a thing where the haze fade gives a colour other than its room's is baked as
     triangles, since a shared mesh cannot carry two colours in its vertices.

7. **A tool bakes it.** `tools/bake_place.gd` writes to `assets/baked/<place_name>/`: for each
   cell `cell.scn` (its meshes), `collision_<n>.res` per chunk (Decision 14) and one
   `nav_<class>.res` per body-size class;
   for each part `parts/<file>.scn` and `parts/<file>.shape.res`; `manifest.res`; the map
   picture; and a report. A cell scene holds no script, no physics body, no texture and no engine
   light: materials and textures are shared files held once.

   **The manifest** is a `PlaceManifest` resource saved with `ResourceSaver`; Key Interfaces gives
   every field. The sun's direction is written for every place, indoors and under ground too, and
   there is no switch for the sun or its shadow. Loading a `.res` with a script class runs code
   from the file, acceptable for build output that is never shared.

   **The report** lists: triangles before and after each cut; welded vertices and T-junctions
   split; light samples; the longest edge across which `s` changes; the longest edge beside or
   above an opening; rooms, layers used and the too-near pairs that decided them; room overlaps
   above `room_overlap_warn`; grounded triangles in no room; marks moved by snapping; size and time
   per cell; navigation triangles per class; floors missed by the rule-25 check (Decision 15);
   every note; the place's benchmark route from `assets/data/benchmark/benchmark_scenes.json`,
   also drawn on the map picture, or a warning that it has none (ADR-0013).

   **Placement checks.** The bake fails a place whose placements of creature kinds number more
   than `creatures_awake_max` (24, ADR-0013's data), and warns of a placement whose `leash_range`
   is more than one `cell_size`, since a walk home from farther is made of 3 x 3-cell legs and can
   stop in a dead end (ADR-0010 Decision 12). Both from the roster's data and failing the bake,
   naming the placement: a **barring** kind (roster rule 20, behaviour rule 25) must stand where
   the clear way, the narrowest span through it of the rule-25 mesh (Decision 15), is at least its
   width and under its width plus `bar_way_slack`; and, with its body cut from that mesh, every
   part an arrival reaches must still hold an arrival (system 3's crossings land there). A
   **rank 4 or 5** kind (roster rule 21) must be seen from the party's eye height at every
   polygon of that mesh at a path distance of `read_range` on a shortest path from an arrival.

8. **What moves or changes is a part.** The builder has
   `part(id, kind, shades := false, travels := false)` and `end_part()`. Geometry made between
   them (a lift, a gate, a wall that opens) is baked where it stands, saved as its own scene with
   its own collision shape, and left out of the cell's mesh, collision and navigation.
   - **Its id** is a placement id (Decision 9), written in the script in one of the forms the CI
     check accepts (Key Interfaces), never built from a counter, a format string or a list.
     `kind` is the lasting-thing kind listed for the id in `ids.txt`; the bake checks it.
   - **Its style** is one of two, never both (ADR-0002, Decision 6). `shades = false` makes a
     *mover* part: its own baked light where it stands, left out of the rays that light everything
     else, casting the engine's shadow. `shades = true` makes a *baked* part: it shades the bake
     like a wall, casts no engine shadow, and leaves its baked shade behind when it moves (a door
     deep in a doorway). Mover is the default.
   - **Its rooms.** A part with `travels = false` is baked with its room's haze colour and takes
     its room's light layer. A part with `travels = true` moves between rooms: the bake writes 0
     into its `CUSTOM0.gba`, marks its surfaces with the shader variant that reads the haze colour
     from the instance uniform (ADR-0002 names the `#define`), and records its starting room. At
     run time its owner sets its `haze_colour` from `haze_colour_at()` and its light layer from
     the room it stands in, whichever its style; it counts against `instance_uniform_max`.
   - **Its collision** is a `ConcavePolygonShape3D` of its own builder triangles at the full baked
     shape, in the part's own space, with `backface_collision` on and the id in its metadata
     (`part_id`). A simpler shape (convex pieces) is written instead only if it passes the bake's
     check against the full one: rays on a 0.1 m grid from the six sides of the part's box hit both
     or neither, within `part_shape_tolerance` (0.02 m); and a 0.4 by 1.8 m cylinder cast at the
     part from the six sides on a 0.5 m grid gives safe fractions that agree within the same
     distance. Faces at a slant and gaps narrower than the grid can still pass unseen: the check is
     a first rule, and any part where it matters keeps its full shape.
   - `<file>` is the id after its place's name, each `/` written as `__`; the bake fails if two ids
     give one name.

9. **Ids are written in the layout and kept by a list.** A placement's id is a string written
   once (`"gorge/shrine/head_of_the_fall"`), never an index or a position. A place name is one
   path segment, without `/` or `#`, and is never `game` (ADR-0003, Decision 1). Every id starts
   with its place's name and `/` and contains no `#`.

   `assets/places/<place_name>/ids.txt` is committed. Each line is `<id> <live|retired> <kind>`,
   for every id ever used in the place, marks and parts alike. The bake counts every mark's id and
   every `part()` id as present, with its kind, and fails, naming the mark or id, when a mark that
   must carry an id has none (every placement, and every anchor a part id is built on through
   `mark_id()`; a note and a plain anchor carry `""`, as ADR-0003 Decision 4 now says); two marks or parts share an id; an id is not in the list; an id is retired; a kind differs from
   the list's; a live id has neither a mark nor a part; an id does not start with `<place_name>/`;
   an id contains `#`.

   An id is never changed in place. A mistyped id is changed by retiring it and listing the new,
   together with a save format step that rewrites it (ADR-0003, Decision 10); a place is renamed,
   split or merged only with such a step. Things made while playing take ids from what made them
   (ADR-0003, Decision 5).

10. **Baked output is build output, not source.** `assets/baked/` is git-ignored. The bake runs
    in the export, in CI and once on a fresh checkout. Nobody edits a baked file by hand.

11. **The runtime never runs a place script and never reads a layout.** The game loads cells,
    parts and the manifest's placements. ADR-0008 decides which are in memory and when.

12. **Rooms and openings are declared by the script.** Rooms are not guessed from geometry.
    - `room(name, boxes, haze_colour, open_air, sound)` declares a room the first time a name is
      used, with one or more axis-aligned boxes, its own haze colour or none, whether it is the
      open air, and an optional room-sound id for system 3; called again with the name alone it
      makes that room current. Every triangle belongs to the room current when it is built. A wall
      between two rooms is built once from each side, so each room has its own face of it. A
      room's boxes end at the inner faces of its walls.
    - **The open air** is a room declared with `open_air = true`, at most one per place, with the
      place's haze colour. Its boxes may cover buildings without carving round them:
      `room_at()` always resolves it last where boxes overlap, whatever the declared order, and
      `room_overlap_warn` does not count overlaps with it. Between other rooms the room declared
      first owns an overlap, and the bake reports overlaps larger than `room_overlap_warn` (render
      data, 0.5 cubic metres).
    - **Every lit triangle is built under a room**, or the bake fails, naming the builder call (the
      method and its count in the script, `wall #12`) and its middle. A plain triangle built with
      no room takes the place's haze colour and the open air's layer, or, in a place with no open
      air, the first declared room's layer; the world camera draws every room layer.
    - **A triangle's room against `room_at()`.** The bake runs the game's own `room_at` code at
      every lit triangle's middle moved 0.05 m along its normal, so a wall built once from each
      side is tested inside the room it faces. Another room fails the bake, naming the builder
      call and both rooms; no room is reported. Every vertex of a lit triangle, moved 0.05 m
      toward the middle and along the normal, must lie inside its room's boxes grown by
      `room_box_slack` (a bake figure, 0.5 m to start, kept with the bake's other figures); a
      vertex beyond it is reported, naming the builder call and the room. So a mover and the
      floor under it take the same room at every triangle's middle, and no surface of a room
      reaches more than `room_box_slack` past its boxes; ADR-0002's sharing distances subtract
      that slack.
    - `opening(room_a, room_b, rect, door)` declares an opening between two rooms or between a
      room and the open air. `rect`: centre c, unit normal n into `room_a`, unit axes u and v in its
      plane, half-sizes a and b; the bake fails when n, u and v are not unit and at right angles
      within 1e-4. `door` is the placement id of the part that closes it, or "".
    - **Light layers.** The bake gives each room one of the 18 room layers (2 to 19; layers 1 and
      20 are held back) by ADR-0002 Decision 12's sharing rule, which owns it. As ADR-0002 is
      being revised to state it: a light carries room X's layer from X, and from a joined room P
      only while it stands within R (`room_light_reach_max`) of the opening between P and X. So X
      and Z may share a layer only if (i) d(X, Z) ≥ R; (ii) for every opening o of X into a room P,
      d(P, Z) ≥ R or d(o, Z) ≥ 2R; (iii) the same with X and Z swapped. Distances are least
      straight-line distances between boxes and opening rectangles, through walls, every door
      counted open. Pairs that fail are **too near**. The bake colours rooms in declared order,
      each with the lowest layer no too-near room holds, so the same sources give the same layers;
      it fails a place that needs more than 18, and reports the count and the too-near pairs.
    - **Room extents per cell.** A cell inside one room holds that room's number. A cell shared by
      rooms holds the room boxes clipped to its square, each with its room, and an index of 8 m
      columns listing the boxes that touch each column. The game's `room_at(point) -> int` reads
      them (ADR-0002, Key Interfaces).

13. **The haze colour is baked per vertex, fading behind each opening.** On every vertex of every
    world mesh and of every part that does not travel, the bake writes into `CUSTOM0.gba` the
    colour of ADR-0002 Decision 7's formula for the triangle's room:

    ```
    for each opening o of X leading to a room Y whose colour is lighter (by luminance):
      d = dot(p - c, n)          (n turned to point into X)    if d < 0: w_o = 0
      x = max(0, |dot(p - c, u)| - a)
      y = max(0, |dot(p - c, v)| - b)
      w_o = (1 - clamp(d / hb, 0, 1)) x (1 - clamp(x / hs, 0, 1)) x (1 - clamp(y / hs, 0, 1))
    colour(p) = X's colour + sum_o w_o x (Y_o's colour - X's colour) / max(1, sum_o w_o)
    ```

    with hb = `haze_blend` (4 m) and hs = `haze_blend_side` (1.0 m to start) from the render data.
    - **The cuts** (Decision 6, step 6): every triangle of X within reach of an opening (0 ≤ d < hb,
      x < hs, y < hs) is cut along d = hb, |u| = a, |u| = a + hs, |v| = b, |v| = b + hs, and along
      d = 0 where a mesh crosses the opening's plane. Beside or above the opening (x > 0 or y > 0)
      edges are then split until none is longer than `haze_fade_edge` (0.26 m). Straight behind the
      opening the fade is linear, so the planes alone make it exact. The bake warns of an opening
      whose two rooms' haze colours differ by more than 166 in 255 in a channel, the difference
      `HazeFormulas.fade_edge_bound` assumes (ADR-0002 row 13). It could instead shrink that
      opening's edge by the pair's real difference, once that function takes the difference.
    - **One piece of code.** The formula is `HazeFade.colour_at()` in the game's code root. The
      bake passes the triangle's room; the game's `haze_colour_at()` passes `room_at()` of the
      point it is asked about (a mover's feet), since ADR-0002 gives the colour of the floor
      under the point.

14. **Collision answers queries from the engine's space, and each cell proves it.** The master
    architecture (§ 6.6) holds the engine's space to static bodies under Jolt, physics on the main
    thread.
    - **A cell's collision** is its builder triangles that collide (ground, walls, every solid
      surface and deep water's top; not shallow water, falls, glows or sky), written as
      **chunks**, each a
      `ConcavePolygonShape3D` of at most `collision_chunk_max` triangles (2,500 to start; bake
      data in ADR-0007's form), so the loader builds a cell in short slices (ADR-0008 Decision 3;
      threaded-load spike). The bake halves the cell's triangles at the median of their middles,
      along x then z in turn (ties by vertex-table ids), until no group is over the cap; no triangle
      is split. The bake fails a chunk over the cap, or chunks that do not hold the cell's
      collision triangles exactly, each once. Each chunk is ordered by ground kind (below) and
      becomes one server static body, the cell's own, on layer 1, or on layer 3 when its
      `body_only` is true (ADR-0010 Decision 1; ADR-0008's ask). Each chunk carries `face_light`,
      12 bytes a face in face order, per corner RGBA8: the light and `s` the bake wrote at that
      vertex (ADR-0014's ask (a)); empty on `body_only` chunks. A part is never chunked; one over
      the cap is reported (a longer slice).
    - **Deep water** (ADR-0010 Decision 7). The script builds water under `ground(&"deep_water")`
      with its surface; the bake measures depth to the bed below, and where it passes
      `wade_depth` cuts the surface and the bed along that line in plan (step 5). The deeper
      part of the surface is collision, kind `deep_water`; the bake adds edge walls on that line
      from the bed to 2 m above the surface, in their own `body_only` chunks, with no picture.
      Where walkable ground spans the line (a baked bridge or dock) the wall's top there is the
      lower of that and the ground's lowest face less 0.01 m, so a body wading under is stopped
      and one on the deck meets nothing (ADR-0010's ask; parts are ADR-0010's).
      Navigation leaves out `deep_water` faces, the bed under them and the walls.
    - **The outer bound.** The script closes the place with geometry (cliff, wall, or plain
      faces); the bake fails a place where walkable ground within 1 m of the outermost squares'
      edge has no collision rising 2 m above it outward (rays at 1 m and 2 m up), since beyond
      the bound is `NOT_LOADED` (ADR-0010 Decision 2).
    - **A part's collision** (Decision 8) becomes its own server static body at its rest transform,
      or the transform its saved state gives, recorded against its id in the `MoverRegistry`. A
      ray's result carries `rid` (measured), so the id of what was hit is found from that table.
      It is moved only with `body_set_state` in its owner's step: never a kinematic body, never a
      node moved by its transform.
    - **Both faces collide.** Every cell and part shape is written with `backface_collision` on.
      The engine's trimesh is otherwise single-sided: a ray or a sweep from behind a face passes
      through (spike Q7; probes). A floor seen from a pit below, the underside of a bridge the
      party walks under, a parapet built as one face: each would let a stone or a line of sight
      through (Alternative 8). Measured with it on: a ray from below a floor hits with
      normal (0, -1, 0), and a 0.4 by 1.8 m cylinder cast up stops where it touches (0.3662 safe,
      0.3667 unsafe). Not measured: edge removal with back faces on (ADR-0010).
    - **Ground kinds.** The builder has `ground(kind)`, the kind under every collision triangle
      built after it (stone, earth, wood, water and so on: rule 25's last row; the list is
      `assets/data/world/world_ground_kinds.json`, ADR-0010's). An unknown kind fails the bake.
      Ground the party cannot stand is painted with a `cannot_stand` kind; there is no marker
      volume. A part face of a `cannot_stand` or `wade` kind fails the bake: a moving floor is
      plain ground. The bake orders each chunk's and part's collision triangles by kind and writes a
      table of face ranges (`ground_kinds`, `ground_face_ends`). A ray's `face_index` then gives the
      kind. Measured: `face_index` is -1 under Jolt unless the project setting
      `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` is on; with it on, 128 of 128
      rays gave the right index, from both sides, after a save and load. Its cost is not measured.
    - **A probe per cell.** For every cell with collision the bake writes a probe: start, unit
      direction, length and expected hit. Chosen thus: take the cell's collision triangles in
      output order; start 1 m out from a triangle's middle along its normal and cast back 2 m
      against the whole place (every cell, every part at rest); the first triangle whose ray hits
      that same triangle first, at least 0.05 m inside its edges, and whose backward ray from the
      middle to the start hits nothing, gives the probe. A cell with collision and no such triangle
      fails the bake. The loader casts the probe with every part's body in `exclude`; it passes
      only if the hit body is one of the cell's chunks, within 0.01 m of the expected point. A cell without
      collision has no probe; what it is to the loader is ADR-0008's.
    - **The bake's own rays.** The bake runs with `-s`, Jolt set explicitly, physics on the main
      thread and `--fixed-fps 60`, and adds its bodies from its first `_process` call or later,
      where a ray hits them in the same call (spike Q6). It casts one ray at a known triangle
      before baking and fails if it misses, and names the physics engine in its report. Rays cast
      against a `TriangleMesh` instead need none of this.

15. **Navigation is baked per body-size class.** For each cell and each class the game names,
    the bake writes one navigation mesh from the cell's ground builder triangles.
    - **What the bake is told.** A list of `NavClass` (name, `agent_radius`, `agent_height`,
      `agent_max_climb`, `agent_max_slope`) and one navigation `cell_size` and `cell_height`, all
      from ADR-0010's data (`assets/data/world/world_nav_classes.json`: four classes, radius and
      height whole multiples of 0.125). The engine rounds `agent_max_climb` down and `border_size` up to whole
      steps, with a warning (measured, at `cell_size` 0.1, a figure not exact in binary). So
      `cell_size` and `cell_height` must be exact binary fractions (0.125 or 0.25), and the bake
      fails on a figure that is not a whole number of steps within 1e-6 of a step. With 0.125 no
      warning was given (measured).
    - **Classes.** Creature behaviour rules 1 and 23 and the roster's Body row (radius 0.1 to 3 m,
      height 0.3 to 8 m) say a creature paths over ground walkable for a body of its size; none
      fixes classes, a creature's slope limit or which class a creature uses. Those are ADR-0010's.
    - **At a cell border.** Each cell's mesh for a class is baked from its own ground and its
      neighbours' ground within a border of the class's `agent_radius` plus one `cell_size`, at
      least: `filter_baking_aabb` is the square grown by that border, and `border_size` is the
      border. Measured on a flat floor at that smallest border: the mesh reaches the square's edge
      where ground goes on, and stops `agent_radius` short of a real edge. Baked alone it stops
      `agent_radius` short of every border, so a class of radius r loses a band r wide each side
      of every border if this rule is broken. Not measured: two cells joined on one map, slopes and
      steps across a border.
    - **Walkable floor has collision.** For every class, a ray down from 0.25 m above the centre
      of each navigation polygon, and of each vertex moved 0.05 m toward it, must hit a chunk of
      that cell or a neighbour within 0.5 m below; a miss fails the bake, naming the cell, the
      class and the map square (ADR-0008's ask).
    - Parts are left out of navigation; a closed door is a blocked step (architecture § 6.7).
      Navigation links are system 3's and are not baked here.
    - **Rule 25, reported.** The bake also bakes, for its report only, one mesh with `agent_radius`
      0.5 m (half rule 25's 1.0 m passage), `agent_height` 2.0 m, `agent_max_climb` 0.375 m
      (`step_height` 0.4 m rounded down to the 0.125 step, so it errs strict) and `agent_max_slope`
      40° (`max_slope`), and reports every walkable floor it leaves out. A warning to whoever lays
      out the place, never a failure, never written to the cells. Of Movement's AC-27 the report
      lists, from that mesh: passages under 1.0 by 2.0 m, risers over 0.4 m, slopes over 40°; from
      the parts: a ridden top that holds no 1.6 m disc; from Decision 14: walkable faces with no
      kind; and walkable edges with walkable ground across within 3.5 m (4.5 m from a part) not
      more than `step_height` higher, as gap candidates. An arrival not on a chunk (on a part),
      on a `cannot_stand` or `wade` kind, or without room for a 0.4 by 1.8 m cylinder fails the
      bake. Which passages and gaps are meant, and so the empty list AC-27 asks, is a person's.

### Asks of other records

| Record | Ask |
|---|---|
| ADR-0002 | Decision 12: own the opening-distance sharing rule, the open air resolved last by `room_at()`, its distances less `room_box_slack`; Decision 6: "every mesh the bake makes casts no shadow" means cells and baked parts; ask row 10: name ADR-0014. Its rows 12 and 13 are taken (Decisions 6 and 13). Added 2026-12-14 (Decision 6 revision): Decision 7's sun call reads `sun_keep` from `CUSTOM1` and uses it in place of `shadow_keep` in the `cut` term only (0 read as `shadow_keep`); the patch and the dynamic branch keep `shadow_keep`; "never darker than the shadow tone" becomes never below the smaller of the two at the point (exactly `sun_keep` at s 1, `shadow_keep` at s 0); row 12's "within 0.02 on sunlit open ground" is met per corner; Criterion 25 gains a frame whose corners carry a `sun_keep` other than `shadow_keep` |
| ADR-0010 | Navigation `cell_size` and `cell_height`; Decision 7: the bed under deep water is also left out of navigation (Decision 14 here); confirm that a seam between chunks never stops a sweep; confirm the sweep's normals and edge removal with back faces on; confirm the border rule with two cells joined on one map |
| ADR-0008 | Use each cell's probe as the readiness check; say what a cell without collision is; far versions of cells and streaming. Its ask of this record (collision in chunks, `CellChunk`): met, Decision 14 |
| ADR-0014 | None of its own asks are open: (a) to (d) are taken: Decisions 6 and 14, `CellChunk.face_light`, `PlaceManifest.shade_light`. Added 2026-12-14 (Decision 6 revision): Decision 4's form term should floor a figure's sun side at the `sun_keep` of the ground under its feet, not the place's `shadow_keep`, so its dark side sits near the baked shade around it. When the figure shader is built, ADR-0014 says whether it wants a per-corner `sun_keep` written beside `face_light` (12 bytes a face more); this record writes it on that ask |
| ADR-0013 | None. Its ask is taken: Decision 7's placement checks and report |
| Architecture § 6.6 | Run Boot's behaviour check with `backface_collision` on, the configuration the game uses; add `enable_ray_cast_face_index` to the physics settings Boot checks. § 10.3's ground kinds and room sounds are now in the manifest (Decisions 12 and 14) |

### What the owner can do in the editor, and what survives a rebake

You open `assets/places/<place>/layout.tscn` in Godot. The baked place is drawn under your marks
as a preview; it is never saved into your file.

- **Move** any mark by dragging it. A placement (a creature, a shrine, a chest) is set down on
  the first ground below it within 3 m. If it should hang on a wall, sit on a ledge or float,
  untick **snap** on the mark and it stays exactly where you put it.
- **Add** a mark by copying one (keep its kind, give it a new id) or by the marking mode in the
  game and **Apply marks**. **Delete** one by deleting it, then mark its id `retired` in
  `ids.txt` (the bake tells you if you forget).
- **Write** a note on a note mark, or in a mark's description. Not as a `;` line in the file.
- **Change** a knob (how high, how wide) in the inspector on the layout's root.
- **Bake** with the button **Bake this place** on the root, or the one command in Decision 4.
  The bake writes a report; read its list of moved marks and notes.

What survives a rebake: every mark where you left it (a snapped one is set down, never moved
sideways, and the report names any moved more than 0.25 m); every id; every note. What does not:
nothing you did by hand is lost, but the shape of ground and walls comes from the script, so a
mark over ground that the script has moved is set on the new ground, or the bake stops and names
it. You cannot sculpt; you place, point and ask.

### Architecture Diagram

```
 the owner                                the team
    |  editor (preview, Bake, Apply marks)   |  writes
    v  marking mode / map                    v
assets/places/<name>/layout.tscn      tools/places/<name>/place.gd
 (PlaceLayoutRoot, PlaceMark,          (rooms, openings, ground kinds,
  PlaceLine, knobs)  ids.txt            terrain, walls, parts)
                        \        |         /
                         v       v        v
           tools/bake_place.gd (godot --headless -s, Jolt, --fixed-fps 60)
             id check; weld; cut at cells; rooms, layers, room check;
             cuts near openings; light over the whole place; splits for s;
             haze colour; snap marks; collision, probes, navigation per class
                                  |
                                  v
           assets/baked/<name>/   (build output, not committed)
             <cell>/cell.scn collision_<n>.res nav_<class>.res
             parts/<file>.scn parts/<file>.shape.res  manifest.res  map  report
                                  |
                                  v
           the game: cells, parts, placements; one static body per chunk and per part;
                     a probe ray per cell
```

### Key Interfaces

The names and types are the shape of the work. Enums live inside classes.

```gdscript
## The one method a place script implements.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void

class_name PlaceLayout extends RefCounted       # reads a layout; the bake's only way in
func anchor(name: StringName) -> Transform3D
func line(name: StringName) -> PackedVector3Array
func knob(name: StringName) -> float
func mark_id(name: StringName) -> String        # a mark's id; fails by name if it has none
func placements() -> Array[Placement]
func notes() -> Array[Note]

# --- the layout's own nodes (editor and bake) ---
@tool class_name PlaceLayoutRoot extends Node3D
@export var place_name: StringName
@export var place_seed: int
@export var knobs: Array[PlaceKnob]
@export var show_preview: bool = true
@export_tool_button("Bake this place") var bake_action: Callable = bake_place
@export_tool_button("Apply marks") var apply_action: Callable = apply_marks

class_name PlaceKnob extends Resource
@export var name: StringName
@export var value: float
@export var min_value: float
@export var max_value: float

@tool class_name PlaceMark extends Marker3D     # its node name is the name anchor() takes
enum Role { ANCHOR, PLACEMENT, NOTE }
@export var role: Role = Role.PLACEMENT
@export var id: String                          # required for placements and anchors used by
                                                # mark_id(); "" for notes and plain anchors
@export var kind: StringName
@export var settings: Dictionary                # the kind's own settings, plain values only
@export_multiline var note: String
@export var snap: bool = true                   # set false on creation for ANCHOR and NOTE

@tool class_name PlaceLine extends Path3D       # its node name is the name line() takes

# --- the builder (bake only) ---
class_name PlaceBuilder extends RefCounted
# The prototype Soup's calls (quad, wall, lump, tube_path, card, sprite and the rest),
# typed and documented, each naming the shader that draws what it makes.
func seed_for(name: StringName) -> int
func room(name: StringName, boxes: Array[AABB] = [], haze_colour: Color = Color(0, 0, 0, 0),
		open_air: bool = false, sound: StringName = &"") -> void   # alpha 0: the place's colour
func opening(room_a: StringName, room_b: StringName, rect: OpeningRect, door: String = "") -> void
func ground(kind: StringName) -> void
func part(id: String, kind: StringName, shades: bool = false, travels: bool = false) -> void
func end_part() -> void

class_name OpeningRect extends RefCounted   # unit normal into room_a; unit axes in the plane
var centre: Vector3; var normal: Vector3; var axis_u: Vector3; var axis_v: Vector3
var half_u: float; var half_v: float

class_name HazeFade extends RefCounted
static func colour_at(point: Vector3, room: int, rooms: Array[RoomInfo],
		openings: Array[OpeningInfo], haze_blend: float, haze_blend_side: float,
		place_colour: Color) -> Color
```

What the bake writes and the game reads. Each line is a `Resource` class; every field is an
`@export var` of the type given.

| Class | Fields |
|---|---|
| `PlaceManifest` | `engine_version: String`, `tool_version: String`, `source_hashes: PackedStringArray` (SHA-256 hex of layout, script, `ids.txt`, in that order), `sun_direction: Vector3` (unit, toward the sun), `shadow_keep: Color`, `shade_light: Color` (both Decision 6), `haze: HazeFigures`, `haze_colour: Color` (the place's), `rooms: Array[RoomInfo]` (index = room number), `openings: Array[OpeningInfo]`, `cells: Array[PlaceCell]`, `nav_classes: Array[NavClass]` (a copy of `world_nav_classes.json`, the source, checked against it at Boot, ADR-0008 Decision 11), `fall_out_height: float` (the lowest collision vertex less `fall_out_margin`, bake data, 5 m to start; Movement rule 17), `parts: Array[PlacePart]`, `id_list: Array[IdEntry]` (every line of `ids.txt`), `ids_present: Array[IdEntry]` (every mark and part id, duplicates kept), `placements: Array[Placement]` (snapped) |
| `IdEntry` | `id: String`, `status: StringName` (`&"live"`, `&"retired"`; `&""` in `ids_present`), `kind: StringName` |
| `HazeFigures` | `reach: float`, `curve: float`, `most: float`, `tone_span: Vector2`, `near_colour: Color`, `far_colour: Color`: the global shader values of ADR-0002 Decision 9, named after the look test's `env_haze`, renamed only with ADR-0002 |
| `RoomInfo` | `name: StringName`, `layer: int` (2 to 19), `boxes: Array[AABB]`, `open_air: bool`, `own_haze: bool`, `haze_colour: Color`, `sound: StringName` (`&""` when none) |
| `OpeningInfo` | `room_a: int`, `room_b: int`, `centre`, `normal`, `axis_u`, `axis_v: Vector3`, `half_u`, `half_v: float`, `door: String` |
| `CellRooms` | `single_room: int` (-1 when shared), `boxes: Array[AABB]`, `box_rooms`, `column_starts`, `column_boxes: PackedInt32Array`, `column_origin: Vector2`, `column_count: Vector2i` |
| `CellProbe` | `from: Vector3`, `direction: Vector3`, `length: float`, `expected_hit: Vector3` |
| `NavClass` | `name: StringName`, `agent_radius`, `agent_height`, `agent_max_climb`, `agent_max_slope: float` (degrees) |
| `PlaceCell` | `cell_id: String` (`"<x>_<z>"`), `square: Rect2` (x and z), `bounds: AABB` (the square, with the heights it holds), `scene_path: String`, `chunks: Array[CellChunk]` (empty when no collision), `nav_paths: PackedStringArray` (one per `nav_classes`, same order), `rooms: CellRooms`, `probe: CellProbe` (null when no collision; may hit any chunk) |
| `CellChunk` | `path: String` (`<cell>/collision_<n>.res`), `triangle_count: int`, `ground_kinds: Array[StringName]`, `ground_face_ends: PackedInt32Array` (one past each kind's last face, within this chunk), `face_light: PackedByteArray` (12 bytes a face; empty when `body_only`), `body_only: bool` (layer 3 when true, else layer 1) |
| `PlacePart` | `enum Style { MOVER, BAKED }`; `id: StringName`, `kind: StringName`, `style: Style`, `travels: bool`, `rest_transform: Transform3D`, `start_room: int`, `scene_path`, `shape_path: String`, `ground_kinds: Array[StringName]`, `ground_face_ends: PackedInt32Array` |
| `Placement` | `id: String`, `kind: StringName`, `transform: Transform3D` (snapped; position and facing), `data: Dictionary`, `arrival: bool` (true for kind `&"arrival"`: ADR-0008 finds it by id with no cell loaded) |

**Part ids the CI check accepts.** The first argument of `part(` must be one of:
- a string literal: `part("gorge/lift/east", ...)`;
- a mark's id plus a literal: `part(layout.mark_id(&"east_lift") + "/cage", ...)`, where the
  mark `east_lift` carries an id (`"gorge/lift/east"`, so the part is `"gorge/lift/east/cage"`),
  the argument of `mark_id` is a `&"..."` or `"..."` literal and the suffix is a `"..."` literal
  starting with `/`.

The check reads the text of `tools/places/**/*.gd` and fails on anything else in that position,
a variable, `%` or `str()` included.

The loader's body for a cell or a part (measured with the transform set before and after the
body enters the space):

```gdscript
var body := PhysicsServer3D.body_create()
PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
PhysicsServer3D.body_add_shape(body, shape.get_rid())      # the shape before the space
PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, transform)
PhysicsServer3D.body_set_space(body, space)
```

### Implementation Guidelines

- A place script **must not** hold a position for anything in its layout, and **must** take every
  random number from `seed_for`. The bake **must** be deterministic (keyed seeds, no frame time, no
  file order, rooms coloured in declared order).
- The bake **must never** write a layout. Notes that must survive **must** be marks or
  `editor_description`.
- A cell scene **must** carry no script, physics body, texture, engine light or node to build.
- Collision and navigation **must** come from the builder triangles (welded, cut at cell borders),
  never from a saved mesh or from triangles cut for the haze or for `s`. Every cut **must** be per
  edge, its new vertex from the edge's ends in vertex-table order, after welding.
- A placement id **must never** be reused or changed; a part's id **must** be in a form the CI check
  accepts.
- The bake **must** print its report and end with a failing exit code on any error; `bake_all.gd`
  **must** stop a bake past its time limit (a failed headless script keeps running).
- Rays through the physics server **must** run under Jolt, main thread, `--fixed-fps 60`, bodies
  added while the tree runs, one known ray checked first, the engine named in the report.
- A cell's shaders **must** be warmed before it is shown (ADR-0002).
- Cell meshes and baked parts **must** be written with shadow casting off, mover parts with it on.
  Every surface **must** name its shader; grounded meshes **must** carry normals and `CUSTOM0` as
  RGBA float, and **must** hold `sun_share_edge` and `haze_fade_edge` where Decisions 6 and 13 say.
- The bake and `haze_colour_at()` **must** call one `HazeFade.colour_at()`; the room check **must**
  call the game's own `room_at` code.
- What the loader sets (sun, `shadow_keep`, haze, rooms, openings) **must** come from the manifest.
- The bake **must never** put an engine light into a cell.
- A part **must** have one style, and **must** be `travels = true` if it moves between rooms. Its
  body **must** be a server static body moved only with `body_set_state`.
- Every baked `ConcavePolygonShape3D` **must** have `backface_collision` on; the bake **must not**
  add collision triangles that are not in the picture.

## Alternatives Considered

### Alternative 1: Places written only as scripts (this record's first form)
Positions as numbers in the script. One source, least to build; but the owner cannot move or
place anything, and one random stream reshuffles the place on any change. **Rejected**: the
owner's objection of 2026-12-12, which is right.

### Alternative 2: Hand-made scenes in the Godot editor
Direct, the engine's own tools; but the agents cannot work the editor, so the owner would model
thirty places alone, the vertex light would still need a tool, and the look comes from the
script's control of every vertex. **Rejected** for the shapes; **adopted** for the layout.

### Alternative 3: Build every place at run time, as the look test does
No tool and no saved files; but 12 s per place measured. **Rejected**: fails the load time by
two orders of magnitude.

### Alternative 4: A modular kit of hand-modelled pieces
Cheap and consistent; but it needs an art source that does not exist, repeats read as repeats,
and a kit cannot grow walls out of the rock. **Rejected** for ground and masonry; kept for props
(doors, chests, banners, statues) placed through placements.

### Alternative 5: Godot's own lightmap baking
Built in, with bounce light; but it needs atlases and an editor bake, and the look is vertex
light drawn through the project's grounded and plain shaders (ADR-0002). **Rejected**; revisit if
a place needs bounce the vertex bake cannot give.

### Alternative 6: Rooms guessed from the geometry
Nothing to declare; but open places have no clear inside, and a guess that changes when a wall
moves changes layers and haze across the place. **Rejected**: ADR-0002 asks for declared rooms.

### Alternative 7: Parts' collision only in the game's own registry
Two kinds of query for one world, where a server static body is measured to be seen in the same
call. **Rejected** by architecture § 6.6, which keeps our own queries as its fallback.

### Alternative 8: Closed collision meshes instead of `backface_collision`
Needs triangles not in the picture; impossible at a cell's border. **Rejected** (Decision 14).

### Alternative 9: Cells owned by a triangle's middle (the fourth form before review)
A large triangle reaches into the next square; a loaded cell beside an unloaded one has holes
the game believes are ground. **Rejected** (Decision 6, step 3).

## Consequences

### Positive
- The owner moves, adds, removes and annotates by hand, in the editor or from inside the game,
  and bakes with one button; a spot they set is kept, or the report says why it moved.
- A place is still text: both sources and the id list are reviewable and diffable.
- The picture, the collision and the navigation cannot disagree, cell by cell.
- Placements and parts with stable ids and kinds give saving something to hold on to; the
  manifest lets a save be reconciled with places not loaded.
- Every cell proves it answers queries before anything walks on it; a mover and its floor always
  agree on their room.

### Negative
- The owner still cannot sculpt. What the owner does by hand is place and point.
- More to build: a builder, the bake, the layout's node classes and `@tool` root with its preview
  and buttons, the marking mode, the map, Apply marks, rooms and their colouring, the haze cuts,
  the probe, navigation per class. Milestone 2 carries them.
- Every place script declares rooms and openings, an outdoor place its open air at least.
- **Layers for a region.** With the sharing rule of Decision 12, a region of N one-room buildings
  whose doors open on the open air needs 1 layer for the open air plus the colours of the
  too-near graph among the buildings, plus what inner rooms add. Two buildings are too near when
  either one's door is closer than 2R to the other's boxes, or their boxes closer than R.
  Buildings spread so that no door is within 2R of another building share one layer: 2 layers in
  all. Buildings on a close grid, each too near only its eight neighbours, need 4 colours: 5
  layers (worked, and the fixture of Validation Criteria). Houses of k rooms each on such a grid
  need at most about 1 + 4k (a worked bound). Under ADR-0002's earlier rule every building with a
  door outside needed its own layer: N + 1, so 17 buildings at most.
- Using the editor needs the project and Godot on the owner's machine, and a way for the changed
  file to come back. Neither has been tried.
- A fresh checkout must bake before it can run.

### Neutral
- Baked scenes are ordinary Godot scenes and open in the editor for inspection.
- Things a place cannot do by design: felled trees, ground that collapses, light that changes
  with the hour. The art bible's fixed light agrees.

## Risks
- **The owner does not take to the editor, or the round trip is clumsy.** Mitigation: the marking
  mode and the map need no editor; marks are plain text that can be pasted into a conversation.
- **A snapped mark lands on the wrong surface.** Mitigation: first up-facing surface within 3 m only, from 0.25 m above,
  `snap` off for such marks, moves over 0.25 m reported.
- **Size** (21.4 MB for the gorge with textures inside; 12 more bytes a vertex). Mitigation:
  textures held once; packing and RGBA half by the picture test.
- **The whole bake may not run headless.** Mitigation: verification item 1 first; light rays
  against a `TriangleMesh` need no physics server.
- **Two machines bake different light; light steps or vertices round apart at borders.**
  Mitigation: keyed seeds; mesh data compared, not files; one vertex table; items 4, 6 and 7.
- **Streaming hitches.** Mitigation: ADR-0008, measured on a real card first.
- **The baked folder left out of an export.** Checked with the first export in Milestone 1.
- **Navigation at borders.** Broken, the rule loses a band as wide as the class's radius, up to
  3 m. Mitigation: the measured border rule; item 5.
- **More than 18 layers** in a dense town of many-roomed houses (Consequences). The bake fails
  it. Mitigation: spread doors, merge rooms, or split the place.
- **Draw calls grow with rooms and border cuts.** Counted per cell by the report.
- **A travelling baked part** keeps its shade where it was baked while its layer follows it
  (ADR-0002 rows 5 and 9). If that reads wrong, it is made a mover.
- **Jolt's face index setting** costs memory and query time not yet measured (Verification
  Required 11, Migration step 1, ADR-0010's author). Mitigation: ground kinds by our own per-cell
  table instead (ADR-0010).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| design/art/art-bible.md | The place owns the light | Light baked over the whole place; every surface names its shader (Decision 6) |
| game-flow.md | Loading blocks the world until a place is ready | Cells are the unit of loading; each proves it answers (Decision 14) |
| party-movement-and-camera.md, rule 1 (R96) | The party's body: a cylinder, `body_radius` 0.4 m, `body_height` 1.8 m | Collision of the visible triangles, both faces, in the engine's space (Decision 14) |
| party-movement-and-camera.md, rule 25 | Passages at least 1.0 m wide, 2.0 m high; risers at most `step_height` 0.4 m; slopes at most `max_slope` 40°; the ground underfoot named | Floors such a body cannot reach are reported (Decision 15); ground kinds per triangle (Decision 14) |
| party-movement-and-camera.md; hits-damage-and-defence.md | Ground, falls by height, lifts ridden | Collision from the visible triangles; a lift is a part with its own body and id (Decisions 8, 14) |
| creature-behaviour.md, rules 1 and 23 | Cylinders, pathing over ground walkable for their size; no climbing, no drop off higher than `creature_step` 0.4 m | One navigation mesh per class per cell, with the border rule (Decision 15) |
| creature-roster-and-threat-reading.md, Body row | Radius 0.1 to 3 m, height 0.3 to 8 m | Any class in that range (Decision 15) |
| systems-index.md, systems 26 and 27 | Identity survives an edit of the world | Ids with kinds, listed, checked, in the manifest (Decision 9) |
| game-concept.md, Milestone 4 | A lift, a far-side gate, shortcuts | Parts, each its own collision body (Decisions 8, 14) |
| party-movement-and-camera.md, the world's measure (TR-movement-017) | Checked on a built place: passages, risers, slopes, platforms of 1.6 m, gaps, arrival points on still ground, every walkable face named | Decision 15: the bake's report lists each of them, and an arrival point off a chunk fails the bake. Which passages and gaps are meant is a person's to say; first run on the combat room (Movement AC-27) |
| party-movement-and-camera.md, rule 17 (TR-movement-022); creature-behaviour.md, rule 37 (TR-behaviour-014) | Each area's data marks its lowest point and the ground the party cannot stand | Decision 14: such ground is painted with a `cannot_stand` kind; Key Interfaces: the manifest's `fall_out_height`, the lowest collision vertex less `fall_out_margin` |
| creature-roster-and-threat-reading.md, rules 20 and 21 (TR-roster-016) | A barring kind only where the clear way fits it; a rank 4 or 5 kind seen clearly from `read_range` on every approach | Decision 7: both are placement checks of the bake, run on a built place with its creature placements |

## Performance Implications
- **CPU**: building happens in the tool. At load, one static body per chunk and per part, one
  probe ray per cell (about 1.5 µs, spike Q8; measured).
- **Size**: no budget here; Milestone 2 sets one. `CUSTOM0` as RGBA float is 16 bytes a vertex
  against 4 for `s` alone: 12 more (measured; ADR-0002 states the same), about 1.2 MB more per
  100,000 vertices before packing (worked); RGBA half would be 4 more (measured). Navigation
  grows with the class count (worked).
- **Cuts near openings** (guessed): a 1 by 2 m door with 4 m reaches puts about 100 to 150 square
  metres in its zone on the darker side; at 0.7 m edges, about 4 triangles a square metre, so 400
  to 600 more triangles an opening, 20,000 to 30,000 for fifty, against 98,382 for the gorge.
- **Cuts at cell borders** (worked): one row of cut triangles a border; small. Counted.
- **Load Time**: 34 to 37 ms for the gorge as one file, no collision (software GL).
- **Draw calls**: one mesh per room and shader in a cell, up to 21 times its rooms (a bound).
- **Bake Time**: 11 to 12 s for the gorge before the new steps; reported per place.
- **Network**: not applicable.

## Migration Plan

`soup.gd` and `gorge.gd` are rewritten to production standards under `tools/` in Milestone 2.
Order of proof:

1. the headless bake: weld, cut at cells, light over the whole place, the two-cell seam test; the
   face index setting's memory and query time on the gorge, measured by ADR-0010's author;
2. the layout's node classes and `@tool` root with its preview and Bake button, the map and the
   marking mode, with the gorge's landmarks on anchors; the owner's loop on the owner's machine;
3. shared materials, the manifest and the id check;
4. rooms, openings, layers, the room check and the haze colour, on the first place with a covered
   part;
5. one part (a lift), with its static body and id;
6. a cell loaded on a thread with its collision and probe, on a real graphics card;
7. navigation per class across a cell border;
8. size and packing.

**Rollback plan**: if baking on every checkout proves unreliable, bake once per release and keep
the baked cells with the release's files; that needs a store outside the repository (no Git LFS).

## Validation Criteria
- **The owner's loop, on the owner's own machine.** The owner opens a layout in the editor, sees
  the preview, moves a landmark, adds a placement by the marking mode and Apply marks, presses
  Bake this place, and sees both in the next run; the saved layout holds no preview node. Then the
  same with the terminal command. Not run yet.
- A placement with `snap` on and 1.5 m above a floor is set on it; with `snap` off it stays where
  it was; the report names the first; a placement sunk 0.1 m into a bridge deck is set on the
  deck's top, not under it; a placement with nothing within 3 m below fails the bake by name; the
  layout file is byte-identical before and after a bake.
- A placement made by Apply marks gets `<place_name>/<kind>/<name>`, takes `_2` when the name is
  already retired, and is listed `live` in `ids.txt`.
- A mark moved changes only the views that see it; the same sources baked twice match exactly
  (mesh data, layers, manifest).
- The gorge, made through the real tool, matches the kept views (mean difference under 2 in 255);
  baked as one piece and as two cells it shows no step in light at the border.
- **Cells.** On a fixture of one 100 m triangle across four squares, each cell's collision lies
  inside its square; with only one cell loaded, `ground_at` over its whole square finds ground; no
  border edge has a vertex on one side that the other lacks. With `collision_chunk_max` 100, a
  cell of 1,000 collision triangles gives chunks of at most 100 that hold each triangle once, and
  the bake fails a fixture chunk over the cap.
- A cell loads without dropping a frame when loaded on a thread (on the reference machine, once
  named, against its frame budget).
- A fall from the bridge deck costs what the visible height says.
- A placement id survives a moved mark, a changed script and a re-bake. The bake fails, naming the
  id, on each of Decision 9's eight faults, one fixture each. The CI check passes both accepted
  `part(` forms and fails a variable, a `%` format and a `str()` call.
- **Shadows.** In a baked place no cell mesh and no baked-style part casts; a test mover on the
  bridge deck changes no pixel where `s` is 0 under it and darkens the sunlit deck (ADR-0002,
  Criterion 4); a mover-style part's shadow moves with it and leaves no shade behind.
- Every surface names a shader of ADR-0002's table; grounded meshes have normals; the longest edge
  across which `s` changes is no more than `sun_share_edge`.
- **Weld.** Two corners from separate builder calls 3e-5 m apart at x = 1000 m are one vertex;
  a vertex that close to an edge there splits it.
- **Rooms.** The bake fails a lit triangle built with no room. On a fixture with a floor built
  under room A inside room B's box, the bake fails naming the call and both rooms; a wall built
  once from each side passes; a floor whose middle is in A but which runs 2 m past A's boxes is
  reported, naming the call and the vertex.
- **Layers, region fixture.** Twenty houses, each one room with boxes 10 by 10 by 4 m, centres on
  a 20 m grid of 5 columns by 4 rows, declared row by row; each with one door 1 m by 2 m in the
  middle of its south wall, opening on one open-air room whose single box covers the region;
  `room_light_reach_max` R = 10 m. Each house is too near its eight neighbours and no other; the
  bake reports 5 layers. The same fixture with R = 50 m makes every pair too near and must fail
  with 21 layers needed.
- **Haze**, a headless unit test in `tests/unit/places/`: every vertex's `CUSTOM0.gba` equals
  `HazeFade.colour_at()` there; no edge beside or above an opening within reach is longer than
  `haze_fade_edge`; ADR-0002's Criterion 21 (d) passes on the bake's triangles.
- A travelling part's vertices carry 0 in `CUSTOM0.gba`, its surfaces use the instance-uniform
  variant, and the manifest names its starting room.
- **Parts**, headless: a part's shape made a server static body is hit by rays from six sides in
  the same call, each `rid` gives the part's id through the table, and after `body_set_state` a
  ray hits it at its new place in the same call. A simpler shape 0.05 m too small fails the bake.
- **Both faces**, headless: every shape the bake writes, loaded back, has `backface_collision` on;
  on a fixture of a floor, a wall built as one face and a bridge deck with no underside, a ray and
  a 0.4 by 1.8 m cylinder cast from behind each face are stopped, the normal toward the caster.
  With the flag off the same test fails.
- **Ground kinds**, headless, with the face index setting on: a ray at each kind's floor in a cell
  gives that kind through the face table.
- **Probes**, headless: every probe hits its cell's own body within 0.01 m; with the cell's body
  left out the check fails; with a part moved across the probe's path it still passes.
- **Navigation**: per class, where ground goes on, each cell's mesh reaches its square's edge
  within one `cell_size`; a path is found across the border on one map (not measured yet); a class
  figure that is not a whole number of steps fails the bake.
- The `CUSTOM0` format and the packing flags pass ADR-0002's Criterion 20.
- **Asks of later records**, headless fixtures: a shelving pool gives `deep_water` faces, layer 3
  walls on the `wade_depth` line and no navigation over the deep part; under a deck 0.5 m above it
  the wall ends 0.01 m below the deck's lowest face, beside it 2 m above the surface; an unknown ground kind, an
  open bound and 25 creature placements each fail the bake; every `face_light` corner equals its
  picture vertex; at every sunlit grounded corner `sun_keep` leaves a full shadow at the corner's
  own sky part, never darker and within 1/255 in the shader's light space, on flat and on tilted
  open ground alike (revised 2026-12-14); on `gate_court` a mover's full shadow lands within 4 in
  255 of a wall's baked shadow on the same paving beside it, never darker.

## Related
- `prototypes/look-test-room/README.md` (findings 28 and 29); `prototypes/world-query-spike/` and
  its report; `prototypes/adr-0001-probes/README.md`
- `design/art/art-bible.md`; `design/gdd/systems-index.md` (systems 3, 26, 27, 47)
- `design/gdd/party-movement-and-camera.md` (rules 1 and 25); `design/gdd/creature-behaviour.md`
  (rules 1 and 23); `design/gdd/creature-roster-and-threat-reading.md` (Body row);
  `design/gdd/reviews/cross-document-rulings-2026-12-12.md` (R96); `design/registry/entities.yaml`
- `docs/architecture/adr-0002-rendering-path.md` (this record depends on it);
  `docs/architecture/adr-0003-what-a-save-can-identify.md` (depends on this record);
  `docs/architecture/architecture.md` § 6.6, § 6.7, § 10, § 14.1, § 15

## What this record answers

### ADR-0002, "What this record asks of ADR-0001"

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | Grounded shaded, plain unshaded | Constraints; Alternative 5 | Met |
| 2 | The sun's direction always in the manifest | Decisions 6, 7 | Met |
| 3 | `room()`, `opening()`, one room a mesh, 18 layers | Decisions 6, 7, 12 | Met, with the open air resolved last and the rule ADR-0002 is restating |
| 4 | Room boxes, overlap warning, room extents per cell | Decision 12 | Met |
| 5 | Parts take their room's layer | Decision 8 | Met |
| 6 | No change for the shade patch | Decision 6 | Met |
| 7 | Sprites grounded and wound toward the eye | Decision 6 | Met |
| 8 | Normals; packing by the picture test | Decision 6 | Met; verification pending (its Criterion 20) |
| 9 | Haze colour per vertex, openings, cuts, one function, travelling parts | Decisions 6, 8, 12, 13 | Met; verification pending (its Criterion 21) |
| 10 | What a figure is lit by | Asks of other records | Not met: ADR-0014's (architecture § 15) |
| 11 | Fires baked; no engine light in a cell | Decision 6 | Met |

### ADR-0003, "What this record asks of ADR-0001"

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | `ids.txt` gives status and kind for every id ever used | Decision 9 | Met |
| 2 | Four more bake failures | Decision 9 | Met |
| 3 | Place names: one segment, no `/` or `#`, never `game`; renamed only with a format step | Decision 9 | Met |
| 4 | `part(id, kind, shades := false)`; mover and baked are "styles" | Decision 8; Key Interfaces | Met; `travels` added for ADR-0002 row 9 |
| 5 | A part id is a literal or a mark's id plus a literal suffix; a CI check | Decision 8; Key Interfaces (`mark_id`, the accepted forms) | Met |
| 6 | Each `part()` id counted as present, with its kind | Decision 9 | Met |
| 7 | The manifest holds the id list and the ids present, with kinds | Decision 7; `PlaceManifest`, `IdEntry` (duplicates kept) | Met |
| 8 | Apply marks and the marking mode write `<place_name>/<kind>/<name>` and list it `live` | Decision 4 | Met, with the name's source and a free suffix stated |
| 9 | Notes that must survive are marks or `editor_description` | Decision 2 | Met |
| 10 | An id is changed only by retiring it with a format step | Decision 9 | Met |
| 11 | A puzzle's id is a placed id of kind `puzzle`, listed and counted present; `puzzle(` checked as `part(` is (asked 2026-12-14) | Amendment 2026-12-14 (c) | Met (amendment (c)) |

### The master architecture (§ 14.1's row for ADR-0001)

| # | The ask | Where | Answer |
|---|---|---|---|
| 1 | Navigation per body-size class, border risk per class | Decision 15 | Met in part: the classes are ADR-0010's; no design document fixes them |
| 2 | Parts as static bodies of their own, full shape, id recoverable | Decisions 8, 14 | Met (id from the ray's `rid` through the `MoverRegistry`) |
| 3 | A probe point per cell | Decisions 7, 14 | Met |
| 4 | Single-sided trimeshes | Decision 14 | Met: `backface_collision` on, measured |
| 5 | Carry ADR-0002's and ADR-0003's asks | The tables above | Met |

## What this record assumes of systems 3, 26 and 27

None of the three has a design document yet. This record builds on the following, and says what
changes here if that document decides otherwise.

| System | Assumed | Rests on it | If its document decides otherwise |
|---|---|---|---|
| 3 World structure | A fixed set of named places, baked offline, joined by passages (the owner, 2026-12-08) | 1, 7, 9 to 11 | Places made at run time: Decisions 7 and 11 revised |
| 3 | Square cells are the unit of loading; which and when is 3's and ADR-0008's | 6, 7, 14 | Whole places as the unit: cells stay the unit of output; probes run at the place's load |
| 3 | One sun, haze and set of rooms per place; no room or opening spans two places | 7, 12, 13 | Two places drawn together: the far one's light is 45's and ADR-0008's; a cross-place opening needs a manifest field |
| 3 | Arrivals are placements of kind `arrival` (`Placement.arrival`); room sounds on rooms; ground kinds per triangle; navigation links not baked | 7, 12, 14, 15 | Each other source adds a builder call and a manifest field |
| 26 World state | ADR-0003's ids; a part is a lasting thing; the bake bakes no state | 8, 9 | A new id form revises 8 and 9 with ADR-0003 |
| 26, 27, 3 | Where a part stands is kept by its owner in the store and collected before its place unloads (the architecture's collect step; when is 27's and ADR-0008's); the bake gives the rest transform | 8, 14 | Not collected: the part comes back at rest; the bake does not change |
| 27 Save and load | A save holds no baked data; it meets a re-bake through ids and manifests | 7, 9, 10 | Telling the player the world changed: the source hashes serve |
| 27 | Every manifest ships with the build and is readable whether loaded or not | 7 | Places arriving later: the check covers those present |

## Revision History

**Second form.** The owner's objection (the layout, Decisions 1 to 4) and the first review.
**Third form.** ADR-0002's first asks. **Fourth form.** ADR-0002's later asks, ADR-0003's ten and
the architecture's four; Decisions 12 to 15; the two-frame wait replaced by spike Q6. All
2026-12-12; detail in git.

**2026-12-12, fourth form, after the technical director's review.** Every finding closed (Review
record). Also: ground kinds by face index and room sounds reserved in the manifest (probe p4);
the smallest navigation border measured at exact binary cell sizes (probe p5); the probes moved
into `prototypes/adr-0001-probes/`; the text cut from 83 KB. Then the seven findings of the
technical director's confirming look (Review record). 2026-12-13: cell collision in chunks
(ADR-0008's ask). 2026-12-13: the two start values in Decision 13's fade follow ADR-0002 after the
owner's look test: `haze_blend_side` 1.0 m (was 4 m) and `haze_fade_edge` 0.26 m (was 0.7 m); the
technical director ruled it, and nothing else in this record changes.

**2026-12-14, Decision 6 revised: a mover's shadow takes the shadow tone of the ground it falls
on.** By the technical director, on the art-director's failed sign-off of place-pipeline story
018 (criterion 5, `production/qa/evidence/place-pipeline-story-018-gate-court-look/evidence.md`)
and that story's lead ruling 9. The owner approves all that leads to his goals (2026-12-14).
- *What was wrong.* `shadow_keep` was one number per place, the largest open-ground ratio. On
  `gate_court`, rolling ground tilted from a 30-degree sun gave 0.635 red, and a mover's shadow
  on the flat court kept 0.669 of the light (measured) while the walls' baked shadows on the
  same paving keep about 0.30 (display about 100 against 175 in sun). Two faults made that gap.
  First, one number cannot follow ground whose sun part changes with its slope; the largest
  keeps "never darker" true by being too light almost everywhere (the bake's spread warning,
  0.579). Second, the ratio was taken on the baked values (story 008, ruling 2) while the shader
  applies it to `to_light()` of them, as this Decision's text already said it should; on the
  flat court that alone turns about 0.57 into 0.30.
- *What changed.* `sun_keep` is worked per corner in `to_light()`'s space and written in
  `CUSTOM1` (R float, three 1/255 steps packed); the sun's `cut` uses it. `shadow_keep` stays
  in the manifest as the place's tone for the patch, the figure's form term and any mesh
  without `CUSTOM1`, now the median `sun_keep` of open ground. The spread warning is gone: the
  report gives `sun_keep`'s range and the clamped corners. The ground bounce of story 018
  (lead ruling 1) is written into the rule. Asks of ADR-0002 (Decision 7, row 12, Criterion
  25) and of ADR-0014 (Decision 4's floor) are added under Asks of other records.
- *Kept.* ADR-0002's limits: Compatibility, one sun, every baked light in vertices, no engine
  light in a cell, no second shadow pass, no texture. Cost: 4 bytes a grounded vertex and no
  new varying (the shader packs `s` and the keep in one vec4).
- *Built by* place-pipeline story 079
  (`production/epics/place-pipeline/story-079-shadow-tone-per-corner.md`), which changes story
  008's `shadow_tones` step, the cell and part writers and the shared light include, checked
  against period-rendering story 019's bound.
- *We will know it was right if* the seventh still of story 018 (the figure half in the
  rampart's baked shadow, half in sun) shows the two shadows as one tone, within 4 in 255,
  never darker, and the art-director passes criterion 5.

**2026-12-14 (d), the light bake's fill and finer split, parts' frame, world tiles, bake time.** By
the technical director. Written down as rules: the buried-corner fill and the finer sun split
(Decision 6), world tiles (Decision 7), a part's `rest_transform` and `PlacePart.local_box`
(Decision 8, Key Interfaces); the ground bounce confirmed as already written. New: a bake-time
budget for the owner's loop (60 s at gate court's size, 15 minutes at ADR-0020's ceilings,
container, proposed), light and splits reused by hash, and the report's warning where a shade
patch under cover can fall under the never-black floor. Detail in Amendment 2026-12-14 (d).

**2026-12-14 (e), what is walked may be a simpler surface than what is drawn.** By the technical
director, from place-pipeline story 087's verification. New: walked-only builder triangles
(collision, no picture), their `face_light` taken from the drawn surface, the fit rule
(`proxy_above_max` 0.015 m, `proxy_below_max` 0.03 m, hollows under 0.10 m wide exempt, risers never
behind the drawn face), and the `proxy_fit` bake step. Decisions 14 and 15 read collision triangles,
not drawn ones. ADR-0010 unchanged. Detail in Amendment 2026-12-14 (e).

## Review record

Technical director, fourth form, 2026-12-12: CONCERNS, 6 blocking, 14 advisory.

- B1 the open air and 18 layers: Decision 12 (open air by flag, resolved last, not in overlaps;
  the opening-distance rule); Consequences; region fixtures.
- B2 a triangle's room against `room_at()`: Decision 12's room check; wrong-room fixture.
- B3 cells by a triangle's middle: Decision 6, weld and cut at square borders; Alternative 9.
- B4 Key Interfaces: manifest typed; `IdEntry`; layout node classes; `mark_id()`; CI forms.
- B5 the owner's path: snapping rule, preview, Bake button and command, the owner's criterion,
  "What the owner can do in the editor".
- B6 shadow casting: Decision 6; guideline; criteria; ask of ADR-0002.
- A7 weld first: Decision 6, step 2.
- A8 binary cell sizes; the minimum border measured (p5): Decision 15.
- A9 the stale cycle risk: deleted.
- A10 the probes: `prototypes/adr-0001-probes/`.
- A11 loader order measured both ways (p4); saved back faces: Key Interfaces; Last Verified.
- A12 typing: no typed Dictionary; `PlacePart.Style`; `HazeFade`'s room argument.
- A13 ground kinds and room sounds: Decisions 12 and 14; manifest fields.
- A14 "lit" and plain triangles: Decision 12.
- A15 Apply marks: Decision 4.
- A16 Boot's check with back faces: Asks of other records.
- A17 the simpler-shape check: Decision 8.
- A18 answer wording: "What this record answers".
- A19 the author's decisions: kept, with B1 changed.
- A20 length: cut from 83 KB.

Technical director, confirming look, 2026-12-12: all six blocking closed; 1 new blocking, 6
advisory.

- N1 marks without ids: Decision 9 (placements and anchors under `mark_id()` must carry one;
  ADR-0003 Decision 4 matches); `mark_id()` fails by name; Key Interfaces example.
- N2 weld tolerance: Decision 6, step 2, one relative tolerance for weld and T-junctions; Weld
  criterion.
- N3 surfaces outside their room's boxes: Decision 12, every vertex against boxes grown by
  `room_box_slack`; Rooms criterion; ADR-0002's distances subtract it.
- N4 Engine Compatibility: `@export_tool_button`, `OS.create_process`, `OS.kill`.
- N5 border planes: Decision 6, step 9, half-open squares.
- N6 face index cost: Verification Required 11; Migration step 1; Risks.
- N7 snap under a deck: Decision 3, `snap_lift` and up-facing faces only; snap criterion.

Asks of later records, 2026-12-13: ADR-0014 (a) to (d), ADR-0002 rows 12 and 13 (13 as the
warning), ADR-0010 (deep water, kinds, classes, bound, leash), ADR-0013 (creatures, route), ADR-0008
(`body_only`): all taken, none refused (Asks of other records). ADR-0010, after its confirming
look: the edge wall stops 0.01 m under walkable ground spanning the line (Decision 14).

2026-12-13: amended after the architecture review (items Names 5 to 8; S2 TR-movement-017,
TR-roster-016, TR-movement-022, TR-behaviour-014; B1-10, B1-15, B1-17).

2026-12-13, the review's re-grade: those four requirements have rows in GDD Requirements
Addressed (they were answered in Decisions 7, 14 and 15 but cited only here).

2026-12-14, accepted by the owner's word (quoted under Status). Earlier the same evening the owner
set the scale the record must serve, in their words: "grand architecture like ICO or shadow of
the colossus mostly alone", "large outdoor areas with clear parts and towns with sensible
layouts", "Dungeons, temples, fortresses, with puzzles and moving parts", and "Undead burg like
dark souls 1. Large scale, verticality, interconnectedness". Those games are the mood and the
scale only; every place is original (no building, layout or landmark is copied). The record's
decisions are unchanged by the acceptance; the kit that makes such places is built under it.

## Amendment 2026-12-14: pieces, the visibility table, the route graph and far forms (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs. Written by the
technical director for the owner's direction of 2026-12-14 ("multi layer, fold in in themselves,
verticality, interconnectability, absolutely massive scale").

- **The bake writes more** (ADR-0020 Decisions 1, 2, 4, 6): pieces (one room's share of one cell,
  numbered in cell then room order); the visibility table, by rays from eye samples on the rule-25
  mesh against the opaque builder triangles, every door counted open, reused when its hash of
  occluders, room boxes, openings and the rule-25 mesh is unchanged; one route graph per size class
  from the navigation meshes of Decision 15, with edges gated by parts' swept boxes; far forms of
  the places the layout root lists in `far_places`, placed by the committed kingdom layout
  `assets/places/kingdom.tscn`; and the place's `view_far`, `far_near` and `far_far`. Key
  Interfaces' `PlaceManifest` gains the fields listed in ADR-0020's Key Interfaces.
- **Decision 7's placement check** compares creature placements with `creatures_placed_max` (256),
  not `creatures_awake_max` (24). New bake failures: more than `place_pieces_max` pieces, more far
  forms or far-form triangles than ADR-0020 Decision 8 allows, more collision triangles than
  `place_collision_triangles_max`, textures over `place_textures_max`, a `view_far` outside
  ADR-0017's range. The report adds the table's lines and the estimated load frames.
- **Decision 6 step 9 is unchanged** and is what makes a piece hideable: each cell's meshes are
  already one per room and shader.
- **Far forms, the art director's conditions** (ADR-0020 Decision 4): the bake fails a far form
  whose anchored landmark's top profile, drawn from the held place's eye samples at 540 lines,
  differs from its source by more than one pixel (a warning at two for the rest; a failing landmark
  keeps its own triangles); tree stands enter as opaque hulls of their cards' outline; a vertex's
  colour is the far place's own baked light times its texture's mean, averaged in linear light;
  a far form older than its source place's light or textures is a warning.
- **The report** also lists every eye sample from which more than `creatures_active_max` creature
  placements are candidates at once (ADR-0020 Decision 6), marked on the map picture; a warning.
- **Texture imports**: the bake fails a place whose figure sheets, sky or interface pictures are
  imported compressed (ADR-0020 Decision 10's never-compress list).

## Amendment 2026-12-14 (b): the place pipeline's additions, `PlacementInfo`, and bake-only data

In effect from 2026-12-14. Written by the technical director for the place-pipeline epic's lead
ruling 5 (the additions, after ADR-0020), with rulings 15 and 21
(`production/epics/place-pipeline/EPIC.md`, "Lead rulings"). Where the lines above differ, this
amendment governs. Each addition is built as its story writes it; the story is the detail.

- **Puzzles** (story 052). `builder.puzzle(name)` returns a declaration with `.element(id)`,
  `.state(var, values)`, `.rule(when, then)` and `.goal(conditions)`. The bake writes
  `PlaceManifest.puzzles: Array[PuzzleInfo]`: ids, finite states, rules over trigger events and
  pose effects. States are finite and every id is a part or mark id in `ids.txt` (Decision 9).
- **Poses** (story 050). `builder.pose(part_id, name, transform)` records a part's named poses
  (`rest`, `open` and more) in `PlacePart.poses`. The `rest` pose equals `rest_transform`. Poses
  are data; who moves a part and when is system 14's (the stand-in runner of story 054 until then).
- **Layers and joins** (story 020). `builder.layer(name, floor_y)` and
  `builder.join(kind, mark_a, mark_b)`, kinds `stairs`, `shaft`, `lift` (a part id), `drop` (one
  way), `ladder`, `far_side_gate` and `shortcut`. The bake writes `PlaceManifest.joins:
  Array[JoinInfo]`. A `ladder` join is baked as geometry and a `climb` placement and is a route edge
  only while `ladders_traversable` is true (ruling 7). The route graph itself is ADR-0020's
  (Decision 6), built from Decision 15's navigation meshes; a join adds no edge the meshes lack.
- **The visibility fields are ADR-0020's.** The first brief's `visibility` fields of story 021
  (visibility cells, 32 m sectors) are withdrawn. The manifest's `pieces`, `piece_lookup`,
  `seen_bits`, `route_classes`, `gate_parts`, `view_far`, `far_forms`, `far_near`, `far_far` and
  `visibility_hash` are defined in ADR-0020's Key Interfaces and governed by ADR-0020 alone; this
  record only writes them (the amendment above).
- **Shape settings from `PlaceLine` metadata** (story 023). A terrain shape's settings (`shape`,
  `width`, `height`, `falloff`) are node metadata on its `PlaceLine` or mark. No field is added to
  `PlaceLine`; `PlaceLayout` reads the metadata, and a missing or mistyped key fails the bake by the
  line's name, as `mark_id()` does.
- **The sun and haze-preset knobs** (stories 008, 037). `sun_yaw` and `sun_pitch` (degrees) are
  knobs on the layout root, read through `knob()`; the bake turns them into
  `PlaceManifest.sun_direction`, and story 025 warns when the sun is under 20 degrees off a main
  path (ruling 13). `haze_preset` is a word on the layout root naming a row of `haze_presets.json`;
  `PlaceLayout` reads it as a `StringName` (`knob()` returns floats only), and the bake fills
  `PlaceManifest.haze` from the row. The game reads the manifest's figures, never the preset.
- **`Placement` is renamed `PlacementInfo`.** A global class `Placement` hides the sound module's
  enum `SoundKinds.Placement` (`src/audio/sound_kinds.gd`), breaks that file's parse and stops
  Boot. Key Interfaces' `Placement` row, `PlaceManifest.placements: Array[PlacementInfo]` and
  `PlaceLayout.placements() -> Array[PlacementInfo]` read with the new name; the fields are
  unchanged. The code is `src/world/place_data/placement_info.gd`. No new global class may take a
  name already used by an enum or inner class reached through a global (a parse check of the whole
  project catches it).
- **Bake-only data lives in `tools/place/data/`, never in `assets/data/`** (rulings 15 and 21).
  Every file under `assets/data/` must be claimed by a `Schema` registered at Boot (ADR-0007; an
  unclaimed file is Boot's warning, and the place pipeline treats it as a defect). A figure only the
  bake reads (`place_builder_knobs.json`, `place_kit_budgets.json`, the haze presets, the
  visibility table's ray counts and eye and jump heights) goes in `tools/place/data/`. A figure the
  game reads at run time stays in `assets/data/` with its `Schema`. The split of ADR-0020's
  `VisibilityKnobs` is recorded in ADR-0020 Decision 11. Story 037's
  `assets/data/world/haze_presets.json` therefore moves to `tools/place/data/haze_presets.json`.

## Amendment 2026-12-14 (c): a puzzle's id (ADR-0003 ask 11)

In effect from 2026-12-14. `builder.puzzle(name)` becomes `builder.puzzle(id)`: `id` is a placed id
`<place_name>/puzzle/<name>`, in a form the part id check accepts (a literal, or
`layout.mark_id(&"...") + "/..."`), listed in `ids.txt` with kind `puzzle`. The bake counts it
present with its kind (Decision 9's failures apply to it), `PuzzleInfo` carries `id: String`, and
`tools/ci/part_id_check.sh` checks the first argument of `puzzle(` as it checks `part(`. Why: a
puzzle's variables are kept state (ADR-0003 Decision 4); an unlisted key would be set aside at
every load.

## Amendment 2026-12-14 (d): the light bake's fill and finer split, parts' frame, world tiles, bake time

In effect from 2026-12-14. Written by the technical director for place-pipeline story 018 lead
rulings 1, 12, 22 and 25, story 014 lead rulings 1, 2 and 4 (after build, ruling 4), and the bake
time ruled with ADR-0013's amendment 2026-12-14 (b), under the owner's standing approval. Each line
was read as inside its Decision when ruled; it is written here so the rule is not inferred. Where
the lines above differ, this amendment governs.

- **Decision 6, the ground bounce** (story 018 ruling 1). Already written into Decision 6's "Two
  tones from the bake" by the 2026-12-14 revision: "A sky ray below the horizon that hits a
  surface brings back `bounce_albedo` of open ground's full-sun light, as part of the sky part."
  `bounce_albedo` 0.3 (story 018 ruling 3); 0 is story 008's bake exactly. No further change.
- **Decision 6 step 4, buried corners** (story 018 ruling 12). A light sample is buried when the
  ray straight up from its start first meets a face from behind (the builder triangle's own facing
  is read; `face_index` from `TriangleMesh.intersect_segment`). "A corner whose sample starts inside
  closed geometry takes the light and `s` of the darkest open corner next to it on the same face",
  over triangles facing within `smooth_degrees`, in up to 6 rounds, in corner order (deterministic).
  The darkest neighbour, not a mean: a mean drew lighter light in from farther out. A buried
  corner's `sun_keep` is worked from its filled light as any corner's. The report counts buried
  and filled corners. Open ground's `shade_light` no longer counts buried paving (gate court moved
  to 0.21, 0.231, 0.266, story 018 ruling 13, before the later shade lift).
- **Decision 6 steps 5 and 7, the finer sun split** (story 018 ruling 22). "An edge across which
  `s` changes by more than `sun_share_step` is split until it is no longer than
  `sun_share_least`; an edge with a buried end is not." `sun_share_step` 0.5, `sun_share_least`
  0.0625 m, on top of the `sun_share_edge` (0.5 m) rule; `sun_share_step` 1.0 turns it off with no
  code change. The report gives the largest change of `s` across an open edge longer than
  `sun_share_least`. It stays on: the art-director signed story 018 with it. Gate court: 13,313
  more vertices, 52,902 triangles drawn for the whole place against ADR-0013's 300,000 a view.
- **Decision 7, world tiles** (story 018 ruling 25): "A builder surface may name a world tile; a
  cell's or a part's meshes are one a room, shader and tile, and a tiled mesh takes the shared
  material for that shader and texture." `PlaceBuilder.tile(path)` holds until changed, like
  `ground`; an untiled mesh is exactly as before. Decision 6 step 9's "one mesh per room and
  shader" reads "per room, shader and tile", so a piece (ADR-0020) is still hideable as one
  group of meshes. A travelling part refuses a tile until its variant material has a texture slot
  (story 018 ruling 27). Draw calls grow by the tiles a room uses; the report already counts them.
- **Decision 8, a part's frame** (story 014 rulings 1 and 4). A part's `rest_transform` is a pure
  translation to the bottom centre of its box (identity basis); its scene and its shape are written
  relative to it. Key Interfaces' `PlacePart` row gains `local_box: AABB`, the part's box in its own
  frame, which World structure hands `PartRegistrar.add_part` as `local_box` (ADR-0010 Decision 6
  step 3). A pose (amendment (b)) is a transform of that frame; `rest` equals `rest_transform`.
- **Decision 7, the report: the floor under cover** (ADR-0002 amendment 2026-12-14 (fourth)). The
  report gives, over walkable ground with `s` 0, the darkest display value a full shade patch can
  draw there (the corner's light times `shadow_keep` in `to_light()`'s space, times the tile's
  mean where the triangle names one, else 1), and warns where it is under the art bible's
  never-black floor of 20 in 255, naming the room. A warning, never a failure.
- **Performance Implications, Bake Time: a budget for the owner's loop.** Bake time is a working
  figure, never a player's; container figures, proposed:
  - A place of gate court's size (about 50,000 drawn triangles) bakes within **60 s**. Today 64 s:
    the two sun-split steps 40.6 s (`sun_split_walkable` 28.5 s, `sun_split_other` 12.1 s, about
    3 ms a new vertex), the world-measure check about 10 s; 17 s before the finer split.
  - The bake grows no faster than its triangles. The report gives each step's seconds and its
    seconds per 10,000 output triangles. At today's cost a place at ADR-0020's ceilings (1,000,000
    collision triangles, about 19 gate courts) would take about 20 minutes; the target there is
    **15 minutes**, with the visibility bake's parallel processes (ADR-0020).
  - **Reuse.** The light and both splits are reused when a hash of their inputs (the welded builder
    triangles, the light knobs and the sun) is unchanged, as the visibility table is, so moving a
    placement mark does not relight the place.
  - `bake_limit_seconds` (180, `tools/place/data/place_run_knobs.json`) stays the watchdog; a place
    that needs more sets its own limit (story 017 ruling 6).
  - The finer split's cost is the first to cut: a follow-up story brings gate court's two split
    steps to at most a quarter of 40.6 s with the seven stills unchanged within 1 in 255. Levers,
    the builder's to choose and record: only the sun's rays at a split vertex, its sky part and
    bounce taken from the edge's ends; a vertex's rays kept across split rounds; the split run in
    parallel processes.

## Amendment 2026-12-14 (e): what is walked may be a simpler surface than what is drawn (place-pipeline story 087)

Ruled by the technical director on 2026-12-14, from place-pipeline story 087's verification. Where
this section and the text above differ, this section is the later word. It changes Decision 14's
first line ("a cell's collision is its builder triangles that collide") and Decision 15's first
line ("from the cell's ground builder triangles"). ADR-0010 is not changed: the walker, its stop
rule and rule 25 judge collision, as they always did; only what collision is made of changes.

**What was found.** Story 087 made the gate court's stair and paving worn (tilted and dished treads,
worn lips, chips, settled slabs, 1.5 cm V joints, dirt in inner corners), all drawn and solid. The
bake was clean on its own seed, but the walker stuck on a tread, climbed wall-foot dirt into the
rampart, the feet followed every joint unsmoothed (the bob 3 to 5 times its limit), rule 25's gap
search read arris chips as gaps, and another seed made a 51.9 degree walkable face. Each is detail a
player sees but should not walk: under step smoothing's threshold, narrower than any foot, or a soft
wedge at a wall foot. Fixing each in the solid geometry makes the look hostage to the walker, and the
next place's detail breaks it again.

**Decision.**

1. **Three kinds of builder triangle.** Drawn and solid (the default, as before); drawn only
   (`solid = false`, as before); and **walked only**: collision with no picture, made by
   `PlaceBuilder.walked_quad(a, b, c, d, toward)` and `walked_tri(a, b, c, toward)`, the ground kind
   set by `ground()`, `BuilderTriangle.walked_only` true. A walked-only triangle is in the cell's
   collision chunks (layer 1, not `body_only`), navigation (Decision 15 reads "the cell's collision
   triangles"), the world-measure check, the snap of marks to the ground, the outer-bound check and
   `fall_out_height`. It is in no cell mesh, not in the light's scene (it casts no baked shadow and
   takes no sample of its own), not in rooms, haze cuts, sun splits or the visibility bake. The light
   cache's `inputs_hash` covers the flag, and its `FORMAT` is bumped.
2. **Its `face_light` is the drawn surface's.** Each corner of a walked-only triangle takes the light
   and `s` of the drawn grounded surface on its vertical (the nearest drawn walkable triangle within
   0.10 m above or below, twice the deepest wear knob), interpolated in that triangle after the sun
   splits. A corner with no drawn surface there fails the bake, naming the
   call and the position. So a figure's ground light (ADR-0014's ask (a)) reads what is drawn under
   its feet.
3. **The fit rule.** Where a call makes walked-only collision for a drawn surface, the drawn surface
   fits it, measured on the vertical through every drawn walkable vertex (normal y above 0.5):
   - (a) no drawn stone stands **above** the collision by more than `proxy_above_max`, 0.015 m
     (story 087 ruling 3's figure: a foot never sinks visibly into stone);
   - (b) no drawn stone lies **below** it by more than `proxy_below_max`, 0.03 m, except a drawn
     hollow narrower across than `proxy_hollow_width_max`, 0.10 m (a joint, a worn lip, a chip, a
     crack), which may go as deep as its own knob says;
   - (c) soft detail (corner dirt) is always drawn only, and may stand above the collision by at
     most its own height knob;
   - (d) a walked-only riser or upright face is never behind the drawn face it stands for, and the
     drawn face stands back from it by at most `proxy_face_back_max`, 0.10 m, in plan, so a walked
     riser never overhangs the tread below;
   - (e) a walked-only floor is one surface: neighbouring pieces share edges, with no step except at
     a real riser, and no walked face with normal y above 0.5 is steeper than the row's
     `wear_slope_max_deg`.

   A bake step, `proxy_fit`, after the build and before collision, checks (a), (b), (d) and (e) and
   fails the bake naming the call, the position and the distance; the report gives the largest of
   each by call. The figures are bake-only, in the top-level `proxy` block of
   `tools/place/data/place_wear_knobs.json`, schema-checked, every field required.
4. **Who uses it.** A builder call makes walked-only collision where its drawn detail would give the
   walker or rule 25 a face it cannot take as meant: steps under step smoothing's 0.05 m threshold,
   hollows narrower than a foot, chips, wedges at a wall foot. Walls stay drawn and solid: their
   warp is what story 085's slide is measured against. A place script may call `walked_quad` only
   under a call it owns, never to patch the walk round a bad face.

**Rejected.**

- *Keep the detail solid and fix each feature* (narrow joints, steeper chip faces, flatter dirt).
  Each fix is local; the next place's detail, or the Yielding row's wider joints, breaks it again,
  and every fix costs the look the art bible asks for.
- *Draw less detail.* Breaks the art bible's Section 3 ("Ground rolls. It is never a plane").
- *Smooth the feet in the walker or the view.* Changes the walker and Movement, hides real risers
  from the bob, and leaves rule 25 and navigation judging chips and joints.

**Costs.** Collision and navigation triangles fall (no joints, chips or dirt); drawn triangles are
unchanged. `proxy_fit` is one vertical query a drawn walkable vertex against the walked triangles,
and the `face_light` lookup one a walked corner; both are expected under a second at gate court's
size, and inside Amendment (d)'s 60 s.

**We will know it was right if** story 087's walk, wall and measure criteria pass on the walked
surface with the six after frames' look unchanged, and the next place (`hill_town`) takes the same
calls with no per-place exception.
