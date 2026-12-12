<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Look-test room

A throwaway engine prototype. It is one small place to look at, with no gameplay:
a walled wayside court that the wood is taking back, with a view out to a valley
and a leaning ruined tower, and since the fourth pass a road through a closed
wood that leads up to the court's gate. The place follows the art bible's Spring
wood region (`design/art/art-bible.md`, "Moss and Mortar"). The way it is drawn
broke four of the art bible's first rules, and the art bible now follows it: see
finding 2.

Since the sixth pass there is a second place, built beside the first and not in
place of it: a gorge with a high stone bridge, a ruined castle on the far cliff
and two waterfalls (`gorge.gd`).

## Hypothesis

**Sixth pass (current).** The owner sent fifteen environment references on
2026-12-12 (`references/pasted-12.jpg` to `pasted-26.jpg`). One motif comes round
in them again and again: a high stone bridge over a gorge, water falling below it,
a castle or gatehouse on the far cliff, and everything beyond standing in pale air
(`pasted-12.jpg`, `pasted-22.jpg`, `pasted-25.jpg`). The look that the first five
passes found for a small court and a road holds at that size, with the same
tiles, the same baked light and the same haze, when four things are added:

- cliffs that are modelled as rock in beds, with ledges things grow on, and not
  as a height map with a rock picture stretched down it
- masonry that grows out of the rock: the castle wall stands on the very brow of
  the cliff, so wall and cliff rise as one face
- air that has height as well as distance: mist lies in the bottom of the gorge
  and takes what is low and far, so the gorge has a depth the eye can read
- nothing behind the last thing made: the gorge lets out into the mist and the
  haze, as the references' castles stand in a pale void

Nothing of the court was changed to do it, and its ten views come out as before.

**Fifth pass (still in force).** The owner's verdict on the fourth pass, 2026-12-12: "the
screenshots right now have a vague comic like feel to them which i dont like." and
"the flat bottom ivy decal doesnt work when its not touching the ground. very
noticable when you tile multiple of these on a wall". The same place stops reading
as a drawing and reads like `references/pasted-3.jpg` and `pasted-11.jpg` when:

- every surface keeps the grit of its photograph: fine light and dark inside each
  stone, board and patch of earth, and no surface is one clean tone
- colour is held back: olive, brown and grey, with no clean green and no clean
  blue anywhere, in the textures, the shade, the haze or the sky
- a leaf can be seen as a leaf: large enough to have a shape, with a light half
  and a dark half, set on twigs, in more than one colour
- undergrowth is made of fronds and blades, not of whole flat leaves
- ivy grows along stems, and a clump that does not stand on the ground is ragged
  on every side

Nothing in the fourth and second passes below is withdrawn except where finding
18 says so.

**Fourth pass (still in force).** A road through a wood reads like the owner's six
further reference pictures (`references/pasted-11.jpg` to `pasted-16.jpg`, read in
`design/art/art-bible.md`, Section 9) when five things hold together:

- the leaves are a ceiling: crowns overlap overhead and the sky shows only in gaps
- sunlight comes through in warm, soft-edged patches on a darker road and on the
  trunks; it is baked world light and does not move
- thick trunks stand close to the eye and frame the view
- the road leads to a lit threshold, and that is the lightest thing in the frame
- a rail fence and one heavy post give the scale, ferns and bushes stand at the
  feet of the trunks, and the air grows luminous toward the threshold

Everything in the second pass below still holds for how the picture is drawn.

**Second pass (still in force).** A place reads as this game's look when it is drawn
the way the owner's ten reference pictures (`references/pasted-1.jpg` to
`pasted-10.jpg`) are drawn:

- a 960x540 picture, smoothed (4x multisampling) and scaled up with linear filtering
- small photo textures in full colour, read with linear filtering and mipmaps, so
  they go soft up close instead of showing square texels
- shapes that are crude but not geometric: rolling ground, walls that lean and
  crumble, bent forked trees, rounded stones; every solid vertex pushed a little
  out of true by slow noise
- all light baked into vertex colours, with normals smoothed across soft edges
- smooth haze, a photographed sky, leaf masses made of many small leaves

