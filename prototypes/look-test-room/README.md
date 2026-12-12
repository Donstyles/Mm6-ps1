<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Look-test room

A throwaway engine prototype. It is one small place to look at, with no gameplay:
a walled wayside court that the wood is taking back, with a view out to a valley
and a leaning ruined tower, and since the fourth pass a road through a closed
wood that leads up to the court's gate. The place follows the art bible's Spring
wood region (`design/art/art-bible.md`, "Moss and Mortar"). The way it is drawn
broke four of the art bible's first rules, and the art bible now follows it: see
finding 2.

## Hypothesis

**Fifth pass (current).** The owner's verdict on the fourth pass, 2026-12-12: "the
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

Add `--bare` after `--shots <output directory>` to leave the leaf sprays out and
save two more views from straight above. That shows the baked light on the ground,
which the crowns otherwise hide.

Rebuild the textures from their photo sources (Python 3 with numpy and Pillow;
the sources are listed in `textures/SOURCES.md` and are not kept in the repository):

```sh
python3 -I prototypes/look-test-room/tools/textures.py <sources directory> prototypes/look-test-room/textures
```

The size of the picture is one constant, `INTERNAL` in `main.gd`.

## Files

| File | What it does |
|---|---|
| `main.gd` | Sets up the 960x540 picture and the materials, makes the sun-fleck pattern, builds the place, bakes the light, renders the views or lets you walk |
| `room.gd` | The place itself: ground, walls, arches, stair, well, pool, camp, trees, growth, loose stone, the far valley and tower; and the approach: road, gate front, great trees, stump, fence, way post, undergrowth |
| `soup.gd` | Geometry helpers (warped quads, knocked blocks, rounded lumps, bent tubes, walls with ragged tops, eye-facing leaf sprays) and the light bake, which also records where leaves shade a surface |
| `shaders/` | Seven unshaded shaders (baked surfaces, blended surfaces, cut-out cards, leaf sprays, water, sky, fire glow) and two shared pieces: haze with lit air (`env_haze.gdshaderinc`) and sun flecks (`env_dapple.gdshaderinc`) |
| `tools/textures.py` | Turns photo colour maps into the tiles, cut-outs and sky: scales and grades the tiles, and composes leaf sprays, ivy, bracken and grass from single photographed leaves |
| `textures/` | The 28 textures the scene loads |
| `shots/` | The latest rendered views |

## Status

In progress. The fifth pass (2026-12-12) answers the owner's two verdicts quoted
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

## Known rough spots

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
