# ADR-0001: How places are made

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12 (against Godot 4.7.2 in the agents' cloud container, by the measurement in
`prototypes/look-test-room/README.md`, finding 28)

## Decision Makers

The agent team (producer's roadmap, 2026-12-12), answering the owner's question "How will
levels be build?". The owner may overrule.

## Summary

Every place in the game (a region, a dungeon, a room) needs a way to be made that a team with
no hand-editing editor can write, review and re-make, and that loads fast and looks like the
look tests. Each place is written as a script, baked offline (light, collision, navigation) in
cells, and saved as scene files the game loads; the script is the source and the baked files are
build output.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering (with Physics and Navigation for the bake) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `modules/physics.md`, `breaking-changes.md`, `deprecated-apis.md` |
| **Post-Cutoff APIs Used** | None known. `ResourceSaver`, `PackedScene`, `ArrayMesh` and `ConcavePolygonShape3D` are pre-4.4 APIs, but the pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. Their behaviour here is taken from the measurement below, not from the reference |
| **Verification Required** | (1) the bake runs under `--headless` with no display; (2) a saved cell can be loaded on a thread without a hitch; (3) size after compression and vertex quantisation (target: see Performance); (4) the same script baked twice, and on two machines, gives the same pictures; (5) navigation baking over a cell; (6) frame time of a loaded region on the reference machine, which is not named yet |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | the ADR on area loading and streaming; the ADR on object identity and saving; the ADR on the rendering path (renderer, internal resolution, the period picture); the ADR on collision and navigation |
| **Blocks** | Milestone 2 (the walk): epics for the place tool, the first real place and the mountain grey-box |
| **Ordering Note** | Write the rendering-path ADR next, since the baked light and the unshaded materials depend on it (the look tests ran in the Compatibility renderer, `project.yaml` says Forward+) |

## Context

### Problem Statement

The look tests built two places (a court, a gorge) from script and photographed them. The
game needs thirty or more places, all of that quality, made by a team that works without a
hand editor, and loaded fast enough to cross a region. How a place is made decides every
level-facing system.

### Current State

`prototypes/look-test-room/` builds a place at start-up: a script describes the geometry into a
builder (`soup.gd`), a bake casts rays through the physics engine for sun and sky light into the
vertices, and nodes are created. The gorge takes 12.1 s to build (98,382 triangles) in the
agents' container. Prototype code is never migrated; it is rewritten to production standards
(`.claude/rules/prototype-code.md`).

Measured on 2026-12-12 (README finding 28): the same place saved as one binary scene is 23.9 MB,
loads in 192 ms, instances in 68 ms, and the nine views from it match the built place to a mean
of 0.8 to 1.1 in 255 with no pixel off by more than 12.

### Constraints

- No hand-editing editor session is available to the team; every asset is made by script or tool.
- The look is baked light on unshaded materials (art bible); a place without the bake looks wrong.
- Saves must recognise an object after a place is re-baked (`design/gdd/systems-index.md`, system 26).
- A hobby project: build time and disk are cheap, the owner's attention is not.
- The pinned engine reference has no page on resource saving, streaming or navigation baking.

### Requirements

- A place can be changed by changing a number in its script and baking again.
- A baked place loads in well under a second per cell and does not hitch the frame on a thread.
- Collision and navigation come from the same geometry as the picture.
- Creatures, shrines, doors and pickups are not part of the baked picture and have stable ids.
- The bake is repeatable: same script and seed, same result.

## Decision

1. **A place is a script.** Each place is `tools/places/<place_name>/place.gd`: it fills a
   production builder (rewritten from the prototype's `soup.gd`) with terrain, walls, arches,
   trees and water. It has a fixed seed. The script is the source of the place.
2. **A place is a grid of cells.** Cells are squares of about 64 m on a side. The cell is the unit of
   baking, collision, navigation, occlusion and loading. Cells share their edge vertices so seams
   do not open. A place with one cell is allowed.
3. **A tool bakes it.** `tools/bake_place.gd`, run headless by `tools/bake_all.sh`, runs the
   script, bakes sun and sky light into the vertices (the prototype's method), and saves for each
   cell: a binary scene `.scn` (meshes and materials), a trimesh collision resource, and a
   navigation mesh. Output goes to `assets/baked/<place_name>/<cell>/`.
4. **Baked output is build output, not source.** `assets/baked/` is git-ignored. The bake runs in
   the export and in CI, and once on a fresh checkout. The only things committed are the script,
   the builder, the tool and the placements.
5. **Placements are data, not geometry.** Creatures, shrines, doors, pickups and triggers are
   entries in `assets/places/<place_name>/placements.tres` (one `Resource` per place), each with a
   stable string id authored in the script (`"gorge/shrine/head_of_the_fall"`), never an index.
   Saving (system 27) and world state (system 26) refer to ids. Re-baking never changes an id.
6. **No hand edits to baked files.** A change is a change to the script or a placement.
7. **The runtime never runs a place script.** The game loads cells. The area-loading ADR decides
   which cells are in memory and when.

### Architecture Diagram

```
tools/places/<name>/place.gd  --run by-->  tools/bake_place.gd (headless)
        |  fills                                  |  rays: sun and sky light into vertices
        v                                         v
 production builder  ------------------>  assets/baked/<name>/<cell>/
 (terrain, walls, trees, water)             cell.scn  collision.res  nav.res
                                                  ^
assets/places/<name>/placements.tres -------------+--- loaded with the cell
   (creatures, shrines, doors; stable ids)
```

### Key Interfaces

- `PlaceScript.build(builder: PlaceBuilder) -> void`: the one method a place script implements.
- `PlaceBuilder`: the calls the prototype's `Soup` already has (quad, wall, lump, tube_path,
  card, sprite and the rest), rewritten typed and documented.
- `PlaceCell` (the loaded cell): `cell_id: String`, `bounds: AABB`, `scene: PackedScene`,
  `collision: Shape3D`, `navigation: NavigationMesh`.
- `Placement`: `id: String`, `kind: StringName`, `transform: Transform3D`, `data: Dictionary`.

### Implementation Guidelines

- The bake **must** be deterministic: seeded noise, no `randf()` without a seed, no dependence
  on frame time.
- A cell scene **must** carry no script and no node that the runtime has to build.
- Ground that the party can stand on **must** appear in the collision resource with the same
  triangles as the picture, so a fall's height (design: party movement and camera, hits damage
  and defence) is measured against what the player sees.
- A placement id **must never** be reused for a different object, and **must never** change when
  a place is re-baked.
- Nobody **must** edit a baked file by hand; the bake overwrites it.
- Baking **must** print a report (triangles, light samples, size per cell) so growth is seen.

## Alternatives Considered

### Alternative 1: Hand-made scenes in the Godot editor
- **Description**: Build each place in the editor with a kit of pieces.
- **Pros**: Direct; the engine's own tools; no new tool to write.
- **Cons**: The team has no editor session; hand placement is not reviewable as text; the bake
  of light into vertices would still be needed; the look tests show the quality comes from the
  script's control of every vertex.
- **Estimated Effort**: Lower to start, much higher per place.
- **Rejection Reason**: Not possible for this team, and slower per place.

### Alternative 2: Build every place at run time, as the look test does
- **Description**: Run the place script when the player arrives.
- **Pros**: No tool, no saved files.
- **Cons**: 12 s per place measured, much more for a region; a stall at every crossing; the bake
  uses the physics server on the main thread.
- **Estimated Effort**: Lowest.
- **Rejection Reason**: Fails the load-time requirement by two orders of magnitude.

### Alternative 3: A modular kit of hand-modelled pieces placed by script
- **Description**: Model walls, arches and towers once as scenes; the place script only places them.
- **Pros**: Cheap per place; consistent.
- **Cons**: Kit pieces need an art source that does not exist (models are an open question in
  the concept); repeated pieces read as repeated (the ivy decal verdict, the cliff tile repeat);
  the look tests' walls grow out of terrain at every point, which a kit cannot do.
- **Estimated Effort**: Higher up front (the kit), lower per place.
- **Rejection Reason**: Cannot make the look. May be added later for props (doors, chests, banners)
  placed through placements.

### Alternative 4: Godot's own lightmap baking over hand-built geometry
- **Description**: Use `LightmapGI` for the light.
- **Pros**: Built in; supports bounce light.
- **Cons**: Needs UV2 lightmap atlases and an editor bake; the look is vertex light on unshaded
  materials, which the prototype proved; not covered by the pinned reference.
- **Estimated Effort**: Unknown.
- **Rejection Reason**: Not needed for the chosen look. Revisit if a place needs bounce the
  vertex bake cannot give.

## Consequences

### Positive
- A place is text: reviewable, diffable, changed by a number and re-baked.
- Load is fast (0.19 s plus 0.07 s measured for a 24 MB cell on software GL).
- The picture, the collision and the navigation cannot disagree, since one geometry makes all three.
- Placements with stable ids give saving something to hold on to.

### Negative
- A tool and a builder must be written and kept (a full milestone's work in Milestone 2).
- Nothing can be sculpted by hand; touch-ups are script changes.
- A fresh checkout must bake before it can run (a few minutes for the whole game, a few seconds per place).
- The baked size, 24 MB for a gorge uncompressed, is too large as it stands.

### Neutral
- Baked scenes are ordinary Godot scenes and open in the editor for inspection.

## Risks
- **Size.** Mitigation: compression and vertex quantisation are required before Milestone 2 ends,
  and a size per cell is reported by every bake.
- **The bake may not run headless**, since it uses the physics server and the builder creates
  nodes. Mitigation: verification item 1, first task of Milestone 2; fallback: bake under the
  virtual display the look tests already use.
- **Two machines may bake different light.** Mitigation: seeds, a picture comparison in CI.
- **Streaming hitches.** Mitigation: the area-loading ADR; cells load on a thread; measured first.
- **Script growth.** Place scripts of 1000 lines (the gorge is 1029) are hard to review.
  Mitigation: the builder gains named parts (a bridge, a tower) used across places.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| game-concept.md | Pillar 5, a 1999 showpiece; the look tests' picture | The baked light and the script's control of every vertex are the look |
| game-flow.md | A Loading mode that blocks the world until a place is ready | Cells are the unit of loading; a baked cell loads in a fraction of a second |
| party-movement-and-camera.md | Ground the party stands on, falls measured by height | Collision comes from the visible triangles |
| hits-damage-and-defence.md | Fall damage from height | The same collision resource gives the height under the party |
| creature-behaviour.md | Creatures walk and path on ground | A navigation mesh per cell from the same geometry (verification item 5) |
| systems-index.md, systems 26 and 27 | Objects keep identity through an edit of the world; saves survive it | Placements carry stable authored ids; re-baking never changes them |

## Performance Implications
- **CPU**: building happens in the tool, not in the game. At run time a cell instance is 68 ms measured.
- **Memory**: 24 MB per gorge-sized cell as saved; a target of 5 MB per 64 m cell after compression
  is set here and confirmed by the Milestone 2 measurement.
- **Load Time**: 192 ms to load a 24 MB cell on software GL.
- **Network**: not applicable.

## Migration Plan

The prototype is not migrated: `soup.gd` and `gorge.gd` are rewritten to production standards
under `tools/` when Milestone 2 begins, and the gorge is the first place made through the real
tool, compared against the kept pictures.

**Rollback plan**: if baking proves unreliable, keep the script but bake once and commit
compressed cells (Git LFS is not available here, so this would need another store).

## Validation Criteria
- The gorge, made through the real tool, matches the kept views (mean difference under 2 in 255).
- A cell loads in under 250 ms and does not drop a frame when loaded on a thread.
- A fall from the bridge deck costs what the visible height says.
- A placement id survives a change to its place script and a re-bake.
- A fresh checkout bakes the whole game in under ten minutes.

## Related
- `prototypes/look-test-room/README.md`, finding 28; `main.gd` (`--export`, `--load`)
- `design/art/art-bible.md`; `design/gdd/systems-index.md` (systems 3, 26, 27)
- `production/roadmap.md`, Milestones 1 and 2