**First pass (rejected).** A 640x360 picture with hard pixels, 32 texels per metre
with 16 colours per tile and no filtering, flat-shaded low-polygon shapes, banded
and dithered haze. The owner's verdict on 2026-12-08: "You overdid it with the low
poly and pixelatedness. The references are not geometric, just crudely modelled.
And textures are mushy rather than pixelated". That version is commit `4abb393`.

## How to run

Godot 4.7.2, from the repository root.

Walk around (WASD, mouse look, keys 1 to 9 jump to the fixed views, Esc frees the mouse):

```sh
godot --path prototypes/look-test-room
```

The gorge is the same command with `-- --place gorge` after it, here and below.
Walking there has no collision: the eye is set on the ground under it, so stepping
off the rim puts you on the gorge floor.

Render the ten fixed views to PNG files (needs a display; on a machine without one,
`xvfb-run` and software OpenGL work):

```sh
cd prototypes/look-test-room
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 -- --shots <output directory>
```

Each view is saved twice: `<name>_540.png` is the 960x540 picture and `<name>.png`
is the same picture scaled up twice. `shots/` keeps the latest scaled-up set as
JPEG files, to keep the repository small. Views 1 to 6 are the court; 7 to 10 are
the approach (`7_road`, `8_under_canopy`, `9_gate_from_wood`, `10_gate_ivy`).
With `--place gorge` the nine views of the gorge are saved instead:
`11_gorge_from_the_wood`, `12_under_the_bridge`, `13_on_the_bridge`,
`14_from_the_far_side`, `15_head_fall`, `16_light_through_the_arches`,
`17_down_the_gorge`, `18_through_the_gate`, `19_from_the_head_of_the_fall`.

Add `--bare` after `--shots <output directory>` to leave the leaf sprays out and
save two more views from straight above. That shows the baked light on the ground,
which the crowns otherwise hide.

The gorge's views now include `map_gorge`: the place from straight above, north at
the top, 200 m from top to bottom, leaves hidden, saved at 1920x1080. `shots/21_map_gorge_grid.jpg`
is that view with a lettered 10 m grid and the layout's marks drawn over it.

Build the gorge from the hand-edited layout (finding 29), so that moving a mark in
`layouts/gorge.tscn` and running again moves the thing that stands on it:

```sh
godot --path prototypes/look-test-room -- --place gorge --layout res://layouts/gorge.tscn
```

The layout is an ordinary scene and opens in the Godot editor (`godot --path
prototypes/look-test-room --editor`, then open `layouts/gorge.tscn`). It holds
only the marks: the place is not shown around them yet.

Save the built gorge as one scene file, or show a saved one without building
(finding 28): `-- --place gorge --export <file.scn>` and `-- --place gorge --load
<file.scn>`.

Rebuild the textures from their photo sources (Python 3 with numpy and Pillow;
the sources are listed in `textures/SOURCES.md` and are not kept in the repository):

```sh
python3 -I prototypes/look-test-room/tools/textures.py <sources directory> prototypes/look-test-room/textures
```

The size of the picture is one constant, `INTERNAL` in `main.gd`.

## Files

| File | What it does |
|---|---|
| `main.gd` | Sets up the 960x540 picture and the materials, makes the sun-fleck pattern, builds the place (the court, or the gorge with `--place gorge`), bakes the light, renders the views or lets you walk |
| `room.gd` | The place itself: ground, walls, arches, stair, well, pool, camp, trees, growth, loose stone, the far valley and tower; and the approach: road, gate front, great trees, stump, fence, way post, undergrowth |
| `gorge.gd` | The second place (sixth pass): the two blankets of ground with their cliffs, the bridge, the gatehouse, curtain walls, round towers and keep, the stream and its two falls, boulders, the wood, growth on the ledges, and the far ground |
| `soup.gd` | Geometry helpers (warped quads, knocked blocks, rounded lumps, bent tubes, walls with ragged tops, eye-facing leaf sprays) and the light bake, which also records where leaves shade a surface |
| `shaders/` | Eight unshaded shaders (baked surfaces, blended surfaces, cut-out cards, leaf sprays, water, falling water, sky, fire glow) and two shared pieces: haze with lit air and low mist (`env_haze.gdshaderinc`) and sun flecks (`env_dapple.gdshaderinc`) |
| `tools/textures.py` | Turns photo colour maps into the tiles, cut-outs and sky: scales and grades the tiles, and composes leaf sprays, ivy, bracken and grass from single photographed leaves |
| `textures/` | The 30 textures the two places load |
| `layouts/gorge.tscn` | The gorge's layout: marks a person can move by hand (the keep, single trees). Read only with `--layout` |
| `shots/` | The latest rendered views, and two pictures for finding 29: `20_layout_before_after.jpg` and `21_map_gorge_grid.jpg` |

