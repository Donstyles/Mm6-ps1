<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Dynamic light spike

Throwaway engine spike for The Folded Kingdom (working title). Written by the project's agent
on 2026-12-12 as evidence for the rewrite of ADR-0002 (the rendering path), after the owner
ruled that a torch the party carries and the lights of spells and shots must light the world.

## The question

The world's light is baked into vertex colours and drawn by the project's own shaders, which
work in display values. Can a carried torch and the lights on shots light that world and the
figures in it, following

    colour = texture x ( baked light x sun-shadow factor  +  sum of the dynamic lights ), then haze

while a surface that no light and no caster reaches still draws exactly what the unshaded
yardstick draws? Under Compatibility first, Mobile and Forward+ for comparison. Lights without
shadows are the main line (the owner: "Perhaps spell light and torch light doesnt need to cast
shadows if that's too computer heavy, but just cast light"); a torch with a shadow is tried last.

## How to run

Godot 4.7.2. From this folder (with no display, under `xvfb-run -a -s "-screen 0 1280x720x24"`):

```
godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility -- --scene l2 --shots <folder>
godot --path . --rendering-driver vulkan --rendering-method mobile -- --scene l2 --shots <folder>
godot --path . --rendering-driver vulkan --rendering-method forward_plus -- --scene l2 --shots <folder>
```

Scenes: `l1` (shader, yardstick, sun shadow, haze), `l2` (the corridor: torch, shot, per-vertex),
`l2m` (fall-off and screen values), `l3` (surface kinds), `l4` (light limits), `l5` (through
walls), `l6` (torch with shadow; add `--soft` for the softening tries), `l8` (flicker), `cmp`
(`--a <dir> --b <dir> --names a,b`: compares saved pictures of two runs), `probe` to `probe6`
(what the renderer does with a shaded colour). Options: `--nosunshadow` (l1, l2, l4), `--vertex`
(builds every shader with `vertex_lighting`), `--energy`, `--range`, `--atten` (torch),
`--counts 0,8,32` and `--nostab` (l4). Each run builds its scene in code, saves its pictures,
prints its measures as lines starting with the scene's name, and quits. Keep it under `timeout`:
a script error leaves Godot running.

## Files

| File | What it is |
|---|---|
| `main.gd` | Builds every scene, takes the pictures, prints the measures |
| `shaders/screen.gdshaderinc` | `to_light`, `to_display`, `to_screen` (ADR-0002) and `engine_light` (what the renderer itself makes of ALBEDO) |
| `shaders/ground_light.gdshaderinc` | The shared varyings, `ground_prepare()` and the light function: the bake on the sun, the dynamic lights added, the haze |
| `shaders/ground.gdshader` | Grounded world surface (floor, wall, ceiling) |
| `shaders/ground_blend.gdshader` | Grounded, two tiles blended by a weight in UV2 |
| `shaders/ground_cutout.gdshader` | Grounded cut-out card |
| `shaders/mover.gdshader` | A figure: baked light from a uniform, plus the dynamic lights |
| `shaders/sprite_lit.gdshader` | The look test's leaf spray made to take light |
| `shaders/yardstick.gdshader` | The look test's way, unshaded: what grounded surfaces must equal |
| `shaders/plain_water.gdshader`, `plain_glow.gdshader`, `plain_sprite.gdshader` | Plain (unshaded) surfaces |
| `shaders/probe*.gdshader` | Write what the light function is handed, for read-back |
| `textures/` | Paving, dressed stone and timber tiles copied from `prototypes/look-test-room/` (not imported: `.gdignore`) |
| `shots/` | Seven kept pictures |

## Pictures

| File | What it shows |
|---|---|
| `shots/01_corridor_dark_and_torch.jpg` | Left: the dark corridor, baked light only. Right: the same with the torch at the eye (energy 1, range 10, warm white) |
| `shots/02_shot_passing_figure_and_card.jpg` | A shot's light flying down the corridor at 3, 6 and 9 m: it lights the floor, walls and ceiling, then the figure, then the standing card |
| `shots/03_per_pixel_against_per_vertex.jpg` | Left: per-pixel light (used). Right: `vertex_lighting`, for the record only: the engine then skips the project's light function, so the bake and the sun shadow are wrong |
| `shots/04_lit_and_unlit_surface_kinds.jpg` | Top torch off, bottom on. Left to right: grounded cut-out card, figure, a glow (plain), a leaf spray as now (plain, stays dark), the same spray made to take light; water (plain) in front |
| `shots/05_light_through_a_wall.jpg` | A light 1 m behind a 0.3 m wall: left off, right on; the near floor lights up at the wall's foot |
| `shots/06_through_wall_held_by_cull_mask.jpg` | Left: leaking. Right: the same light held in by its cull mask (the near room on another render layer) |
| `shots/07_torch_shadow_off_and_on.jpg` | The torch with no shadow, with its shadow (blur 1), with its shadow (blur 3): the figure's shadow on the wall, thin-edged |

## Status

Concluded 2026-12-12. The full report with every figure and command:
`/tmp/claude-0/s/486740622801/scratchpad/light/lights-report.md` (session scratch).

## Findings

Measured in the agents' container on software drivers (llvmpipe: OpenGL 4.5 for Compatibility,
Vulkan for Mobile and Forward+). Frame times mean nothing here and were not judged. Differences
are a mean in 255, the largest, and the share of pixels with a channel off by more than 12.

