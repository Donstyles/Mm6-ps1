# ADR-0002: The rendering path

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12 (written); revised the same day after two reviews.

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container, on software drivers only
(llvmpipe: OpenGL 4.5 for Compatibility, Vulkan 1.4 for Forward+ and Mobile). Nothing below is a
speed claim, and nothing has been run on a real graphics card or on a machine of the owner's.

Measured, and kept in the repository:

- The look test's gorge under all three renderers (`prototypes/look-test-room/README.md`,
  finding 30).
- A mover's shadow on baked ground under all three (`prototypes/mover-shadow-spike/README.md`,
  findings 1 to 5).

Measured by the two reviewers in scratch projects, not kept in the repository (the figures are
copied here because the scratch files will not outlive the session):

| What was tried | Result |
|---|---|
| A floor facing away from the sun, under a box that casts, with no baked share of sun | The floor takes the box's full shadow, under Compatibility and Forward+. The engine does not ask which way a surface faces. Without Decision 7 a mover's shadow goes through floors |
| Decision 7's light function, with the share in a varying | Ground with share 0 is unchanged (ratio 1.000); sunlit ground falls to 0.562 of its brightness (Compatibility) and 0.556 (Mobile); across a band where the share rises from 0 to 1 the shadow fades in smoothly |
| A lower floor with share 0, a slab above it, a mover on the slab | The lower floor does not change: the largest change of any pixel is 0.0000, under Compatibility and Mobile. With share 1 on the lower floor the shadow comes through (0.562), as the first row predicts |
| Which vertex channels a `light()` function can read | `UV2` directly: yes. A varying set in `vertex()` from `UV2` or `CUSTOM0`: yes. A varying set in `fragment()`: yes. `CUSTOM0` or `COLOR` named directly in `light()`: a compile error. `CUSTOM0` named directly in `fragment()`: a compile error. `CUSTOM0` was tried in the float format only |
| The shadow under haze | With the haze's share in the light function the shadow fades with distance: 0.655 at 8 m, 0.757 at 20 m, 0.885 at 38 m (Mobile within 0.01). Without it the shadow stays at 0.57 to 0.59 at every distance, so a far shadow darkens the haze |
| The world drawn into a 960 by 540 viewport with four-times multisampling | The same picture as drawing straight to a window of that size (mean difference 0.000), with and without a shadow. The shadow's edge shows no bright rim |
| Filling a larger window from that viewport | A container of the window's size with `stretch` off draws the small picture unscaled in a corner. A container of 960 by 540 with `stretch` on, scaled up, with linear filtering, fills the window and matches a smooth resize (mean 0.175 in 255) |
| Cut-out surfaces | A grounded cut-out card takes the shadow (0.547) and the ground seen through its holes takes it too (0.562). A cut-out mover casts a shadow with the holes in it |
| The shadow's edge at 540 lines (one split, 4096 map, the engine's low soft filter, reach 40 m) | 1.7 to 1.9 pixels wide at 5 m (about 8 cm); under one pixel at 15 m and 30 m. With the eye sliding or turning in small steps the edge moves by 0.09 of a pixel or less. `shadow_blur` 2.0 gives the same width as 1.0: a wider edge is not to be had that way |
| A blended surface over a shadow, Compatibility against Mobile | Plain ground: mean 0.33 to 0.47 in 255. Water that blends by mixing: 2.7 to 3.7. A glow that blends by adding: 33 to 36. `to_screen()` does not make additive surfaces agree |
| Haze figures as global shader values | Declared `global uniform` in the shader and added from script before the shader loads: they work, and changing one while the game runs changes the picture, under Compatibility and Mobile |
| An orthographic camera | The sun's shadow came out as stripes under Compatibility. Every figure above is from a perspective camera |

Not measured: speed; any real graphics card; the owner's machine; a mover that itself moves under
the shadow test; the shadow settings other than the one set named above; a sprite that turns to
face the eye as a grounded surface; any figure.

## Decision Makers