## Status

In progress. The sixth pass (2026-12-12) built the gorge. The owner has not seen
it yet. It is 98,382 triangles and 62,699 light samples, and builds and bakes in
about ten seconds on the machine it was made on. What is in it:

- **The ground.** Two blankets of ground, one each side of the stream, 170 m
  long. Each column of a blanket runs from the middle of the bed, across the
  floor, up 34 rows of cliff, over the rim and 78 m back across the high ground.
  The cliffs are 24 m high at the bridge. The rock lies in beds 3.3 m thick, each
  cut back at its foot and standing proud at its top, with ribs down the face.
  Grass lies wherever a spot faces up; moss gathers low down and on the cliff
  that faces north.
- **The bridge.** 38 m long, 3.6 m thick and 25.6 m from its footing to its deck,
  on three round arches of 4.7 m radius, with a paved deck, two parapets (a
  length of each fallen), a course of dressed stone under the parapet and
  another where the arches spring, hanging moss and ivy.
- **The castle.** A gatehouse 13 m wide and 4.6 m thick with the way through it,
  curtain walls with worn battlements on the brow of the north cliff, two round
  towers with walls a metre thick, and a keep 27 m high up the rise behind.
- **Water.** The stream, a head-fall of 13 m out of a hanging cleft west of the
  bridge, and a second fall over a lip east of it. None of it moves.
- **Air.** Mist below the gorge's rim (`env_haze.gdshaderinc`), a paler and
  slightly warmer haze than the wood's, and a ball of lit spray at the foot of
  the head-fall. With the mist's strength at 0, which is what the court uses, the
  shaders give exactly the picture they gave before.
- **The sun** stands in the south-west for this place, so the north cliff and the
  bridge's west face are lit and light falls through the arches onto the cliff
  behind.

The court's ten views were rendered again after the change and compared with the
kept pictures: the mean difference is about 1 part in 255 in every view, which is
what saving the kept ones as JPEG accounts for.

The fifth pass (2026-12-12) answers the owner's two verdicts quoted
under Hypothesis. Nothing was built or moved: the place is the same 126,480
triangles and 87,354 light samples. What changed is how it is surfaced and lit:

- **Tiles.** All twelve photo tiles were remade: scaled down with a filter that
  keeps edges, their fine contrast put back, and graded last, darker and with
  about half the colour they had. The five large ones (wall, paving, rock, grass
  ground, earth) are 512 texels a side where they were 256; bark, timber, moss
  and the two smaller stone tiles are 256 where they were 128. Grass ground and
  timber have new sources (`textures/SOURCES.md`). The paving's darkest joints
  are lifted so the stones are not drawn in outline.
- **Leaf sprays.** Rebuilt as boughs that fork into twigs set with leaves, over a
  dark inside. 382, 498 and 699 leaves in the three sprays where there were
  1,700 to 2,300; a leaf is some 10 to 24 texels long, has a light and a dark
  half, and takes one of six colours from tired green to dead brown.
- **Ivy.** Grown along wandering, forking stems. Two clumps stand on the ground;
  three new ones (`ivyfree`, `ivyfree2`, `ivyfree3`) are ragged on every side and
  are used for every patch whose foot is off the ground: ten of the thirteen
  patches on the gate front and the upper clumps at the court's corners. The growth
  hanging from wall tops is ragged along its top edge too.
- **Fern.** The cards are now fronds with leaflets (bracken); they were whole
  broad leaves fanned out.
- **Light and air.** The shade is a dim grey that leans cool, the light leans
  warm; the haze is a warm grey (`#B0B6A7` near, `#D4D7C9` far) in place of the
  art bible's mint pair; the sky keeps under a third of its blue; the pool is a
  darker, greyer green.
- **A tenth view,** `10_gate_ivy`: the gate front from six metres, to judge the
  ivy by.