1. **Every renderer lights in the measure of light, Compatibility too.** Measured: a shaded
   colour shows as `to_display(engine_light(ALBEDO) x DIFFUSE_LIGHT)`; Compatibility's
   `engine_light` is a cubic, not the sRGB curve, and makes dark values darker (0.10 shows as 22,
   not 25.5; 0.025 as 0), shaded and unshaded alike. Measured, C. ADR-0002's "Compatibility takes
   display values as they are" holds only where the light function adds exactly 1.
2. **Compatibility draws a light whose shadow is on in a pass of its own and adds the passes as
   display values** (sun shadow off: 124, the light sum 123.6; on: 178, the display sum 178.1).
   Measured, C; Mobile sums as light (123). So the bake and the haze ride on the sun in
   `light()`, not on EMISSION.
3. **L1: the form works and the yardstick holds exactly**: 0.000 mean, max 0, 0% under C, M and
   F+, haze on and off, with the yardstick's colour in ALBEDO, the sun adding exactly 1 x the
   sun-shadow factor, and dynamic light scaled to light the texture. `LIGHT_IS_DIRECTIONAL` exists
   under all three. The sun-shadow factor with `s` is unchanged (ratio 0.679 on `s` 1, 1.000 on
   `s` 0, 0 pixels changed on `s` 0 ground). A light far off in haze adds less and nothing at
   h = 1. Measured, C, M, F+.
4. **L2: the look.** Floor 3 m ahead 15.5 dark, 43.2 torch-lit; the figure 27.3 to 50.8. Fall-off
   is `max(1 - (d/range)^4, 0)^2 x d^(-omni_attenuation)` (within 0.007); `omni_attenuation` 0.5 to
   1 gives a soft pool, 0 a rim. Energy 1 white at 1 m shows a texture at its own colour (mid-grey
   127), at 3 m 75, at 6 m 46 (attenuation 1). The light's colour shows as given. Per-vertex light
   cannot carry the form (the engine skips `light()`). Measured, C.
5. **L3: grounded, blend, cut-out, mover and a shaded leaf spray all take the light** (added
   +24 to +53 in 255); plain surfaces take none (+0.0). Measured, C.
6. **L4: 8 lights per mesh, 32 in view (C).** On one big mesh the 8 nearest its centre are drawn,
   whatever the eye does; cut into 8 m pieces all 32 were drawn; no pops as the eye turned (0 of
   227). Mobile: 8 per mesh, no cap at 40; Forward+: no limit seen. Draw-call counts do not move
   with lights in any renderer. Measured.
7. **L5: lights go through walls; a per-room cull mask holds them in at no cost** (near floor
   25.5 exactly as unlit, own room unchanged). Range only by starving the light. Measured, C.
8. **L7: one source for three renderers.** No light: 1.1 to 2.3 mean, 0% off. Torch on: C is
   brighter (13.9 to 14.4 mean, about 70% off) because the shadowed sun's pass adds as display
   values; with the sun's shadow off, C matches Mobile (0.62, 0%). Measured.
9. **L8: no error, no warning in 120 frames of flicker and flight**; Mobile compiled 3 pipeline
   specialisations during the flight (twice the same). Measured.
10. **L6: a torch shadow works under C with only movers casting, and `ATTENUATION` carries it
    unchanged; its edge is 1 cm (1 px) at 4 m whatever the blur, filter or light size, and it
    adds a draw per mesh it touches.** Measured, C. Not measured under M and F+.
11. Not measured: speed on a real graphics card; whether Compatibility's cubic and pass sum are
    the same on a real card's driver as on llvmpipe.