The agent team (producer's roadmap, 2026-12-12: "the rendering-path ADR next"). The look this
record serves is the owner's, by their verdicts of 2026-12-08, 2026-12-10 and 2026-12-12 as the
art bible's two amendments record them.

Reviewed on 2026-12-12 by `technical-director` (verdict: sound with changes; five blocking and
twelve advisory findings) and by `godot-shader-specialist` (the measurements in the table
above). This revision answers all seventeen findings; "Review record" at the end says where.
The owner may overrule any of it.

## Summary

The game needs one way of drawing its world: light baked into the geometry, soft textures, smooth
haze, a small picture smoothed up to the screen, and shadows only from things that move. It is
drawn with Godot's Compatibility renderer and a small set of the project's own shaders that take
nothing from the engine's lights except one sun's shadow, and that shadow falls only where the
bake found sun. The shaders are written so that the other two renderers draw nearly the same
picture after one setting is changed; surfaces that blend by adding are the exception.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `breaking-changes.md`, `current-best-practices.md` |
| **Post-Cutoff APIs Used** | The shader language's `CURRENT_RENDERER`, `RENDERER_COMPATIBILITY`, `RENDERER_MOBILE` and `RENDERER_FORWARD_PLUS`, as tests for the shader preprocessor (`#if`). The pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. They were measured in 4.7.2 (shadow spike, finding 4). Also measured and not in the reference: `ATTENUATION` in a spatial shader's `light()` function carrying a directional light's shadow under all three renderers; how each renderer takes a shader's colour; `CUSTOM0` through a varying; `global uniform` with `RenderingServer.global_shader_parameter_add` and `global_shader_parameter_set` |
| **Verification Required** | (1) frame time of the gorge, and later of a loaded region, on a real graphics card under Compatibility, with grounded surfaces shaded; (2) the same on the owner's machine with the graphics driver Godot picks there, which on Windows may be the maker's own OpenGL driver or a translation layer over Direct3D 11 (from memory of earlier 4.x versions, not from the pinned reference); (3) Decision 7 in a real place with a floor above a floor: the width of the band that leaks at a roof's edge against `sun_share_edge`; (4) the shadow's edge under a mover that walks, and with the settings not yet tried (two or four splits, a 2048 map, the hard filter), under all three renderers; (5) a figure standing in baked shade does not look as if it floats; (6) smooth haze over a wide sky shows no steps in an 8-bit picture on a real screen; (7) no hitch the first time each material is drawn, after the warm-up; (8) the small picture's height when the window is not 16 by 9 or not a multiple of 540 lines; (9) a sprite that turns to face the eye as a grounded surface; (10) the texture import settings named under Implementation Guidelines, on the first imported texture |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None. This record states what the picture needs from a baked place; ADR-0001 depends on this record and carries those needs ("What this record asks of ADR-0001", below) |
| **Enables** | ADR-0001 (how places are made), which bakes light for the picture this record fixes; the ADR on area loading and streaming; the ADR on the performance budget and the reference machine; the record that will say how a figure takes a place's light |
| **Blocks** | Milestone 2 (the walk): every epic that draws the world. Milestone 3 (the fight): the first creature and its shadow |
| **Ordering Note** | ADR-0001 is revised to carry this record's needs before either is accepted, and loses "the ADR on the rendering path" from its own "Enables", so that the two no longer point at each other. 4 Period rendering has no design document yet: this record fixes the machinery its document will tune, and the look itself stays the art bible's and the owner's |

## Context

### Problem Statement

Godot offers three renderers. `project.yaml` names Forward+, which is the engine's default for a
new project and was never a decision. Both look tests were built and judged by the owner under
Compatibility, and their shaders lean on one of its habits (look test, finding 7). ADR-0001
bakes light for "the picture the look tests used" and cannot be accepted until that picture has
a renderer of record. The first production code of Milestone 2 is world shaders, so the choice
has to be made before it.

### Current State

There is no production code. The look test (`prototypes/look-test-room/`) holds eight shaders
written for Compatibility: every world surface is unshaded, its colour is a small photographed
tile times light baked into vertex colours, under a smooth haze worked out in the shader. The
world is drawn into a picture of 960 by 540 with four-times multisampling and smoothed up to the
screen. No engine light, no shadow map, no fog, no glow and no screen effect is used.

Three things were not known until measured on 2026-12-12:

- Under Forward+ and Mobile those shaders give a washed-out picture (mean difference 60 to 69 in
  255). With one line at the end of each shader they match Compatibility to a mean of 0.3 to 1.9,
  with at most 0.01% of pixels off by more than 12. What is left is where surfaces blend.
- The art bible asks for shadows from movers on that baked world ("Only movers move the
  shadows"). An unshaded surface takes no shadow: 0 pixels changed. A shaded surface whose light
  function takes only the shadow draws the unshaded picture exactly (0.00) and takes the shadow,
  in all three renderers. That was measured on a flat floor drawn straight to a window; the
  reviewers then measured it in the small multisampled viewport, on cut-outs and under haze
  (the table above).
- The engine's shadow does not stop at a floor, and darkens ground the bake already shaded.
  Something must tell each point of the ground whether the sun reaches it. The bake knows.

### Constraints

- The look is decided by the owner's verdicts, not by this record: soft textures, smooth haze,
  soft baked light, no comic colour, nothing that is a single sheet.
- The art bible forbids on world surfaces: normal maps, any light painted into a tile, glow,
  dither, and any change to a place's baked light by the state of the game ("The place owns the
  light").
- Combat presentation forbids glow, a wash over the picture and a flash of the whole picture.
- The interface is a separate layer at the screen's own resolution (Interface foundation,
  rule 1).
- The platform is the PC. The target is 60 frames a second. There is no reference machine yet,
  and nobody knows what machine the owner plays on.
- Everything measured so far was measured on software drivers. Nothing here is a speed claim,
  and every remark below about cost or about which machines can run what is an expectation
  until Verification Required 1 and 2 are done.

### Requirements

- Draw the look test's pictures as the owner saw them.
- Shadows of movers, in their true shape, on baked world surfaces; none from the world itself.
- A small world picture smoothed up; a sharp interface over it.
- Run on as many PCs as possible, old laptops with built-in graphics included.
- Stay cheap to change: as little of the look as possible may depend on one renderer.

## Decision

1. **The renderer is Compatibility** (`gl_compatibility`) on the PC, the game's only platform.
   `project.yaml`'s `engine.rendering` becomes `"Compatibility"` when this record is accepted.

2. **Shaders work in display values.** A texture's colour is what the screen shows where nothing
   shades it. No colour texture or colour value in a shader drawn into the world picture carries
   the engine's `source_color` hint. Every such shader (a surface's, a figure's, a mover's, an
   effect's, the sky's) ends by passing its colour through one shared function, `to_screen()`,
   from one include file. Under Compatibility it returns the colour as it is; under Mobile and
   Forward+ it turns the display value into the measure of light those renderers expect. The
   choice is made by the preprocessor (`#if CURRENT_RENDERER == RENDERER_COMPATIBILITY`) inside
   that one file, so no branch runs on the graphics card and no script sets a switch.