Three render passes were made and looked at against the two reference pictures.
All ten views are in `shots/`. They were sent to the owner on 2026-12-12; there
is no answer yet, so whether this answers the verdict is not known. Only the
fixed views were rendered in this pass; walk mode was not tried.

The pass before it: on 2026-12-12 the owner sent six more reference pictures with the
words "More references". The fourth pass answered them with a wooded
approach to the court. The layout is our own: no layout, model or texture is taken
from any reference picture. No new texture was needed.

What was built, all of it south of the court:

- **A gate front.** The passage used to end in a blank wall. It now ends in a wall
  of paler stone 6.4 m wide and 0.7 m thick, with a blunt gable about 5.5 m high and
  a round arch 2.6 m wide. It faces the sun, and the ground before it is kept clear
  of tall crowns, so it stands lit at the end of the road.
- **A road.** It winds about 35 m south from the gate, cobbled near the gate and
  trodden earth further out, a little sunk between its verges. The ground climbs
  1.5 m away from the gate, so the walker comes down to it.
- **A closed wood.** 44 great trees (trunks 0.7 to 1.2 m thick, 10.5 to 13 m high)
  and 6 young ones. Their limbs reach across the road and their leaves lie in a
  shallow roof. Roots leave the trunk as ridges and lie half in the earth.
- **Sunlight through the leaves.** Four gaps in the roof let plain sun reach the
  road, and one more lights a trunk's foot. Everywhere else under the leaves there
  are sun flecks (finding 10).
- **Lit air.** A ball of sunlit air stands in the clearing before the gate. Things
  seen through it are veiled; things in front of it stay dark (finding 13).
- **Scale-givers.** A split-rail fence on round posts along the east verge (one top
  rail fallen, the last post leaning), a hewn way post 2.6 m high and 0.44 m thick
  set in three stones where the fence begins, and the stump of a felled tree.
- **Growth.** Ferns, grass and here and there a bush at the foot of every trunk,
  bushes along the clearing's edge, mossed stones by the road, ivy in several
  layers on the gate front and on the court's outer walls.

Three fixed views were added: `7_road` (down the road from its far end),
`8_under_canopy` (looking up from the middle of the road) and `9_gate_from_wood`
(from under the last trees, toward the clearing and the gate). The six court views
still stand; their geometry has not moved (finding 15). They differ from before in
two ways: view 3 shows the wood through the opened passage, and the tree shade in
views 1, 2, 5 and 6 now has sun flecks in it.

The scene is 126,480 triangles and 87,354 light samples; it builds and bakes in
about twenty seconds under software OpenGL (it was 76,344 triangles, 50,865
samples and about ten seconds before this pass). Eight render passes were made and
looked at. Views 7, 8 and 9 were sent to the owner on 2026-12-12; there is no
answer yet. View 7 is framed 54 degrees high, narrower than the game's own 60
(finding 14). Walk mode follows the ground and
has no collision with walls or trunks, so the party can walk over the well's mouth
without falling.

The pass before this one answered the owner's words of 2026-12-10, "No infinitely
thin roof planes please. Also well doenst have a shaft.": the well roof is two
slopes of boards 7 cm thick on a ridge pole and rafters, and the well has a shaft
5.4 m deep with dark water at the bottom (view 6).

## Findings so far

1. **Photo-sourced textures beat generated ones.** The first version drew every tile
   with code. The owner rejected those tiles outright (2026-12-08). All tiles now
   come from CC0 photo textures (Poly Haven, ambientCG).
2. **The owner's references overrule four rules in the art bible.** The art bible
   asked for hard unfiltered texels at 32 texels per metre, a 640x360 picture, haze
   in dithered bands, and hand-painted colour maps. The owner rejected the picture
   built to those rules and pointed at the references instead, which show filtered
   photo textures, a smoother picture and smooth haze. This prototype now follows
   the references. The art bible and the concept were amended to match on
   2026-12-10 (the amendment at the head of `design/art/art-bible.md`), with the
   owner's words as the ruling. No art-director pass has been run on the amendment.
3. **"Crude, not geometric" comes from three cheap things.** Slow noise that moves
   every solid vertex up to about a third of a metre, normals smoothed across every
   edge under 52 degrees, and a few times more polygons. Flat facets and dead
   straight lines were what made the first pass look geometric.
