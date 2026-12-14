# ADR-0020: Layered places: what is drawn, what thinks, and how far the eye reaches

## Status

Accepted (2026-12-14), by the owner's explicit confirmation. The coordinator put a plain summary of
this record to the owner (pieces and the visibility table; 24 Active and 24 Still creatures;
waking; far forms to 8 km; 192 MiB of textures), ending "Do you approve ADR-0020?". The owner
answered: "i auto approve everything". The technical director takes that answer, given to that
question about this record by name, as the owner's explicit confirmation, and sets `Accepted`.
The game-designer's reading and the art director's word (both "agree with changes", sections at
the end) are folded into the Decisions below; see Revision History.

> **Who may move this to `Accepted`: the owner, or `technical-director` on the owner's explicit
> confirmation. No other agent, and no skill on its own.**

**The amendments now take effect.** The "Amendment 2026-12-14" sections this record wrote at the
end of ADR-0001, ADR-0002, ADR-0008, ADR-0010, ADR-0013, ADR-0017 and ADR-0018 govern from
2026-12-14. The one at the end of ADR-0014 is an ask of a record still Proposed and takes effect
when ADR-0014 is accepted.

**GDD rules the game-designer said must be amended** (the game-designer drafts them for the owner;
this record does not edit the GDDs). In `design/gdd/creature-behaviour.md`:

- **Rule 3**: "each living creature thinks" becomes "each Active creature thinks"; Still and
  Dormant creatures are quiet and keep their record (Decision 5).
- **Rule 40**: names the three tiers beside "When the party leaves an area its creatures stop
  thinking".
- **Rules 6 and 7 and formula 1**: senses measured flat were written for one floor; add "across a
  floor" (`floor_gap`), footsteps never crossing a floor, and loud events crossing only by route
  within `hear_range` of path (Decision 6).
- **Rule 11**: a cry reaches a pack member across a floor only by route within `cry_range` of path.
- **Rule 10** is kept, and this record now follows it: harm makes a Still creature Hunting in the
  frame of the harm (Decision 7).
- Rule 23 already says creatures come by route only; no change asked.

## Date

2026-12-14

## Last Verified

2026-12-14, Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf), the agents' cloud container, Linux.
The technical director ran five probes for this record in a scratch folder (not kept in the
repository: this task wrote only this record and the amendments; each is described closely enough
to run again, and the first story of each epic below re-runs and keeps the one it rests on). All
under Xvfb with the Compatibility renderer (`gl_compatibility`, `--rendering-driver opengl3`, Mesa
llvmpipe), so every count is exact and every picture is a software picture:

| Probe | What it showed (MEASURED) |
|---|---|
| V1 occlusion culling under Compatibility | A 40 by 20 m quad as an `ArrayOccluder3D` (vertices and indices set from script with `set_arrays`) in an `OccluderInstance3D`, with `rendering/occlusion_culling/use_occlusion_culling` on: 100 boxes behind it were culled, `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME` 101 to 1, at frame 30. In a first run read at frame 10, none were culled yet: culling begins some frames after the occluder appears. With the occluder hidden, or the viewport's `use_occlusion_culling` false: 101 |
| V2 what a visibility range measures to | An instance whose origin stood 50 m from the eye and whose triangle stood about 5 m from it, `visibility_range_end` 30: drawn. The distance is to the instance's bounds, not its origin |
| V3 the cost of hiding instances | 2,000 mesh instances: `Node3D.visible` off then on took 1.33 and 0.72 ms (a second run 2.26 and 0.87); `RenderingServer.instance_set_visible` on their instance RIDs took 0.16 and 0.08 ms (a second run 0.31 and 0.52). About 0.04 to 0.26 µs an instance through the server, 0.36 to 1.1 µs through the node |
| V4 depth at a distance | `near` 0.1 m, two tilted quads, the nearer drawn red; share of the overlap that showed red. 1 km: 1.00 at every gap from 0.5 m. 2 km: 0.41 at 0.5 m, 0.82 at 1 m, 1.00 from 2 m. 3 km: 0.11 at 0.5 m, 0.64 at 1 m, 1.00 at 2 m, 0.88 at 4 m, 1.00 from 8 m. 5 km: 0.27 to 0.61 from 0.5 to 8 m, 0.94 at 16 m, 1.00 at 32 m. So two surfaces fight unless they stand about 2 m apart at 2 km and 32 m apart at 5 km, as a 24-bit depth buffer predicts (a step of about z² / (near x 2^24)) |
| V5 block compression under Compatibility | A 512 px RGBA texture with mipmaps: 1,398,100 bytes uncompressed; `Image.compress(COMPRESS_S3TC)` gave `FORMAT_DXT1`, 174,776 bytes (one eighth); `COMPRESS_BPTC` gave `FORMAT_BPTC_RGBA`, 349,552 bytes (one quarter). `RENDERING_INFO_TEXTURE_MEM_USED` rose by exactly those sizes. `RenderingServer.has_os_feature`: `s3tc` true, `bptc` true, `etc2` false. `rendering/textures/vram_compression/import_s3tc_bptc` reads false in a new project |

Every engine name used here was found in the 4.7.2 class reference (`godot --doctool`):
`OccluderInstance3D`, `ArrayOccluder3D.set_arrays`, `GeometryInstance3D.visibility_range_begin`,
`visibility_range_end` and their margins and `visibility_range_fade_mode`,
`RenderingServer.instance_set_visible`, `instance_geometry_set_visibility_range`,
`VisibleOnScreenNotifier3D`, and the four `rendering/occlusion_culling/*` settings. Godot 3's
`Room`, `RoomManager` and `Portal` nodes do not exist in 4.x and are not used.

Not measured: anything on a real graphics card; the bake's ray cost on a place of a million
triangles; the far picture's draw order within one frame (Verification Required 3); the activity
step's cost.

## Decision Makers

The technical director, for the owner's direction of 2026-12-14, under the owner's standing
delegation. The game-designer and the art director are asked for the readings named in Status.
The owner may overrule any of it.

## Summary

A folded, many-layered and very large place stays smooth by one baked table and one ranking. The
bake cuts every place into **pieces** (one room's share of one cell), writes a **visibility table**
saying which pieces, and which far forms of other places, can be seen from each piece, and a
**route graph** saying which pieces a creature of each size can walk from; at run time the eye's
piece hides every mesh, figure, light, card and part picture the table rules out, and a creature
**thinks only when it could reach or see the party** (at most 24 Active, 24 Still with a body and
no thought, the rest Dormant at no cost per frame), waking when a door, gate or lift opens a route
or when harm or a cry reaches it. Landmarks 2 to 5 km off are drawn as **far forms** in a second,
far picture with its own depth range, behind the held place's own picture.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering (culling, a second viewport), Navigation (the bake's route graph), Core (the creature ranking) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`VERSION.md`: 4.5 to 4.7 are past the model's knowledge; Rendering is HIGH in `modules/rendering.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (Compatibility is OpenGL 3.3), `modules/navigation.md`, `breaking-changes.md`, `deprecated-apis.md` (`VisibilityNotifier3D` renamed `VisibleOnScreenNotifier3D` in 4.0), `current-best-practices.md`; the 4.7.2 class reference from `--doctool`. None of the pinned docs covers occlusion culling, visibility ranges, texture compression or viewport draw order: each is measured above or listed under Verification Required |
| **Post-Cutoff APIs Used** | None that is new after 4.3. Every call named is pre-4.4 and NOT SOURCEABLE from `docs/engine-reference/**`; each was found by name in the 4.7.2 class reference and V1 to V5 ran it in 4.7.2 |
| **Verification Required** | (1) V1 to V5 on a real card of ADR-0013's class under Compatibility; (2) BPTC and DXT1 sampling on the class's drivers (V5 ran llvmpipe only); (3) the far picture is drawn in the same frame as the world picture that shows it: a camera turning 3 degrees a frame shows a far marker and a world marker on one line within 1 pixel; (4) the bake's table time on the first place over 200 pieces; (5) the activity step's cost at 256 placements on the container, then the class |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted: rooms, openings, cells, the bake, the manifest, `room_at`), ADR-0002 (Accepted: what is drawn, light layers, haze, the sky), ADR-0008 (Accepted: whole-place loading, the ledger, `PlaceRenderView`), ADR-0010 (Accepted: size classes, the path window, the think ring, the path queue), ADR-0013 (Accepted: the budgets this record re-cuts), ADR-0017 (Accepted: the camera and its knobs), ADR-0018 (Accepted: making creatures, the roster's read). ADR-0014 (Proposed) is asked, not depended on |
| **Enables** | The place-pipeline epic's table, route-graph and far-form stories; Creature behaviour's activity story; any place with more than 24 creature placements; any place seen from another across a fold |
| **Blocks** | Every place with more than 24 creature placements, or with a sightline to another place, or over 2,000 m from any eye to any surface it shows; the render bridge's culling step; Creature behaviour's activity step |
| **Ordering Note** | No cycle: the records amended below do not depend on this one; their amendments take effect on this record's acceptance. ADR-0014 is Proposed and gets an ask (its amendment section) |

## Context

### Problem Statement

The owner asked for places that are "multi layer, fold in in themselves, verticality,
interconnectability, absolutely massive scale", and for a "system to run smoothly to not draw every
enemy above or below you". The art bible (Section 3, the owner's direction on scale) asks for
sightlines of 300 m to 2 km across a fold, landmarks read at 2 to 5 km, and a camera reach that
covers them. The accepted records were written for one place at a time of about the gorge's size.
This record asks whether they already decide how such a place stays smooth, and answers where they
do not.

### Current State: what the accepted records already decide

| Need | Where it is decided now | Enough for the owner's scale? |
|---|---|---|
| Rooms and openings | ADR-0001 Decision 12: rooms declared by the script as boxes, `opening(room_a, room_b, rect, door)`, `room_at(point)`, room extents per 64 m cell | Yes as a source: the declared rooms and openings are exactly what a visibility table needs. They are used today only for haze and light layers |
| Meshes grouped so they can be hidden | ADR-0001 Decision 6 step 9: "Within a cell, triangles are gathered into one mesh per room and shader" | Yes: a room's share of a cell is already its own meshes |
| Lights held to rooms | ADR-0002 Decision 12, story 030: a light's `light_cull_mask` is its room's layer plus joined rooms within reach | Holds light in; draws nothing less. A light in a room nobody can see still costs |
| What is not drawn | Only the engine's frustum culling. ADR-0002 Decision 9 sets `view_far` 1,000 m (ADR-0017's knob, range 300 to 4,000) and rules out the engine's lighting features; nothing decides culling by rooms, levels or walls | **No.** A tower stacked over catacombs draws every floor in the frustum, above and below |
| Far forms | ADR-0001's Ordering Note and "Asks of other records" hand "far versions of cells" to ADR-0008; ADR-0008 Decision 2 loads a whole place and says "nothing streams"; no record writes far versions. The game concept's engine checklist item 2 asks for "manual far versions of landmarks; long draw distance" | **No.** And V4 shows that `view_far` raised to 5 km would make far surfaces 30 m apart fight |
| Which creatures think | ADR-0013 Decision 8: `creatures_awake_max` = 24 "living creatures in the held place ... No creature is put to sleep (rule 3)"; ADR-0001 Decision 7 fails the bake of a place with more than 24 creature placements; ADR-0010 Decision 13: every awake creature is in the think ring | **No.** 24 creatures for a whole massive burg; and every one of them thinks, probes and paths whatever floor it is on |
| Paths across layers | ADR-0010 Decision 12: one map per size class, a path only in the 3 x 3 cells round the creature, a far goal answered `NEAREST` in legs | Correct per creature, but nothing says a creature with no route to the party should not ask at all |
| Memory and loading | ADR-0008 Decision 2 (whole place), ADR-0013 Decisions 6 and 12 (5 s, 512 MB a held place, 256 MB of textures as 2,000 textures of 128 px) | Textures: **no**, since 2026-12-14 the art bible's tiles are 512 px (its example place: about 133 MiB). Load: bounded only by the 5 s figure |