3. **So the other two renderers are one setting away, within a stated limit.** Nothing in the
   production shaders may work only under Compatibility. After the setting is changed, opaque
   and cut-out surfaces match to under 1 in 255 and surfaces that blend by mixing (water, falls,
   mist) to about 3 in 255. Surfaces that blend by adding (glows, sparks) do not match: they
   come out darker by about 35 in 255, because blending happens after the shader and the
   renderers blend in different measures. A move to another renderer therefore means setting
   the strength of each additive effect again by eye; it is a handful of shaders. The picture
   test (Validation Criteria) keeps the rest true.

4. **No engine light lights the world.** A place has exactly one engine light: a
   `DirectionalLight3D` that points the way the bake's sun pointed, with its shadow on. Its
   direction is read from the place's baked manifest by the place's loader and is never typed
   into a scene, so the mover's shadow and the baked shade cannot disagree. Nothing takes
   colour or brightness from it.

5. **Two kinds of surface, and every world shader is one or the other.**
   - *Grounded*: shaded, with ambient light and highlights switched off in the shader, and a
     `light()` function that takes nothing from the light but its shadow (Decision 7). With
     nothing casting on it, a grounded surface draws exactly what an unshaded one would.
   - *Plain*: `unshaded`. It takes no shadow.

   | Production shader | Kind | What it draws | Why |
   |---|---|---|---|
   | `spatial_env_baked` | Grounded | Ground, floors, walls, stairs, bridges, cliffs, roofs | Anything a mover's shadow can fall on |
   | `spatial_env_blend` | Grounded | Ground where two or three tiles run into each other | The blending is done inside the shader and the surface is opaque, so it takes the shadow like any ground. Otherwise a creature's shadow would vanish wherever the road meets the grass |
   | `spatial_env_cutout` | Grounded | Leaves, ivy, railings and cards that stand on the ground, cut by a threshold | Measured: the card and the ground seen through it both take the shadow |
   | `spatial_env_sprite` | Plain, for now | Sprays of leaves that turn to face the eye | Its vertices are moved in the eye's space; nobody has tried it as a grounded surface (Verification Required, 9). Sprays stand mostly in crowns, above where shadows fall. If ferns at a creature's feet stay bright inside its shadow, this row changes |
   | `spatial_env_sky` | Plain | The sky | Nothing casts on it |
   | `spatial_env_water`, `spatial_env_fall` | Plain | Water, falls, mist | They blend over what is behind them; the shadow shows on the ground beneath (measured through water) |
   | `spatial_fx_glow` and other effects | Plain | Glows, sparks | They add light; a shadow on them means nothing |

   There is one shader for each row, not a grounded and a plain copy of each. Far ground beyond
   the shadow's reach uses the grounded ground shaders, which draw the plain picture there. A
   plain copy for far ground is added only if Verification Required 1 shows the shaded ones
   cost too much.

6. **Only movers cast.** Every mesh the place bake makes has shadow casting off. A creature, a
   townsperson, a shot no smaller than Combat presentation's `shadow_min` (0.15 m), and a thrown
   or dropped thing have it on. The party has no body in the picture and casts nothing unless
   4 Period rendering's document decides otherwise. A part of a place that moves (ADR-0001's
   lift, gate or wall that opens) is one of two things and never both: *baked*, when it shades
   the bake, casts no engine shadow and leaves its baked shade behind when it moves; or a
   *mover*, when it is left out of the bake's rays and casts the engine shadow. ADR-0001 says
   how a layout marks which. This record's advice is mover for anything the sun reaches.