4. **Soft textures need filtering and blending, not resolution.** Tiles of 128 or
   256 texels across two to four metres, read with linear filtering and mipmaps,
   give the soft look of the references. (Fifth pass: soft, but also clean. The
   tiles are now 256 or 512 texels; see finding 19.) Grass, earth and paving, or stone and
   moss, are mixed in one material by per-vertex weights, with the darker joints
   of the base texture taking the overlay first. No tile stands alone with a hard
   border.
5. **Foliage has to be many small leaves.** (Withdrawn in the fifth pass; see
   finding 20. What follows is what the second pass found.) Leaf sprays with a few hundred large
   leaves looked like painted blobs. Sprays with about 2,000 small leaves, with
   light clumps and dark hollows, read as a leaf mass. The sprays turn to face the
   eye, so a crown never shows a card edge-on. Leaves are never lit darker than
   open shade, or the inside of a crown goes black.
6. **A photographed sky does more than a drawn one.** The sky is the upper half of
   a CC0 panorama, turned so its sun matches the baked sun and faded into the haze
   colour at the horizon.
7. **The Compatibility renderer passes an unshaded shader's colour to the screen
   unchanged.** Measured by reading pixels back: no conversion from linear light is
   applied. So the shaders work in display values from texture to screen.
8. **Baking light into vertex colours with physics ray casts is fast and enough.**
   Ten sun rays and twenty sky rays per vertex give soft shadow patches under the
   trees and dark corners.
9. **Nothing may be a single sheet, and the ground must be cut for anything that
   goes below it.** The owner noticed both at once: a roof drawn as one plane and
   a well whose inside was the courtyard floor. Every board, slab and roof needs
   its thickness and its edges, and a hole needs the ground sheet cut wider than
   what stands in it, with the gap filled up to the wall. A cut narrower than the
   well left the fill folded over itself and daylight showing at the wall's foot.

10. **Vertex light is too coarse for sun flecks; a pattern weighted by the bake is
    not.** The bake counts, for every vertex, how many of its ten sun rays were
    stopped by leaves and not by anything solid, and stores that share. The shaders
    add a warm fleck pattern multiplied by it. So flecks appear only where leaves
    are what stands between a surface and the sun: never in a wall's shadow, never
    in open sun. The pattern is read in the plane that faces the sun, so a fleck is
    round on the ground and stretches up a trunk the way real ones do.
11. **The fleck pattern must be soft spots that merge.** Thresholded noise looked
    like camouflage. Separate clean discs looked like bubbles. Soft, slightly
    squashed spots of mixed size, scattered in clusters, added together and then
    pushed through a soft threshold read as light through leaves. A second, slow
    noise leaves whole stretches without flecks. The flecks are a little dimmer and
    less orange than baked sun, or they outshine the real pools of light.
12. **A closed wood bakes black unless leaves let sky light through.** With crowns
    as solid blockers the wood floor got almost no sky light. A sky ray stopped by
    leaves now counts as about a third of open sky and adds a faint green. The
    floor reads as deep green shade, and the sunlit patches have something to
    stand out from.
13. **Luminous air is one ball, worked out exactly along the line of sight.** The
    haze is the same in every direction. The glow before the gate is a soft ball
    of lit air at a fixed place, and each pixel adds the amount of it that lies
    between the eye and the surface. A trunk in front of the ball stays dark; the
    gate behind it is veiled. A screen-space glow could not do that.
14. **The threshold is the lightest thing only if the sun can reach it.** The gate
    front faces the sun, its stone is toned paler than the other walls, and no
    tall crown stands between it and the sun. Two old trees were felled for that
    (one is the stump). The trees round the clearing shade the road, not the gate.
    Open sky is still lighter than sunlit stone, so the view down the road is
    framed with no open sky in it: at 60 degrees a gap of sky at the frame's edge
    outshone the gate, at 54 degrees the gate is the lightest thing.
15. **New ground can be added without moving old ground.** Everything new is built
    last, with its own dice. Old trees that had to go are still rolled for and
    built into a throwaway mesh, so every later roll falls as before. Ground
    heights and ground mix are unchanged north of the line where the approach
    starts. The six court views kept every stone and tuft.
