<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Soft-shadow spike

**Status: concluded (2026-12-12).** Throwaway. Nothing here ships.

## The question

The owner wants a creature's shadow "mushy" and wide, not crisp. On a world whose light is baked
and whose surfaces use the project's own grounded shader (ADR-0002 Decision 7), under the
Compatibility renderer first:

1. Can the engine's own shadow be given an edge 20 to 40 cm wide for a 1.8 m figure, steady while
   the figure walks and the eye moves, with the figure's shape still readable?
2. What can be drawn under a creature where the sun does not reach (`s` = 0), so it does not float?

Edge width, used throughout: along a ground line across the shadow's side, the distance between
the points where the shadow has 10% and 90% of its full depth.

## How to run

No editor needed. From this folder (software drivers are fine; pictures 960 by 540):

```
timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility -- --scene s1
```

Scenes (`--scene`): `s1` edge-width table (or `--list` of settings), `s2` steadiness, `s3` shape
pictures (`--row 1 --labels ...` for the side-by-side row), `s5` patch in shade, `s6` Decision 7
checks, `s8` reach, `arrays` (can a global shader value be an array). A setting is written
`size:quality:reach:blur:angle:bias:normal_bias:mode`, e.g. `2048:4:40:1:0:0.1:0` (quality 0 hard
to 5 ultra; mode `o` one split, `p2` two). Other options: `--cfg <setting>`, `--azimuth <deg>`
(sun's direction, 50 degrees up always), `--shots <dir>` to keep pictures, `--lift <m>` (S1
plate height). Mobile / Forward+: `--rendering-driver vulkan --rendering-method mobile` or
`forward_plus`. The exact command for every figure is in the report (see below).

## Files

- `main.gd`: builds every scene in code, measures, prints plain lines, quits.
- `shaders/spatial_env_grounded.gdshader`: the grounded surface (Decision 7: takes only the sun's
  shadow, scaled by `s` and the haze) plus the trial patch under movers where `s` < 1.
- `shaders/spatial_char_mover.gdshader`: flat-coloured casters.
- `shaders/spatial_fx_array_probe.gdshader`: the failed global-array probe (kept as evidence).
- `shaders/screen.gdshaderinc`: `to_screen()` as in ADR-0002.
- `shots/`: pictures for the owner (below).

## Findings

Renderer is Compatibility unless said. All Measured on llvmpipe; no speed figures.

1. **Measured: the edge is set by the shadow map's texel and the soft filter.** Width at 5 m
   (15 m within 1.5 cm), reach 40 m, one split: 4096: 3.7 / 8.3 / 12.3 cm (hard / low / high);
   2048: 6.8 / 16.7 / **24.2**; 1024: 13.5 / **34.0** / 48.7; 512: 27 / 69 / 97; 256: 54 / 125 /
   164 cm. Reach 20 halves each. Compatibility has three steps only: hard = very_low,
   low = medium, high = ultra. The size works at run time
   (`RenderingServer.directional_shadow_atlas_set_size`), same as the project setting.
   In pixels at 5 m: x 0.67 across the view, x 0.22 along it (15 m: x 0.23 and x 0.026).
2. **Measured: `shadow_blur` and `shadow_bias` do nothing under Compatibility; `light_angular_distance`
   widens the filter** (1024 low: 34 cm at 0, 48 at 10 degrees, 114 at 45) without regard to
   the caster's height; **`shadow_normal_bias` shrinks the shadow** by about half a texel at the
   default 1.0 (13 cm at 1024); set it to 0.
3. **Measured: steady under the eye, crawls in texel steps under a walking caster.** Chosen setting
   (2048 high, nb 0): eye sliding or turning moves the edge under 0.11 px; a caster moving 1 cm a
   frame moves its edge in steps of up to 2.7 cm, a wobble of 0.70 px at 5 m (1024 low: 1.74 px;
   today's 4096 low: 0.35 px). Full depth under the body never varies. Thin parts shimmer: the
   arm tip's depth goes 0.31 to 0.52 of full as the caster walks; the 3 cm spear is too faint to
   see (under 0.15 of full in 99 of 120 frames; at 1024 it blinks).
4. **Measured: shape.** At 24 cm the body and raised arm read, the head merges, a beast's legs
   merge into one band; at 34 cm a figure-shaped blob; at 49 cm and wider a patch (picture 01).
5. **Measured: Decision 7 still holds with the chosen setting**: upper floor over `s` 0: 0 pixels
   changed; ground in full shade: 0 pixels; open ground under the body keeps 0.304 / 0.316 /
   0.360 against shadow_keep 0.30 / 0.32 / 0.36. Under the raised arm the ground keeps 0.73 of
   its light (about a third of the full depth); under the head 0.40. It still fades with the haze
   (0.40 kept at 7 m, 0.54 at 19 m, 0.66 at 29 m, haze_far 60).
6. **Measured: the patch in shade works under Compatibility.** Global shader values cannot be
   arrays (shader error "The 'SCOPE_GLOBAL' qualifier is not supported for uniform arrays"); a
   16 by 2 float texture as a global sampler works. The patch keeps 0.41 of the light at the feet,
   fading to 1.0 at 0.6 m; 0 pixels changed where `s` = 1; on a stair the next step keeps about
   0.8, two steps away 1.0. It must be applied in `light()`; on ALBEDO it came out far too dark.
   Cost: up to 32 texture reads a pixel (16 movers, 2 reads each).
7. **Measured: Mobile and Forward+ are wider with the same settings** (34 cm against 24); there
   `shadow_blur` 0.7 gives 24.2 cm. `light_angular_distance` acts differently in each renderer;
   leave it at 0.
8. **Measured: reach.** Full depth to about 33 m, a third at 35 to 37 m, nothing from 39 m (reach 40).
   At 35 m a beast leaves a pale smear (8 px), a standing figure nothing. Two splits double the
   near edge (48 cm) and make no far shadow deeper: keep one split.
9. **Not built: the project's own shadow picture (S4)**, since 1 to 3 reach the target.
10. **Not measured:** speed of any of this on a real graphics card; how the shimmer of thin parts
    looks at full frame rate on a real screen; a real animated creature (only rigid boxes moved).

**Choice: 2048 map, soft filter high, reach 40 m, one split, normal bias 0** (Mobile/Forward+:
add `shadow_blur` 0.7). Steadiest of the settings in the 20 to 40 cm band and still shows the
body and raised arm.

## Pictures (shots/)

- `01_row_crisp_to_widest.jpg`: the same three casters (figure with raised arm, spear, beast)
  under six settings, labelled A (today, 8 cm edge) to F (97 cm). For the owner to choose from.
- `02_today_left_chosen_right.jpg`: close up, eye about 5 m away. Left: today's crisp shadow
  (4096, low). Right: the chosen setting (2048, high).
- `03_sun_shadow_and_shade_patch.jpg`: left of the light band the ground has sun (`s` = 1): the
  figure casts its true-shape soft shadow. Right of it, baked shade (`s` = 0): a soft patch under
  each mover (the figure in the middle, the beast behind it, the figure on the stair).
- `04_stair_no_patch_left_patch_right.jpg`: a figure on a stair in shade. Left: nothing under
  it (it floats). Right: the patch, strongest on its own step, fading on the steps beside.

Report with every figure and command:
`/tmp/claude-0/s/486740622801/scratchpad/light/shadows-report.md` (scratch; the findings above
carry its substance).