7. **The shadow falls only where the bake found sun, and fades with the haze.** For each vertex
   of a grounded surface the bake writes `s`, the baked share of sun: the share of the bake's
   bundle of sun rays that reached that vertex, from 0 to 1, and 0 where the surface faces away
   from the sun. The shader carries it and the haze's share `h` (0 at the eye, rising with
   distance, as `env_haze` works it out) into the light function:

   ```glsl
   // vertex():    v_sun = CUSTOM0.r;
   // fragment():  v_clear = 1.0 - h;          // h: the share of the pixel the haze has taken
   void light() {
       float cut = v_sun * v_clear * (1.0 - ATTENUATION);
       DIFFUSE_LIGHT += mix(vec3(1.0), shadow_keep, cut);
   }
   ```

   - `shadow_keep` is the place's figure for how much light a full shadow leaves: three numbers
     from 0 to 1 (so a shadow may be cooler than the ground), from the manifest. It is a share
     of light, not of the display value: 0.30 to 0.36 shows as about 0.56 of the brightness.
   - The channel is fixed: `CUSTOM0.r`, a float, read in `vertex()` and handed on in a varying.
     Vertex colour is taken (the baked light, and in its alpha the weight of the sun flecks),
     `UV2` is taken (the blend shader's weights and the sprite shader's offsets), and `CUSTOM0`
     cannot be named in `fragment()` or `light()` directly.
   - Where the sun reaches a lower floor past a roof's edge, a figure at that edge does throw
     its shadow there, and should. What is wrong is only the band where `s` fades across one
     triangle. So wherever `s` differs between the two ends of an edge of a grounded triangle,
     that edge is no longer than `sun_share_edge`, 0.5 m to start (the spike's sheets were cut
     that fine; the figure is settled in Milestone 2 with the first place that has a floor above
     a floor). The bake's report gives the longest such edge.
   - The engine fades the shadow out as it nears its reach. That is a second, separate fade and
     is left on.
   - It passes when: a mover on an upper floor or a bridge changes 0 pixels on a surface below
     whose `s` is 0; a mover's shadow on ground in full baked shade changes 0 pixels; on open
     ground at the eye's feet the shadow leaves `shadow_keep` of the light, within 0.02.
   - If it fails in a real place: mover shadows fall only on surfaces the bake marks as open
     ground (every vertex has `s` 1), every other surface is plain, and the owner is asked to
     rule on "Only movers move the shadows" so narrowed. The project's own shadow picture
     (Alternative 5) is not a way out of this: it is thrown along the sun just as the engine's
     is.

8. **The world picture is small and smoothed up.** The world is drawn into its own viewport,
   `world_lines` (540) lines high and as wide as the window's shape asks, with four-times
   multisampling and no other anti-aliasing. Its size is set by the project's code, never by a
   container that stretches it to the window. Its picture is then drawn across the window with
   linear filtering. The interface is drawn over it at the window's own resolution, in its own
   layer. Both figures are data, and Settings may later offer others.

9. **Nothing else of the engine's lighting is used**: no `WorldEnvironment` fog, glow, tone
   mapping other than linear, ambient light, reflection, screen-space effect, global
   illumination, light-map node or decal. Haze is the shaders' own (the look test's `env_haze`)
   and is applied by every shader drawn into the world picture except the sky's, which softens
   its own horizon. A place's haze figures are global shader values, set by the place's loader
   from the manifest, so that no material can hold a stale copy. The sky is a mesh with the
   plain sky shader, and the camera clears to the place's far haze colour behind it. If a later
   record needs one of the things ruled out here, it says which and why.

10. **Surfaces that blend are few and ordered.** A blended surface is plain, uses `blend_mix`
    or `blend_add` and no other mode, and writes no depth (`depth_draw_never`). Where they
    overlap they are drawn in a fixed order by `render_priority`: water, then falls, then mist,
    then glows and other effects. A grounded surface is never blended. Cut-outs use a threshold
    (`ALPHA_SCISSOR_THRESHOLD`) as the look test's do; coverage from alpha and dithered alpha
    are not used unless a later measurement under Compatibility brings them in.

### What this record asks of ADR-0001

ADR-0001 is revised to carry these before either record is accepted.

1. Its constraint "baked light on unshaded materials" becomes "baked light on the project's own
   shaders; grounded surfaces are shaded and take only a mover's shadow".
2. The manifest gives, for each place: the sun's direction as the bake used it, `shadow_keep`,
   and the haze figures.
3. The bake writes `s` into `CUSTOM0.r` of every vertex of a grounded surface, and holds
   `sun_share_edge` where `s` changes (Decision 7). Its report gives the longest such edge.
4. Every baked surface carries which shader of Decision 5's table draws it.
5. Every baked mesh has shadow casting off.
6. Each part is marked baked or mover (Decision 6), and the bake leaves a mover out of its rays.
7. It no longer lists the rendering-path ADR under "Enables".

### Architecture Diagram

