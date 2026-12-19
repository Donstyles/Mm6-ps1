# Epic: Place pipeline

> **Layer**: Foundation (the tool and kit in `tools/place/`; the data classes the game reads in `src/world/place_data/`)
> **GDD**: docs/architecture/adr-0001-how-places-are-made.md (the pipeline has no GDD; ADR-0001 stands in, with the owner's goals of 2026-12-14 below)
> **Architecture Module**: `tools/place/` (builder, layout nodes, bake steps, kit, generators), `tools/bake_place.gd`, `tools/bake_all.gd`, `tools/places/<place>/place.gd`, `assets/places/<place>/`, `src/world/place_data/` (`PlaceManifest` and its records), `src/render/haze_fade.gd`, `src/world/room_at.gd`, `src/gameplay/mechanisms/` (a puzzle stand-in only)
> **Milestone**: 2 (The walk) for the spine, terrain, architecture and long-sight stories; 4 (the first loop: a lift, a far-side gate, shortcuts) for moving parts, puzzles and the generators
> **Status**: Ready (stories 021 and 022 unblocked 2026-12-14: ADR-0020 Accepted; story 055 Blocked: ADR-0003)
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13.2
> **Stories**: 78 stories (67, plus 068 to 078 for ADR-0020; see Stories below)

## Overview

The place pipeline is the tool and the kit through which the agents themselves build every place in the game, as ADR-0001 decided (accepted by the owner's word on 2026-12-14; the record's own Status line is being updated by the coordinator). A place is two committed sources: a **layout**, a Godot scene of marks the owner moves by hand, and a **script** that builds ground, masonry and parts on those marks. A bake turns them into cells with baked light and haze in the vertices, chunked collision, navigation per size class, parts, a manifest and a report. The owner's hands are on the layout, and nothing placed by hand is moved without being reported.

This epic builds the spine end to end first (stories 001 to 017: a tiny real place, `gate_court`, baked, loaded through World structure's path and walked), then the owner's ways in (marks, the map), then the kit the agents build with (terrain, vegetation, props, water, sky, distance, architecture, moving parts and puzzles), the layout generators (towns, a tiered burg, dungeons and temples) with a real place of each kind, and the art-director's sign-off of every kit's look.

### The owner's goals (2026-12-14, verbatim)

- "I want you to build a pipeline so you will build environments like ico or dark souls 1 or shadows of the coloosus yourself"
- "grand architecture like ICO or shadow of the colossus mostly alone"
- "large outdoor areas with clear parts and towns with sensible layouts"
- "Dungeons, temples, fortresses, with puzzles and moving parts"
- "Undead burg like dark souls 1. Large scale, verticality, interconnectedness"
- "I approve everything that leads to these goals"
- Later the same day: "Environments should be multi layer, fold in in themselves, verticality, interconnectability, absolutely massive scale. Probably needs system to run smoothly to not draw every enemy above or below you"
- Fidelity references: `design/art/reference/owner-2026-12-14/` (graveyard in night mist, bare wood in brown fog, rocky trail under a storm sky, waterfall gorge with rope bridge and lily pond, birch wood with shrine and fence, valley road with a stone bridge and far castle)

Those games and pictures set mood, scale and fidelity only. **Every place is original**: no copied building, layout or landmark, and the generators' layouts are the team's own. The owner does not want throwaway tests or proofs: the places built here (`gate_court`, `hill_town`, `high_burg`, `sunken_temple`; working names) are kept in the game and the owner moves their marks.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: How places are made | Two committed sources (layout, script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and the id list; the bake never writes a layout | HIGH |
| ADR-0002: The rendering path | Compatibility; grounded and plain shaders; `CUSTOM0` carries `s` and the haze colour; one sun; rooms on 18 light layers; only movers cast | HIGH |
| ADR-0008: Scene management and area loading | A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger | HIGH |
| ADR-0010: Collision, bodies and navigation | Static bodies only in the engine; parts moved by `PartMover`; ground kinds by face; one nav map per size class | HIGH |
| ADR-0013: Performance budgets and the reference machine | Counts block now (1,000 draw calls and 300,000 primitives in the worst view, 512 MB held place, 5 s load); times are proposals | HIGH |
| ADR-0007: Data, configuration and text | Every knob is JSON under `assets/data/`, read at Boot against schemas | LOW |
| ADR-0004: Frame order, modes and clocks | Parts move in `w4_bodies`; the world clock stops with the world (story 054) | HIGH |
| ADR-0003: What a save can identify | Proposed; story 055 only | HIGH |
| ADR-0020: Layered places, visibility and activity | Pieces (a room's share of a cell); a sampled visibility table and a route graph per size class baked into the manifest; `PieceCuller` hides what the eye piece's row rules out; other places shown as far forms in a far picture; `view_far` per place; the counts of Decision 8 and the 192 MiB texture budget checked at the bake (stories 021, 022, 068 to 078) | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-movement-017 | The world's measure checked on a built place (passages, risers, slopes, platforms, gaps, arrivals, every walkable face named) | ADR-0001 Decision 15 (story 013) |
| TR-movement-022 | Each area marks its lowest point and the ground the party cannot stand | ADR-0001 Decision 14 (stories 012, 015) |
| TR-behaviour-014 | The same, for creatures | ADR-0001 Decision 14 |
| TR-roster-016 | A barring kind stands only where the clear way fits it; a rank 4 or 5 kind is seen from `read_range` | ADR-0001 Decision 7 (placement checks; their roster data comes from the roster epic) |

**Requirements covered by Accepted ADRs**: 4 / 4 (ADR-0001 accepted 2026-12-14)

### Untraced Requirements

The owner's goals above are not GDD requirements and have no TR id. System 14 (Shortcuts and mechanisms) has no GDD: stories 050 to 054 build the pipeline's side of it only.

## Blocked Parts

- **Rooms, visibility and drawing** (stories 021, 022): unblocked 2026-12-14. ADR-0020 is that record; both stories were rewritten against its Decisions 1 to 3, and its remaining place-pipeline work is stories 068 to 078.
- **A puzzle's saved state** (story 055): ADR-0003 is Proposed.
- Nothing here rests on ADR-0014 (figures). A shrine's figure is the Figures epic's.

## Stories

The stories are in dependency order: each depends only on earlier ones. They are small to medium; the count is above the 25 to 40 first asked because the owner's later notes added the vegetation, props, sky and distance, layers and visibility, and every kit has its own look story.


### The spine: one tiny real place baked, loaded and walked (001 to 019)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [The manifest and its records are resources that save and load with every field, and a ground kind is read from a face number](story-001-place-data-classes-round-trip.md) | Logic | Complete | 2 | ADR-0001, ADR-0008 |
| 002 | [`PlaceBuilder` records triangles under a room, a shader and a ground kind, draws chance only from `seed_for`, and fails a bad call by its name and count](story-002-builder-core-rooms-seeds-surfaces.md) | Logic | Complete | 2 | ADR-0001, ADR-0002, ADR-0007 |
| 003 | [The builder's shape calls make closed, outward-wound, seeded solids, and cards and sprites that collide with nothing](story-003-builder-shape-calls.md) | Logic | Complete | 2 | ADR-0001, ADR-0002 |
| 004 | [A layout scene's marks, lines and knobs are read by name, a missing one fails by name, and reading never changes the file](story-004-layout-nodes-and-reader.md) | Integration | Complete | 2 | ADR-0001 |
| 005 | [`ids.txt` is checked for Decision 9's eight faults, a new placement id is made by rule, and a `part(` call with a built id fails CI](story-005-ids-list-and-part-id-check.md) | Logic | Complete | 2 | ADR-0001 |
| 006 | [Corners from separate calls weld to one vertex, T-junctions split, and every triangle across a cell border is cut once, the same on both sides](story-006-weld-and-cut-at-cell-borders.md) | Logic | Complete | 2 | ADR-0001 |
| 006b | [The weld keeps a sprite's triangles, whatever their area, so sprites reach their cells](story-006b-weld-keeps-sprite-triangles.md) | Logic | Complete | 2 | ADR-0001 |
| 007 | [`bake_place.gd` runs the bake's steps in Decision 6's order under Jolt, fails with a nonzero exit on any error, and gives the same data twice](story-007-the-bake-process.md) | Integration | Complete | 2 | ADR-0001, ADR-0010, ADR-0013 |
| 008 | [Sun and sky light and the share of sun are baked at every vertex over the whole place, edges are split where the share changes, and the two shadow tones are derived](story-008-light-and-sun-share-in-vertices.md) | Logic | Complete | 2 | ADR-0001, ADR-0002 |
| 009 | [Every lit triangle's room is checked against `room_at()`, rooms get light layers by ADR-0002's sharing rule, and more than 18 fails the bake](story-009-rooms-openings-and-light-layers.md) | Logic | Complete | 2 | ADR-0001, ADR-0002 |
| 009b | [Two rooms share a light layer only under the chained-mask rule, so no light can reach both](story-009b-layer-sharing-for-chained-masks.md) | Logic | Complete | 2 | ADR-0002 (amended 2026-12-14) |
| 010 | [Every vertex's haze colour is `HazeFade.colour_at()`, triangles near openings are cut for it, and no edge beside an opening is longer than `haze_fade_edge`](story-010-haze-colour-and-opening-cuts.md) | Logic | Complete | 2 | ADR-0001, ADR-0002 |
| 011 | [Each cell is written as a scene of meshes only, one mesh per room and shader, with casting off, shared materials and a packing that passes the picture test](story-011-cells-written-and-packed.md) | Integration | Complete | 2 | ADR-0001, ADR-0002 |
| 012 | [Collision is written in chunks of at most 2,500 triangles, both faces collide, each face has its ground kind, and each cell carries a probe that proves it](story-012-collision-chunks-kinds-probes-bound.md) | Integration | Complete | 2 | ADR-0001, ADR-0010, ADR-0008 |
| 013 | [One navigation mesh per cell and size class reaches the cell's edge and joins its neighbour's, and the bake reports rule 25's faults](story-013-navigation-per-size-class.md) | Integration | Complete | 2 | ADR-0001, ADR-0010, ADR-0008 |
| 013b | [The bake runs navigation as a step, writes each cell's meshes and the manifest's classes, and drops floor sealed under a solid](story-013b-nav-step-in-the-bake.md) | Integration | Complete | 2 | ADR-0001, ADR-0010 |
| 013c | [The rule-25 report also names gap candidates, ridden tops too small to stand on, and walkable faces with no ground kind](story-013c-rule25-gaps-tops-and-kinds.md) | Logic | Complete | 2 | ADR-0001 |
| 014 | [A part is baked where it stands as its own scene and shape with its id, left out of the cell, in one of two styles](story-014-parts-moving-and-baked.md) | Integration | Complete | 2 | ADR-0001, ADR-0010 |
| 015 | [Marks are set on the ground by a stated rule, the manifest is written, and the report lists moved marks, notes, ids, retired ids and the map](story-015-snapping-manifest-and-report.md) | Integration | Complete | 2 | ADR-0001, ADR-0013 |
| 016 | [`bake_all.gd` bakes every place one process each and kills a stuck one, and the layout root's button bakes and reloads a preview that is never saved](story-016-bake-commands-button-and-preview.md) | Integration | Complete (owner's loop open) | 2 | ADR-0001 |
| 017 | [`gate_court`, a small real place, is baked, loaded through World structure's path and walked from its arrival, through its gate and up its stair, with a creature's path across a cell border](story-017-gate-court-baked-and-walked.md) | Integration | Complete | 2 | ADR-0001, ADR-0008, ADR-0010, ADR-0013 |
| 018 | [`gate_court` reads as baked light and haze in vertices on the project's shaders, and the art-director signs its stills](story-018-gate-court-look-signed-off.md) | Visual/Feel | Done | 2 | ADR-0001, ADR-0002 |
| 019 | [The game's marking mode records marks with notes and pictures, and Apply marks writes them into the open layout with a new id each](story-019-apply-marks-and-marking-mode.md) | UI | Ready | 2 | ADR-0001 |

### Layers, folds, rooms and visibility (020 to 022)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 020 | [A place script stacks layers and joins them by stairs, shafts, lifts, drops, ladders and far-side shortcuts, and the bake reports the route graph, loops and one-way joins](story-020-layers-folds-and-joins.md) | Logic | Done 2026-12-14 (route graph, loops, one-way joins, reach, clearance; ladders off until a climb rule) | 2 | ADR-0001, ADR-0010 |
| 021 | [The bake writes, for every piece, the pieces and far forms seen from anywhere in it, by rays from the walkable eye samples, and reuses the table while its hash is unchanged](story-021-room-visibility-table.md) | Logic | Done 2026-12-14 (seen_bits per piece by eye-sample rays, reused by inputs hash; 0.42 s cold on gate_court) | 2 | ADR-0020 (D2), ADR-0001, ADR-0002 |
| 022 | [`PieceCuller` hides, when the eye changes piece, every cell mesh and part picture the eye piece's row rules out, through the rendering server, so a crowd one floor down costs nothing to draw](story-022-drawing-follows-the-table.md) | Integration | Done 2026-12-14 (PieceCuller hides by the eye piece's row through one server seam, 0.025 ms a crossing; the on/off picture is owed to 077) | 2 | ADR-0020 (D3), ADR-0002, ADR-0008, ADR-0013 |

Build order for 021 and 022 (they keep their numbers so earlier references stay valid): 068, then 021, then 076, then 022.

### The terrain kit (023 to 030)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 023 | [Ground height is made from authored valley, ridge, pass, basin, cliff and crag shapes, and noise alone cannot make a mountain](story-023-control-shapes-to-height-field.md) | Logic | Done 2026-12-15 | 2 | ADR-0001 |
| 024 | [The height field becomes triangles that follow it, cliffs become walls, each face gets its ground kind, and a cell over its triangle budget fails](story-024-terrain-mesh-cliffs-ground-kinds.md) | Integration | Done | 2 | ADR-0001, ADR-0010, ADR-0013 |
| 025 | [A road line becomes a flattened strip with shoulders and cross-fall, its ground kind is the road's, and a road along the sun's line warns](story-025-roads-as-flattened-strips.md) | Logic | Done | 2 | ADR-0001, ADR-0010 |
| 026 | [An area's parts are zones with declared boundaries, every boundary has a treatment, and a zone leaks only through its thresholds](story-026-zones-and-readable-boundaries.md) | Logic | Done | 2 | ADR-0001, ADR-0010 |
| 027 | [Ponds and rivers are water planes on shelving banks, deep water is a collision top with edge walls, and a river only runs downhill](story-027-water-ponds-rivers-deep-water.md) | Integration | Done | 2 | ADR-0001, ADR-0010, ADR-0002 |
| 028 | [Rock is built as large chunky faceted masses and cliff faces, seeded, flat-shaded, with a walkable ledge where a trail runs](story-028-rock-masses-and-faceted-cliffs.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |
| 029 | [Ground kinds blend softly into each other on the blend shader with at most three tiles a triangle, from a kind-to-texture table](story-029-ground-blends-and-photo-textures.md) | Integration | Done | 2 | ADR-0001, ADR-0002 |
| 030 | [A waterfall is a scrolling sheet from lip to foot with a mist card at its foot, scrolled by `world_time` and never by `TIME`](story-030-waterfall-sheet-and-mist-card.md) | Integration | Done | 2 | ADR-0001, ADR-0002 |

### Vegetation and props (031 to 036)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 031 | [A plant is a seeded, parameterised spec built as meshes and cutout cards, and plants over their card or overdraw budget fail the bake](story-031-vegetation-contract-and-budgets.md) | Logic | Done | 2 | ADR-0001, ADR-0002, ADR-0013 |
| 032 | [Broadleaf trees and birches are tapered trunk meshes with root ridges and leaf-cluster cards on their branches, at three sizes](story-032-broadleaf-and-birch-trees.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |
| 033 | [Pines and firs are needle-card trees, and bare many-branched trees are branching silhouettes with a one-card far version](story-033-conifers-and-bare-trees.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |
| 034 | [Bushes, grass, reed and flower cards and lily pads are placed by the ground and water under them, within the card and overdraw budgets](story-034-bushes-grass-reeds-flowers-lily-pads.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |
| 035 | [Post-and-rail fences (whole or broken) follow a line on the ground, and headstones lean and sink into it, all seeded and parameterised](story-035-fences-and-headstones.md) | Logic | Done | 2 | ADR-0001 |
| 036 | [Carts, wells, crates and shrine niches are built at the kingdom's fixed scale-giver sizes, never scaled to suit a view](story-036-carts-wells-crates-and-shrines.md) | Logic | Done | 2 | ADR-0001 |

### Sky, distance, long sight and composition (037 to 040)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 037 | [A place gets a painted overcast sky and a coloured haze (blue night, brown fog, lilac valley) from presets chosen by a knob](story-037-painted-sky-and-per-place-haze.md) | Integration | Done | 2 | ADR-0001, ADR-0002 |
| 038 | [Far ridges and mountains are layered silhouettes each paler than the nearer, and every landmark has a cheap far form with its own top profile](story-038-far-forms-layers-and-landmarks.md) | Logic | Done | 2 | ADR-0001, ADR-0002, ADR-0013 |
| 039 | [A place's worst view stays within 1,000 draw calls and 300,000 primitives, its held memory within 512 MB and its load within 5 s, and a place over them fails](story-039-long-sight-budgets-measured.md) | Integration | Done | 2 | ADR-0013, ADR-0001 |
| 040 | [A place script can require that a path leads the eye to a landmark and that each layer of distance is paler, and the bake checks both](story-040-composition-rules-for-place-scripts.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |

### The architecture kit (041 to 049)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 041 | [Every kit piece is built through one contract with a triangle budget, and ashlar walls have irregular seeded courses and blocks](story-041-kit-contract-and-ashlar-walls.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0002, ADR-0013 |
| 042 | [Round arches, arcades and columns are built from seeded voussoirs and drums, and an arch between rooms declares its opening from its clear rectangle](story-042-arches-arcades-columns.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0002 |
| 043 | [Stairs and switchbacks rise between two marks at equal risers, and terraces step ground up behind battered retaining walls](story-043-stairs-switchbacks-terraces-retaining-walls.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0010 |
| 044 | [Towers, keeps and ramparts with walkways and crenellations are built floor by floor as rooms, with a top profile no other landmark shares](story-044-towers-keeps-ramparts.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0002, ADR-0010 |
| 045 | [Stone bridges on piers span long and high, rope-and-plank bridges sag, and every deck collides on both faces and keeps its underside clear](story-045-bridges-on-piers-and-rope-bridges.md) | Logic | Done | 2 | ADR-0001, ADR-0010 |
| 046 | [Gates are open diagonal lattices with a ring, portcullises and drawbridges are parts at rest, and each declares the opening it closes](story-046-gates-portcullis-drawbridge-geometry.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0010 |
| 047 | [Houses come in three sizes with boards-on-rafters roofs, a door on the street side, and a room only when marked enterable](story-047-roofs-and-houses-three-sizes.md) | Logic | Done 2026-12-15 | 2 | ADR-0001, ADR-0002 |
| 048 | [Any piece can be kept, yielding or swallowed, changing its outline first, and a ruin never closes a route its kept form had](story-048-ruin-and-weathering-variants.md) | Logic | Done | 2 | ADR-0001, ADR-0002 |
| 049 | [Light in the vertices is darker in inner corners and where things meet the ground, and open ground is unchanged](story-049-corner-and-base-darkening-baked.md) | Logic | Done 2026-12-15 (off in shipped places until 066) | 2 | ADR-0001, ADR-0002 |

### Moving parts and puzzles (050 to 055)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 050 | [Lifts, doors and rotating bridges are parts with poses, a swept path that hits nothing, and a ridden top a party can stand on](story-050-lifts-doors-rotating-bridges.md) | Integration | Done | 4 | ADR-0001, ADR-0010 |
| 051 | [Pressure plates, levers and counterweights are placements and parts that name what they drive, and a bad name fails the bake](story-051-plates-levers-counterweights.md) | Logic | Done | 4 | ADR-0001, ADR-0010 |
| 052 | [A place script declares a puzzle's elements, states, rules and goal, and the manifest carries it](story-052-puzzle-declaration-in-the-place-script.md) | Logic | Done | 4 | ADR-0001 |
| 053 | [The bake searches every declared puzzle's states and fails one that cannot be solved or can leave the party stuck, naming the state](story-053-puzzle-solvable-and-never-stuck.md) | Logic | Done | 4 | ADR-0001, ADR-0010 |
| 054 | [At run time a puzzle's state moves its parts through their poses, a lever opens `gate_court`'s gate, and the solver's solution reaches the goal](story-054-puzzle-state-drives-parts.md) | Integration | Done | 4 | ADR-0001, ADR-0010, ADR-0004 |
| 055 | [A puzzle's state is saved and restored, and a re-baked place keeps the party's solved shortcuts](story-055-puzzle-state-in-the-save.md) | Integration | Blocked | 4 | ADR-0003, ADR-0001 |

### Layout generators and the first real places of each kind (056 to 062)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 056 | [A layout generator writes marks from a seed into a layout without ever moving or deleting what the owner has done](story-056-layout-generator-contract.md) | Integration | Done | 4 | ADR-0001 |
| 057 | [A town is generated from a street graph: gates, a main street, a market at the crossing, a temple on the height, lanes, houses fronting streets and walls](story-057-town-layout-generator.md) | Logic | Done | 4 | ADR-0001, ADR-0010 |
| 058 | [`hill_town`, a real walled town on a hill, is generated, scripted from the kit, baked within budget and walked from gate to temple](story-058-hill-town-baked-and-walked.md) | Integration | Ready | 4 | ADR-0001, ADR-0008, ADR-0013 |
| 059 | [A tiered burg is generated as a route graph with loops, shortcuts that open from the far side, and a landmark ahead and one behind at every tier](story-059-vertical-burg-route-generator.md) | Logic | Ready | 4 | ADR-0001, ADR-0010 |
| 060 | [`high_burg`, a real tiered burg, is generated, built from the kit, baked within budget and walked up through a shortcut that opens from the far side](story-060-high-burg-baked-and-walked.md) | Integration | Ready | 4 | ADR-0001, ADR-0008, ADR-0013 |
| 061 | [Dungeon and temple room graphs are generated with loops, stacked floors and puzzle templates, within the 18 light layers](story-061-dungeon-and-temple-room-graph-generator.md) | Logic | Ready | 4 | ADR-0001, ADR-0010 |
| 062 | [`sunken_temple`, a real temple dungeon with a lift, levers and a plate, is generated, built, baked and solved on foot](story-062-sunken-temple-baked-and-walked.md) | Integration | Ready | 4 | ADR-0001, ADR-0008, ADR-0013 |

### The look: art-director sign-off (063 to 067)

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 063 | [Terrain, rock, ground blends, ponds, rivers and the waterfall read as the owner's references, and the art-director signs their stills](story-063-look-terrain-rock-ground-water.md) | Visual/Feel | Ready | 4 | ADR-0001, ADR-0002 |
| 064 | [Trees, conifers, bare trees, ground cover, fences, headstones, carts, wells and shrines read as the owner's references, and the art-director signs their stills](story-064-look-vegetation-and-props.md) | Visual/Feel | Ready | 4 | ADR-0001, ADR-0002 |
| 065 | [Painted skies, coloured haze, layered far silhouettes and a path that leads to a landmark read as the owner's references, and the art-director signs their stills](story-065-look-sky-distance-composition.md) | Visual/Feel | Ready | 4 | ADR-0001, ADR-0002 |
| 066 | [Ashlar walls, arches, columns, stairs, terraces and corner darkening read as one masonry in light, and the art-director signs their stills](story-066-look-masonry-stairs-arches.md) | Visual/Feel | Ready | 4 | ADR-0001, ADR-0002 |
| 067 | [Towers, keeps, ramparts, houses, stone and rope bridges and lattice gates read as the owner's references, and the art-director signs their stills](story-067-look-buildings-bridges-gates.md) | Visual/Feel | Ready | 4 | ADR-0001, ADR-0002 |

### Layered places: pieces, the route graph, far forms, checks and culling (068 to 078, ADR-0020)

Added 2026-12-14 by the producer from ADR-0020's "What the epics must build". The rendering half (`LightPool`'s hidden lights, the far viewport and camera, the far shader, the compression picture checks) is period rendering stories 032 to 036; the creature half is creature behaviour stories 101 to 106.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 068 | [The bake numbers every piece, one room's share of one cell, writes `pieces` and `piece_lookup`, and `PieceTable.piece_at` gives a point's piece, or -1, without allocating](story-068-pieces-and-piece-at.md) | Logic | Done 2026-12-14 (pieces and piece_lookup in the manifest; PieceTable.piece_at allocates nothing; eye samples to 021, far forms to 070) | 2 | ADR-0020 (D1) |
| 069 | [The bake writes a route graph per size class, pieces joined where navigation polygons meet, and every edge a part's swept box crosses is a gate open only while that part's owner says its way is open](story-069-route-graph-per-size-class.md) | Logic | Done 2026-12-15 (gates inside a piece to a follow-up, ruling 3) | 2 | ADR-0020 (D6, D7), ADR-0010 |
| 070 | [The kingdom layout places every place, and each place shown across a fold is baked as a far form from its open-air exterior, simplified on a distance grid and put in the world picture or the far picture](story-070-kingdom-layout-and-far-forms.md) | Logic | Ready | 2 | ADR-0020 (D4) |
| 071 | [A far form keeps every anchored landmark's top profile within one pixel, brings its treeline, and takes its colour from the far place's own bake, and a stale far form is a warning](story-071-far-forms-keep-profile-treeline-colour.md) | Integration | Ready | 2 | ADR-0020 (D4, conditions 1 to 3) |
| 072 | [Each place's `view_far` is baked from its longest sight plus 5 percent, kept within 300 to 4,000 m, and the far picture's `far_near` and `far_far` are written beside it](story-072-view-far-baked-per-place.md) | Logic | Ready | 2 | ADR-0020 (D4, D8), ADR-0017 |
| 073 | [The bake refuses a place past ADR-0020's counts: creature placements, far forms and the far picture, collision triangles, and it reports the estimated load frames](story-073-bake-checks-adr-0020-counts.md) | Logic | Ready | 2 | ADR-0020 (D8), ADR-0013 |
| 074 | [A place's textures, as the engine holds them, stay within 192 MiB, and no figure sheet, sky or interface picture is ever imported compressed](story-074-texture-budget-and-never-compress.md) | Logic | Ready | 2 | ADR-0020 (D10), ADR-0013 |
| 075 | [The bake reports every walkable spot from which more creature placements are candidates than the 24 Active slots, with the count and a mark on the map picture](story-075-spots-over-the-creature-cap.md) | Logic | Ready | 4 | ADR-0020 (D6) |
| 076 | [The loader records each piece's mesh instance RIDs and each part picture's in `PlaceRenderView`, puts the world-layer far forms under `Place`, and builds the far world at load](story-076-loader-records-piece-rids.md) | Integration | Done 2026-12-14 (piece mesh and part picture RIDs per place; far forms moved to 070) | 2 | ADR-0020 (D3, D4), ADR-0008 |
| 077 | [In CI every baked place draws the same picture with `PieceCuller` on and off from every eye of its benchmark route and 500 seeded walkable eyes, and its worst view stays within the counts with culling on](story-077-culling-never-changes-the-picture.md) | Integration | Done 2026-12-14 (0 pixels over 501 eyes on gate_court, which hides nothing; a hiding place is 090) | 2 | ADR-0020 (D2, Validation 1, 2), ADR-0013 |
| 078 | [In the non-release marking mode a key turns culling off and on, and the owner can mark what vanished at that spot](story-078-culling-key-in-marking-mode.md) | Integration | Ready | 2 | ADR-0020 (D2), ADR-0001 |
| 079 | [A mover's shadow takes the shadow tone of the ground it falls on: `sun_keep` is baked per corner in the shader's light space, written in `CUSTOM1`, and used by the sun's cut](story-079-shadow-tone-per-corner.md) | Logic | Complete | 2 | ADR-0001 (D6, revised 2026-12-14), ADR-0002 (D7) |
| 080 | [The finer sun split at a quarter of its cost with gate court's stills unchanged, the light reused by hash, and seconds per step in the report](story-080-finer-sun-split-at-a-quarter-light-reused-by-hash.md) | Logic | Done | 2 | ADR-0001 (amendment 2026-12-14 (d)), ADR-0013 (amendment 2026-12-14 (b)) |
| 081 | [Report lines: the pieces within route reach and the activity job's frames per class, and the floor under cover](story-081-report-route-reach-job-frames-and-floor-under-cover.md) | Logic | Done 2026-12-14 (floor under cover; route reach on a baked graph to 069) | 2 | ADR-0020 (amendment 2026-12-14 (b)), ADR-0001 (amendment 2026-12-14 (d)), ADR-0002 (amendment 2026-12-14 (fourth)) |
| 082 | [A figure in the passage: the shade patch under cover at least 20 in 255, checked in a gate court picture before anything changes](story-082-a-figure-in-the-passage-patch-under-cover.md) | Visual/Feel | Ready | 2 | ADR-0002 (amendment 2026-12-14 (fourth)), ADR-0001 |
| 083 | [`face_keep` written beside `face_light`, and `ground_keep` in the figure shader](story-083-face-keep-beside-face-light-and-ground-keep.md) | Logic | Blocked (ADR-0014 Proposed; figure shader not built) | 2 | ADR-0014 (amendment 2026-12-14 (second)), ADR-0001 (D6) |
| 084 | [The bake tools name no class in a loop, so `bash tests/run.sh place_` ends with nothing leaked](story-084-the-bake-tools-name-no-class-in-a-loop.md) | Logic | Done | 2 | ADR-0001 |
| 085 | [The gate court's east wall holds a party sliding along it: no hitch, no stick, no walking into the wall](story-085-the-gate-court-east-wall-holds-a-sliding-party.md) | Logic | Done 2026-12-14 (the walker's stop rule, ADR-0010 amendment (seventh): every wall and lift stop ends 1 mm clear; criterion 4 to 086) | 2 | ADR-0001, ADR-0010 (amendment 2026-12-14 (seventh)) |
| 086 | [A bake check slides the walker's own sweep along each solid wall, and the bake lists any wall the body passes](story-086-a-bake-check-presses-the-walkers-sweep-along-each-wall.md) | Logic | Ready | 2 | ADR-0001 (D15), ADR-0010 (amendment 2026-12-14 (seventh)) |
| 087 | [The gate court's stair and paving read worn by feet and weather, not geometric, and still walk and measure as before](story-087-the-gate-courts-stair-and-paving-read-worn-not-geometric.md) | Visual/Feel | Done 2026-12-14 (art director signed the court and close-up wear under creative director ruling 57; game designer signed the walk; stair outline to 088, bake margin to 089) | 2 | ADR-0001, ADR-0010, ADR-0020 (D8) |
| 088 | [A worn flight's treads differ in length, and its open side, back corners and riser ends follow them](story-088-a-worn-flights-treads-differ-in-length.md) | Visual/Feel | Done 2026-12-14 (treads cut up to 0.06 m; art director signed; the upper outline mark missed under creative director ruling 1 (A)) | 2 | ADR-0001, ADR-0020 (D8) |
| 089 | [The gate court's cold bake keeps a fifth of its 60 s budget spare](story-089-the-gate-courts-cold-bake-keeps-a-fifth-of-its-budget-spare.md) | Logic | Done 2026-12-14 (cold bake 56.8 s to 28.9 s of steps, same output) | 2 | ADR-0001, ADR-0020 (D8) |
| 090 | [A small layered proving place, baked by CI, whose table hides pieces, so the culling check proves something](story-090-a-layered-proving-place-the-culler-must-hide.md) | Integration | Done 2026-12-14 (proving_stack: 5 pieces, 4 of 10 pairs hidden, 252 hidden over 501 eyes at 0 pixels; nav seam and clearance edge faults fixed) | 2 | ADR-0001, ADR-0020 |
| 091 | [A worn flight stands in stacked rooms: under a lintel, past its own head, and against tuck masses, without bake faults](story-091-a-worn-flight-stands-in-stacked-rooms.md) | Logic | Done 2026-12-15 | 2 | ADR-0001 |
| 092 | [A kit house's door is walked on baked navigation, and its windows are not measured as passages](story-092-a-kit-house-door-is-walked-and-a-window-is-not-a-passage.md) | Integration | Done 2026-12-19 | 2 | ADR-0001 |
| 093 | [The light bake's bury test reads a face hidden inside a solid as buried, whatever stands opposite it](story-093-the-bury-test-reads-a-face-hidden-in-a-solid-as-buried-on-any-ground.md) | Logic | Done 2026-12-19 | 2 | ADR-0001, ADR-0002 |
| 094 | [A place sets how finely the sun split cuts it, and near relief casts no baked sun shadow where the place says so](story-094-a-place-sets-how-finely-the-sun-split-cuts-it.md) | Logic | Done 2026-12-19 | 2 | ADR-0001, ADR-0002, ADR-0013 |
| 095 | [The hill town looks like a place, not a placeholder](story-095-the-hill-town-looks-like-a-place-not-a-placeholder.md) | Visual/Feel | Ready | 2 | ADR-0001, ADR-0002 |


### The first playable milestone

**Story 017 (`gate_court` baked and walked)** is the first place baked, loaded through World structure's path and walked end to end, with a frame retained. Story 018 is its look; story 019 gives the owner the marking mode and Apply marks; story 058 (`hill_town`), 060 (`high_burg`) and 062 (`sunken_temple`) are the first real places of their kinds. Story 017 waits on stories in other epics that are not written yet (World structure's loader and `PlaceRoot`, and `CylinderWalker`); its notes say what stands in until then.

### What the owner's loop looks like when it is done

The owner opens `assets/places/<place>/layout.tscn`, sees the baked place drawn as a preview under the marks, drags a mark or copies one, presses **Bake this place**, and sees the change in the next run; the same bake from a terminal; marks made in the game's marking mode applied with **Apply marks**; and a gridded map of the place. The owner's own run of this loop is recorded by story 016 and stays open until the owner has done it.

## Lead rulings needed

Each is a place where ADR-0001 is silent, or another record conflicts with it. The default is what the stories assume; the technical director or the owner may overrule it.

1. **Lead ruling needed:** ADR-0001's own Status line still reads Proposed. Default: treated as Accepted on 2026-12-14 on the owner's word (as its Revision History says); every story says so in its ADR status check. The coordinator updates the record's header.
2. **Lead ruling needed:** where the code lives. ADR-0001 fixes `tools/bake_place.gd`, `tools/bake_all.gd`, `tools/apply_marks.gd`, `tools/places/<place>/place.gd` and `assets/places/<place>/`, and says only that `HazeFade` is in "the game's code root". Default: the builder, bake steps, kit and generators in `tools/place/`; the resource classes the game reads in `src/world/place_data/`; `HazeFade` in `src/render/haze_fade.gd`; `room_at` in `src/world/room_at.gd`.
3. **Lead ruling needed:** who owns the loader. World structure's epic owns `PlaceRoot`, `LoadPlaceTask`, `CellJob`, `PlaceCatalog` and the files adapters; it has no story files yet. Default: this epic owns the data classes (story 001) and the end-to-end walk (story 017) and writes no loader of its own; the stories World structure writes read story 001's classes. If those stories are not written when 017 is reached, the technical director names the builder.
4. **Lead ruling needed:** generated layouts. ADR-0001 says the bake never writes a layout. Default: a separate generator tool (story 056) is the layout's first writer and afterwards add-only (never moves or deletes a mark the owner touched, never re-adds a retired id).
5. **Lead ruling needed:** additions to ADR-0001's manifest and builder interfaces, for the technical director to amend: `builder.puzzle(...)` and `PlaceManifest.puzzles` (story 052), `builder.pose(...)` and `PlacePart.poses` (story 050), `builder.layer(...)`, `builder.join(...)` and `PlaceManifest.joins` (story 020), `visibility` fields (story 021), shape settings read from `PlaceLine` node metadata (story 023), the knobs `sun_yaw`, `sun_pitch` and `haze_preset` (stories 008, 037). Default: built as written in those stories.
6. **Lead ruling needed:** rooms, visibility and activity (stories 021, 022). ADR-0001's rooms are scripted boxes with at most one open-air room, so a large outdoor area is one room and gives no culling, and ADR-0002 Decision 12's world camera draws every room layer (the layers cannot name more than 18 rooms). Default: a **visibility cell** (each room, and the open air cut into `visibility_sector` squares, 32 m to start) is the unit of the table; hiding is a `visible` flag on the per-room, per-shader meshes already in each cell scene, on movers by the cell they stand in, and on lights leaving the pool; which creatures think is Creature behaviour's and ADR-0010's think ring, not decided here. Both stories stay Blocked until the technical director's record exists.
7. **Lead ruling needed:** ladders. Party movement's rules have no climbing (step 0.4 m, slope 40 degrees). Default: a `ladder` join is baked as geometry and a `climb` placement and counts as a route edge only when the knob `ladders_traversable` is true (false until Movement has a rule) (story 020).
8. **Lead ruling needed:** massive scale against a whole-place load. ADR-0008 Decision 2 loads a whole place behind Loading and leaves streaming and far versions of cells as an open ask; ADR-0013 holds a place to 512 MB, 300,000 primitives and 1,000 draw calls in view and 5 s to load. Default: no streaming and no separate far cells; a place is sized to those counts (story 039 fails one over them) and a place's far views are cheap far forms in its rim cells (story 038). A larger world is more places joined by crossings. Streaming, if the owner wants a single huge place, is an ADR-0008 amendment.
9. **Lead ruling needed:** per-piece triangle, card and overdraw budgets (story 031 and 041). ADR-0013 gives only the 300,000 and 1,000 figures for a view. Default: the proposed per-piece numbers in `place_kit_budgets.json` (counts block, times do not), tuned from the first real place.
10. **Lead ruling needed:** texture and sky sources (stories 029, 037). The agents have no photograph library and the art bible wants small soft textures from photographs. Default: `technical-artist` supplies them; this epic consumes files named in `ground_look.json` and the sky table, and a real place with a flat-colour stand-in gets a bake warning.
11. **Lead ruling needed:** overlap with the period-rendering epic. Sky, haze and water shaders and the haze figures are that epic's (ADR-0002); this epic builds the geometry, cards and per-place data that use them and changes one shader line (story 030, a `world_time` scroll for `spatial_env_fall`; `render_check.sh` bans `TIME`). Default: period-rendering owns the shaders and signs that one edit; stories 037 and 038 pick values and build meshes only. Also shared: `HazeFade` (story 010 builds it, period-rendering story 031 calls it) and the picture test (story 011 uses period-rendering story 013's).
12. **Lead ruling needed:** overlap with system 14, Shortcuts and mechanisms, which has no GDD and is provisional owner of parts. Default: stories 050 to 054 build poses, triggers, the puzzle data, the solver and a stand-in runner only; system 14's design replaces the runner.
13. **Lead ruling needed:** puzzle solvability zones (story 053). Default: zones are layers, rooms and `zone()`s the script declared, checked against navigation at rest; the check is conservative toward failing.
14. **Lead ruling needed:** the scale-giver sizes (story 036) are proposals; the level-design lead confirms them in `gate_court`.
15. **Lead ruling needed:** which houses are enterable (story 047). Default: none unless marked, bounded by the layer limit of 18.
16. **Lead ruling needed:** working names of the real places (`gate_court`, `hill_town`, `high_burg`, `sunken_temple`) and the first place's role; the narrative lead may rename them before any save exists (a rename later needs ADR-0003's format step).
17. **Lead ruling needed:** the sun. Default: each place's `sun_yaw` and `sun_pitch` knobs set its direction, at least 20 degrees off its main paths (period-rendering story 016, ruling 2), checked by story 025's warning.
18. **Ruled (2026-12-14): accepted, see ruling 14.** The count. 67 stories against the 25 to 40 first asked; the extra is the vegetation, props, sky and distance, layers and visibility, and five look stories added by the owner's later notes.
19. **Ruled (2026-12-14): default accepted.** story 038 against ADR-0020 Decision 4 (story 070). Default: 038's `far_layer` ridges stay for land that belongs to no place; its landmark far forms in rim cells are replaced by story 070's far forms; 038 is re-read before `/story-readiness`.
20. **Ruled (2026-12-14): default accepted.** Stories 015 and 039 are edited to the new figures when 073 and 074 land. story 015's placement check against `creatures_awake_max` (24) is superseded by `creatures_placed_max` (256, story 073), and story 039's "256 MB of textures" by 192 MiB (story 074). Default: both stories read the new figures when 073 and 074 land.
21. **Ruled (2026-12-14): split by reader.** A figure the game never reads (the ray counts and the eye and jump heights) goes in `tools/place/data/visibility_knobs.json` (ruling 15). A figure the game reads at run time stays in `assets/data/world/world_visibility_knobs.json` with a `Schema` registered at Boot. The technical director's next ADR-0020 revision records the split. The question was: `VisibilityKnobs` path (story 021). ADR-0020 names `assets/data/world/world_visibility_knobs.json`; ruling 15 puts bake-only figures in `tools/place/data/`. Default: the ADR's path.
22. **Ruled (2026-12-14): default accepted.** `PieceCuller` (story 022) and the loader's RIDs (story 076) are code of the render bridge and of World structure. Default: tracked here as ADR-0020 lists them under the place pipeline; the code goes in `src/render/` and World structure's files, signed by those epics' leads.
23. **Ruled (2026-12-14): default accepted.** the `RouteGates` adapter is system 14's, which has no epic; story 069 gives the base and a fake. Default: story 054's stand-in runner implements it until system 14 is designed.
24. **Ruled (2026-12-14): default accepted.** The technical director adds ADR-0020's rules to the control manifest as the next manifest revision. the control manifest (2026-12-13.2) carries no ADR-0020 rule yet. Default: stories 021, 022 and 068 to 078 quote ADR-0020's Implementation Guidelines as their rules until the technical director adds them.
25. **Ruled (2026-12-14).** `tools/ci/part_id_check.sh` (story 005) runs in the CI workflow as its own step after the tests. The devops-engineer wires it in when the CI workflow is next revised. Until then, the lead runs it with each place-pipeline verify.

## Lead rulings (2026-12-14)

1. ADR-0001 is Accepted (2026-12-14, commit 6392562), on the owner's words quoted in its Status.
2. Code locations are accepted as proposed:
   - builder, bake, kit and generators go in `tools/place/`;
   - the classes the game reads go in `src/world/place_data/`;
   - `HazeFade` is `src/world/haze_fade.gd` (changed 2026-12-14, story 010 ruling 1), and `room_at` is `src/world/room_at.gd`.
3. World structure owns the loader. This epic owns only the data classes (story 001) and the walk (story 017).
4. A generator writes a layout first, and after that it only adds. The bake never writes a layout.
5. The additions ADR-0001 needs are taken to the technical director for one amendment: puzzles, poses, layers and joins, the visibility fields, shape settings read from `PlaceLine` metadata, and the sun and haze-preset knobs. That amendment comes after the visibility and activity record.
6. Stories 021 and 022 stay Blocked until the technical director's record on rooms, visibility and creature activity exists.
7. Ladders are accepted as proposed: a `ladder` join is baked, but it cannot be walked until party movement has climbing and `ladders_traversable` is turned on.
8. The owner asked for "absolutely massive scale". The default (no streaming; a place sized to ADR-0013's counts, far views as cheap far forms in rim cells; a larger world made of more places joined by crossings) holds only until the technical director rules. That ruling is part of the same visibility and activity work. If one huge continuous place is needed, ADR-0008 is amended. No story here assumes either answer before then.
9. Per-piece budgets are counts that block. Times do not block. All are proposed numbers in `place_kit_budgets.json`.
10. Textures and sky paintings come from the technical-artist: procedural photo-style tiles and painted panoramas, made in-house with no paid service. The art bible's Section 6 sizes govern.
11. The overlaps with period-rendering are accepted as written:
    - the shaders and `HazeFigures` stay period-rendering's;
    - story 037's `haze_presets.json` and sky dome are this epic's, and the dome is wound toward the eye (period-rendering story 021, ruling 5);
    - story 030's one-line scroll in `spatial_env_fall.gdshader` from `world_time` follows period-rendering story 021, ruling 9.
12. Stories 050 to 054 build poses, triggers, puzzle data, the solver and a stand-in runner. System 14's design, when written, takes them over.
13. The defaults in rulings 13 to 17 are accepted: puzzle zones; scale-giver sizes, confirmed in `gate_court`; no enterable houses unless marked; working place names; and the sun at least 20 degrees off main paths, with a bake warning.
14. The count of 67 stories is accepted. The owner's later directions account for the growth.
15. (Added after stories 001 to 003.) Bake-only data goes in `tools/place/data/`, never in `assets/data/`. `place_kit_budgets.json` and every other bake figure live there. ADR-0020 is Accepted (2026-12-14), so stories 021 and 022 are no longer blocked by ruling 6; their briefs follow ADR-0020's Decisions 1 to 3.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of ADR-0001 that this module owns is verified (its Validation Criteria list), including the owner's loop on the owner's own machine (story 016)
- Logic and Integration stories have passing tests in the test root (`tests/unit/places/`, `tests/integration/places/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` and, for looks, the art-director's sign-off
- The same sources baked twice give the same data, and no layout is ever written by the bake
- Nothing marked Blocked above is built before its record exists and is accepted