So the records decide the **sources** well (rooms, openings, cells, classes, the ring) and decide
neither part of the question: nothing culls by layer or wall, nothing draws far forms, and the
creature rule is "all think, at most 24 exist". This record is option (b).

### Constraints

- Compatibility (OpenGL 3.3); the world picture is 540 lines; 9.5 ms of main thread and 14 ms of
  GPU for rendering (ADR-0013 Decision 4).
- The bake is headless, with no graphics card (ADR-0001 Decision 4): anything baked is computed
  with rays, never by rendering.
- Pillar 1: "anything you can see, you can eventually stand on"; the owner's clarification: regions
  are "loaded as needed". Art bible Section 8: "a landmark may never be hidden by distance, and
  nothing may appear or vanish nearer than the first haze band"; and "One model per object and no
  swapped lower-detail versions".
- Creature behaviour rule 4: nothing left to chance; ties by nearness, then placement number.
- The owner's attention is not spent on waits: a placement moved must not trigger a long rebake.
- Coding standards: work counted in tests, never time.

### Requirements

- Nothing in a piece the eye cannot see is drawn: geometry, figures, lights, cards, part pictures.
- Culling never changes the picture (exact, testable on the software renderer).
- A creature on a layer it cannot reach and cannot be seen from costs nothing a frame.
- A creature wakes in time when a route opens, and is never frozen in the middle of a fight.
- Landmarks at 2 to 5 km are drawn without depth fighting.
- Every new budget is a count in ADR-0013's terms, blocking, with its basis.

## Decision

### Decision 1: the piece, the unit of visibility and activity

A **piece** is one room's share of one cell: the triangles of room `r` that lie in cell `(x, z)`,
which ADR-0001 Decision 6 step 9 already gathers into that cell's meshes for `r`, one a shader. The
bake numbers pieces in cell order (manifest order), then room order within the cell, from 0, and
writes them in the manifest (Key Interfaces). A room with no triangles in a cell but boxes there
still gets a piece in that cell when the walkable ground or an eye sample lies in it (an empty
court over a cell border), so every point a body can stand at has a piece.

