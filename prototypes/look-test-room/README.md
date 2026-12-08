<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Look-test room

A throwaway engine prototype. It is one small place to look at, with no gameplay:
a walled wayside court that the wood is taking back, with a view out to a valley
and a leaning ruined tower. It follows the art bible (`design/art/art-bible.md`,
"Moss and Mortar", Spring wood region).

## Hypothesis

A place built the way a 1999 game was built reads as this game's look in Godot 4.7,
and looks good enough to build levels the same way:

- a 640x360 picture scaled up three times with hard pixels, no anti-aliasing
- textures at 32 texels per metre, at most 16 colours per tile, no mipmaps
- all light baked into vertex colours, no engine lights and no normal maps
- haze in flat bands joined by an ordered dither
- foliage as cut-out cards with hard edges

## How to run

Godot 4.7.2, from the repository root.

Walk around (WASD, mouse look, keys 1 to 5 jump to the fixed views, Esc frees the mouse):

```sh
godot --path prototypes/look-test-room
```

Render the five fixed views to PNG files (needs a display; on a machine without one,
`xvfb-run` and software OpenGL work):

```sh
cd prototypes/look-test-room
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 -- --shots <output directory>
```

Each view is saved twice: `<name>_360.png` is the raw 640x360 picture and
`<name>.png` is the same picture scaled up three times. The latest set is kept in `shots/`.

Rebuild the textures from their photo sources (Python 3 with numpy and Pillow;
the sources are listed in `textures/SOURCES.md` and are not kept in the repository):

```sh
python3 prototypes/look-test-room/tools/textures.py <sources directory> prototypes/look-test-room/textures
```

## Files

| File | What it does |
|---|---|
| `main.gd` | Sets up the 640x360 picture, builds the place, bakes the light, renders the views or lets you walk |
| `room.gd` | The place itself: ground, walls, arches, stair, well, pool, camp, trees, growth, the far valley and tower |
| `soup.gd` | Geometry helpers and the light bake (sun and sky rays against the scene, per vertex) |
| `shaders/` | Three unshaded shaders (baked surfaces, cut-out cards, sky) and the shared haze code |
| `tools/textures.py` | Turns photo colour maps into period tiles and cut-outs |
| `textures/` | The 24 tiles and cut-outs the scene loads |
| `shots/` | The latest rendered views |

## Status

In progress. The scene builds and bakes in about two seconds (about 53,000 triangles,
about 19,000 light samples). Walk mode has no collision.

## Findings so far

1. **Photo-sourced textures beat generated ones.** The first version drew every tile
   with code. The project owner rejected those tiles outright (2026-12-08). The tiles
   now come from CC0 photo textures (Poly Haven, ambientCG), scaled down to 32 texels
   per metre, graded toward the art bible's colours and cut to 16 colours. The owner
   has not yet judged this version.
2. **This conflicts with a rule in the art bible.** The art bible says colour maps are
   hand-painted only. The owner's stated preference now points at photo sources. The
   art bible has not been changed; the owner has to rule on it.
3. **The Compatibility renderer passes an unshaded shader's colour to the screen
   unchanged.** Measured by reading pixels back: no conversion from linear light is
   applied. So the shaders work in display values from texture to screen. A first
   version converted to linear light and came out far too dark.
4. **No mipmaps reads better at this size.** With mipmaps the walls smeared at
   middle distance. Nearest filtering without mipmaps keeps the stones crisp and
   the shimmer is acceptable at 640x360.
5. **Baking light into vertex colours with physics ray casts is fast and enough.**
   Ten sun rays and twenty sky rays per vertex on a half-metre grid give soft
   shadow patches under the trees and dark corners, in under two seconds.
6. **Band the haze, do not blend it.** Four flat bands with a narrow dithered join
   read as the period look. A wide dither made a stipple pattern across near walls.

## Known rough spots

- Passage walls show very large texels up close.
- Lily pads and leaf cards are blobby at close range.
- The rock slabs at the terrace edge are plain.
- The far tower is only just visible in most views.