16. **A root drawn straight from trunk to tip is a stake leaning on a tree.** Roots
    read as roots once they start inside the trunk a metre up, swell out of its
    side, come down steeply and then lie half in the earth with a slight curve.
    They must hang on the trunk's bent axis, not on its base point.
17. **A trunk shows sun only from the sun's side.** With the sun behind the viewer's
    left shoulder, the trunks right of the road carry warm patches and the ones
    left of it are dark shapes. No gap in the roof changes that. It gives the road
    view one dark frame and one lit one, which suits it.

18. **Five things made the picture read as a drawing.** Found by laying views 2
    and 9 beside `references/pasted-3.jpg` and `pasted-11.jpg` after the owner's
    verdict ("a vague comic like feel"). (a) Each tile was one clean tone: it had
    been graded and then area-averaged down, which removes the fine contrast of
    the photograph. (b) Colour was high and the same clean green lay on grass,
    moss, leaves and haze. (c) Each leaf was one flat colour and a few texels
    across, so a spray was a stippled disc and a crown a row of scallops. (d)
    The fern cards were whole broad leaves: flat green blades. (e) The shade was
    blue-green against an orange light, under a mint haze: the colour scheme of
    an illustration. The references are gritty, low in colour and brown, olive
    and grey throughout. All five were changed (Status). Withdrawn by this:
    finding 5, and the art bible's mint haze for the Spring wood.
19. **Grade a tile last, and scale it down with a filter that keeps edges.** The
    brightness and contrast a tile is given must be measured on the finished
    tile. Scaled with a Lanczos filter, with the difference from a one-texel blur
    added back at 0.8, and graded after that, a tile keeps its grit at any size.
    Doubling the texels a side helps only within about three metres of the eye;
    beyond that the 540-line picture cannot show it.
20. **A leaf needs a shape, two tones and a twig.** A flat-coloured leaf reads as
    a paper disc however it is photographed. Three things together made sprays
    read as foliage: leaves about 10 to 24 texels long (oak and a pointed,
    toothed leaf; round ones read as coins), each with one half lighter than the
    other across the midrib and a darker base, and leaves set alternately along
    forking twigs with their tips pointing out, so the outline is leaf tips and
    gaps. A spray drawn this way needs a fifth to a third of the leaves.
21. **Ivy is stems first.** Scattering leaves inside a soft outline gives a hedge
    clipped along one side, and the straight side shows wherever the clump is not
    on the ground (the owner's second verdict). Growing stems that wander, fork
    and turn back upward, and letting leaves crowd the old wood and thin to
    single leaves at the tips, gives a clump with no outline at all. Only a clump
    that stands on the ground may end at the texture's edge; every other one
    keeps a margin a leaf wide on all four sides, so it can lie anywhere on a
    wall and over its neighbours. Which clump a patch takes is decided by where
    its foot is, in turn and not by a roll, so the rest of the place does not
    move (finding 15).

22. **A cliff is a blanket, not a height map.** A height map cannot lean out over
    its own foot, and a rock picture stretched down a steep one smears. The gorge's
    ground is a grid of columns across the gorge, each with the same count of
    points from the bed to the far edge of the high ground, and every point is
    free to move toward the stream or away from it. Rock in beds (each cut back at
    its foot, proud at its top) gives ledges without placing one by hand, and the
    ledges are where bushes, fern and hanging moss go. Because neighbouring faces
    share their corners, nothing is a sheet with an edge in the air.
23. **Two materials meet without an edge where both are the same grass.** The
    bed, the cliff and the high ground are three blended materials. Each ends in
    the same grass tile, and the rows where they meet (the foot of the cliff and
    its rim) are given grass in full on both sides. No seam shows.
24. **Walls on the very brow.** The first try put the gatehouse on open ground
    with a bare ridge and a lone tower behind it. It read as a hut on a golf
    course. Standing the curtain wall 1.7 m back from the rim, with its footing
    sunk, makes wall and cliff one face 30 m high, and that is what makes it a
    castle. One wall routine (`soup.gd`, `wall`) made the bridge, the gatehouse
    and the curtain; only the round towers needed new code.
25. **Mist by height is cheap and carries the depth.** A surface below a set
    height sinks toward the far haze tone, more the lower and farther it is. It
    is not summed along the line of sight, and it does not need to be: the gorge
    floor 60 m off reads as deep, and the gorge's mouth is not modelled at all
    past 92 m. The made ground simply stops in the mist, and the picture has the
    pale void of the references.
26. **A tree seen whole needs a full crown.** The wood's cheap trees (12 leaf
    sprays) are fine in a wood, where crowns overlap. Standing alone against the
    sky they are three blobs on sticks. Trees in the open take 38 sprays.