`piece_at(point) -> int` is the cell of `point` and `room_at(point)` (ADR-0002 Decision 12's rule,
0.14 to 0.74 µs), mapped to the piece number by a small per-cell table. A point in no room box
gives -1, and every caller keeps its last piece (ADR-0002's rule for lights and movers). A place
may have at most `place_pieces_max` (4,096) pieces; the bake fails past it.

### Decision 2: the visibility table, baked into the manifest

For each piece `S`, the bake writes the set of pieces, and of far forms (Decision 4), that can be
seen from any eye position in `S`. The table is computed with rays, after Decision 6 step 9 of
ADR-0001, by `tools/bake/visibility_bake.gd`:

1. **Occluders.** Every builder triangle of an opaque shader (ADR-0002's table: grounded and plain
   world surfaces, not cut-out foliage, glows, water's top, cards or sky) is an occluder. Parts are
   not occluders: every door counts as open, as in ADR-0002's layer colouring, so a door shutting
   never needs the table changed. The bake builds the occluders as static bodies on a layer of
   their own in its own space (ADR-0001 Decision 14's bake rays, the same Jolt set-up).
2. **Eye samples.** Points on a grid of `pvs_eye_step` (2 m) over every polygon of the rule-25
   navigation mesh (ADR-0001 Decision 15), at `eye_height` and at `eye_height` plus Movement's
   largest jump rise above the floor; plus **drop columns**: for every walkable edge the rule-25
   report lists as a drop deeper than `step_height`, points every `pvs_eye_step` down the vertical
   from the upper eye to the lower floor, so an eye falling down a shaft is covered. Each sample
   goes to its piece by `piece_at`. A piece with no sample (a room the party never stands in) takes
   the samples of the pieces whose boxes touch it, so it is never empty.
3. **Rays from each sample.** `pvs_rays_per_sample` (1,024) directions on a fixed spiral (the same
   on every bake, rotated per sample by a seed made of the place's seed and the sample's index, so
   the bake is repeatable: ADR-0001 Decision 5), each cast to `view_far_max` (Decision 4) against
   the occluders. Every piece whose box (its room's boxes clipped to its cell, grown by
   `room_box_slack`) the segment crosses before its hit is marked seen, and so is the hit
   triangle's piece. Pieces crossed, not only hit, is what marks see-through things (foliage,
   water, a glow) and a piece's open air.
4. **Rays through openings.** For every opening (ADR-0001 Decision 12) within `view_far_max` of a
   sample, rays from the sample through points on the opening's rectangle on a grid of
   `pvs_opening_step` (0.25 m), so an arrow slit or a door far away is never missed by the spiral.
5. **The guard.** Every piece whose box lies within `pvs_guard` (4 m) of `S`'s box is marked seen
   from `S`, so a sampling miss never falls near the eye, where it would show most.
6. **Far forms.** The same rays, continued past the place's outer bound, mark the far forms they
   meet (Decision 4); a far form is seen from `S` when any such ray reaches its box.
7. **Written** as a bit set a piece: `ceil((pieces + far_forms) / 8)` bytes, in `PlaceManifest`
   (Key Interfaces). At 1,000 pieces and 16 far forms that is 127 bytes a piece, 127 KB a place.

**Not conservative, and caught.** Ray sampling can miss a sliver. Steps 4 and 5 cover the
likeliest misses; the CI check of Validation 1 catches the rest by comparing pictures, and the
non-release marking mode (ADR-0001 Decision 4) gains a key that turns culling off and on, so the
owner can see a miss and mark it ("something vanished here"). A miss found is fixed by an opening
the script forgot or by raising `pvs_rays_per_sample` for that place.

**When it is rebaked.** The bake hashes the occluder triangles, the room boxes, the openings and
the rule-25 mesh; an unchanged hash keeps the last table, so moving a placement, a note or a part's
settings never reruns it. The bake report gives pieces, samples, rays, seen pieces per piece
(median, largest), the time, and every piece seen from more than `pvs_wide_warn` (a quarter of the
place) as a hint where a wall or a bend would help.

### Decision 3: what the table hides, and who hides it

The **eye piece** is `piece_at` of the shown eye position (the camera's, ADR-0017), held when it
gives -1. Each frame, in `f6_present`, the render bridge's `PieceCuller` step compares it with
last frame's; on a change it applies the difference between the two rows, so a frame with no
change costs one `piece_at` and one compare.

| What | Hidden when | How | Owner |
|---|---|---|---|
| A cell's meshes | Their piece is not in the eye piece's row | `RenderingServer.instance_set_visible` on the instance RIDs of the piece's meshes, collected by the loader at the cell's scene step into `PlaceRenderView` (V3: 0.04 to 0.26 µs each). No other code changes a cell mesh's visibility | Render bridge, `PieceCuller` |
| A part's picture | Its piece (`piece_at` of its centre; a travelling part re-asked when it moves) is not in the row | The same call on the part picture's instances. Its body, motion and collision are untouched | Render bridge, with the parts' owner's positions |
| A figure | Its creature's piece is not in the row, or the creature is Dormant (Decision 5) | Figures hides the figure's picture and, while the creature is Dormant, stops its pose job; an Active or Still figure's **shadow copy keeps casting** (ADR-0014 Decision 5's copy) while it is within the sun shadow's reach, so a figure just out of sight still throws its shadow into the street the eye sees | Figures (ADR-0014's ask) |
| A play light | Its piece is not in the row and no piece in the row has a box within the light's `omni_range` | `LightPool` leaves it unlit for the frame; its handle stays valid | Render bridge, `LightPool` |
| Fight cards and shot pictures | Their piece is not in the row | Hidden; Hits' shots fly on untouched (gameplay is never culled) | Combat presentation |
| The far picture (Decision 4) | No far-form bit and no open-air piece is in the row | Its viewport is set not to update (`UPDATE_DISABLED`), saving the whole pass underground | Render bridge |
| Sound | **Never by this table.** ADR-0012's distance and wall rays decide what is heard; a sound through a floor is heard. A Dormant creature makes none (Decision 5), a Still one makes no footfall | ADR-0012, unchanged |

The engine's frustum culling still runs on what is left. `OccluderInstance3D` is not used at
first: V1 shows it works under Compatibility, but it starts late, costs processor time on threads
not yet measured, and tells game code nothing. It is the first lever if S1's worst view fails in
the open air (a hill hiding a town within one piece's row): the bake would write the largest
opaque faces of each cell as an `ArrayOccluder3D`, one per cell.

`visibility_range_*` is not used on world meshes: the art bible rules out swapping or hiding by
distance nearer than the first haze band, and the table already does the hiding. It stays allowed
for small props beyond the first haze band if the art director rules so; V2 shows it measures to
the instance's bounds.

### Decision 4: the far reach, far forms and the far picture

**The held place is drawn whole wherever the table allows**, with no lower-detail swap (art bible
Section 8), out to the place's own `view_far`, which the bake now computes: the longest distance
any step-3 ray travelled before its hit, plus 5 percent, written in the manifest and set on the
world camera by the render bridge at `place_loaded` (ADR-0017's amendment). It must lie inside
ADR-0017's range (300 to 4,000 m); a place that needs more fails the bake. V4: within 2,000 m two
surfaces 2 m apart never fight; between 2,000 and 4,000 m they must be 8 m apart, which the bake
reports as a warning for the held place's far surfaces (a ridge behind a ridge is far more).

**Other places are shown by far forms.** Pillar 1's regions are separate places, loaded as needed,
so what is seen across a fold of another place is not loaded. It is shown by that place's **far
form**:

- **The kingdom layout.** `assets/places/kingdom.tscn`, committed, holds one anchor a place: where
  each place's origin stands in the kingdom (position and turn about the vertical). The owner may
  move them like any layout mark. Each place's layout root lists the places it shows
  (`far_places: Array[StringName]`); the bake warns when A shows B and B does not show A (art
  bible: "Sightlines run both ways").
- **What a far form is.** Baked from the other place's opaque open-air builder triangles (its
  exterior), welded and simplified by vertex clustering on a grid of `far_form_grid` (2 m at
  1,000 m, growing with distance at two pixels of the 540-line picture), and never coarser than a
  tenth of the place's tallest anchored landmark's height divided by 2, so its top profile (art
  bible: "one or two big features ... nothing smaller than a tenth of its height counts") survives.
  It uses one plain far shader: no texture, no collision, no navigation, no light layer but the
  open air's. A far form's triangles are at most `far_form_triangles_max` (20,000).
- **The art director's five conditions** (accepted 2026-12-14; the section at the end):
  1. **Silhouette first.** The bake draws each far form and its source exterior from the held
     place's eye samples at the 540-line picture, and **fails** when an anchored landmark's top
     profile differs by more than one pixel (a warning at two pixels for the rest). A landmark that
     fails keeps its own triangles, inside `far_form_triangles_max`.
  2. **The treeline comes too.** Tree stands and crowns enter the far form as opaque hulls of their
     cards' outline, coloured by their atlas's mean; conifer stands keep pointed tops where the grid
     allows. A wooded ridge never reads bald.
  3. **Colour from the baked far place.** A vertex's colour is the far place's own baked light times
     its texture's mean, averaged in linear light and weighted by alpha; never relit by the held
     place. The far form is rebaked when its source place's light or textures change; a stale far
     form is a bake warning.
  4. **One air: the held place's.** The far shader uses the held place's haze colour and the world
     picture's own haze curve (ADR-0002's), by true distance, with the height term if it is
     adopted. The curve reaches `haze_most` at the far end of the reach, not at 1.5 km, so layers at
     2, 3.5 and 5 km still step paler, and never passes 92 percent. ADR-0002's picture test checks,
     in the composed frame: a form at one distance shows the same value in either picture (within 1
     percent); a landmark stays at least 10 percent of the value range from its haze layer; the last
     land layer sits within 10 percent of the sky at the horizon across the seam of the two pictures.
  5. **Nearer than 400 m, shown beside the real thing.** A far form whose nearest view is under
     400 m is shown in the picture test beside its source exterior; if it reads flat, the grid
     tightens or the layout moves it out.
- **Two layers.** For each far form the bake takes its nearest and farthest distance from every
  eye sample of the held place. If its nearest is closer than the held place's `view_far`, it is
  drawn **in the world picture** (a plain mesh in `Place`, its own piece column in the table), and
  the place's `view_far` covers its farthest point. Otherwise it is drawn **in the far picture**.
- **The far picture.** A second `SubViewport`, a child of the world viewport so the engine draws
  it first (Verification Required 3), the same size, with its own `World3D` holding only the sky
  mesh and the far-picture far forms, and no light. Its camera is written by the render bridge in
  the same `_write_camera` call as the world camera, with the same pose and `fov`, `near` at 90
  percent of the nearest far-picture form's nearest distance and `far` at 110 percent of the
  farthest's, at most `far_reach` (8,000 m); both figures are baked into the manifest. With `near`
  at 1,000 m, V4's arithmetic gives a depth step of about 1.5 mm at 5 km: no fighting. The world
  picture's sky mesh draws the far picture's texture at `SCREEN_UV` instead of its own gradient
  (the gradient moves into the far picture), so ADR-0002's "the sky is a mesh with the plain sky
  shader, and the camera clears to the place's far haze colour behind it" holds in the far picture,
  and everything in the world picture stands in front of it, which the two layers' rule makes true.
- **Budgets.** At most `far_forms_max` (16) far forms a place; at most 100,000 primitives and 32
  draw calls in the far picture (the far forms, the sky); both count against ADR-0013 Decision 5's
  1,000 draw calls and 300,000 primitives for the whole frame. No textures: a far form costs
  vertex memory only, about 1 MB at 20,000 triangles.
- **Landmarks are never hidden by distance**: a far form has no visibility range; only the table
  hides it (Pillar 1's "what is shown is promised" holds because the table marks it from every
  piece where a ray reaches it).

### Decision 5: three tiers of creature activity

Every creature placed in the held place is made at load, as now (ADR-0018 Decision 12: the
roster's record, its bearer, its immunities). From then on each living creature is in exactly one
tier:

| Tier | What it does each frame | Body in `MoverRegistry` | Figure | In the think ring and `PathQueue` | At most |
|---|---|---|---|---|---|
| **Active** | Everything Creature behaviour, ADR-0010 and ADR-0018 say: timing, thinks, senses, moves, probes, paths, acts, pushes | Yes | Built, posed, drawn when its piece is drawn | Yes | `creatures_active_max` 24 chosen (ADR-0013's former `creatures_awake_max`, same number, same row 8 basis); up to `creatures_active_ceiling` 32 woken by harm or a cry (Decision 7) |
| **Still** | Nothing of its own: no time counts, no think, no move, no probe, no path. It can be struck, shot, pushed, read and looked at, and any of these wakes it (Decision 7) | Yes, standing | Built, posed in its standing loop (Figures' choice within its 24-animated cap), drawn when its piece is drawn | No | `creatures_still_max` 24 |
| **Dormant** | Nothing. Its record (place, facing, mind, meter, hand, health) is kept exactly as it was | No | Not posed, not drawn (Figures keeps or frees it: ADR-0014's ask) | No | The rest, up to `creatures_placed_max` 256 a place |

**Only a creature in a quiet state may leave Active.** A creature is **quiet** when its mind is
Unaware (standing at home, or where it fell asleep: rules 13 and 38), its hand is Free, it is on
the ground (not falling, not carried by a push or lunge), it is not in the path queue, and it
carries no mark with a running clock (`ConditionsView`). A quiet Unaware creature already stands
still and begins nothing (rule 13), so taking it out of the ring changes nothing the player can see
except its senses, which the game-designer agreed (Decision 6, "Across a floor"). A creature that is not quiet is never demoted, whatever
its distance or layer: a creature that lost the party on another floor goes through the GDD's own
no-way timer, Returning and home (rules 16, 17), and only then becomes quiet.

Conditions steps only creatures that carry marks (an ask of its stories): a Dormant creature carries
none with a running clock, by the quiet rule.

### Decision 6: reach, by route and by sight, not by distance alone

A creature is a **candidate** for Active or Still when its **sense distance** holds and either its
**route** or its **sight** holds:

- **Sense distance.** The straight distance from its feet to the party's is at most its kind's
  `sense_reach` plus `activity_margin` (8 m: what the party covers at its top speed in one
  `activity_interval`, with room). `sense_reach` is the largest of its profile's sight range,
  `hear_reach`, nearness range and `cry_range` (Creature behaviour rules 6 to 8 and 11), worked out
  once at data read.
- **Route.** In its size class's **route graph**, the party's piece can be reached from the
  creature's piece within `route_reach_max` (150 m of path).
- **Sight.** The creature's piece is in the visibility row of the party's eye piece, and the
  straight distance is within the larger of its `sense_reach` and the party's longest shot
  (Hits' `shot_range` for the longest act in the party's hands, read from data at Boot), so
  anything the party can see and shoot has at least a body to hit.

- **Across a floor** (the game-designer's reading). A creature is **across a floor** from the party
  when the line of rule 6 between them is cut and their feet differ in height by more than
  `floor_gap` (2.5 m: above `creature_step` and `eye_height`, under one storey). Across a floor:
  footsteps (rule 7's noise from speed) never reach it; a loud event (rule 7: a hero's act
  released, a landing from more than `loud_landing`) reaches it only when its class's route graph,
  open edges only, joins its piece to the party's within `hear_range` of path (at most 40 m, under
  `route_reach_max`, so the activity step's Dijkstra already holds the answer), at noise 1 and
  without `hear_blocked`; no route within that bound, nothing crosses. Sound follows the way, not
  the stone. A creature that hears across a floor comes by route only (rule 23).

So a creature one floor down, 10 m below the party with no stair between them and no hole to look
through, is no candidate: it is Dormant, and its floor's meshes are not drawn. The same creature
under a grating the party can look through is Still (it has a body and a figure, and an arrow
wakes it); with a stair between them within 150 m of path, it is a candidate for Active.

**The route graph** is baked per size class (ADR-0010 Decision 12's four, and the party's rule-25
class) from the same navigation meshes ADR-0001 Decision 15 writes: nodes are pieces; an edge runs
from piece A to piece B when a navigation polygon of the class in A shares an edge with one in B
(within a cell, or across a cell border as the joined maps do), with the shortest walk between the
two pieces' shared edges as its cost. **Gated edges**: when a part's swept volume (its rest box
grown over its travel) overlaps the shared edge, the edge carries that part's id, and is open only
while the part's owner says its way is open (a door open, a portcullis up, a lift at that floor, a
drawbridge down). Navigation links (system 3's, when designed) become edges the same way, gated by
their part. A drop the party may jump down is **not** a creature edge: creatures do not path down
drops in this pass (rule 23's ground), so a drop matters only when the party takes it, which moves
the party's piece. The graph is written in the manifest (Key Interfaces): about 6 edges a piece,
8 bytes an edge, 4 classes, so under 200 KB at 1,000 pieces.

**The activity step**, `CreatureActivity.step_activity(clocks)`, runs first in `w2_creatures`,
before ADR-0010's path queue and the thinks. It recomputes the candidates every
`activity_interval` (0.25 s of world time) and at once in a frame after the party's piece changed,
a gate changed (Decision 7), or a wake was asked. A recompute:

1. For each class with a living creature, a Dijkstra from the party's piece over that class's
   graph with every edge reversed (creature to party), open edges only, stopping at
   `route_reach_max`. Bounded by the reach, so it visits tens of pieces, not the place.
2. The candidates: creatures listed by piece (the step keeps a piece-to-creatures index, moved as an
   Active creature crosses into another piece) in the pieces the Dijkstras reached and the pieces of
   the party's row, each tested by Decision 6's three conditions.
3. **The ranking**, deterministic (rule 4): creatures that are not quiet first (they keep their
   slots); then candidates with both route and sight, **ranked with them** any sight candidate
   holding an act whose reach covers the party now (an archer on a wall, a caster across a shaft:
   the game-designer's reading, so a vertical place's archers are not left Still while ground
   creatures take the 24 slots); then by route cost; then by straight distance; then by placement
   number.
4. **Tiers.** The first `creatures_active_max` are Active; the next `creatures_still_max` are Still;
   the rest are Dormant. A creature that would move down a tier moves only when it is quiet and has
   been ranked below its tier for `demote_delay` (2 s), so a creature at the edge of reach does not
   flicker in and out of the ring. A creature promoted from Dormant has its body set in the
   `MoverRegistry` at its kept place and joins the ring just behind the cursor (ADR-0010 Decision
   13). One demoted leaves the ring, is forgotten by the path queue (`PathQueue.forget`) and, when
   Dormant, its body leaves the registry.

**Spots over the cap, reported.** A Still creature in plain view does not notice the party: the
cap's honest cost. The bake reports, for each place, every walkable spot (eye sample) from which
more than `creatures_active_max` creature placements are candidates at once (Decision 6's three
conditions, every gate open, each placement at home), with the count and a mark on the map picture,
so the level designer meets it on paper, not in play. A warning, never a failure.

### Decision 7: how a creature wakes

- **A route opens.** The parts' owner calls `RouteGates.changed()` in the step where a gated part's
  way opens or closes (a shortcut door unbarred, a gate raised, a lift arriving, a bridge lowered).
  The next `w2_creatures` recomputes (step order: the parts' owner moves parts in `w4_bodies`, so a
  door opened in frame n wakes the creatures behind it in frame n + 1, before their first think).
  Creatures newly in route and sense distance are ranked as any other; the ones that rank become
  Active, Unaware at home, and the GDD's senses do the rest.
- **The party drops or climbs.** A fall, a lift or a stair that takes the party into another piece
  changes its piece: recompute that frame. A drop into a pit of Dormant creatures wakes them the
  frame the party's feet pass into the pit's piece, before they land (the party falls for at
  least a few frames; the first think follows within one `think_interval`).
- **Harm.** Any harm to a Still creature (Hits, Conditions) makes it **Hunting in the frame of the
  harm**, as rule 10 says, and its cry's `cry_delay` counts from that frame (the mind is Creature
  behaviour's record, written by its harm handler whatever the tier). Only its entry into the ring
  waits: it joins in the next frame's `w2_creatures`, past `creatures_active_max` up to `creatures_active_ceiling` if every Active slot
  is held by a creature that is not quiet; else the lowest-ranked quiet Active creature is
  demoted to make room. A Dormant creature has no body and cannot be struck.
- **A cry.** When an Active creature cries (rule 11), `CreatureActivity` lists every creature within
  `cry_range` of it through the piece index, whatever its tier, and wakes those the cry reaches by
  the GDD's rule, on the same terms as harm. **Across a floor** (Decision 6) a cry reaches a pack
  member only when that member's route to the crier's piece is within `cry_range` of path: one
  search bounded by `cry_range`, at most once per crier per `cry_rest`. No such route, nothing
  crosses, and the creature stays in its tier, so a cry never fills slots up to
  `creatures_active_ceiling` with creatures that can never arrive.
- **A wake past the ceiling** waits as a request, served first when a slot frees; its harm is
  already on its record (health is the roster's), so nothing is lost.

### Decision 8: the budgets, in ADR-0013's terms

Counts block (ADR-0013 Decision 3); times are proposed.

| Figure | Value | Kind | Basis |
|---|---|---|---|
| `creatures_active_max` | 24 | Count, blocking | ADR-0013 Decision 8's `creatures_awake_max`, renamed, same row 8 arithmetic (0.69 to 0.91 ms on the container at 1 path a frame) |
| `creatures_active_ceiling` | 32 | Count; a named worst frame (g) | Only by harm or a cry with every slot engaged; row 8 at 32 is 4/3 of the 24-creature figure, inside 4 x row 8 |
| `creatures_still_max` | 24 | Count, blocking | A Still creature costs only its registry entry: `bodies_along` and `bodies_near` grow from 24 to 48 bodies (ADR-0010's fifth amendment made `bodies_near` cheap); the roster's read grows to at most 48 rays |
| `creatures_placed_max` | 256 | Count, blocking at the bake (replaces ADR-0001's check against 24) | The activity step lists at most the creatures in reached pieces; a record and a bearer are kilobytes. 256 is ten times today's place; raised by a revision once S2-layers is measured |
| Activity step | 0.1 ms a frame, mean; a recompute up to 0.4 ms in its frame | Time, proposed, inside row 8 | Not measured. Row 8's 1.5 ms held 1.04 to 1.37 ms at x 1.5 for 24; Still creatures take no thinks, probes or sweeps |
| `PieceCuller` | 0.02 ms a frame with no change; up to 0.3 ms in a frame the eye changes piece | Time, proposed, row 14 | V3: 0.04 to 0.26 µs a hidden or shown instance through the server; a piece change touches the pieces entering and leaving, usually under 500 instances |
| `place_pieces_max` | 4,096 | Count, blocking at the bake | The table's size (512 bytes a piece at 4,096) and the bake's time |
| `far_forms_max`; far form triangles; far picture | 16; 20,000 each; 100,000 primitives and 32 draw calls | Counts, blocking at the bake and in S1 | Inside Decision 5's 1,000 draw calls and 300,000 primitives for the frame |
| World `view_far` | Baked per place, 300 to 4,000 m | Count, blocking at the bake | ADR-0017's range; V4 |
| `place_collision_triangles_max` | 1,000,000 | Count, blocking at the bake | 400 chunks of 2,500; 2.1 ms a chunk build at the median on the container (ADR-0013 Decision 6) is 0.84 s of builds. ADR-0013's 5 s load holds only if `load_steps_per_slice` reaches 2 or 3 from S4; until S4 runs, the bake reports the estimated load frames at 1 and warns over 300 |
| `place_textures_max` | 192 MiB, as the engine holds them | Count, blocking at the bake | Decision 10 |
| Draw calls, primitives | ADR-0013 Decision 5's 1,000 and 300,000, now counted with culling on, the far picture included | Unchanged ceilings | Worst view on the place's benchmark route |
| Query count | The roster's read: worst 48 (was 24); creature probes and sight: unchanged (Active only) | ADR-0013 Decision 8's table | Still creatures do not probe or look |

### Decision 9: the size of a held place, and streaming

ADR-0008 Decision 2 stands: a whole place loads behind Loading. This record bounds a held place by
counts (Decision 8) rather than by a size in metres: a place may be as large as its collision
triangles, pieces and textures allow, and a dense vertical burg of a million collision triangles is
about ten look-test courts. A region larger than that is several places joined by crossings, each
showing the others as far forms across the folds, which is what the owner's clarification of
Pillar 1 already describes ("regions ... loaded as needed").

Everything decided here is ready for streaming if the owner later wants seamless crossings within a
region: a cell outside the near ring would show its own far form, its pieces would stay in the
table and its creatures Dormant. That is ADR-0008's amendment to make ("Streaming, if that check
passes, is an amendment reusing `CellJob`"), after its Validation 16 on a real card; this record
neither makes nor blocks it.

### Decision 10: texture memory a place, and block compression

The art bible's tiles are 512 px at 128 texels a metre since 2026-12-14; its example place holds
about 133 MiB lossless (60 world tiles, 12 foliage atlases, 40 prop sheets, 12 figure sheets, a
sky). ADR-0013 Decision 12's row "of which its textures, 256 MB ... 2,000 textures of 128 px" is
replaced by:

- **A budget a held place:** `place_textures_max` = **192 MiB** as the engine holds them (mipmaps
  included), counting the place's world tiles, atlases, prop sheets and sky, and the figure sheets
  of every creature kind it places. Basis: the example's 133 MiB with about 45 percent room. The
  held place's 512 MB share is unchanged; its other 320 MB covers meshes (the gorge's meshes were
  a small part of its 21.4 MB), collision shapes, navigation, the table and the far forms. The bake
  adds the place's textures (sizes as imported) and fails past the budget, naming the largest.
- **Lossless first.** Under the budget, textures stay lossless and uncompressed, as the art bible
  asks.
- **Compression is the lever past it, the least seen texel first** (the art director's order,
  2026-12-14): (1) BPTC (`FORMAT_BPTC_RGBA`, one quarter of the size, V5) for far-mass tiles (more
  than 100 m from any path, under at least 30 percent haze); (2) BPTC for ground, rock, masonry and
  bark tiles and dressed features; (3) BPTC for foliage atlases, their cut-out edges checked against
  the lossless edge at the near read; (4) DXT1 (one eighth) for far-mass tiles with no cut-out, and
  nothing else. BPTC is imported with `compress/mode` set to VRAM compressed and
  `rendering/textures/vram_compression/import_s3tc_bptc` on (it reads false in a new project, V5).
- **Never compressed:** figure sheets (a place over budget on figures places fewer kinds); the sky;
  interface pictures and lettering (outside this budget, named so no import default reaches them);
  DXT1 on any near tile, cut-out or figure.
- **Each step passes** ADR-0002's picture test only if every compressed texture's mean stays within
  1 percent a channel of the lossless one and no block edge shows at the near read. Import settings
  are per file, so a texture compressed for one place is compressed everywhere it is used, and the
  test shows every place that uses it. A step refused sends the place back to fewer textures.
- **Compatibility supports both on the PC**: V5 on llvmpipe (`has_os_feature` `s3tc` and `bptc`
  true); on the class's drivers it is Verification Required 2. ETC2 and ASTC are not used (not a PC
  format; `etc2` false in V5).
- **Far forms carry no texture** (Decision 4), so landmarks at 5 km cost no texture memory.

### Decision 11: data, and what is fixed

This record's visibility knobs are split by reader (place-pipeline lead ruling 21; ADR-0001
amendment 2026-12-14 (b)):

- **Figures the game never reads** live in `tools/place/data/visibility_knobs.json`, read by the
  bake only, with no `Schema` at Boot: `pvs_eye_step` 2.0, `pvs_rays_per_sample` 1,024,
  `pvs_opening_step` 0.25, `pvs_guard` 4.0, `pvs_wide_warn` 0.25, and the eye-sample heights
  `pvs_eye_height` and `pvs_jump_rise` (Decision 2's `eye_height` and Movement's largest jump
  rise; the bake fails when they differ from Movement's own figures, once Movement's data holds
  them).
- **Figures the game reads at run time** stay in `assets/data/world/world_visibility_knobs.json`
  (ADR-0007's form, sealed `VisibilityKnobs`, its `Schema` registered at Boot): `far_forms_max`
  16, `far_form_triangles_max` 20,000, `far_reach` 8,000. The bake fails past them, and the game
  checks a loaded manifest's far forms and `far_far` against them and S1 counts against them.
  A figure moves between the two files only by a revision here.

The activity knobs live in `assets/data/creatures/creatures_activity_knobs.json` (sealed
`ActivityKnobs`): `activity_interval` 0.25 (range 0.1 to 1.0, at least `max_world_step`),
`activity_margin` 8.0, `route_reach_max` 150 (range 50 to 400), `demote_delay` 2.0, `floor_gap`
2.5 (the game-designer's figure; Creature behaviour's data once its GDD is amended). The counts of
Decision 8 are ADR-0013's data. **Fixed in code**: the ranking's order (Decision 6, step 3), the
quiet rule (Decision 5), the bake's spiral, that parts never occlude, that sound is never culled by
the table.

### Architecture Diagram

```
BAKE (tools/bake_place.gd, headless)                RUN TIME
-----------------------------------                 --------
builder triangles --(ADR-0001 steps 1-9)--> cells, meshes per room and shader
rooms, openings ---------------------------> pieces (room x cell) ------------+
rule-25 nav mesh --> eye samples --> rays --> visibility table (bit set) -----+--> PlaceManifest
nav meshes per class --> route graph (+ gates from parts' swept boxes) -------+      |
kingdom.tscn + far_places --> far forms (world layer | far layer) ------------+      |
                                                                                      v
                       World structure (ADR-0008) loads; PieceTable view; instance RIDs per piece
                                         |                                  |
              f6_present: render bridge  |            w2_creatures: Creature behaviour
              PieceCuller(eye piece) ----+            CreatureActivity.step_activity
               - cell meshes, parts                    - party piece, Dijkstra per class
               - LightPool lights                      - rank: not quiet, route+sight, cost,
               - Figures, cards (ask)                    distance, placement number
               - far picture on/off                    - Active (ring, PathQueue) / Still
              WorldViewport                              (registry body) / Dormant (nothing)
               +- FarViewport (own World3D: sky,     RouteGates.changed() <- parts' owner
                  far forms; near/far from manifest) harm, cries -> wake
```

### Key Interfaces

```gdscript
# src/world/piece_table.gd: read-only view of the held place's pieces, table and route graph.
# Made once at Boot stage 7 with the ledger, refilled per place, never replaced (ADR-0008).
class_name PieceTable extends RefCounted
## The piece at a point: its cell and room_at (ADR-0002); -1 in no box, outside every cell, or
## with no place held. No allocation.
func piece_at(point: Vector3) -> int
func piece_count() -> int
func far_form_count() -> int
## True when `to_piece` may be seen from anywhere in `from_piece` (Decision 2).
func sees(from_piece: int, to_piece: int) -> bool
## True when far form `far_index` may be seen from `from_piece`.
func sees_far(from_piece: int, far_index: int) -> bool
## The row of `from_piece`, copied into `out` (resized once to the row's byte count).
func row_of(from_piece: int, out: PackedByteArray) -> void
## Route graph of a size class: the edges leaving `piece`, as parallel arrays.
func edges_from(nav_class: int, piece: int, to_out: PackedInt32Array,
		cost_out: PackedFloat32Array, gate_out: PackedInt32Array) -> void
func gate_part_id(gate: int) -> StringName

# Added to ADR-0001's PlaceManifest (Key Interfaces there):
#   pieces: PackedInt32Array          # per piece: cell index, room index (two ints a piece)
#   piece_lookup: PackedInt32Array    # per cell: first piece index; rooms map by offset
#   seen_bits: PackedByteArray        # row-major, ceil((pieces + far_forms) / 8) bytes a row
#   route_classes: Array[RouteGraph]  # per class: CSR arrays (offsets, to, cost, gate)
#   gate_parts: Array[StringName]
#   view_far: float                   # the world camera's far for this place (Decision 4)
#   far_forms: Array[FarForm]         # file, transform in this place's space, layer (WORLD | FAR)
#   far_near: float, far_far: float   # the far picture's camera, 0 when it has none
#   visibility_hash: PackedByteArray  # Decision 2's hash, for reuse

# src/world/route_gates.gd: narrow base, implemented by the parts' owner's adapter (system 14).
@abstract class_name RouteGates extends RefCounted
@abstract func is_open(part_id: StringName) -> bool
## A count that rises whenever any gate opens or closes; the activity step compares it.
@abstract func serial() -> int

# src/render/piece_culler.gd: the render bridge's F6 step (ADR-0002's bridge holds it).
## Once a frame: the eye piece from the shown pose; applies the row's difference on a change.
func cull_step(eye_point: Vector3) -> void
## For Figures, Combat presentation and LightPool: whether a piece is drawn this frame.
func is_drawn(piece: int) -> bool

# src/gameplay/creatures/activity_rules.gd (`ActivityRules.Tier`): Creature behaviour's part (system 12).
enum Tier { ACTIVE, STILL, DORMANT }
## First in w2_creatures. Recomputes on its interval, a piece change, a gate change or a wake.
func step_activity(clocks: ClockView) -> void
func tier_of(creature: BearerId) -> Tier
## Harm, a cry, a push: woken before the next think (Decision 7). Recorded only.
func ask_wake(creature: BearerId, reason: StringName) -> void
# src/gameplay/creatures/activity_rules.gd: pure. The quiet test, the candidate test,
# the ranking and the tier cut, over plain arrays; every one unit-tested.
```

### Implementation Guidelines

- The bake must write the pieces, the table, the route graph and the far forms on every bake, and
  must reuse the table only when Decision 2's hash is unchanged.
- No code but `PieceCuller` may change a cell mesh's or part picture's visibility; no code may use
  `Node3D.visible` on them.
- Game rules must never read `PieceCuller`: what is drawn is presentation. Play reads `PieceTable`
  (the same table, from the party's own piece) through `CreatureActivity`.
- A creature that is not quiet must never be demoted. A Still or Dormant creature must never count
  time, think, move, probe or ask for a path.
- Sound must never be culled by the table.
- Every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place.
- `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after
  their first use; rows are copied into packed arrays made once.

## Alternatives Considered

### Alternative 1: the engine's occlusion culling alone
- **Description**: Bake `ArrayOccluder3D` shapes per cell and let `OccluderInstance3D` cull.
- **Pros**: No table; works under Compatibility (V1); exact per frame.
- **Cons**: Hides only render instances, so it tells the creatures, lights and figures nothing;
  starts some frames late (V1); its processor cost on the class is unknown; a test cannot ask it
  what is hidden.
- **Estimated Effort**: Lower for drawing, none for activity.
- **Rejection Reason**: It answers half of part 1 and none of part 2. Kept as a lever (Decision 3).

### Alternative 2: portals walked each frame through the declared openings
- **Description**: Each frame, from the eye's room, walk openings that lie in the view frustum,
  narrowing it through each (the classic portal walk; Godot 3's nodes did this and are gone in 4).
- **Pros**: Tight; no table; no sampling misses.
- **Cons**: The open air is one room over the whole place (ADR-0001 Decision 12), so outdoors it
  culls nothing; cell borders inside a room are not portals; the walk runs in GDScript each frame.
- **Estimated Effort**: Similar.
- **Rejection Reason**: Weakest where the owner's places are largest. It may later narrow the
  table's row indoors if S1 asks for it.

### Alternative 3: a bigger creature cap, everyone thinking
- **Description**: Keep "all think" and raise `creatures_awake_max`.
- **Rejection Reason**: Row 8 is spent at 24 (ADR-0013 Decision 4); thinks, probes and paths grow
  with the count whatever floor the creature is on.

### Alternative 4: activity by distance alone
- **Description**: Creatures within a radius are awake.
- **Rejection Reason**: A folded, stacked place puts creatures 10 m away behind floors with no
  route. The owner's words, "not draw every enemy above or below you", are about exactly them.

### Alternative 5: lower-detail versions of the held place's own far cells
- **Description**: Swap far cells of the held place for simplified meshes by distance.
- **Rejection Reason**: The art bible rules out swapped lower-detail versions; the table and the
  haze do the work inside a place. Far forms are kept for other places, which are not loaded at all.

### Alternative 6: one camera with `view_far` at 5 km, or a depth trick
- **Description**: Raise the world camera's far plane, or remap far forms' depth in the vertex
  shader into the last slice of the depth range.
- **Rejection Reason**: V4: surfaces must be 32 m apart to stop fighting at 5 km. A remapped depth
  interpolates wrongly across a triangle and leaves about a thousand depth steps for 1.5 to 8 km.
  A second picture with its own range costs one more pass and is exact.

### Alternative 7: stream cells now
- **Description**: Make the held place's far cells stream in and out during play.
- **Rejection Reason**: ADR-0008 left it to a measurement on a real card that has not run; the
  pieces, the far forms and the tiers make it a later amendment there, not a need now.

## Consequences

### Positive
- Layers above and below, and rooms behind walls, cost nothing to draw; the creatures in them cost
  nothing to run unless they could reach or see the party.
- A place may hold up to 256 creatures instead of 24, with the same 24-think budget.
- Landmarks at 2 to 5 km draw without fighting, with no texture memory.
- The table is one artefact serving drawing, lights, figures and the creature ranking; it is
  checked exactly in CI by pictures.
- Every figure is a count, blocking, in ADR-0013's terms.

### Negative
- The bake grows a ray pass that may take minutes on a massive place (reused when the geometry is
  unchanged).
- The table is sampled, not proven; misses are caught by tests and the marking mode, not by
  construction.
- A second viewport costs a pass whenever the open air is in view.
- A creature with no route and no sight does not sense the party; across a floor, sound reaches
  it only by route (Decision 6, the game-designer's reading).
- Seven records gain an amendment.

### Neutral
- ADR-0008's whole-place loading stands; the place's size is now bounded by counts.
- Sound is unchanged.

## Risks

| Risk | Likelihood | Mitigation |
|---|---|---|
| The table misses a sliver: something vanishes | MEDIUM | Steps 4 and 5 of Decision 2; Validation 1 in CI; marking mode's culling key; raise `pvs_rays_per_sample` for the place |
| The bake's ray pass is too slow for the owner's loop | MEDIUM | The hash reuse (only geometry, rooms or openings rerun it); one process per range of pieces, as `bake_all` already runs processes |
| The far picture is a frame late | LOW to MEDIUM | Verification Required 3; if late, the far picture is drawn by the render bridge with `RenderingServer.force_draw` ordering or moved into the world picture as a sky mesh drawn with depth off and its own matrix (a revision here) |
| A route opens and creatures wake late | LOW | Recompute in the next frame (Decision 7); a drop into a pit wakes it as the party enters the pit's piece |
| A fight drifts past the ceiling of 32 | LOW | Woken requests wait; harm is on the record; ADR-0013 named worst frame (g) |
| A massive place takes over 5 s to load | MEDIUM | The bake's estimated load frames; S4 raises `load_steps_per_slice`; else split the place |
| BPTC looks wrong on 512 px tiles | MEDIUM | Lossless first; each compression step only after the picture test and the art director |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| game-concept.md | Pillar 1, "One Place, Folded": interconnected, "anything you can see, you can eventually stand on"; regions "loaded as needed"; "What is hidden is not promised; what is shown is" | The table draws exactly what can be seen; far forms show other places across folds; regions stay separate places (Decisions 2, 4, 9) |
| game-concept.md | Technical Considerations, item 2: "Large-world support: precision at mountain scale; manual far versions of landmarks; long draw distance" | Decision 4 |
| creature-behaviour.md | Rule 3 (thinks spread evenly), rule 4 (no chance; ties by nearness then placement number), rule 13 (Unaware stands at home), rules 16 and 17 (losing the party, the no-way timer), rule 40 ("When the party leaves an area its creatures stop thinking") | Thinks stay as rule 3 lays them out for Active creatures; the ranking follows rule 4; only quiet creatures leave the ring, the GDD's own timers bring the rest home (Decisions 5 to 7). Rule 3's "each living creature" is read as "each Active creature": the game-designer's to confirm |
| art-bible.md | Section 3, the owner's direction on scale: sightlines 300 m to 2 km, landmarks at 2 to 5 km, "The camera's reach covers its farthest view"; Section 8: "a landmark may never be hidden by distance", no swapped lower-detail versions, texture memory at the new sizes "is ADR-0013's and ADR-0002's to rule" | Decisions 3, 4 and 10 |
| party-movement-and-camera.md | Rules 19 and 20 (the view, drawn from 0.1 m) | The world camera keeps `view_near` 0.1; only its far is set per place within ADR-0017's range |

## Performance Implications
- **CPU**: `PieceCuller` 0.02 ms a frame, 0.3 ms on a piece change (row 14); the activity step 0.1
  ms mean, 0.4 ms in a recompute (row 8). Saved: every think, probe, path, sweep and clip of
  creatures past 24, and the culling and draw calls of every hidden piece. Proposed, unmeasured.
- **GPU**: the far picture's pass when the open air is in view (at most 32 draw calls, 100,000
  primitives); less drawn everywhere else.
- **Memory**: the table and route graph under 400 KB at 1,000 pieces; far forms about 1 MB each,
  no textures; textures a place 192 MiB.
- **Load Time**: unchanged per cell; a massive place is bounded by `place_collision_triangles_max`.
- **Bake time**: a ray pass of `samples x 1,024` rays plus the opening rays; minutes on a massive
  place; reused when the geometry is unchanged.

## Migration Plan

No game code exists. The place-pipeline epic adds the bake steps before its first real place;
Creature behaviour's first story builds `CreatureActivity` with the ring; the render bridge's
culling story follows ADR-0002's story 030. The renames (`creatures_awake_max` to
`creatures_active_max`) are made in ADR-0013's data before any story reads the old name.

**Rollback plan**: every part can be switched off on its own. Culling: `PieceCuller` treats every
piece as drawn (one flag in the render data). Activity: `creatures_still_max` 0 and
`creatures_active_max` raised to the placed count returns to "all think" (with ADR-0013's cap of
24 placements back in force). The far picture: far forms drawn in the world picture with `view_far`
raised, accepting V4's fighting.

## Validation Criteria

1. **Culling never changes the picture.** In CI, on the software renderer under Xvfb with
   Compatibility, for every baked place: at every eye of its benchmark route and at 500 walkable
   eye positions drawn from a seeded stream, the world picture with `PieceCuller` on equals the
   picture with it off, 0 pixels different. A difference names the place, the eye and the piece.
2. **Counts.** The worst view of each place, culling on, far picture included, is within 1,000
   draw calls and 300,000 primitives (ADR-0013 Decision 5); the bake refuses every count of
   Decision 8 past its figure.
3. **Repeatable.** Two bakes of a place write identical table, route-graph and far-form bytes; a
   bake after moving one placement reuses the table (the report says so).
4. **The floor below sleeps** (unit, `tests/unit/creatures/creature_activity_test.gd`): a fixture
   of two stacked pieces 10 m apart with no edge between them and no sight: a creature in the lower
   piece is Dormant; with a grating (sight) it is Still; with an edge of 40 m it is a candidate and
   Active.
5. **A route opens** (unit): gating the fixture's edge by a part, `RouteGates` closed then opened:
   the creature is Dormant, then Active in the next step, joined behind the cursor, Unaware at home.
6. **Never demoted in a fight** (unit): a Hunting, Returning, Fleeing, Telling, falling or marked
   creature keeps its tier however its rank falls; quiet for `demote_delay`, it moves down.
7. **The ranking is the same every run** (unit): a fixture of 40 candidates gives the same tiers,
   ties by placement number, on every run and in any input order.
8. **Wakes** (unit): harm to a Still creature makes it Hunting in the frame of the harm, its
   `cry_delay` counted from that frame, and it enters the ring in the next frame; with 24 engaged
   Active ones it makes 25 Active; at 32 the 33rd waits and is served when a slot frees; a cry
   wakes a Dormant creature within `cry_range` on its floor, and one across a floor only with a
   route within `cry_range` of path.
8a. **Across a floor** (unit): a creature 10 m below the party with no route hears neither
   footsteps nor a loud event; with a stair route of 30 m it hears a loud event at noise 1 and not
   footsteps; an archer with sight and reach ranks with route candidates.
9. **Work counts** (integration, the place harness): a two-floor place with 200 placements, the
   party on the upper floor: thinks a frame at most `ceil(active x step / think_interval) + 1` with
   `active` at most 24; `MoverRegistry` bodies at most 48; path requests only from Active creatures;
   the roster's read at most 48 rays.
10. **The far picture.** Two far surfaces 2 m apart at 5 km draw without fighting (V4's set-up in
    the far picture); a camera turning 3 degrees a frame keeps a far marker and a world marker on
    one line within 1 pixel (Verification Required 3).
11. **Textures.** The bake's texture total for each place is within 192 MiB; S1 records
    `texture_memory_mb` within it on the class; no figure sheet, sky or interface picture is ever
    imported compressed (an import-settings check in CI).
11a. **Far forms** (ADR-0002's picture test): the five conditions of Decision 4, including the
    one-pixel landmark profile check and the three composed-frame value checks.
12. **The benchmark** (ADR-0013 Decision 9) gains S2-layers: a two-floor place with 200 placements
    and 24 Active hunting; row 8 at or under S2's. Information until the class runs it.

## Open questions

1. **For the game-designer**: answered 2026-12-14, agree with changes (section at the end), folded
   into Decisions 5 to 7 and Status's list of GDD rules to amend.
2. **For the art director**: answered 2026-12-14, agree with changes (section at the end), folded
   into Decisions 4 and 10.
3. **For the level designer** (open). `route_reach_max` (150 m), `floor_gap` (2.5 m) and
   `place_pieces_max` against the first massive place; where a wall or a bend would cut a piece's
   row (the report's `pvs_wide_warn`); the spots over the cap the bake reports.

## What the epics must build

**Place pipeline (ADR-0001's bake, system 3):**
1. Pieces: numbering, `piece_lookup`, `PieceTable.piece_at`, and their unit tests.
2. The occluder set and the visibility bake (Decision 2, steps 1 to 7), its hash and reuse, its
   report lines; parallel processes for a massive place.
3. The route graph per class with gated edges from parts' swept boxes.
4. The kingdom layout (`assets/places/kingdom.tscn`), `far_places` on the layout root, far-form
   simplification, the two layers, `view_far`, `far_near` and `far_far` in the manifest.
5. The bake's new checks: `creatures_placed_max`, `place_pieces_max`, far-form counts and the
   landmark profile check, `place_collision_triangles_max` and the estimated load frames,
   `place_textures_max` and the never-compress list; the report of spots over the creature cap;
   far forms with treeline hulls, colour from the far place's bake, and a stale-far-form warning.
6. The loader: instance RIDs per piece in `PlaceRenderView`; far forms of the world layer in
   `Place`; the far world built at `place_loaded`.
7. Validation 1's picture check in CI, and the marking mode's culling key.

**Rendering (the render bridge, ADR-0002):** `PieceCuller` in `f6_present`; `LightPool`'s hidden
lights; the far viewport, its camera written in `_write_camera`, the sky moved into it and drawn in
the world picture at `SCREEN_UV`; the far shader on the held place's haze, reaching `haze_most` at
the far end of the reach; the picture test's far-form and compression checks; Verification
Required 3.

**Creatures (Creature behaviour, system 12, with the roster and Conditions):**
`ActivityRules` (pure) and `CreatureActivity` first in `w2_creatures`; the three tiers in the ring,
the path queue and the registry; `ask_wake` from harm, cries and pushes; harm making a Still
creature Hunting in its frame; the across-a-floor hearing and cry rules by route; archers ranked with
route candidates; `RouteGates` read; Conditions stepping only marked creatures; Validation 4 to 9.

**Parts (system 14):** the `RouteGates` adapter, `serial()` raised whenever a gated part's way opens
or closes.

**Figures (ADR-0014):** hide a figure whose piece is not drawn; keep an Active or Still figure's
shadow copy casting; no per-frame work for a Dormant creature's figure.

## Related

- ADR-0001 (rooms, openings, cells, the bake): amended (Amendment 2026-12-14 at its end).
- ADR-0002 (what is drawn, lights, the sky): amended.
- ADR-0008 (loading, `PlaceRenderView`): amended.
- ADR-0010 (size classes, the ring, the path queue): amended.
- ADR-0013 (budgets): amended.
- ADR-0014 (figures, Proposed): asked, by an amendment section.
- ADR-0017 (the camera): amended.
- ADR-0018 (making creatures, the read): amended.
- ADR-0012 (sound): no change; sound is not culled by the table.
- `design/gdd/creature-behaviour.md` rules 3, 4, 7, 11, 13, 16, 17, 40; `design/gdd/game-concept.md`
  Pillar 1; `design/art/art-bible.md` Sections 3 and 8.

## Review record

- 2026-12-14, written by the technical director for the owner's direction of that evening, with
  the coordinator's additions (texture memory a place; the camera's far reach for 2 to 5 km).
  Proposed; the stance on acceptance is in Status.

## Revision History

- 2026-12-14: written, Proposed.
- 2026-12-14: Accepted by the technical director on the owner's explicit confirmation ("Do you
  approve ADR-0020?", answered "i auto approve everything"). Folded in: the game-designer's reading
  (across a floor and `floor_gap`; hearing and cries crossing floors by route only; harm making a
  Still creature Hunting in the frame of the harm; archers and casters with reach ranked with route
  candidates; the bake's report of spots over the cap) and the art director's word (the five
  far-form conditions; the compression order, least seen texel first, and the never-compress list).
  Open questions 1 and 2 closed; the amendments in the other records take effect.
- 2026-12-14: Decision 11 revised for the place-pipeline epic's lead ruling 21: the visibility
  knobs are split by reader. The bake-only figures (the ray counts, the opening step, the guard,
  the wide-row warning, and the eye and jump heights of the samples) move to
  `tools/place/data/visibility_knobs.json`; the figures the game reads at run time
  (`far_forms_max`, `far_form_triangles_max`, `far_reach`) stay in
  `assets/data/world/world_visibility_knobs.json` with a `Schema`. No value changes. Recorded with
  ADR-0001's amendment 2026-12-14 (b); the rules are drafted for control manifest 2026-12-14.1.
- 2026-12-14 (b): the tier cut's step 4 written down (Still held to `creatures_still_max`), a
  wake's demotion taken through it, the sight-only line owed by creature-behaviour story 102, and
  the recompute sliced into a job of `activity_settle_max` pieces a frame touching only its working
  set; the activity step's 0.4 ms now bounds any one frame. By the technical director for story 106
  rulings 1 to 3 (Amendment 2026-12-14 (b) at the end).
- 2026-12-14 (c): a woken Still creature gives its own Still slot to the creature it demotes (one
  move; step 4 runs only when Still would grow); the cut's step 3 serves Still creatures before
  Dormant ones; a new step 5 keeps a creature due down from Active waiting in Active while Still is
  over its cap, closing amendment (b)'s Open case. Still holds at most `creatures_still_max` after
  every cut. By the technical director for creature-behaviour story 108 ruling 1 and story 109
  rulings 1 to 4 (Amendment 2026-12-14 (c) at the end).

## Game-designer reading (2026-12-14)

Read against `design/gdd/creature-behaviour.md` rules 3, 6 to 11, 13, 14, 16, 17, 23 and 40 and
formula 1, and against the owner's three asks: huge layered places in the spirit of a vertical
undead town, smooth play, and no drawing or simulating of every enemy above or below the party.

### Point (a), Open question 1: Agree with a change

**Agree** that a creature with no route to the party and no sight of it does not sense the party,
even through a floor. Under the GDD it could only turn Wary, face a point it can never reach, stand
and go home (rules 14, 16, 17; rule 23: creatures do not jump, climb or drop). Its floor is not
drawn, so the player never sees that turn. A think spent on it buys nothing the player meets.

**The change.** This is a gap in the GDD, not a departure from it, and the record should say so.
The GDD's senses measure **flat** distance (rules 6, 7, formula 1) and were written for one floor:
read literally, a creature 10 m straight below a walking party is at flat distance 0 and hears its
footsteps at `hear_blocked`, so every crypt under a street would stir at every step. Until the
GDD is amended (below), "no route, no sight, no sense" is the intended behaviour, and Decision 6's
straight distance is the right measure. Decision 7's cry, which lists creatures within
`cry_range` "whatever its tier", must follow the same rule, or a cry fills slots up to
`creatures_active_ceiling` with creatures that can never arrive.

**Should noise cross floors with no route?** No. It crosses floors along a way only: sound follows
the way, not the stone. Proposed bounded rule, for a GDD amendment the game-designer drafts for
the owner:

1. A creature is **across a floor** from the party when the line of rule 6 is cut and their feet
   differ in height by more than `floor_gap` (proposed 2.5 m: above `creature_step` and the
   party's `eye_height`, under one storey).
2. Footsteps (noise from speed, rule 7) never reach a creature across a floor.
3. A loud event (rule 7: a hero's act released, a landing from more than `loud_landing`) reaches
   a creature across a floor only when its class's route graph, open edges only, joins its piece
   to the party's within `hear_range` of path, at noise 1 and without `hear_blocked`. `hear_range`
   is at most 40 m, under `route_reach_max`, so the cost is already in the activity step's
   Dijkstra, and such a creature is already a candidate (its straight distance is at most its
   route cost). No new search.
4. A cry (rule 11) reaches a pack member across a floor only when that member's route to the
   crier's piece is within `cry_range` of path: one search bounded by `cry_range`, at most once
   per crier per `cry_rest`.
5. No route within those bounds: nothing crosses, and the creature stays in its tier.

The rest is rule 9 unchanged. One blow upstairs makes the floor below Wary: it turns toward the
sound and stands. A sustained fight fills the meter and brings it Hunting. When the fight stops,
rule 16 leaves it Wary on the stair after `lose_time`, listening, and rule 14 walks it home. That
is the vertical town: a fight on one level draws the level below up the stairs, and the player
hears them coming.

**Should a creature heard through a floor come by route only?** Yes, without exception. Rule 23
already says so. No creature is placed, dropped or moved nearer to shorten the way, and none comes
out of a floor that has no way. It walks its route at its own speed, so a player who hears a cry
below can count the seconds to the stair head and choose to hold the stair or leave. That arrival
time is the payoff: a threat that is read and answered, not a surprise.

### Point (b), Decisions 5 and 6 against rule 3: Agree with a change

Rule 3 is titled "Thinking and timing are separate". Its substance is the 0.2 s cadence, the
spread across frames, acts that last exactly their length on the world clock, the step bound and
the order inside a frame. "Each living creature thinks" states a cadence, not a promise that every
creature in a place thinks: rule 40 already stops creatures thinking when the party leaves an
area. **Agree** that "each Active creature thinks" keeps everything rule 3 protects for every
creature the player can meet, because only a quiet creature leaves Active (Decision 5): Unaware,
hand Free, on the ground, no running clock. Such a creature stands and begins nothing (rule 13), so
no tell, lunge or recovery is ever frozen and rule 3's second paragraph holds. A Still creature
stays Unaware and so stays open (rules 13, 33): an ambush on it is still telling.

Changes asked:

1. **The GDD carries it.** Rules 3 and 40 are amended to name the tiers (each Active creature
   thinks; Still and Dormant creatures are quiet and keep their record), drafted for the owner
   with point (a)'s amendment, so a story reading rule 3 alone is not misled.
2. **Harm keeps rule 10's frame.** Harm to a Still creature makes it Hunting in the frame of the
   harm, as rule 10 says, and its cry's `cry_delay` counts from that frame. Only its entry into the
   ring waits for the next `w2_creatures`.
3. **A creature that can harm the party without a route ranks with those that have one.** Decision
   6 ranks sight-only candidates after route ones. A creature that sees the party and holds an act
   whose reach covers it (an archer on a wall, a caster across a shaft) should rank with route and
   sight candidates, or a vertical place's archers stand Still while ground creatures take the 24
   slots.
4. **Report the cap where it shows.** A Still creature in plain view does not notice the party.
   That is the cap's honest cost and acceptable beyond 24 candidates, but the bake's report should
   name spots where more than `creatures_active_max` candidates are reachable at once, so the level
   designer meets it on paper, not in play.

With these changes the game-designer has no design objection to acceptance.

## Art director word (2026-12-14)

Read against the art bible's "Owner ruling 2026-12-14: fidelity" subsections (Sections 1 to 6),
its haze layer table (Section 2), "Owner direction 2026-12-14: layers, the fold and massive scale"
(Section 3) and Section 8, and against the owner's six environment pictures of 2026-12-14, taken
for mood and scale only. This answers Open question 2.

**Decision 4, far forms: accepted, on five conditions.** Under the bible's haze, far forms read
right. From 1.5 km the air holds 88 to 92 percent of a surface's colour and a layer is "told apart
mostly by its outline"; from 400 m to 1.5 km it holds 75 to 88 percent, and a 4 m tile is a few
pixels wide, so its mipmap is already near its mean colour. The owner's valley picture (image 6)
shows exactly this: the far castle and the mountains are flat lilac shapes, each paler than the one
before, with no surface in them. A texture adds nothing there. Far forms do not break "one model
per object": that rule forbids a swap the player watches happen, and a far form is never seen near.

1. **Silhouette first.** Beyond 1.5 km the outline is the whole read, so the top profile must
   survive, not only the size. The bake draws each far form and its source exterior from the held
   place's eye samples at the 540-line picture, and fails when an anchored landmark's top profile
   differs by more than one pixel (a warning at two pixels for the rest). Vertex clustering
   collapses thin parts (a broken spire, a leaning crown, a bridge's piers); a landmark that fails
   keeps its own triangles, inside `far_form_triangles_max`.
2. **The treeline comes too.** Opaque builder triangles alone drop the foliage cards: a wooded
   ridge reads bald and a Swallowed place reads Kept (Section 3: a state "must be legible from a
   black silhouette alone"). Tree stands and crowns enter the far form as opaque hulls of their
   cards' outline, coloured by their atlas's mean; conifer stands keep pointed tops where the grid
   allows (image 6's far firs).
3. **Colour from the baked place.** A vertex's colour is the far place's own baked light times its
   texture's mean, averaged in linear light and weighted by alpha. The place owns its light (Section
   2); a far form is never relit by the held place. It is rebaked when its source place's light or
   textures change; a stale far form is a bake warning.
4. **One air: the held place's.** The colour is in the air, not on the surfaces (Section 4). The far
   shader uses the held place's haze colour and the world picture's own haze curve (ADR-0002's), by
   true distance, with the height term if it is adopted (Section 2, low ground paler). The curve
   reaches `haze_most` at the far end of the reach, not at 1.5 km, so layers at 2, 3.5 and 5 km
   still step paler, and never passes 92 percent. In the composed frame: a form at one distance
   shows the same value in either picture (within 1 percent); a landmark stays at least 10 percent
   of the value range from its haze layer; the last land layer sits within 10 percent of the sky at
   the horizon across the seam of the two pictures. ADR-0002's picture test checks all three.
5. **Nearer than 400 m, shown beside the real thing.** Folds run from 300 m. A far form whose
   nearest view is under 400 m (nearer than the Far band) is shown in the picture test beside its
   source exterior; if it reads flat, the grid tightens or the layout moves it out.

**Decision 10, compression: lossless first stands; the order is changed.** Past 192 MiB, the least
seen texel goes first:

1. BPTC for far-mass tiles (more than 100 m from any path, under at least 30 percent haze).
2. BPTC for ground, rock, masonry and bark tiles and dressed features.
3. BPTC for foliage atlases, their cut-out edges checked against the lossless edge at the near read.
4. DXT1 for far-mass tiles with no cut-out, and nothing else.

**Never compressed:**

- **Figure sheets.** The owner's creature reference puts all of a figure's detail in its skin, and
  a figure is seen at arm's length (the near read, a third of the frame), with face and hands at
  twice the body's density. Block squares show there first, for about 16 MiB of the example's 133.
  The ADR's step (2) is struck; a place over budget on figures places fewer kinds.
- **The sky.** One painted panorama with a low value range and soft edges, seen in every open-air
  frame and the ground every landmark is measured against; block compression bands it.
- **Interface pictures and lettering.** Outside this budget; named so no import default reaches them.
- **DXT1 on any near tile, cut-out or figure.** Its 5-6-5 colour shifts the palette's
  low-saturation greys (Lichen grey; haze hues at 6 to 25 percent saturation). The step (3) clause
  "without the art director's ruling" is answered: no.

Each step passes ADR-0002's picture test only if every compressed texture's mean stays within 1
percent a channel of the lossless one (it still averages to its palette role, Section 4) and no
block edge shows at the near read. Import settings are per file, so a texture compressed for one
place is compressed everywhere it is used: the test shows every place that uses it. Once this
record is Accepted, the art bible's Section 8 lines on lossless textures are brought into line.

## Amendment 2026-12-14 (b): the tier cut's step 4, wakes through it, and a sliced recompute

In effect from 2026-12-14. Written by the technical director for creature-behaviour story 106
lead rulings 1 to 3 and story 102 lead ruling 2, under the owner's standing approval. Where the
lines above differ, this amendment governs. Recorded in ADR-0013 by its amendment 2026-12-14 (b).

- **Decision 6 step 4, a sight-only candidate** (story 102 ruling 2; owed since then). A quiet
  candidate by sight alone (no route within `route_reach_max`, no act that reaches the party) takes
  at best a Still slot: it passes over the Active slots, which stay for the next in rank
  (`ActivityRows.still_only`). A creature that is not quiet keeps its rank's slot. This is what
  Validation 4's grating case already says.
- **Decision 6 step 4, the cut in four steps** (story 106 ruling 1). `ActivityRules.cut_tiers`:
  (1) targets in rank order: a quiet creature that is no candidate is Dormant; the rest take the
  first `creatures_active_max` Active slots, the next `creatures_still_max` Still, the rest
  Dormant; (2) down: only a quiet creature ranked below its tier for `demote_delay`; (3) up: at
  once, into a free slot of its target tier, else of the next tier down still above its own;
  (4) **Still held to `creatures_still_max`**: while Still holds more than `creatures_still_max`
  after steps 2 and 3, its lowest-ranked creature that is quiet and whose target is Dormant goes
  Dormant at once, its `demote_delay` clock cut short, as Decision 7 makes room in Active. So the
  registry holds at most `creatures_active_max + creatures_still_max` bodies outside named worst
  frame (g). **Open case**, for a follow-up story: a Still tier over its cap that holds no
  creature ranked out (only creatures whose move up failed). The rule it writes must keep Still at
  `creatures_still_max` after every cut and must never take a creature whose piece is drawn to
  Dormant to make room; the builder proposes it with a failing test and the lead rules.
- **Decision 7, a wake's demotion goes through step 4** (story 106 ruling 2). When a wake finds
  every Active slot held and demotes the lowest-ranked quiet Active creature to Still, step 4 runs
  on the Still tier at once. If step 4 finds no Still creature to let go, the quiet Active creature
  is not demoted; the woken creature takes a slot past `creatures_active_max` up to
  `creatures_active_ceiling` (ADR-0013's named worst frame (g)), and at the ceiling it waits as
  Decision 7 says. `creatures_still_max` therefore holds on every frame; only Active may pass its
  cap, and only within (g).
- **The recompute is sliced and touches only its working set** (story 106 ruling 3; ADR-0013
  amendment 2026-12-14 (b)). Measured over fakes on a 128-piece, 256-placement two-floor place: a
  recompute frame 1.83 to 2.60 ms against 0.4 ms, about one frame in 15.
  - **A wake needs no search.** A wake (harm, a cry, a push) is served in the next
    `w2_creatures` against the tiers the last cut left, with step 4 as above. Validation 8's timing
    is unchanged.
  - **Every other recompute is a job.** The interval, a change of the party's piece and a gate
    change start a job, or restart the running one from the party's piece now. Each frame the job
    settles at most `activity_settle_max` pieces across its classes' searches (a knob in
    `ActivityKnobs`, set by the follow-up story from measurement so that one frame's share stays
    inside 0.4 ms at x 1.5 on the container); in its last frame it lists the candidates, ranks and
    cuts. The tiers of the last cut hold until then. `route_reach_max` (150 m) is unchanged.
  - **Its latency is reported, not assumed.** For each place and class the bake's report gives the
    most pieces any piece reaches within `route_reach_max`, and the frames a job takes at
    `activity_settle_max`; a warning past `activity_job_frames_warn` (6, 0.1 s at 60). An
    observation for the level designer, never a failure.
  - **Decision 7's timings read with the job.** A gate opened in frame n wakes the creatures behind
    it when the job begun in frame n + 1 ends; a Dormant creature has no think to miss. A drop into a
    pit wakes its creatures when the job begun the frame the party's feet enter the pit's piece
    ends, before the party lands for any drop the job's frames cannot cross (a 1 m fall takes about
    27 frames at 60).
  - **Only the working set is touched.** No pass over every placed creature: rows are stamped as
    the search's costs already are, and feet and the quiet test are read only for Active and Still
    creatures and the candidates the job lists. The real `ActivityCreatureView` answers from packed
    arrays, never a dictionary per read.
- **Decision 8, the activity step row** reads: 0.1 ms a frame, mean; **at most 0.4 ms in any one
  frame**, a job's slice included. Time, proposed, inside row 8.

## Amendment 2026-12-14 (c): a woken Still creature's slot, the cut's step 3 order and step 5

In effect from 2026-12-14. Written by the technical director for creature-behaviour story 108 lead
ruling 1 and story 109 lead rulings 1 to 4, under the owner's standing approval. Where the lines
above differ, amendment (b) included, this amendment governs. ADR-0013 is unchanged: no cut and no
wake puts Active past `creatures_active_max` outside its named worst frame (g).

- **Decision 7 with amendment (b), a woken Still creature gives its own slot** (story 108 ruling 1,
  the reading of amendment (b)'s "demotes ... to Still, step 4 runs on the Still tier at once").
  When a wake finds every Active slot held and the woken creature is itself Still, the two moves
  are one: the woken creature leaves Still as the lowest-ranked quiet Active creature enters it.
  Still does not grow, step 4 has nothing to do, Active stays within its cap and nobody is let go.
  Step 4 runs only when Still would grow, which only a wake from Dormant (a cry) can do; for that
  wake the reading and amendment (b)'s sequence are the same. The creature being demoted is never
  the one step 4 lets go: when step 4 finds nobody else, it is not demoted and the woken creature
  takes a slot past `creatures_active_max` as amendment (b) says (so with `creatures_still_max` 0
  a wake into a full Active tier never makes a Still creature). `ActivityRules.serve_wake` reads
  the targets `ActivityRules.target_tiers` wrote for the order it is given (step 1 reads no tier),
  and a creature waiting for its wake is marked not quiet (story 108 ruling 3).
- **Decision 6 step 4, step 3's order** (story 109 ruling 1). Moves up run in two passes, each in
  rank order: first Still creatures, then Dormant ones. A creature with a body is served before
  one without, so an Active slot that step 2 frees goes to the Still creature waiting for it, not
  past it to a Dormant creature ranked above it while Still stays full. The Dormant creature takes
  the next free slot, or falls to Still when Still has room, as before.
- **Decision 6 step 4, step 5: the one coming down waits** (story 109 rulings 1 and 2). This closes
  amendment (b)'s Open case (a Still tier over its cap holding nobody ranked out). If Still holds
  more than `creatures_still_max` after step 4, a creature that step 2 moved down from Active into
  Still in this cut goes back to Active, highest-ranked first, until Still holds
  `creatures_still_max`. Its `demote_delay` clock stays due, so it comes down in the first cut with
  room. **Nobody is taken to Dormant to make room**, drawn or not. Step 5 knows who came down by
  the clock step 2 keeps for them (a Still creature whose target is Still has no clock otherwise);
  every such clock is cleared before the cut returns unless its creature went back to Active. No
  field is added to `ActivityRows`.
- **What is guaranteed.** (1) **Still holds at most `creatures_still_max` after every cut.** Still
  grows in a cut only by step 2's moves from Active (step 3 enters Still only into room; step 4
  only lets go), step 5 undoes those moves, and every cut and every wake leaves Still within its
  cap, so every cut begins within it. (2) **Active after a cut is never larger than the larger of
  `creatures_active_max` and its size at the start of the cut.** With step 3's order, step 5 fires
  only when Active began the cut past its cap, after a wake within (g); a cut never grows Active
  past its cap, and only a wake's slot past the cap is held longer. With the first line above,
  amendment (b)'s bound stands without its Open case: the registry holds at most
  `creatures_active_max + creatures_still_max` bodies outside (g). Shown by
  `test_every_cut_from_every_small_state_holds_still_and_takes_nobody_ranked_in_to_dormant`
  (every start state of four drawn creatures at caps 2 and 1, ceiling 3: 192,512 cuts; Still over
  its cap 0 times, Active past both its cap and its start 0 times, a creature not ranked out taken
  to Dormant 0 times) and by story 108's checks through `CreatureActivity` on every frame stepped.
  Measured alone, step 5 grew Active past its cap from a cut in 436 of those states, and step 3's
  order left Still over its cap in 872: neither clause is enough without the other.
- **The cost the player sees, accepted** (story 109 ruling 3). A Dormant creature ranked just above
  a Still one waits a cut or more for Active. A creature due down from Active stays Active, quiet
  and standing as before, while Still is over its cap. Rank order and rule 4's determinism are
  otherwise unchanged.
- **Turned down** (story 109 ruling 1). Another creature goes (the lowest-ranked quiet Still
  creature not drawn, whatever its target): it takes a ranked-in creature's body out of the
  registry and back each cut, needs a drawn flag written by `CreatureActivity`, and still needs the
  wait when every creature is drawn. The Still creature waiting for Active goes up past
  `creatures_active_max`: it grows Active outside (g) by a cut.