```
window (the screen's own resolution)
 ├─ world viewport: 540 lines, 4x multisampled, its size set in code
 │    │   its picture is drawn across the window with linear filtering
 │    ├─ baked place (ADR-0001): meshes with vertex light; cast no shadow
 │    │     ├─ grounded surfaces : shaded, light() takes the shadow
 │    │     │                      where the bake found sun .......... to_screen()
 │    │     └─ plain surfaces    : unshaded (sky, water, falls,
 │    │                            glows, sprays for now) ............ to_screen()
 │    ├─ movers: cast shadows; lit from baked data (not decided here) . to_screen()
 │    ├─ one DirectionalLight3D, pointed by the manifest: shadow only
 │    └─ haze figures: global shader values set by the place's loader
 └─ interface layer (29 Interface foundation): drawn sharp over the world picture
```

### Key Interfaces

- `res://src/render/shaders/screen.gdshaderinc`: `vec3 to_screen(vec3 display_rgb)`. The last
  line of every shader drawn into the world picture is `ALBEDO = to_screen(...)`.
- `res://src/render/shaders/env_haze.gdshaderinc`: the haze, as in the look test, reading the
  global shader values and giving back the hazed colour and `h`.
- `res://src/render/shaders/env_ground_light.gdshaderinc`: the varyings and the `light()`
  function of Decision 7, shared by the three grounded shaders so there is one copy.
- A place's baked manifest (ADR-0001) gives the sun's direction, `shadow_keep` and the haze
  figures. The place's loader points the light and sets the global shader values from it.
- A grounded vertex carries: baked light (vertex colour), the weight of the sun flecks (vertex
  alpha, as in the look test) and `s` (`CUSTOM0.r`).
- The shadow's settings and the world viewport's height, multisampling and filter are read from
  data (`assets/data/render.cfg`, or the project's own settings file when the settings ADR
  names one). First values, owned by 4 Period rendering when it is written: `world_lines` 540;
  multisampling 4x; `shadow_reach` 40 m; one split; a 4096 shadow map; the engine's low soft
  filter; the engine's own bias figures. At that reach one texel of the map is about 2 cm on
  the ground (40 m of view is some 90 m across; an estimate, not a measurement), against a
  smallest casting thing of 0.15 m.

### Implementation Guidelines

Colour and the renderer

- A shader drawn into the world picture must never use `source_color` on a colour, and must
  never write `ALBEDO` without `to_screen()`. That includes figures, movers and effects.
- A shader must never test the renderer anywhere but inside `screen.gdshaderinc`, and there
  only with `#if`.
- A world material must be a `ShaderMaterial` on one of the project's shaders. A
  `StandardMaterial3D` must never be used in the world picture.

Light and shadow

- A baked world mesh must never cast a shadow. A grounded shader must switch ambient light and
  highlights off (`ambient_light_disabled`, `specular_disabled`) and must take nothing from a
  light but `ATTENUATION`.
- A scene must never hold an `OmniLight3D`, a `SpotLight3D`, a second `DirectionalLight3D` or a
  `WorldEnvironment` that sets fog, glow, ambient light or tone mapping, unless a later record
  allows it.
- The place's light must take its direction from the manifest. Its shadow settings must come
  from data.
- `shadow_keep` must be named for what it is, a share of light. A surface that keeps 0.30 of its
  light shows about 0.55 of its display value (shadow spike, finding 5).
- The world camera must be a perspective camera. An orthographic view that needs the sun's
  shadow (a map picture, a test) must be checked first: the shadow came out striped under one.
- Do not count on `shadow_blur` to widen the shadow's edge under Compatibility.

Haze and the sky

- Every shader drawn into the world picture, the sky's excepted, must apply `env_haze`.
  Creature roster's `read_range` rests on a creature sinking into the same air as the ground it
  stands on.
- The haze figures must be global shader values, added before any world shader loads and set by
  the place's loader. A material must never carry its own copy.
- The camera's clear colour must be the place's far haze colour.

Blended and cut-out surfaces

- A blended surface must follow Decision 10: plain, `blend_mix` or `blend_add`,
  `depth_draw_never`, and its place in the fixed order.
- A cut-out must use a threshold. It must never be blended.

Distance

- Nothing in the world picture is hidden by distance unless the art bible's rule allows it: a
  landmark is never hidden, and nothing appears or vanishes nearer than the haze can cover.
  Which meshes are far ground is ADR-0001's and the loading ADR's to say.

Textures

- A production texture is an imported file, not an image loaded by script as the look test did.
  Its import must be set on purpose and checked on the first one (Verification Required, 10):
  mipmaps generated; kept without loss and not block-compressed until a measurement says
  compression leaves the look alone; the editor's change of compression on first use in 3D
  (`detect_3d/compress_to`) switched off; `process/fix_alpha_border` on for cut-outs. The
  setting names are from the art bible's reading of the engine's own class list; what each does
  is not verified.
- Filtering is chosen in the shader (`filter_linear_mipmap` for tiles; each card as its look
  test shader has it), never left to a default.

