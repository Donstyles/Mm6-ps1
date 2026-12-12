# ADR-0001: How places are made

## Status

Proposed (revised 2026-12-12; see Revision History at the end)

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container, and only in part. Measured:
saving and loading a built place, and a hand-edited layout (`prototypes/look-test-room/README.md`,
findings 28 and 29); physics rays, mesh saving and the two packing flags with no display (the
Godot specialist's review, on made-up meshes). Not measured: everything else under Verification
Required below.

## Decision Makers

The agent team (producer's roadmap, 2026-12-12), answering two things the owner said that day:

- "How will levels be build?"
- "Building levels as scipts mean I will have a hard time giving you input and won't be able to
  hand place or designate spots. Are you sure this is a good base?"

Reviewed by `technical-director` on 2026-12-12: sound with changes, seven blocking findings.
The second form answers each (Revision History). The third form, the same day, takes in what
ADR-0002 (the rendering path) asks of the bake. The owner may overrule any of it.

## Summary

Every place in the game (a region, a dungeon, a room) is made from two committed sources. A
**layout** says where things are: it is an ordinary scene of marks that the owner can move, add
and annotate by hand. A **script** says what the ground and the masonry are made of, and builds
them on the layout's marks. A tool bakes the two into files the game loads. The owner's hands
are on the layout; the baked files are build output.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering (with Physics and Navigation for the bake) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `modules/physics.md`, `breaking-changes.md`, `deprecated-apis.md` |
| **Post-Cutoff APIs Used** | None known. `ResourceSaver`, `PackedScene`, `ArrayMesh`, `Marker3D`, `Path3D` and `ConcavePolygonShape3D` are pre-4.4 APIs, but the pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. Their behaviour here is taken from the measurements below. The two packing flags that exist in 4.7.2 are `ResourceSaver.FLAG_COMPRESS` and `Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES` (listed from the engine by the Godot specialist's review). `TriangleMesh` (for the light rays) and `Resource.set_scene_unique_id` were reported usable in 4.7.2 by the technical director's review and have not been confirmed by a second run |
| **Verification Required** | (1) the bake runs under `--headless` with no display: in part (physics rays answer one physics frame after the body is added, and meshes save and load, with no display; the whole bake has not been run that way); (2) a saved cell loads on a thread without a hitch, with its collision, on a real graphics card; (3) size of a place and of a cell after packing, with textures held once outside the cells; (4) the same sources baked twice, and on two machines, give the same pictures; (5) navigation baking across a cell border; (6) no step in light at a cell border (the gorge baked as one piece and as two cells); (7) whether vertex packing rounds a shared edge vertex the same way in two cells; (8) the owner opens a layout in the Godot editor, moves a mark, and sees it in the next build; (9) frame time of a loaded region on the reference machine, which is not named yet |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (the rendering path), Proposed. It fixes the picture the bake serves (the Compatibility renderer, the project's own shaders, grounded and plain surfaces) and states what the bake must write for it. ADR-0002 must be Accepted before this record is |
| **Enables** | the ADR on area loading and streaming; the ADR on object identity and saving; the ADR on collision and navigation; the record that will say how a figure takes a place's light |
| **Blocks** | Milestone 2 (the walk): epics for the place tool, the layout and the owner's marking mode, the first real place and the mountain grey-box |
| **Ordering Note** | ADR-0002 is written and this record carries what it asks (Decisions 6 to 8). Not decided here or there: what the bake gives a figure (a creature, a townsperson) to be lit by, a grid of light samples or the light of the nearest ground; that is settled before Milestone 3, in a record of its own or a revision of this one. The saving ADR owns the three kinds of state a placed thing can have (kept for good, reset on rest, lost on unload) and saves from an older world; this record gives it only the ids |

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

### Constraints

- The agents have no hand-editing editor session; what they make is made by script or tool.
- The owner can run the Godot editor and the game on their own machine. Which machine is not
  known, and nothing has been tried there.
- The look is baked light on the project's own shaders (art bible; ADR-0002). Surfaces a mover's
  shadow can fall on are shaded and take nothing from the engine's light but that shadow; the
  rest are unshaded. A place without the bake looks wrong.
- Saves must recognise an object after a place is re-baked (`design/gdd/systems-index.md`, system 26).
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

## Decision

1. **A place has two sources.** The layout says where; the script says what. Both are committed
   text. Nothing else is a source.
2. **The layout is a scene the owner edits by hand.** `assets/places/<place_name>/layout.tscn`
   is an ordinary Godot scene. It holds:
   - **anchors**: a named mark for every landmark (a bridge foot, a gate, a tower, a stair);
   - **lines**: a drawn path for anything long (a road, a wall, a stream);
   - **placements**: a mark for each creature, shrine, door, pickup and trigger, with its kind,
     its id and its settings;
   - **notes**: a mark with words on it, for "something should happen here". The bake builds
     nothing from a note and lists every note in its report, so nothing asked for is lost;
   - **knobs**: the numbers of the place that a person may want to change (how high, how wide,
     how ruined), shown as fields on the layout's root.
   In the editor the baked place is shown under the marks, and that preview is never saved into
   the layout.
3. **The script builds on the layout.** Each place is `tools/places/<place_name>/place.gd`. It
   fills a production builder (rewritten from the prototype's `soup.gd`) with terrain, walls,
   arches, trees and water. It asks the layout for every position a person may want to move and
   holds no such number itself. A mark the script needs and cannot find fails the bake by name.
   Marks are set on the ground by the bake; a mark over nothing fails the bake by name.
4. **The owner has three ways in, and all three end in the layout.**
   - **In the editor.** Open the layout, drag a mark, save.
   - **In the game.** Every build that is not a release has a marking mode: free flight, a line
     that says where the eye is (place, map square, nearest anchor), a key that marks the spot
     looked at with a typed note and a picture, and a key that puts a thing of a chosen kind
     there. Marks go to a file and to the clipboard. `tools/apply_marks.gd` writes them into the
     layout as notes and placements.
   - **On the map.** Every bake writes a picture of the place from straight above with a
     lettered grid and the marks drawn on it. The owner names a square, or draws on the picture,
     and the team moves the mark.
5. **Chance is keyed by name.** Every part of a place, and every thing placed by hand, draws
   its random numbers from a seed made of the place's seed and its own name. No stream of
   random numbers runs through a whole script.
6. **Light is baked over the whole place, then the place is cut into cells.** Sun and sky light
   and the smoothing of normals see every occluder within the longest ray (90 m in the
   prototype), whatever cell it is in. Then each triangle goes to the cell its middle lies in;
   no triangle is cut. All cells pack their vertices from one origin. The cell is the unit of
   output, loading, collision and navigation. It is not the unit of light. The size of a cell
   (64 m to start) and whether far ground is kept as cells at all are settled in Milestone 2
   from measurement.

   For the picture ADR-0002 fixes, the bake also does this:
   - Every surface is marked with the shader that draws it, one of the rows of ADR-0002's
     table of grounded and plain shaders. The builder's calls say which; the bake fails on a
     surface with none.
   - On every vertex of a grounded surface it writes `s`, the baked share of sun: the share of
     its bundle of sun rays that reached the vertex, from 0 to 1, and 0 where the surface
     faces away from the sun. It goes in `CUSTOM0.r` as a float. Vertex colour keeps the baked
     light and, in its alpha, the weight of the sun flecks; `UV2` keeps what the blend and
     sprite shaders use it for.
   - Where `s` differs between the two ends of an edge of a grounded triangle, the bake splits
     that edge until it is no longer than `sun_share_edge` (0.5 m to start, settled in
     Milestone 2) and bakes light and `s` at the new vertices. A split does not move the
     surface, so collision and navigation keep the triangles as they were before it.
   - Every mesh it makes has shadow casting off.
7. **A tool bakes it.** `tools/bake_place.gd`, run headless by `tools/bake_all.sh`, one process
   per place, writes to `assets/baked/<place_name>/`: for each cell a binary scene of meshes, a
   collision shape and a navigation mesh; a manifest (engine version, tool version, a hash of
   each source, and what the place's loader needs for the picture: the sun's direction as the
   bake used it, `shadow_keep`, and the haze figures); the map picture; and a report
   (triangles, light samples, vertices added by splitting, the longest edge left across which
   `s` changes, size and time per cell, every note). A cell scene holds no script, no physics body and no texture: materials
   and textures are shared files held once.
8. **What moves or changes is a part.** The builder has `part(id)`. Geometry made under a part
   (a lift, a gate, a wall that opens) is baked where it stands and saved as its own scene with
   its own collision, and is left out of the cell's mesh, collision and navigation. A part's id
   is a placement id. A part is one of two kinds and never both (ADR-0002, Decision 6).
   `part(id)` makes a *mover*: it takes its own baked light where it stands, is left out of
   the rays that light everything else, and casts the engine's shadow, so its shadow moves
   with it. `part(id, shades = true)` makes a *baked* part: it shades the bake like any wall,
   casts no engine shadow, and leaves its baked shade behind when it moves. Baked is for a
   part the sun never reaches or whose shade nobody will see move (a door deep in a doorway);
   mover is the default.
9. **Ids are written in the layout and kept by a list.** A placement's id is a string a person
   or the team writes once (`"gorge/shrine/head_of_the_fall"`), never an index and never the
   mark's position. `assets/places/<place_name>/ids.txt` is committed and lists every id ever
   used, with those retired. The bake fails on a duplicate id, a missing id, an id not in the
   list, and a retired id used again. Things made while playing (drops, summoned creatures)
   take ids derived from what made them.
10. **Baked output is build output, not source.** `assets/baked/` is git-ignored. The bake runs
    in the export, in CI and once on a fresh checkout. Nobody edits a baked file by hand.
11. **The runtime never runs a place script.** The game loads cells, parts and the layout's
    placements. The area-loading ADR decides which are in memory and when.

### Architecture Diagram

```
 the owner                                the team
    |  editor / marking mode / map           |  writes
    v                                        v
assets/places/<name>/layout.tscn      tools/places/<name>/place.gd
 (anchors, lines, placements,          (terrain, walls, trees, water,
  notes, knobs)        \                 parts; no positions of its own)
                        \                  /
                         v                v
                     tools/bake_place.gd (headless)
                      light over the whole place, then cut into cells
                                  |
                                  v
                     assets/baked/<name>/        (build output, not committed)
                       <cell>/cell.scn  collision.res  nav.res
                       parts/<id>.scn   manifest   map.jpg   report
                                  |
                                  v
                               the game  (loads cells, parts and placements)
```

### Key Interfaces

- `PlaceScript.build(builder: PlaceBuilder, layout: PlaceLayout) -> void`: the one method a
  place script implements.
- `PlaceLayout`: `anchor(name) -> Transform3D`, `line(name) -> PackedVector3Array`,
  `knob(name) -> float`, `placements() -> Array[Placement]`, `notes() -> Array[Note]`.
- `PlaceBuilder`: the calls the prototype's `Soup` already has (quad, wall, lump, tube_path,
  card, sprite and the rest), rewritten typed and documented, each naming the shader that
  draws what it makes, plus `part(id, shades := false)` and `seed_for(name) -> int`.
- `PlaceCell` (the loaded cell): `cell_id: String`, `bounds: AABB`, `scene: PackedScene`,
  `collision: Shape3D`, `navigation: NavigationMesh`.
- `Placement`: `id: String`, `kind: StringName`, `transform: Transform3D`, `data: Dictionary`.

### Implementation Guidelines

- A place script **must not** hold a position for anything listed in its layout, and **must**
  take every random number from `seed_for`.
- The bake **must** be deterministic: no `randf()` without a keyed seed, no dependence on frame
  time or on the order files are found in.
- A cell scene **must** carry no script, no physics body, no texture, and no node that the
  runtime has to build.
- Ground the party can stand on **must** appear in the collision shape with the same triangles
  as the picture, so a fall's height is measured against what the player sees.
- A placement id **must never** be reused for a different object, and **must never** change when
  a place is re-baked or a mark is moved.
- The bake **must not** write to a layout. Only a person, or `apply_marks` at a person's word,
  changes one.
- Baking **must** print its report, so growth is seen and no note is dropped.
- Collision and navigation **must** be made from the builder's own triangles, never read back
  from a saved mesh: a packed mesh without normals gives no vertices back.
- The bake tool **must** end with a failing exit code on any error, and `bake_all.sh` **must**
  run each bake under a time limit: a script error in a headless Godot script leaves the
  process running.
- If the bake casts rays through the physics server, it **must** wait two physics frames after
  adding its bodies (a ray on the same frame hits nothing), and the record of the bake **must**
  name the physics engine that answered.
- A cell's shaders **must** be warmed before the cell is shown, so the first sight of it does
  not stall (ADR-0002 says how).
- Every baked mesh **must** have shadow casting off, and every baked surface **must** name its
  shader from ADR-0002's table.
- A grounded surface **must** carry `s` in `CUSTOM0.r` on every vertex, and **must** hold
  `sun_share_edge` wherever `s` changes.
- The sun's direction, `shadow_keep` and the haze figures **must** be written to the manifest
  by the bake and read from it by the loader. They **must never** be typed into a scene.
- A part **must** be a mover or a baked part, never both: a mover is left out of the bake's
  rays, and a baked part casts no engine shadow.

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
- **Cons**: Needs lightmap atlases and an editor bake; the look is vertex light on unshaded
  materials, which the prototype proved; not covered by the pinned reference.
- **Rejection Reason**: Not needed for the chosen look. Revisit if a place needs bounce the
  vertex bake cannot give.

## Consequences

### Positive
- The owner can move, add, remove and annotate by hand, in the editor or from inside the game,
  and a hand edit stays where it was made.
- A place is still text: both sources are reviewable and diffable.
- The picture, the collision and the navigation cannot disagree, since one geometry makes all three.
- Placements with stable ids give saving something to hold on to.
- A request about a place can be pinned to a spot, with a picture, where before it was a sentence.

### Negative
- The owner still cannot sculpt. The shape of a cliff or a wall is changed by asking, or by a
  knob where it is a number. What the owner does by hand is place and point.
- More to build: a builder, a bake tool, the layout's mark types, the marking mode, the map and
  `apply_marks`. Milestone 2 carries them.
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
- **Size.** 21.4 MB for the gorge with its textures inside. Mitigation: textures held once
  outside; packing measured in Milestone 2; size reported by every bake.
- **The bake may not run headless**, since it uses the physics server for its rays.
  Mitigation: verification item 1, first task of Milestone 2; the review proposes casting rays
  against a `TriangleMesh`, which needs no physics server (reported at 1.9 million 90 m rays in
  4.4 s headless; to be confirmed).
- **Two machines may bake different light.** Mitigation: keyed seeds; compare mesh data, not
  files (saved scenes carry random ids inside them); a picture comparison in CI.
- **Light steps at cell borders.** Mitigation: decision 6 and verification item 6.
- **Streaming hitches.** Loading on a thread has not been tried at all, and figures from
  software GL in the Compatibility renderer say nothing about a real card or Forward+.
  Mitigation: the area-loading ADR; measured first, on a real graphics card.
- **Packing costs precision.** Packed texture coordinates lose precision as their values grow,
  and packed positions may round a shared edge differently in two cells. Mitigation:
  verification item 7; keep texture coordinates small per surface.
- **The baked folder may be left out of an export**, since it is git-ignored. Not checked.
  Mitigation: checked when the first build is exported in Milestone 1.
- **Script growth.** Place scripts of 1000 lines (the gorge is about 1100) are hard to review.
  Mitigation: the builder gains named parts (a bridge, a tower) used across places.
- **Navigation at borders.** A cell's navigation mesh shrinks at its own edge unless it is baked
  with its neighbours' ground. Mitigation: verification item 5; the collision and navigation ADR
  also owns ground kinds for footfalls, water, links and blockers, which are not decided here.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| design/art/art-bible.md | The place owns the light; baked light on unshaded materials | Light is baked into the vertices over the whole place |
| game-flow.md | A Loading mode that blocks the world until a place is ready | Cells are the unit of loading. Whether a crossing is seamless is system 3's and the area-loading ADR's, not decided here |
| party-movement-and-camera.md | Ground the party stands on, falls measured by height | Collision comes from the visible triangles. Ground kind for footfalls is left to the collision ADR |
| hits-damage-and-defence.md | Fall damage from height | The same collision gives the height under the party |
| creature-behaviour.md | Creatures walk and path on ground | A navigation mesh per cell from the same geometry (verification item 5) |
| systems-index.md, systems 26 and 27 | Objects keep identity through an edit of the world; saves survive it | Ids are written once, listed, never reused, and survive a moved mark and a re-bake |
| game-concept.md, Milestone 4 content | A lift, a far-side gate, shortcuts that open | Parts: geometry baked where it stands and kept out of the cell |

## Performance Implications
- **CPU**: building happens in the tool, not in the game.
- **Memory and size**: no figure is promised here. The earlier target of 5 MB per cell is
  withdrawn: it read the whole gorge as one cell. Milestone 2 sets a budget per place and a
  budget per cell from the first real bake, with textures counted once.
- **Load Time**: 34 to 37 ms for the whole gorge as one file on software GL, with no collision.
  The cost of collision per cell is not measured.
- **Draw calls**: the gorge has 21 material surfaces; cut into cells that is up to 21 per cell
  in view. Counted in Milestone 2.
- **Bake Time**: 11 to 12 s for the gorge. No figure for the whole game is promised; each bake
  reports its time per place.
- **Network**: not applicable.

## Migration Plan

The prototype is not migrated: `soup.gd` and `gorge.gd` are rewritten to production standards
under `tools/` when Milestone 2 begins. Order of proof in Milestone 2:

1. the headless bake with light over the whole place, the cut into cells and the two-cell seam test;
2. the layout, the map and the marking mode, with the gorge's landmarks on anchors;
3. shared materials and the manifest;
4. one part (a lift);
5. a cell loaded on a thread with its collision, on a real graphics card;
6. navigation across a cell border;
7. size and packing.

The gorge is the first place made through the real tool, compared against the kept pictures.

**Rollback plan**: if baking on every checkout proves unreliable, bake once per release and keep
the baked cells with the release's files. There is no store for them in the repository (Git LFS
is not available here), so this would need one.

## Validation Criteria
- The owner moves a landmark and places a thing by each of the three ways, and sees both in the
  next build.
- A mark moved changes only the views that see it; the same sources baked twice match exactly.
- The gorge, made through the real tool, matches the kept views (mean difference under 2 in 255).
- The gorge baked as one piece and as two cells shows no step in light at the border.
- A cell loads without dropping a frame when loaded on a thread.
- A fall from the bridge deck costs what the visible height says.
- A placement id survives a moved mark, a changed script and a re-bake; a reused id fails the bake.
- In a baked place no mesh casts a shadow, every surface names a shader of ADR-0002's table,
  and the report's longest edge across which `s` changes is no more than `sun_share_edge`.
- A test mover on the gorge's bridge deck changes no pixel on the ground under the deck where
  `s` is 0, and darkens the sunlit deck (ADR-0002, Validation Criteria 4).
- A mover part's shadow moves with it and leaves no shade behind; a baked part casts nothing.

## Related
- `prototypes/look-test-room/README.md`, findings 28 and 29; `main.gd` (`--export`, `--load`,
  `--layout`); `layouts/gorge.tscn`; `shots/20_layout_before_after.jpg`, `shots/21_map_gorge_grid.jpg`
- `design/art/art-bible.md`; `design/gdd/systems-index.md` (systems 3, 26, 27, 47)
- `production/roadmap.md`, Milestones 1 and 2
- `docs/architecture/adr-0002-rendering-path.md`: this record depends on it; "What this record
  asks of ADR-0001" there is answered by Decisions 6 to 8 here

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
note. Left to other records: the kinds of saved state (saving ADR), navigation links, blockers
and ground kinds (collision and navigation ADR), far versions of cells (area-loading ADR).

The Godot specialist's review (same day) tested physics rays and mesh packing with no display
and ran out of turns before threaded loading, collision and navigation. Taken in: the real
names of the packing flags and what they saved on a made-up mesh; that a packed mesh cannot be
read back, so collision is made from the builder's triangles; the wait after adding physics
bodies; that a failed headless script does not quit; and that Last Verified claimed more than
was measured, which is now stated item by item.

**2026-12-12, third form.** ADR-0002 (the rendering path) was written and reviewed the same
day. Its review found that this record did not know what the picture needs from the bake, and
that the two records each named the other as coming first. What changed here:

| What ADR-0002 asks | Where |
|---|---|
| "Unshaded materials" is no longer true of every surface | Constraints |
| The manifest gives the sun's direction, `shadow_keep` and the haze figures | Decision 7 |
| The bake writes the baked share of sun, `s`, and holds `sun_share_edge` where it changes | Decision 6 |
| Every surface names the shader that draws it | Decision 6 |
| Every baked mesh has shadow casting off | Decision 6 |
| A part is a mover or baked, never both | Decision 8 |
| One direction between the two records | ADR Dependencies: this record depends on ADR-0002 and no longer lists it under Enables |

The engine facts behind these (which vertex channels a light function can read, that a shadow
passes through a floor without `s`, that `s` in a varying stops it) were measured for ADR-0002
and are in its Last Verified. Nothing in this form has been run through a real bake: the bake
tool does not exist yet. What a figure is lit by is still open (Ordering Note).
