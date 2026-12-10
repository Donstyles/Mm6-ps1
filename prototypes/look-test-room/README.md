<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Look-test room

A throwaway engine prototype. It is one small place to look at, with no gameplay:
a walled wayside court that the wood is taking back, with a view out to a valley
and a leaning ruined tower. The place follows the art bible's Spring wood region
(`design/art/art-bible.md`, "Moss and Mortar"). The way it is drawn broke four
of the art bible's first rules, and the art bible now follows it: see finding 2.

## Hypothesis

**Second pass (current).** A place reads as this game's look when it is drawn the
way the owner's ten reference pictures (`references/pasted-1.jpg` to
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

Walk around (WASD, mouse look, keys 1 to 6 jump to the fixed views, Esc frees the mouse):

```sh
godot --path prototypes/look-test-room
```

Render the six fixed views to PNG files (needs a display; on a machine without one,
`xvfb-run` and software OpenGL work):

```sh
cd prototypes/look-test-room
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 -- --shots <output directory>
```

Each view is saved twice: `<name>_540.png` is the 960x540 picture and `<name>.png`
is the same picture scaled up twice. `shots/` keeps the latest scaled-up set as
JPEG files, to keep the repository small.

Rebuild the textures from their photo sources (Python 3 with numpy and Pillow;
the sources are listed in `textures/SOURCES.md` and are not kept in the repository):

```sh
python3 -I prototypes/look-test-room/tools/textures.py <sources directory> prototypes/look-test-room/textures
```

The size of the picture is one constant, `INTERNAL` in `main.gd`.

## Files

| File | What it does |
|---|---|
| `main.gd` | Sets up the 960x540 picture and the materials, builds the place, bakes the light, renders the views or lets you walk |
| `room.gd` | The place itself: ground, walls, arches, stair, well, pool, camp, trees, growth, loose stone, the far valley and tower |
| `soup.gd` | Geometry helpers (warped quads, knocked blocks, rounded lumps, bent tubes, walls with ragged tops, eye-facing leaf sprays) and the light bake |
| `shaders/` | Seven unshaded shaders (baked surfaces, blended surfaces, cut-out cards, leaf sprays, water, sky, fire glow) and the shared haze code |
| `tools/textures.py` | Turns photo colour maps into the tiles, cut-outs and sky |
| `textures/` | The 25 textures the scene loads |
| `shots/` | The latest rendered views |

## Status

In progress. The second pass went to the owner on 2026-12-08. Their answer on
2026-12-10 (verbatim): "No infinitely thin roof planes please. Also well doenst
have a shaft." Both are fixed in this version:

- The well roof is two slopes of boards 7 cm thick, with eave and gable edges, a
  ridge pole, two rafters a side, and posts that reach the ridge.
- The well has a shaft: the ground stops at the wall's foot, the shaft goes down
  5.4 m in rings that get darker and damper, and there is dark water at the
  bottom with the rope going into it. View 6 looks down it.

The look as a whole has not been judged again. The scene is about 76,300
triangles and about 50,900 light samples; it builds and bakes in about eleven
seconds under software OpenGL. Walk mode follows the ground and has no collision
with walls, so the party can walk over the well's mouth without falling.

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
   give the soft look of the references. Grass, earth and paving, or stone and
   moss, are mixed in one material by per-vertex weights, with the darker joints
   of the base texture taking the overlay first. No tile stands alone with a hard
   border.
5. **Foliage has to be many small leaves.** Leaf sprays with a few hundred large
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

## Known rough spots

- Leaf sprays close to the eye go blurry, and at the stair top they fill a third of the view.
- The paving tile repeats visibly from above.
- Grass tufts are thin and few; the references have thicker clumps.
- The far tower reads as a pale slab through the gate arch.
- The log by the fire is a plain shape.