Housekeeping

- Every shader file starts with a comment that says what it draws, what it costs in texture
  reads, and which kinds of surface use it, as the look test's do.
- Behind the loading screen, before the world is shown, every material the place uses is drawn
  once in the world viewport, with the place's light and its shadow on, and with one skinned
  figure of each kind the place holds. Whether that removes every hitch is Verification
  Required 7.

## Alternatives Considered

### Alternative 1: Forward+ (what `project.yaml` says today)

- **Description**: Godot's full renderer, on Vulkan, Direct3D 12 or Metal.
- **Pros**: The engine's default path. Everything the engine can do is there if the look ever
  asks for it. Expected, not measured: more than 8 bits a colour inside the renderer, so a wide
  soft sky is less likely to show steps. (The engine's Shader Baker, new in 4.5, pre-compiles
  shaders; the pinned reference does not say for which renderers, so it is not counted for or
  against any of the three.)
- **Cons**: Its strengths (many lights, global illumination, fog volumes, reflections) are all
  things the art bible forbids or this game does not use. Expected, not measured and not in the
  pinned reference, which says only that Compatibility has the "broadest hardware support": it
  needs a graphics card and driver that run Vulkan or Direct3D 12 well, and older built-in
  graphics may not.
- **Estimated Effort**: The same shaders, with the conversion in `to_screen()`, and the additive
  effects set again.
- **Rejection Reason**: It buys nothing this look uses, and the pinned reference names
  Compatibility as the renderer for the widest range of machines. It stays one setting away
  (Decision 3).

### Alternative 2: Mobile

- **Description**: Godot's lighter Vulkan renderer.
- **Pros**: Lighter than Forward+ and still on the modern driver path. Measured closer to the
  Compatibility picture than Forward+ (mean 0.40 to 0.82 against 0.34 to 1.87).
- **Cons**: The same driver path as Forward+, and so the same expectation about older machines.
  Limits on lights for each mesh that do not matter here.
- **Estimated Effort**: As Alternative 1.
- **Rejection Reason**: The same as Alternative 1. If the hardware expectation proves wrong,
  the case against Mobile is weak, and it is the first renderer to try if Compatibility fails
  Verification Required 1, 2 or 6.

### Alternative 3: Compatibility, shaders written only for it

- **Description**: Keep the look test's shaders as they are: display values written straight
  out, no shared end function.
- **Pros**: Nothing to write.
- **Cons**: The whole look would rest on one renderer's habit. A driver fault on the owner's
  machine, or a later need for one feature of the other renderers, would mean changing every
  shader under pressure.
- **Estimated Effort**: Least.
- **Rejection Reason**: One line a shader buys the way out, and it is measured to work.

### Alternative 4: Engine lights and shadows for everything, no baked light

- **Description**: Light the world with the engine's sun, sky and shadow maps, as a modern
  project would.
- **Pros**: A moving sun is possible. No bake step.
- **Cons**: It is not the look the owner chose ("Like in the reference images": soft, diffuse,
  dark in recesses), which the look test reached with baked light. The art bible rules out
  hard-edged world shadows. Expected, not measured: real-time shadows over a whole region cost
  more than a bake does.
- **Estimated Effort**: Larger, and it throws away 30 findings.
- **Rejection Reason**: Against the owner's decision of 2026-12-08.

### Alternative 5: The project's own shadow picture for movers

- **Description**: Draw the movers from the sun's side into a small texture each frame and read
  it in the world shaders; no engine light at all.
- **Pros**: Full control of the edge, which could be made as wide and soft as the art bible's
  proposal asks. World shaders could all stay unshaded.
- **Cons**: It rebuilds what the engine's shadow map already does, and must be kept working. It
  goes through floors just as the engine's does, so it needs Decision 7 all the same.
- **Estimated Effort**: Several days, against none.
- **Rejection Reason**: The engine's own shadow does the job in all three renderers. This stays
  the way to a wider, softer edge if the owner asks for one, and for nothing else.

## Consequences

### Positive

- The pictures the owner has judged are the pictures the game draws.
- The game uses the renderer the pinned reference names for the widest range of machines.
- Moving to another renderer is a project setting and a handful of additive effects, not a
  rewrite, and a test keeps it so.
- One light, no light lists, no environment effects: very little of the renderer is in play.

### Negative

- **The sun stands still.** A place's sun is fixed by its bake, and so are its shadows. A day
  that passes with moving shadows is not possible under this record; the art bible's "If a day
  and night cycle is adopted" could be met only by baking a place more than once and changing
  whole sets of light. The owner should know this before the content phase.
- **No light the party carries.** A torch that lights a wall as the party walks is not possible
  under this record.
- **Mover shadows are thin-edged.** Measured: under two pixels at 5 m, under one beyond. The art
  bible's proposal is "the same soft edge the world's own shadows have", which are far wider.
  The engine's filter does not give that under Compatibility. The owner has not ruled between a
  soft and a hard edge, and sees this with the first creature.
