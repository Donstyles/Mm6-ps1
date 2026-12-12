<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Mover shadow spike

Throwaway engine spike for The Folded Kingdom (working title). Written by the
project's agent on 2026-12-12 as evidence for the rendering decision.

## The question

The world's light is baked into vertex colours and drawn by shaders that take
nothing from the engine's lights (`prototypes/look-test-room/`). The art bible
says "Only movers move the shadows": a hero, a creature or a machine casts a
shadow in its true shape on that baked world. Can a surface carry baked light
exactly as the look test draws it and still take such a shadow, under each of
Godot's three renderers, from one shader source?

## How to run

Godot 4.7.2. From this folder, once per renderer:

```
godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility -- --shots <folder>
godot --path . --rendering-driver vulkan --rendering-method forward_plus -- --shots <folder>
godot --path . --rendering-driver vulkan --rendering-method mobile -- --shots <folder>
```

It builds a floor and a wall with a made-up baked light, stands a dark figure
with one raised arm before the wall, takes its pictures, prints its measures
and quits. With no display, run it under `xvfb-run`.

## Files

| File | What it is |
|---|---|
| `main.gd` | Builds the scene, takes the pictures and measures them |
| `shaders/spatial_env_plain.gdshader` | The look test's way: unshaded. The yardstick |
| `shaders/spatial_env_shadowed.gdshader` | The same picture on a shaded surface whose light function takes only the shadow |
| `shaders/spatial_fx_renderer.gdshader` | Asks the shader language which renderer compiles it |
| `shaders/screen.gdshaderinc` | Display value to a measure of light |
| `shots/` | Two kept pictures |

## Status

Concluded 2026-12-12.

## Findings

Measured in the agents' container on software drivers (llvmpipe: OpenGL 4.5
for Compatibility, Vulkan 1.4 for Forward+ and Mobile). Differences are a mean
in 255 and the share of pixels with a channel off by more than 12.

1. **A shaded surface can draw exactly the unshaded picture.** With the same
   colour handling, the shaded surface with nothing casting on it and the
   unshaded surface differ by 0.00 and 0.00% under all three renderers. The
   light function adds one whole measure of light where nothing shades, and
   ambient light and highlights are switched off in the shader.
2. **It takes the mover's shadow; the unshaded surface takes none.** Under all
   three renderers the shadow of the figure and its arm lies on the floor and
   climbs the wall (`shots/01_shadow_three_renderers.jpg`). The unshaded
   surface changes in 0 pixels when the figure is set to cast. The world's own
   surfaces cast nothing, so the only shadow in the picture is the mover's.
3. **One rule of colour makes the three renderers agree.** Compatibility takes
   a shader's colour as a display value, shaded or not, and does its light
   sums as light behind the scenes. Forward+ and Mobile take it as a measure of
   light. So a shader that works in display values writes its colour as it is
   under Compatibility and converts it under the other two. Done that way, the
   picture with the figure and its shadow differs between Compatibility and
   Forward+ by 0.16 and 0.02%, and between Compatibility and Mobile by 0.32 and
   0.02%.
4. **The shader can ask which renderer it is on.** `CURRENT_RENDERER` with
   `RENDERER_COMPATIBILITY`, `RENDERER_MOBILE` and `RENDERER_FORWARD_PLUS`
   compiles and answers rightly under each renderer in 4.7.2. One shader source
   can therefore serve all three with no switch set from a script.
5. **The shadow's depth is set as a share of light, not of the display
   value.** A surface told to keep 0.30 to 0.36 of its light in full shadow
   shows about 0.55 to 0.59 of its display value there, under every renderer.
   The knob must be named for what it is.

## Not answered

- Speed. A software driver says nothing about a graphics card.
- A shadow that falls where the baked light already has shade darkens it a
  second time, and a figure on an upper floor would shadow the floor below
  through the ceiling, because the world's surfaces cast nothing. The cure to
  try is to scale the shadow by the share of sun the bake found at that spot.
  Not built here.
- A figure standing in baked shade has no shadow of its own at all, and may
  look as if it floats. Not looked at.
- The edge: how soft, how far from the eye it holds, and whether it crawls as
  the view moves. One still view at one distance was taken.
- Cut-out and blended surfaces (leaves, water), many movers, and any light
  other than the one sun.