27. **The shade side of a gorge goes black with the court's light.** Half the
    gorge never sees the sun and sees little sky. The darkest multiplier was
    raised from 0.14 to about 0.2 and the light taken back off lit surfaces from
    0.10 to 0.20, for this place only.
28. **A built place can be saved and loaded back, and it comes back the same.**
    Added 2026-12-12 for the first architecture decision (how places are made).
    `-- --place gorge --export <file.scn>` builds the gorge as before and saves
    everything but the camera as one binary scene; `-- --place gorge --load
    <file.scn>` shows that file without building or baking. Measured in the
    agents' container (software GL): building and baking took 11.3 to 12.2 s.
    The saved scene is 21.4 MB (98,382 triangles in 21 meshes, uncompressed; 24
    textures, 12.4 MiB before packing, are held inside the file). It loads in 34
    to 37 ms and instances in under 1 ms, over three runs. The nine views taken
    from the loaded scene differ from the kept pictures by a mean of 0.9 to 1.2
    in 255, with no pixel off by more than 12, which is JPEG noise: the baked
    light and every material survive the save.
    **Corrected the same day.** The first measurement gave 23.9 MB, 192 ms to
    load and 68 ms to instance. The technical director's review of ADR-0001 found
    that file still held the bake's two physics bodies and their 914 shapes,
    because they were let go at the end of the frame and the save ran before
    that. Counting the nodes of the file confirmed it. The bodies are now let go
    before the save, and the first figures are withdrawn.
    Not done: collision (a real place needs its own), textures and materials kept
    once outside the place's file, compression, streaming, and a place made of
    parts that can be re-baked one at a time.
29. **A place can take its positions from a file a person moves things in by
    hand.** Added 2026-12-12 after the owner's objection to places written only
    as scripts: "Building levels as scipts mean I will have a hard time giving
    you input and won't be able to hand place or designate spots."
    `layouts/gorge.tscn` is an ordinary scene of named marks. With `--layout`
    the keep stands where the `keep` mark is, the rise it stands on and the end
    of the road to its door go with it, and each `poplar_*` or `tree_*` mark
    grows that tree. Measured over the nine views and the map:
    - with no layout the gorge is as it was (mean 0.9 to 1.2 against the kept
      pictures, no pixel off by more than 12);
    - the same layout built twice gives the same pictures to the pixel (0.00);
    - one poplar mark moved 5 m changes 0.2 to 0.7% of the pixels in the three
      views that see it and under 0.01% in the other six and the map;
    - the keep mark moved 28 m east with two tree marks added moves the keep,
      its rise and its road, and grows the two trees
      (`shots/20_layout_before_after.jpg`).
    Two things made a hand edit stay where it was made. Every part of the place
    draws its chances from a seed of its own name, and each try at a tree in the
    north wood from a seed of its number, where before one stream ran through the
    whole script and moving anything reshuffled every tree after it. And what is
    put down by hand is built last, from a seed of its mark's name, so it looks
    the same wherever it is moved to. Because of the new seeds the gorge built
    from the layout is not tree for tree the kept gorge (97,888 triangles
    against 98,382).
    Not done: the layout was written and changed as text here, and nobody has
    opened it in the Godot editor; it shows only the marks, not the place around
    them; a mark says where and not which way or how large; the road is not a
    line drawn in the layout; nothing can be marked from inside the walk. The map
    is pale from the haze at that height and its contrast is stretched in
    `21_map_gorge_grid.jpg`.