- **In a wood, shadows show only in the pools of sun.** Decision 7 removes a mover's shadow
  wherever the bake found no sun, which under trees is most of the floor. The art bible's tell
  ("a dark shape sliding over lit ground") then works in the pools and not between them. The
  owner sees this with the first creature in a wood.
- A figure can only be lit from baked data: no engine light gives it colour and there is no
  ambient light. The bake must give figures something to read (a grid of light samples, or the
  light of the nearest ground). That choice is not made here; it is made in ADR-0001's revision
  or a record of its own before Milestone 3, and whether a figure takes other movers' shadows
  is decided with it.
- Expected: Compatibility's picture has 8 bits a colour, so a very smooth, wide haze could show
  steps (Verification Required, 6). The look test's skies are photographs, whose grain hides it.
- Expected: Compatibility is not where the engine's new work goes first.
- Grounded surfaces are shaded, which costs more than unshaded. By how much is not measured.
- Additive effects do not carry across renderers (Decision 3).

### Neutral

- `project.yaml` changes from Forward+ to Compatibility.
- Speed is unknown either way until a real graphics card draws a real place.
- This record replaces these items of the art bible's Section 8 technical view, which was
  written before the look test: multisampling off (now four-times); nearest filtering on every
  material (now linear with mipmaps); a 360-line picture scaled up with hard pixels (now 540
  lines, smoothed); the engine's fog modes as the haze (the shaders' own). These still stand:
  generated lower-detail meshes off; no tangents; cut-outs by threshold; textures kept without
  loss; a landmark never hidden by distance.

## Risks

- **The owner's machine draws it wrongly or slowly.** Nobody has run anything there.
  *Mitigation*: the first exported build (Milestone 1) is the gorge walk; the owner runs it and
  the build records its own frame times. If Compatibility fails there, Mobile is one setting
  away.
- **Decision 7 leaks at roof edges.** *Mitigation*: `sun_share_edge`, measured in Milestone 2;
  the stated way out if it cannot be held.
- **The shadow's edge crawls under a walking mover.** Measured still under a moving eye; not
  measured under a moving caster. *Mitigation*: tried with the first creature (Verification
  Required, 4).
- **A figure in shade floats**, since Decision 7 gives it no shadow there. *Mitigation*: a soft
  dark patch at the feet where `s` is low, if the first creature shows the need. The art bible's
  proposal (a true shape, never a round patch) is not ruled on by the owner; the owner sees
  both.
- **Steps in the haze.** *Mitigation*: seen on a real screen in the first build; a fine grain in
  the haze, or Mobile, if they show.
- **A hitch when a material is first drawn.** *Mitigation*: the warm-up; measured on a real
  graphics card (Validation Criteria).
- **Shaded ground costs too much on old built-in graphics.** *Mitigation*: plain copies of the
  ground shaders for far ground (Decision 5).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/art/art-bible.md`, amendment of 2026-12-10 | World textures read with linear filtering and mipmaps; a world picture of 960 by 540, multisampled four times, scaled up with linear filtering; smooth haze; soft baked light; one colour map a surface | Decisions 2, 5, 8 and 9 |
| `design/art/art-bible.md`, Section 2, "Only movers move the shadows" | Every shadow that moves belongs to a hero, a creature or a machine | Decisions 4 to 7. Narrowed by Decision 7 to where the bake found sun; the owner is told |
| `design/art/art-bible.md`, Section 2, "The place owns the light" | No state may change a place's baked light, haze hue or shadow tone | Decisions 4 and 9: no light but the bake's sun, used for shadow only; haze figures come from the place |
| `design/gdd/game-concept.md`, technical risks, item 1 | "unlit vertex-colour shading that can still read dynamic shadows, a low-resolution picture scaled up with smoothing, interface at native resolution, smooth haze" | The whole decision; the shadow half was measured in the spike and by the reviewers |
| `design/gdd/interface-foundation.md`, rule 1 | The world picture and the interface are separate layers, each fitted to the screen in its own way | Decision 8 |
| `design/gdd/combat-presentation-and-feedback.md`, rules on bright effects, and `shadow_min` | No glow, no wash over the picture, no flash of the whole picture; a shot of 0.15 m or more throws a moving shadow | Decision 9; Decision 6 and the shadow map's first figures |
| `design/gdd/creature-roster-and-threat-reading.md`, `read_range` | A creature is read at a distance through the place's air | Decision 9: figures take the same haze as the ground |
| 4 Period rendering | Not written yet | This record fixes its machinery; its document tunes the figures |

## Performance Implications

- **CPU**: One light and no light lists. Draw calls are set by how places are cut (ADR-0001's
  cells) and by the number of movers. Not measured.
- **Memory**: One shadow map of 4096 by 4096. No light maps, no environment buffers. The world
  picture is 960 by 540 with four samples. One more float channel on grounded vertices.
- **Load Time**: A warm-up draw of each material behind the loading screen.
- **Network**: None.

## Migration Plan

There is no production code to move. The look test's shaders are prototypes and are written
again to production standard in `src/render/shaders/`, with `to_screen()` from the start; none
of the prototype's files is copied in.

**Rollback plan**: set the renderer to Mobile (or Forward+) in the project settings and set the
additive effects' strengths again. The other shaders do not change. If a renderer other than
Compatibility becomes the shipped one, this record is superseded by a new one that says why.

## Validation Criteria

1. **The picture test.** A fixed set of views of the gorge, as the first baked production place,
   is drawn in the agents' container under Compatibility on llvmpipe and compared with pictures
   kept from that same driver: a mean difference under 2 in 255 and under 0.1% of pixels off by
   more than 12. Kept pictures are replaced only with a written reason. Until the production
   gorge exists, the look test's views stand in.
2. **The other renderer.** The same views under Mobile on the container's software Vulkan
   driver stay within a mean of 3 in 255 of the Compatibility pictures, with additive effects
   left out of the views. This keeps Decision 3 true. ADVISORY until a build machine runs it.
3. **A grounded surface draws the plain picture.** With no mover in the place, the picture test's
   views match a run in which every grounded shader is forced unshaded, to 0 in 255.
4. **Decision 7**, in the first place with a floor above a floor: a mover on the upper floor
   changes 0 pixels on a surface below whose `s` is 0; a mover in full baked shade changes 0
   pixels; on open ground the shadow leaves `shadow_keep` of the light within 0.02; at a roof's
   edge the band that leaks is no wider than `sun_share_edge`.
5. **The shadow's edge.** At 540 lines, with a mover walking at its own speed across flat sunlit
   ground 5 m and 15 m from a still eye, the edge of its shadow shows no step of more than one
   pixel between frames other than its own motion. Measured on a real graphics card.
6. **Haze.** In the picture test's views a figure at 30 m differs from the ground beside it by
   no more in haze than 2 in 255 (they sink into the same air).
7. **First draw.** After the warm-up, on a real graphics card, no frame in the first 10 seconds
   of the gorge walk is longer than 33 ms.
8. **The owner's machine.** The first build records its own frame times over a fixed walk of 60
   seconds through the gorge at the window's own size, with the name of the graphics chip and
   the driver Godot picked. Pass: 95 in 100 frames under 16.7 ms. If not: the same build is run
   once more under Mobile, and the performance ADR sets the reference machine and the budget
   from the two recordings.
9. **The same look.** The owner is shown one view from the look test and the same view from the
   first build side by side and asked one question: is the second the same look? The answer is
   written into this record's Last Verified.
10. **Steps in the sky.** With the first build the owner is asked whether the sky or the haze
    shows steps on their screen. The answer is written into Last Verified.
11. **Textures.** The first imported tile and the first imported cut-out are drawn beside the
    look test's script-loaded ones: a mean difference under 1 in 255.

## Review record

`technical-director`, 2026-12-12, sound with changes. Its findings and where each is answered:

| Finding | Answered in |
|---|---|
| B1 Decision 7: formula, channel, density, haze, pass test, fallback | Decision 7 |
| B2 What ADR-0001 must carry; the two records pointing at each other; parts | "What this record asks of ADR-0001"; ADR Dependencies; Decision 6 |
| B3 Every shader as plain or grounded; the shadow in the small multisampled viewport | Decision 5's table; Last Verified |
| B4 Missing rules: blended surfaces, cut-outs, haze, sky, distance, shadow settings, textures, figures and effects | Decisions 9 and 10; Key Interfaces; Implementation Guidelines |
| B5 Criteria that could not fail, and missing ones | Validation Criteria 1 to 11 |
| A1 Claims with nothing behind them | Marked "expected" throughout; Constraints |
| A2 The soft edge | Last Verified; Consequences, "Mover shadows are thin-edged" |
| A3 "The same picture" | Summary; Decision 3 |
| A4 How a figure is lit | Consequences; ADR Dependencies |
| A5 A fixed sun | Consequences, "The sun stands still" |
| A6 PC only; the driver on Windows | Decision 1; Verification Required 2 |
| A7 The warm-up | Implementation Guidelines, Housekeeping |
| A8 `#if` | Decision 2; Implementation Guidelines |
| A9 Which items of the art bible's Section 8 are replaced | Consequences, Neutral |
| A10 Woods | Consequences |
| A11 The sun's direction | Decision 4 |
| A12 Depends On; the Summary | ADR Dependencies; Summary |

## Related

- `docs/architecture/adr-0001-how-places-are-made.md`: depends on this record and is revised to
  carry what it asks.
- `prototypes/look-test-room/README.md`, findings 7 and 30; `prototypes/mover-shadow-spike/README.md`.
- `design/art/art-bible.md`: the two amendments, Section 2 and Section 8's technical view.
- `production/roadmap.md`, Milestone 1.