30. **The look does not belong to one renderer.** Added 2026-12-12 as evidence
    for the rendering decision. The gorge was built and its nine views taken
    under each of Godot's three renderers in the agents' container, where
    Forward+ and Mobile run on a software Vulkan driver (llvmpipe, Vulkan 1.4)
    and Compatibility on software GL. Measured against the Compatibility
    pictures, as a mean difference in 255 and the share of pixels off by more
    than 12:
    - Forward+ and Mobile with the shaders as they are: mean 60 to 69, nearly
      every pixel off. The picture is washed out pale
      (`shots/22_renderers.jpg`, middle). This is finding 7 seen from the other
      side: those two renderers take a shader's colour as a measure of light and
      convert it for the screen, where Compatibility passes it through.
    - Forward+ against Mobile, shaders as they are: mean 0.16 to 0.29, no pixel
      off. The two agree with each other.
    - With one line added at the end of each of the eight shaders that converts
      the display value back to a measure of light: Forward+ mean 0.34 to 1.87,
      Mobile mean 0.40 to 0.82, and at most 0.01% of pixels off
      (`shots/22_renderers.jpg`, right). What is left sits where surfaces blend:
      the fall, its mist and the water, which those renderers mix as light and
      Compatibility mixes as display values.
    The change was made in a copy outside the repository; the shaders here are
    unchanged and still built for Compatibility. Not measured: speed (a software
    driver says nothing about a graphics card), any real graphics card, and
    anything the look test does not use (engine lights, shadows, glow, fog,
    screen effects).

## Known rough spots

Of the gorge (sixth pass):

- Shadows on the cliffs are blocky. Light is baked at the corners of the cliff's
  grid, about 1.2 m by 0.7 m, so the shadow under a ledge is a row of rectangles
  (views 11 and 16).
- The cliff tile has one block that is easy to find again, and its repeat shows
  on the large lit faces (view 16).
- The battlements have slanted sides: a wall's top is drawn through columns half
  a metre apart, so a merlon cannot have an upright edge.
- The water is still, and the stream is the pond tile drawn out along its run.
- The yard behind the gate is bare grass, the keep has no door and the way up to
  it is only a track in the turf. The poplars by the gate are crude.
- The mist is laid on by a surface's height alone. An eye that stands in the
  mist and looks along the gorge floor sees less of it than it should.
- The second fall has no view of its own: from below it the lip hides the bridge.
- Like the court, the place is built by a script. That is a way to make pictures
  quickly, not a way to make a game's levels.

Of the fifth pass:

- The paving still shows its repeat in the lit part of the court (view 2): the
  same large stone comes round every 2.6 m.
- The ivy on the sunlit gate front is thin from far off (view 9): single leaves
  and strands read as speckle at that distance.
- The moss on the small stone in the court's middle (view 2) reads as a noisy
  patch from close by.
- The road under the closed wood is low in key throughout (view 7).
- The art bible's Spring wood shadow tone (`#486058`) no longer matches this
  place. Its haze and its foliage line were amended on 2026-12-12 to match.

Of the approach (fourth pass):

- Open sky is lighter than the gate front. In view 7 the gate is the lightest
  thing in the frame. In views 8 and 9 it is the lightest solid thing, but the
  sky in the gap over the clearing is lighter (about 200 to 218 on a scale of
  255, against about 160 for the lit stone).
- View 9 still shows a broad piece of sky over the clearing; the leaf ceiling is
  whole only in views 7 and 8.
- The foreground of view 7 is low in key: the road's sun pools are soft, and the
  left trunk is a dark mass down the frame's left side.
- Roots are six-sided tubes. Up close they look like legs more than like roots.
- Ivy and hanging moss are cut-out layers a hand's width off the wall, as in the
  court. (The card shapes the fourth pass showed on the gate front are gone:
  finding 21.)
- The sun flecks on the well's shaft wall (view 6) are stretched into streaks,
  because the pattern is read in the sun's plane and that wall is nearly edge-on
  to the sun.
- Fence rails show their texture repeating as rings along their length.
- The old far-wood trees left of the clearing have thin crooked trunks next to
  the great trees.
- Flecks do not move. That is intended (baked world light), but nothing in the
  wood moves at all yet.

Of the court (unchanged):

- Leaf sprays close to the eye go blurry, and at the stair top they fill a third of the view.
- The paving tile repeats visibly from above.
- Grass tufts are thin and few; the references have thicker clumps.
- The far tower reads as a pale slab through the gate arch.
- The log by the fire is a plain shape.
