# ADR-0002: The rendering path

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12 (written); revised the same day after two reviews; rewritten the same day as its
second form, after the owner's rulings on lights and shadows and two spikes ("Review record").

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container, on software drivers only
(llvmpipe: OpenGL 4.5 for Compatibility, Vulkan 1.4 for Forward+ and Mobile). Nothing below is a
speed claim, and nothing has been run on a real graphics card or on a machine of the owner's.

Measured, and kept in the repository:

- The look test's gorge under all three renderers (`prototypes/look-test-room/README.md`,
  finding 30).
- A mover's shadow on baked ground under all three (`prototypes/mover-shadow-spike/README.md`,
  findings 1 to 5).
- Lights that move on the baked world (`prototypes/dynamic-light-spike/README.md`). Its scenes
  are named below as "light spike, `l1`" and so on. The coordinating agent ran `l1` again and saw
  the same figures (yardstick mean 0.000, max 0; sun-shadow ratio 0.679; 0 pixels changed on
  ground the sun does not reach).
- A wide, soft mover shadow and a patch under movers in shade
  (`prototypes/soft-shadow-spike/README.md`). Its scenes are named below as "shadow spike, `s1`"
  and so on.

Each spike's full report, with the command behind every figure, is summed up in its README.

Measured by the two reviewers of the first form in scratch projects, not kept in the repository
(the figures are copied here because the scratch files will not outlive the session):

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

The first form's haze row describes a light function this form no longer uses (Decision 7); the
shadow still fades with haze in the second form (light spike, `l1`; shadow spike, `s6`).

Not measured: speed and cost per pixel; any real graphics card; the owner's machine; whether
Compatibility's own colour conversion, its way of adding a shadowed light's pass and its compile
behaviour are the same on a real card's driver; the shade patch and the second form's light
function in one shader; whether 20 light layers are enough for the largest place; a spot light
for a shot; the torch's shadow under Mobile and Forward+; whether figures take other movers'
shadows; the steadiness of the 1024 map with the high filter (look E of Decision 11).

## Decision Makers

The agent team (producer's roadmap, 2026-12-12: "the rendering-path ADR next"). The look this
record serves is the owner's, by their verdicts of 2026-12-08, 2026-12-10 and 2026-12-12 as the
art bible's two amendments record them, and by their two rulings of 2026-12-12 on lights and
shadows (Context), which overrule parts of this record's first form.

The first form was reviewed on 2026-12-12 by `technical-director` (verdict: sound with changes;
five blocking and twelve advisory findings) and by `godot-shader-specialist` (the measurements
in the table above). This second form stands on two spikes run after the owner's rulings and has
not been reviewed. "Review record" at the end says what each review's findings became. The
owner may overrule any of it.

## Summary

The game draws its world with Godot's Compatibility renderer and a small set of the project's
own shaders: light baked into the geometry, soft textures, smooth haze, a small picture
smoothed up to the screen. The bake and the haze ride on each place's one sun, which also throws
the movers' wide, soft shadows where the bake found sun; in shade a mover gets a soft patch at
its feet. Up to seven lights without shadows (a torch the party carries, and the lights of
spells and shots) add their own light per pixel, held to their rooms by light layers.
Compatibility is the target; the other two renderers run the same shaders and are not promised
to look the same.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Rendering |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (4.7 is past the model's knowledge; see `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md`, `breaking-changes.md`, `current-best-practices.md` |
| **Post-Cutoff APIs Used** | The shader language's `CURRENT_RENDERER`, `RENDERER_COMPATIBILITY`, `RENDERER_MOBILE` and `RENDERER_FORWARD_PLUS`, as tests for the shader preprocessor (`#if`). The pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. They were measured in 4.7.2 (shadow spike, finding 4). Also measured and not in the reference: `ATTENUATION` in a spatial shader's `light()` function carrying a directional light's shadow under all three renderers, and an omni light's fall-off (light spike, `probe`); `LIGHT_IS_DIRECTIONAL` under all three; `LIGHT_COLOR` as the light's colour through the sRGB curve times energy times PI; how each renderer takes a shader's colour, and Compatibility's own conversion of `ALBEDO` into light (a cubic, light spike, L1); `CUSTOM0` through a varying; `global uniform` with `RenderingServer.global_shader_parameter_add` and `global_shader_parameter_set`, a global `sampler2D` added that way, and that a global uniform array does not compile (shadow spike, `arrays`); `light_cull_mask` against a mesh's layers; `rendering/limits/opengl/max_lights_per_object`; `RenderingServer.directional_shadow_atlas_set_size` and `directional_soft_shadow_filter_set_quality` at run time; `render_mode vertex_lighting` skipping `light()` |
| **Verification Required** | (1) frame time of the gorge, and later of a loaded region, on a real graphics card under Compatibility, with grounded surfaces shaded and seven lights on; (2) the same on the owner's machine with the graphics driver Godot picks there, which on Windows may be the maker's own OpenGL driver or a translation layer over Direct3D 11 (from memory of earlier 4.x versions, not from the pinned reference); (3) Decision 7 in a real place with a floor above a floor: the width of the band that leaks at a roof's edge against `sun_share_edge`; (4) the mover shadow's edge and its crawl on a real graphics card (measured on llvmpipe only, shadow spike `s1` and `s2`); (5) the shade patch's cost on a real graphics card; (6) smooth haze over a wide sky shows no steps in an 8-bit picture on a real screen; (7) no hitch the first time each material is drawn, after the warm-up, with 0 to 8 lights; (8) the small picture's height when the window is not 16 by 9 or not a multiple of 540 lines; (9) Compatibility's colour cubic, its dark end and its adding of a shadowed light's pass as display values, on a real card's driver; (10) the texture import settings named under Implementation Guidelines, on the first imported texture; (11) that 20 light layers are enough for the largest place |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None. This record states what the picture needs from a baked place; ADR-0001 depends on this record and carries those needs ("What this record asks of ADR-0001", below) |
| **Enables** | ADR-0001 (how places are made), which bakes light for the picture this record fixes; the ADR on area loading and streaming; the ADR on the performance budget and the reference machine; the record that will say how a figure takes a place's light; the code that draws the lights of `design/gdd/combat-presentation-and-feedback.md` rule 10a and of 11 Spells and schools |
| **Blocks** | Milestone 2 (the walk): every epic that draws the world. Milestone 3 (the fight): the first creature, its shadow and the first light a burst carries |
| **Ordering Note** | ADR-0001 is revised to carry this record's needs before either is accepted, and loses "the ADR on the rendering path" from its own "Enables", so that the two no longer point at each other. The second form asks more of ADR-0001 (the table below). 4 Period rendering has no design document yet: this record fixes the machinery its document will tune, and the look itself stays the art bible's and the owner's |

## Context

### Problem Statement

Godot offers three renderers. `project.yaml` names Forward+, which is the engine's default for a
new project and was never a decision. Both look tests were built and judged by the owner under
Compatibility, and their shaders lean on one of its habits (look test, finding 7). ADR-0001
bakes light for "the picture the look tests used" and cannot be accepted until that picture has
a renderer of record. The first production code of Milestone 2 is world shaders, so the choice
has to be made before it.

The first form of this record lit the world by the bake alone, with one sun whose only job was
the movers' shadows, and gave those shadows a thin edge. The owner then ruled, on 2026-12-12:

> "Torch spell / player light is needed. Spells and projectiles need to be able to cast dynamic
> light.
>
> Shadows of creatures are thin-edged (under 2 pixels at 5 m), not the wide soft edge the art
> bible proposed. I don't understand what that means. Mushy wide shadows sounds better."

> "Perhaps spell light and torch light doesnt need to cast shadows if that's too computer heavy,
> but just cast light. You decide what's feasible and if it will look fitting"

These overrule the first form's Decision 4 ("No engine light lights the world"), its consequence
"No light the party carries", and its thin-edged mover shadow. Two spikes were run to find what
is feasible and what looks fitting. This form is written from them.

### Current State

There is no production code. The look test (`prototypes/look-test-room/`) holds eight shaders
written for Compatibility: every world surface is unshaded, its colour is a small photographed
tile times light baked into vertex colours, under a smooth haze worked out in the shader. The
world is drawn into a picture of 960 by 540 with four-times multisampling and smoothed up to the
screen. No engine light, no shadow map, no fog, no glow and no screen effect is used.

What was not known until measured on 2026-12-12:

- Under Forward+ and Mobile those shaders give a washed-out picture (mean difference 60 to 69 in
  255). With one line at the end of each shader they match Compatibility to a mean of 0.3 to 1.9,
  with at most 0.01% of pixels off by more than 12. What is left is where surfaces blend.
- The art bible asks for shadows from movers on that baked world ("Only movers move the
  shadows"). An unshaded surface takes no shadow: 0 pixels changed. A shaded surface whose light
  function takes only the shadow draws the unshaded picture exactly (0.00) and takes the shadow,
  in all three renderers.
- The engine's shadow does not stop at a floor, and darkens ground the bake already shaded.
  Something must tell each point of the ground whether the sun reaches it. The bake knows.
- Every renderer, Compatibility included, lights in the measure of light, not in display values.
  Compatibility turns `ALBEDO` into light with its own cubic, not the sRGB curve. Where the light
  function adds exactly 1 the display value comes back as it went in (light spike, `probe3`, L1).
- Compatibility draws a light whose shadow is on in a pass of its own and adds the passes as
  display values; Mobile and Forward+ add them as light (light spike, `probe6`). So the bake and
  the haze must ride on the sun's own call of the light function, never on `EMISSION`.
- With no shadow, an omni light shines straight through a wall (light spike, L5).
- The engine's own shadow gives a wide, soft edge under Compatibility once its map is made
  coarser and its soft filter raised (shadow spike, `s1`).

### Constraints

- The look is decided by the owner's verdicts, not by this record: soft textures, smooth haze,
  soft baked light, no comic colour, nothing that is a single sheet; lights that move and cast no
  shadow; wide, soft mover shadows.
- The art bible forbids on world surfaces: normal maps, any light painted into a tile, glow,
  dither, and any change to a place's baked light by the state of the game ("The place owns the
  light").
- Combat presentation forbids glow, a wash over the picture and a flash of the whole picture. It
  allows at most `fx_lights_max`, 6, lights carried by looks at once, and the light the party
  carries outside that count (rule 10a; rulings R77 and R78 in
  `design/gdd/reviews/cross-document-rulings-2026-12-12.md`).
- The interface is a separate layer at the screen's own resolution (Interface foundation,
  rule 1).
- The platform is the PC. The target is 60 frames a second. There is no reference machine yet,
  and nobody knows what machine the owner plays on.
- Everything measured so far was measured on software drivers. Nothing here is a speed claim,
  and every remark below about cost or about which machines can run what is an expectation
  until Verification Required 1 and 2 are done.

### Requirements

- Draw the look test's pictures as the owner saw them.
- Shadows of movers, in their true shape, with a wide soft edge, on baked world surfaces; none
  from the world itself.
- A torch the party carries, and the lights of spells and shots, lighting the world and the
  figures, with no shadow.
- A small world picture smoothed up; a sharp interface over it.
- Run on as many PCs as possible, old laptops with built-in graphics included.
- Stay cheap to change: as little of the look as possible may depend on one renderer.

## Decision

1. **The renderer is Compatibility** (`gl_compatibility`) on the PC, the game's only platform.
   `project.yaml`'s `engine.rendering` becomes `"Compatibility"` when this record is accepted.
   Both spikes ran on it and reached every target this record sets.

2. **Shaders work in display values, and add light through the renderer's own conversion.** A
   texture's colour is what the screen shows where nothing shades it. No colour texture or colour
   value in a shader drawn into the world picture carries the engine's `source_color` hint. Every
   such shader (a surface's, a figure's, a mover's, an effect's, the sky's) ends by passing its
   colour through one shared function, `to_screen()`, from one include file. Under Compatibility
   it returns the colour as it is; under Mobile and Forward+ it turns the display value into the
   measure of light those renderers expect. The choice is made by the preprocessor
   (`#if CURRENT_RENDERER == RENDERER_COMPATIBILITY`) inside that one file, so no branch runs on
   the graphics card and no script sets a switch.

   The renderer then lights that colour in the measure of light, Compatibility included
   (light spike, `probe3`: `ALBEDO` 1.0 with 0.25 added by the light function shows 137 in 255,
   not 64). A grounded surface's `ALBEDO` is the display value the yardstick shows, and the sun
   hands back exactly 1 where nothing shades it, so that value passes through (light spike, `l1`:
   mean 0.000, max 0, under all three). Anything a light function adds is light, and a shader
   that works out a share of light from a display value uses `engine_light()` from the same
   include: under Compatibility the renderer's own cubic,
   `c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878)`; under Mobile and Forward+ the sRGB
   curve. With the sRGB curve in its place under Compatibility the light spike was off by up to
   3 in 255 and a light on dark albedo came out weak (light spike, L1).

   **Compatibility's dark end.** It does not show a dark display value as it is: unshaded
   `ALBEDO` 0.10 shows as 22 in 255 (not 25.5), 0.05 as 7 (not 13), 0.025 as 0; from 0.2 up it is
   within 1 (light spike, `probe5`). Shaded and unshaded alike, so the yardstick holds. There is
   no banding (0 to 0.25 gives 65 distinct levels). Consequences, "Dark places".

3. **Compatibility is the target. Mobile and Forward+ run the same source and are not promised
   to look the same.** Nothing in the production shaders may fail to compile or run under Mobile
   or Forward+, and no shader may test the renderer except in `screen.gdshaderinc`. But the
   pictures differ by the measured amounts below, and no work is spent to close them unless the
   game moves renderer (Migration Plan).

   | What is drawn | Compatibility against Mobile | Compatibility against Forward+ | Measured in |
   |---|---|---|---|
   | Dark corridor, no dynamic light | mean 1.127, max 6, 0% of pixels off by more than 12 | 2.279, max 7, 0% | light spike, L7 |
   | The yardstick scene, lit and hazed | 0.522, max 3, 0% | 0.193, max 3, 0% | light spike, L7 |
   | The corridor with the torch on | 14.436, max 57, 72.0% | 13.868, max 57, 69.2% | light spike, L7 |
   | A shot's light 3 m ahead | 17.242, max 79, 82.3% | 16.833, max 79, 81.7% | light spike, L7 |
   | Water that blends by mixing, over a shadow | 2.7 to 3.7 | not measured | first form's reviewers |
   | A glow that blends by adding | 33 to 36 | not measured | first form's reviewers |
   | The mover shadow's edge, same settings | 24.2 cm against 34.0 cm at 5 m | the same as Mobile | shadow spike, S7 |

   - **With a dynamic light on, Compatibility is brighter where the light falls.** The floor 3 m
     ahead with the torch shows 43.2 (Compatibility), 35.4 (Mobile), 36.7 (Forward+). The cause
     is the pass rule of the Context: the bake rides in the sun's pass, which Compatibility adds
     as a display value while the sun's shadow is on, so a dynamic light adds to the bake as a
     display value there and as light under the other two. With the sun's shadow off,
     Compatibility shows 34.5 and matches Mobile (mean 0.623, 0%). This record keeps the sun's
     shadow on in every place (Decision 4), so a light looks the same in every place under
     Compatibility.
   - **Additive surfaces** come out darker under Mobile and Forward+ by about 35 in 255, because
     blending happens after the shader and the renderers blend in different measures.
   - **The shadow's edge** needs `shadow_blur` 0.7 under Mobile and Forward+ to match
     Compatibility's 24 cm (24.2 and 25.1 cm), since their filter differs (shadow spike, S7).
     `light_angular_distance` behaves three different ways in the three renderers and stays 0.
   - So a move to another renderer means setting the strength of each light, each additive
     effect and the shadow's blur again by eye. The picture test (Validation Criteria) keeps
     Compatibility true; the check under Mobile only keeps the source running.

4. **The lights: one sun in every place, and at most seven lights without shadows.**
   - **The sun.** Every place has exactly one `DirectionalLight3D`, indoors and under ground too,
     with its shadow on. It points the way the bake's sun pointed. Its direction is read from the
     place's baked manifest by the place's loader and is never typed into a scene, so the mover's
     shadow and the baked shade cannot disagree. Its call of the light function carries the bake,
     the haze, the movers' shadows and the shade patch (Decision 7): the bake is drawn only
     through it, so a place without it draws only its haze. It takes no colour or brightness of
     its own into the picture. Its shadow stays on where nothing the sun reaches is in view, so
     that a dynamic light adds in the same way in every place (Decision 3); the cost of that
     shadow pass indoors is not measured (Risks).
   - **Dynamic lights.** A torch the party carries, and the light a look carries (Combat
     presentation, rule 10a), are each one `OmniLight3D` with its shadow off, lit per pixel by
     the project's own light function. No other kind of engine light is used: no `SpotLight3D`
     (a spot for a shot's light was not tried), no light with a shadow (Alternative 6), and no
     per-vertex lighting (Alternative 7).
   - **How many.** At most `fx_lights_max` (6) carried by looks plus the one light the party
     carries: 7 at once. `fx_lights_max` is data from 0 to 7, so that `fx_lights_max` + 1 is
     never above 8 (ruling R89). Under Compatibility the engine draws at most 8 lights on a mesh and 32 in
     view, and on a mesh touched by more than 8 it draws the 8 nearest the mesh's centre and drops
     the rest, whatever the eye does (light spike, L4). The sun does not take one of the 8: with
     the sun's shadow on, 8 omni lights were drawn on one mesh. So `max_lights_per_object` is set
     no lower than 8 (its default), 7 is under it, and no light is dropped. ADR-0001 cuts lit
     world meshes into pieces no larger than 8 m (the table below), the size at which every
     light in the spike was drawn up to the cap of 32, so that if the count is ever raised
     "nearest the mesh's centre" cannot drop a light the eye is near.
   - **Other light sources a place may hold later** (a brazier, a window's glow) are baked into
     the place's light, with a plain glow card where they show, and are not engine lights.
     A later decision may make one an engine light only by counting it inside the same limit of
     8 a mesh, together with the 7 above.
   - **The game draws the strength it is handed.** The game code fades each light in and out
     itself (`light_rise`, `light_fade`, formula 9a) and hands the light its strength each frame
     (Key Interfaces). A light whose strength is 0 is hidden, so it holds no place among the 8.

5. **Two kinds of surface, and every world shader is one or the other.**
   - *Grounded*: shaded, with ambient light and highlights switched off in the shader, and the
     shared light function of Decision 7. From the sun it takes the bake, the haze, a mover's
     shadow and the shade patch; from a dynamic light it takes that light, on the texture's own
     colour. With nothing casting on it and no dynamic light, a grounded surface draws exactly
     what an unshaded one would.
   - *Plain*: `unshaded`. It takes no shadow and no light. What changes on it is only what shows
     through it or behind it.

   | Production shader | Kind | What it draws | Why |
   |---|---|---|---|
   | `spatial_env_baked` | Grounded | Ground, floors, walls, stairs, bridges, cliffs, roofs | Anything a mover's shadow or a light can fall on |
   | `spatial_env_blend` | Grounded | Ground where two or three tiles run into each other | The blending is done inside the shader and the surface is opaque, so it takes the shadow and the light like any ground (light spike, L3: +24.3 and +26.4 in 255 under a torch) |
   | `spatial_env_cutout` | Grounded | Leaves, ivy, railings and cards that stand on the ground, cut by a threshold | Measured: the card and the ground seen through it take the shadow, and the card takes a torch's light (+24.8) |
   | `spatial_env_sprite` | Grounded | Sprays of leaves that turn to face the eye | Tried (light spike, L3): with the shared include it takes a torch's light (+36.0, where the plain one stays dark), once its quad is wound with its front face to the eye. Every light lights it as if it faced the eye, which suits a soft mass of leaves |
   | `spatial_char_mover` | Grounded, with its baked light as a uniform | Creatures, townspeople, figures | The light spike's mover shader: the grounded one with the vertex colour replaced by a uniform `baked_light` set by script, and `s` 0. It takes dynamic lights (+53.1). How a figure gets its baked light is not decided here (Consequences) |
   | `spatial_env_sky` | Plain | The sky | Nothing casts on it or lights it |
   | `spatial_env_water`, `spatial_env_fall` | Plain | Water, falls, mist | They blend over what is behind them; the shadow and the light show on the ground beneath (light spike, L3: all of water's +13.1 is the floor seen through it). A shot flying over water does not light the water's surface |
   | `spatial_fx_glow` and other effects | Plain | Glows, sparks | They add light of their own; a shadow or a light on them means nothing |

   There is one shader for each row, not a grounded and a plain copy of each. Far ground beyond
   the shadow's reach uses the grounded ground shaders, which draw the plain picture there. A
   plain copy for far ground is added only if Verification Required 1 shows the shaded ones
   cost too much.

6. **Only movers cast, and only the sun's shadow exists.** Every mesh the place bake makes has
   shadow casting off. A creature, a townsperson, a shot no smaller than Combat presentation's
   `shadow_min` (0.15 m), and a thrown or dropped thing have it on. The party has no body in the
   picture and casts nothing unless 4 Period rendering's document decides otherwise. A part of a
   place that moves (ADR-0001's lift, gate or wall that opens) is one of two things and never
   both: *baked*, when it shades the bake, casts no engine shadow and leaves its baked shade
   behind when it moves; or a *mover*, when it is left out of the bake's rays and casts the
   engine shadow. ADR-0001 says how a layout marks which. This record's advice is mover for
   anything the sun reaches. No dynamic light casts a shadow.

7. **The shadow falls only where the bake found sun, fades with the haze, and a patch stands in
   for it in shade.** For each vertex of a grounded surface the bake writes `s`, the baked share
   of sun: the share of the bake's bundle of sun rays that reached that vertex, from 0 to 1, and
   0 where the surface faces away from the sun. The shared include (from the light spike's
   `shaders/ground_light.gdshaderinc`) works out, in `fragment()`, which part of the colour the
   sun's shadow may darken, which part is haze, and what a dynamic light lights:

   ```glsl
   // vertex():   v_sun = CUSTOM0.r;
   // fragment(): lit    = min(tex * bake * 2.0, 1.0);      // tex: texture; bake: vertex colour
   //             hazed  = mix(lit, haze_colour, h);         // h: the haze's share (env_haze)
   //             albedo = max(hazed, 0.004);
   //             ALBEDO = to_screen(albedo);                // exactly what the yardstick shows
   //             v_lit  = to_light(lit) * (1.0 - h) / to_light(albedo);            // the shadow darkens this
   //             v_base = 1.0 - v_lit;                                             // the haze: nothing touches it
   //             v_tex  = engine_light(tex) * (1.0 - h) / engine_light(albedo);    // a dynamic light lights this
   //             v_patch = the shade patch at this point (below)
   void light() {
       if (LIGHT_IS_DIRECTIONAL) {                    // the place's sun
           float cut = v_sun * (1.0 - ATTENUATION);
           DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut)
                                           * mix(vec3(1.0), shadow_keep, v_patch);
       } else {                                       // a dynamic light (Decision 4)
           float facing = max(dot(NORMAL, LIGHT), 0.0);
           DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex;
       }
   }
   ```

   So on screen: colour = texture x (baked light x sun-shadow factor + sum of the dynamic lights),
   then haze, as display values under Compatibility with the sun's shadow on.

   - `shadow_keep` is the place's figure for how much light a full shadow leaves: three numbers
     from 0 to 1 (so a shadow may be cooler than the ground), from the manifest. It is a share
     of light, not of the display value: 0.30 to 0.36 shows as about 0.56 of the brightness.
   - The haze is outside the factor, so the shadow fades with the haze by itself; the first
     form's `v_clear` is gone. Measured (light spike, `l1`): the shadow keeps 0.679 of the
     display luminance near the eye (h 0.12) and 0.988 at 30 m (h 0.52), against 1.000 on ground
     with `s` 0; Compatibility, Mobile and Forward+ agree (0.679 and 0.680; 0.988). This fades
     faster with distance than the first form's function did.
   - The bake and the haze must be added in the sun's call, never as `EMISSION`: measured wrong
     by a mean of 24.7 in 255, 69% of pixels off by more than 12, under Compatibility with the
     sun's shadow on (light spike, `l1`).
   - The channel is fixed: `CUSTOM0.r`, a float, read in `vertex()` and handed on in a varying.
     Vertex colour is taken (the baked light, and in its alpha the weight of the sun flecks),
     `UV2` is taken (the blend shader's weights and the sprite shader's offsets), and `CUSTOM0`
     cannot be named in `fragment()` or `light()` directly. A function may not write a varying,
     so the shared function hands its results back in `out` arguments.
   - Where the sun reaches a lower floor past a roof's edge, a figure at that edge does throw
     its shadow there, and should. What is wrong is only the band where `s` fades across one
     triangle. So wherever `s` differs between the two ends of an edge of a grounded triangle,
     that edge is no longer than `sun_share_edge`, 0.5 m to start (the spike's sheets were cut
     that fine; the figure is settled in Milestone 2 with the first place that has a floor above
     a floor). The bake's report gives the longest such edge.
   - The engine fades the shadow out as it nears its reach (full depth to about 33 m, about a
     third at 35 to 37 m, nothing from 39 m at reach 40; shadow spike, S8). That is a second,
     separate fade and is left on.
   - **The shade patch.** Where the sun does not reach, a mover would float. So a soft dark patch
     is drawn at its feet: a soft ellipse along the mover's facing
     (`1 - smoothstep(0.3, 1.0, r)`), faded by the surface's height above or below the feet
     (`1 - smoothstep(0.05, patch_reach_h, |dy|)`, `patch_reach_h` 0.5 m), only on faces looking
     up (`smoothstep(0.5, 0.9, n.y)`), times the mover's strength and `(1 - s)`. Where movers'
     patches overlap the strongest is taken. It is applied in `light()` like the shadow, never on
     `ALBEDO` (on `ALBEDO` it came out much darker than asked: 0.165 kept where 0.405 was meant).
     The movers come from a 16 by 2 float texture held as a global sampler, for the 16 movers
     nearest the eye (Key Interfaces); a global uniform array does not compile under
     Compatibility. Measured (shadow spike, `s5`, first-form light function): a 1.8 m figure,
     patch 0.6 by 0.5 m, strength 0.85, keeps 0.410, 0.423, 0.458 of the light 0.15 m in front
     of its feet, 0.63 at 0.30 m, 0.97 at 0.45 m and 1.000 at 0.60 m; 0 pixels changed where
     `s` is 1. On a stair in shade the figure's own step keeps 0.434, the step below 0.784, the
     step above 0.837, two steps away 1.000. Its price is up to 32 texture reads a pixel on every
     grounded pixel, as the loop runs whatever `s` is; that is not measured on a real graphics
     card, so the patch is a setting that can be turned off (Key Interfaces) and its cost is a
     Validation Criterion. The haze term the spike put into the patch is left out here, since
     `v_lit` already carries `(1 - h)`; the patch inside this form's light function is not
     measured (Validation Criteria).
   - It passes when: a mover on an upper floor or a bridge changes 0 pixels on a surface below
     whose `s` is 0; a mover's sun shadow on ground in full baked shade changes 0 pixels; on open
     ground at the eye's feet the shadow leaves `shadow_keep` of the light, within 0.02.
     Measured with the soft setting of Decision 11 (shadow spike, `s6`): 0 pixels, 0 pixels, and
     0.304, 0.316, 0.360 under the body against 0.30, 0.32, 0.36. With the patch on, the patch
     darkens ground in shade by design.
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
   illumination, light-map node or decal, and no engine light but those of Decision 4. Haze is
   the shaders' own (the look test's `env_haze`) and is applied by every shader drawn into the
   world picture except the sky's, which softens its own horizon. A dynamic light lights the
   colour before the haze takes it, and the haze is not lit: one omni light 1 m over the floor
   adds 120.5 in 255 at 5 m with haze and 126.0 without, 22.9 against 40.9 at 40 m, and nothing
   where the haze is whole (light spike, L1). A place's haze figures are global shader values,
   set by the place's loader from the manifest, so that no material can hold a stale copy. The
   sky is a mesh with the plain sky shader, and the camera clears to the place's far haze colour
   behind it. If a later record needs one of the things ruled out here, it says which and why.

10. **Surfaces that blend are few and ordered.** A blended surface is plain, uses `blend_mix`
    or `blend_add` and no other mode, and writes no depth (`depth_draw_never`). Where they
    overlap they are drawn in a fixed order by `render_priority`: water, then falls, then mist,
    then glows and other effects. A grounded surface is never blended. Cut-outs use a threshold
    (`ALPHA_SCISSOR_THRESHOLD`) as the look test's do; coverage from alpha and dithered alpha
    are not used unless a later measurement under Compatibility brings them in.

11. **Mover shadows are wide and soft: the engine's own.** The owner chose the wide edge. Under
    Compatibility the edge is set by the shadow map's texel and the soft filter, and nothing
    else widens it but `light_angular_distance` (shadow spike, `s1`): `shadow_blur` and
    `shadow_bias` change nothing there. The setting is the shadow spike's choice, look **C**: a
    2048 map, the soft filter at high (`SHADOW_QUALITY_SOFT_HIGH`; ultra is the same under
    Compatibility), reach 40 m, one split, `shadow_normal_bias` 0, `light_angular_distance` 0.
    It gives an edge (10 to 90 percent of full depth) of 24.2 cm at 5 m and 24.6 cm at 15 m with
    the sun from the side, and 20 cm with the sun behind the casters (shadow spike, `s1`). At 5 m
    that is 16.3 pixels across the view and 5.3 along it; at 15 m, 5.8 and 0.65.
    - What it shows (shadow spike, `s3`, `s6`): body and raised arm readable, the arm a pale
      smudge; the head merges into the shoulders; a beast's legs merge into one band; a spear is
      a faint dotted trace. Under the body the full depth is kept (`shadow_keep` within 0.02);
      under the raised arm only about a third of it (0.73 of the light kept instead of 0.32).
    - Steadiness (shadow spike, `s2`): the eye moving or turning moves the shadow by under
      0.11 px. A walking caster's edge crawls in steps of up to one texel: 2.7 cm steps, a wobble
      of 0.70 px about its path at 5 m, 0.12 px at 15 m. Thin parts shimmer as the caster moves:
      the arm tip's depth runs 0.31 to 0.52 of full, a leg's 0.55 to 0.80, and the 3 cm spear
      stays under 0.15 in 99 of 120 frames.
    - Far shadows are shallower than with a crisp map: a standing figure's shadow at 20 m has
      0.188 of the light lost against 0.421 near (shadow spike, S8).
    - Two splits are not used: with the same map the near edge doubles (48.2 cm against 23.9 cm)
      and a beast's shadow never reaches full depth (0.377 of 0.421).
    - The owner was shown pictures A to F (`prototypes/soft-shadow-spike/shots/01_row_crisp_to_widest.jpg`)
      and told that C is the default and that D or E can be had by asking. Changing look is one
      line of data (Key Interfaces):

      | Look | Setting | Edge at 5 m | Its price, measured |
      |---|---|---|---|
      | **C** (chosen) | 2048, soft high | 24.2 cm (20 cm, sun behind) | Crawl 0.70 px at 5 m in 2.7 cm steps; spear melted |
      | D | 1024, soft low | 34.0 cm (27 cm, sun behind) | A soft figure-shaped blob, arm a faint bump, spear gone (`s3`). More crawl: 1.74 px at 5 m in steps of 6.1 cm; the spear blinks, under 0.15 of full in 58 of 120 frames and 0.000 when still; arm depth jumps by up to 0.30 between frames (`s2`) |
      | E | 1024, soft high | 48.7 cm | A patch, the shape mostly gone (`s3`). Steadiness not measured; it has D's texel, so crawl steps of D's size are expected |

    - Under Mobile and Forward+ the same edge needs `shadow_blur` 0.7 (Decision 3).

12. **Lights stay in their rooms by light layers.** With no shadow a light shines through a wall:
    a light 1 m behind a 0.3 m wall raised the floor 0.3 m before the wall on the eye's side
    from 25.5 to 73.3 in 255 (light spike, L5). The light's cull mask holds it in exactly (25.5,
    and its own side unchanged at 45.3), at no cost. Cutting its range holds it only by starving
    its own room; its own shadow holds it at the price of Alternative 6.
    - **Rooms and layers.** ADR-0001's bake gives every room of a place one of the 20 render
      layers, and each lit world mesh the layer of the room it belongs to. Two rooms share a
      layer only when no light standing in either, or in a room open to either, can reach the
      other: in practice, rooms that touch through a wall differ, as neighbouring countries
      differ on a map, and rooms farther apart than the longest `light_reach` (8 m) may share.
      The sun's cull mask holds every layer.
    - **A light's mask** is the layer of the room it is in plus the layers of the rooms open to
      that room now (through an opening, or a door whose part is open), set by the game code. A
      mover takes the layer of the room it stands in, so a light lights a creature only in the
      rooms it can light.
    - **A shot's light crossing a doorway** changes mask in the frame its carrier passes from one
      room into the next. Both rooms are in both masks while the door is open, so neither room
      changes as it crosses. A room open to the old room and not to the new one loses the light
      in that frame; that room could only be reached from the new place through a wall, so the
      loss is right. Whether it shows as a pop is not measured (Validation Criteria).
    - **More rooms than layers.** Layers are reused for rooms that can never see each other. That
      20 is enough for the largest place is not shown by the spike: the bake reports how many it
      used and fails a place that needs more than 20 (Validation Criteria).
    - Nothing else in the engine does this job: `OmniLight3D` has no occluder or portal,
      `distance_fade` fades by distance to the eye, and `light()` cannot tell which light it is
      lighting from, so a shader-side room test is not possible (light spike, L5).

### What this record asks of ADR-0001

ADR-0001 is revised to carry these before either record is accepted. It already carries the
first form's asks (shaded grounded surfaces, the manifest's sun direction, `shadow_keep` and
haze, `s` in `CUSTOM0.r` with `sun_share_edge`, the shader named on every surface, no baked mesh
casting, baked and mover parts, one direction between the two records). The second form asks
these changes to ADR-0001 as it is written now:

| # | Where in ADR-0001 | Change | Why |
|---|---|---|---|
| 1 | Constraints, third item ("Surfaces a mover's shadow can fall on are shaded and take nothing from the engine's light but that shadow; the rest are unshaded"), and the same words in GDD Requirements Addressed ("baked light on unshaded materials") and Alternative 5 ("vertex light on unshaded") | "Grounded surfaces are shaded: they take the place's sun, which carries the bake, the haze, a mover's shadow and the shade patch, and the dynamic lights of ADR-0002 Decision 4. Plain surfaces are unshaded" | Decisions 4, 5 and 7 |
| 2 | Decision 7, the manifest; Implementation Guidelines, "The sun's direction ... must be written to the manifest" | The manifest gives the sun's direction for every place, indoors and under ground too, as the bake used it; where no sun reaches, `s` is 0 on every vertex and the direction is still written. The manifest carries no switch for the sun or its shadow: both are always on | Decision 4: the bake is drawn only through the sun's call of the light function (light spike, Against ADR-0002 item 7) |
| 3 | Decision 6, the list "For the picture ADR-0002 fixes, the bake also does this"; Implementation Guidelines; Validation Criteria | Add: every mesh of grounded surfaces is cut into pieces no larger than 8 m in each direction. Each triangle goes to the piece of an 8 m grid, from the cell's origin, that its middle lies in, and to its room (row 4); no triangle is cut. A piece never holds two rooms. The report gives the largest piece's bounds. The cell stays the unit of output, loading, collision and navigation; a piece is one mesh in the cell's scene | Decision 4. Light spike, L4: with 8 m pieces every light was drawn up to the cap of 32, against 8 on one 48 by 40 m mesh |
| 4 | Decision 2 (what the layout holds) or Key Interfaces, `PlaceBuilder`; Decision 6's list; Decision 7, the manifest | Add rooms: the builder gains `room(name)`, under which geometry belongs to that room, and `opening(room_a, room_b, door := "")`, where `door` is the placement id of a part that closes it. A grounded triangle belongs to the room it faces into. The bake gives each room one of the 20 render layers so that two rooms share one only when no light standing in either, or in a room open to either, can reach the other within 8 m; it sets each piece's layers to its room's; it fails a place that needs more than 20 and reports how many it used. The manifest lists each room with its layer and its openings | Decision 12. Light spike, L5 |
| 5 | Decision 8, parts | A mover part takes the layer of the room it stands in, like any mover; a baked part takes its room's layer like any baked mesh | Decision 12 |
| 6 | Decision 6's list, the bullet on `s` | No change for the shade patch: it reads `s` and the face's normal, which the bake already writes; the movers' feet come from the game at run time | Decision 7 |
| 7 | Key Interfaces, `PlaceBuilder`, the `sprite` call; Decision 6's list | `spatial_env_sprite` is now grounded: the bake writes `s` in `CUSTOM0.r` on a sprite's vertices like any grounded surface, and the builder winds each sprite quad with its front face toward the eye (the face its view-space normal (0, 0, 1) names). Wound the other way it draws the same but takes no light (light spike, L3: +0.0) | Decision 5 |
| 8 | Implementation Guidelines | Add: "A place's fires, braziers and lit windows **must** be baked into its light, with plain glow cards where they show. The bake **must never** put an engine light into a cell" | Decision 4 |

### Architecture Diagram

```
window (the screen's own resolution)
 ├─ world viewport: 540 lines, 4x multisampled, its size set in code
 │    │   its picture is drawn across the window with linear filtering
 │    ├─ baked place (ADR-0001): meshes with vertex light, in pieces of at most 8 m,
 │    │     │                    each on its room's light layer; cast no shadow
 │    │     ├─ grounded surfaces : shaded; light() takes from the sun the bake, haze,
 │    │     │                      the mover's shadow and the shade patch, and from
 │    │     │                      each dynamic light its light ................. to_screen()
 │    │     └─ plain surfaces    : unshaded (sky, water, falls, glows) .......... to_screen()
 │    ├─ movers: cast the sun's shadow; grounded, baked light as a uniform ...... to_screen()
 │    ├─ one DirectionalLight3D, pointed by the manifest, shadow on: 2048 map,
 │    │     soft high, reach 40 m, one split (look C)
 │    ├─ up to 7 OmniLight3D, no shadow: 6 carried by looks + 1 the party carries,
 │    │     each masked to its room and the rooms open to it
 │    ├─ global shader values: haze figures; mover_feet (16 x 2 float texture); mover_count
 │    └─ (game code: light strengths, masks, the 16 movers nearest the eye)
 └─ interface layer (29 Interface foundation): drawn sharp over the world picture
```

### Key Interfaces

- `res://src/render/shaders/screen.gdshaderinc`: `vec3 to_screen(vec3 display_rgb)`, and
  `vec3 engine_light(vec3 display_rgb)` (Decision 2: Compatibility's cubic under it, the sRGB
  curve under the others). The last line of every shader drawn into the world picture is
  `ALBEDO = to_screen(...)`.
- `res://src/render/shaders/env_haze.gdshaderinc`: the haze, as in the look test, reading the
  global shader values and giving back the hazed colour and `h`.
- `res://src/render/shaders/env_ground_light.gdshaderinc`: the varyings, the shared
  `fragment()` function (results in `out` arguments), the shade patch and the `light()`
  function of Decision 7, shared by every grounded shader so there is one copy.
- A place's baked manifest (ADR-0001) gives the sun's direction, `shadow_keep`, the haze
  figures and the rooms with their layers and openings. The place's loader points the sun and
  sets the global shader values from it.
- A grounded vertex carries: baked light (vertex colour), the weight of the sun flecks (vertex
  alpha, as in the look test) and `s` (`CUSTOM0.r`).
- **A light that moves, from the design's figures to the engine's** (Combat presentation,
  rule 10a and formula 9a):

  | Design figure | Engine | Rule |
  |---|---|---|
  | `light_reach` (m) | `OmniLight3D.omni_range` | The same number. The engine's fall-off is `max(1 - (d / omni_range)^4, 0)^2 x d^(-omni_attenuation)`, measured within 0.007 at 13 distances from 0.6 to 9.9 m (light spike, `probe`), so the light reaches 0 at its range with no rim |
  | (none) | `omni_attenuation` = 1.0, fixed | Between 0.5 and 1 the pool is soft with no rim (steepest drop 5 in 255 per 0.25 m); at 0 its edge is a hard disc (9 per 0.25 m at 7.5 m); at 2 it dies early (light spike, `l2m`). 1.0 is chosen because it is what the pictures judged fitting were drawn with (`shots/01_corridor_dark_and_torch.jpg`, `02_shot_passing_figure_and_card.jpg`, `04_lit_and_unlit_surface_kinds.jpg`), and it is the engine's default. At 1.0 the visible pool ends before the range: a torch of range 8 at 1.6 m adds +102 under it, +46 at 3 m, +12 at 6 m and 0 by 7 m. So `light_reach` reads as "where the light has gone", and the light is clearly seen to about three quarters of it |
  | `light_colour` | `light_color` | Taken as given. The engine takes it through the sRGB curve and the screen shows it as given, times the texture (light spike, `probe`, L2). A colour is chosen as the tint it should show: (1, 0.86, 0.68) reads warm but not orange |
  | `light_strength`, drawn as `light_now` (formula 9a) | `light_energy = light_now`; the shader's `dyn_gain` = 1.0 | `light_strength` is a share of full sunlight on the same surface: at 1.0 a surface at the carrier, facing the light, is lit as brightly as the sun lights it. Full sunlight is taken as the bake's light x 2 = 1, the texture shown at its own colour (the look test's lit end, `light_mul` 1.05, 0.98, 0.85 in its `soup.gd`, is near it: read from its code, not measured). Measured: energy 1, white, 1 m straight over a 0.5 grey floor with no bake shows 127 in 255, the texture's own colour, at `omni_attenuation` 0.5, 1 and 2 (light spike, `l2m`, Compatibility). The light function divides `LIGHT_COLOR` (colour x energy x PI) by PI, so with `dyn_gain` 1 the energy is the share. "At the carrier" means 1 m from it: the fall-off `d^-1` is 1 at 1 m, 2 at 0.5 m and 0.5 at 2 m, and the range's window at 1 m keeps 0.992 of it for a reach of 4 m and 0.998 for 6 m (worked from the measured formula). Where a surface already has its bake, the light adds to it (as display values under Compatibility with the sun's shadow on, Decision 3) |
  | `light_rise`, `light_fade`, `light_dim_share`, `fx_lights_max` | none | The game code works `light_now` each frame and hands it over; the renderer only draws the strength it is handed. A light at 0 is hidden |

  The light the party carries is drawn the same way; its figures are 11 Spells and schools'.
  The light spike's torch (energy 1, range 10, colour (1, 0.86, 0.68), at the eye) is a
  reference that looked fitting in picture 01, not a ruling.
- **Lights per mesh**: `rendering/limits/opengl/max_lights_per_object` stays 8 or more;
  `max_renderable_lights` stays 32 (the defaults, read in the light spike, L4).
- **Light layers**: a lit world mesh's `layers` is its room's (ADR-0001); a light's
  `light_cull_mask` is its room's plus the rooms open to it now; the sun's mask is all layers; a
  mover's `layers` is the room it stands in (Decision 12).
- **The shade patch**: a global `sampler2D` `mover_feet`, a 16 by 2 `Image.FORMAT_RGBAF` texture
  added once with `global_shader_parameter_add("mover_feet", GLOBAL_VAR_TYPE_SAMPLER2D, ...)`,
  updated each frame with `ImageTexture.update(image)` and read with `texelFetch`. Row 0: feet
  x, y, z and the patch's radius along the facing; row 1: facing x, z, the radius across, the
  strength. A global int `mover_count` (at most 16), a global float `patch_on` and a global float
  `patch_reach_h`. The game code writes the 16 movers nearest the eye. First figures, from the
  spike: radius 0.6 m along by 0.5 m across for a 1.8 m figure, strength 0.85, `patch_reach_h`
  0.5 m.
- **Data** (`assets/data/render.cfg`, or the project's own settings file when the settings ADR
  names one), first values owned by 4 Period rendering when it is written: `world_lines` 540;
  multisampling 4x; `shadow_look = "c"`, the one line that picks the mover shadow's look, with
  the looks listed beside it (`c`: 2048 map, soft high; `d`: 1024, soft low; `e`: 1024, soft
  high); for every look reach 40 m, one split (`SHADOW_ORTHOGONAL`), `shadow_normal_bias` 0,
  `light_angular_distance` 0, `shadow_blur` 1.0 (0.7 under Mobile and Forward+), `shadow_bias`
  the engine's own; `shade_patch` on (off sets `patch_on` 0 and `mover_count` 0, so the loop
  reads nothing). The map size and filter are set at run time through
  `RenderingServer.directional_shadow_atlas_set_size` and
  `directional_soft_shadow_filter_set_quality`; the map size gave the same edge set that way as
  by the project setting (shadow spike, `s1`). The first form's estimate of a 2 cm texel at
  4096 was wrong: the hard filter's edge is 3.7 cm at 4096 and scales with the texel, so a
  texel there is nearer 3 to 4 cm (an inference from the measured widths); at 2048, twice that.

### Implementation Guidelines

Colour and the renderer

- A shader drawn into the world picture must never use `source_color` on a colour, and must
  never write `ALBEDO` without `to_screen()`. That includes figures, movers and effects.
- A shader that turns a display value into a share of light must use `engine_light()`, never
  `to_light()`, wherever the result multiplies light added in `light()`.
- A shader must never test the renderer anywhere but inside `screen.gdshaderinc`, and there
  only with `#if`.
- A world material must be a `ShaderMaterial` on one of the project's shaders. A
  `StandardMaterial3D` must never be used in the world picture.

Light and shadow

- A baked world mesh must never cast a shadow. A grounded shader must switch ambient light and
  highlights off (`ambient_light_disabled`, `specular_disabled`) and must take its light only
  through the shared `light()` function.
- The bake and the haze must be added in the sun's call of `light()`, never through `EMISSION`.
  The shade patch must be applied in `light()`, never on `ALBEDO`.
- A shader must never use `render_mode vertex_lighting`: the engine then skips `light()`.
- A scene must never hold a `SpotLight3D`, a second `DirectionalLight3D`, an `OmniLight3D` that
  the light code did not make for a carrier or for the party's light, or a `WorldEnvironment`
  that sets fog, glow, ambient light or tone mapping, unless a later record allows it.
- An `OmniLight3D` must have its shadow off, `omni_attenuation` 1.0, `omni_range` from
  `light_reach` and its strength from the game each frame; it must be hidden at strength 0.
  No more than 7 may be visible at once (6 carried by looks, 1 the party carries).
- Every light's `light_cull_mask`, and every mover's `layers`, must be set from the room it is
  in; a light's mask must change in the frame its carrier changes room.
- The place's sun must take its direction from the manifest and must be present, with its
  shadow on, in every place. Its shadow settings must come from data, and changing the look
  must stay one line (`shadow_look`).
- `shadow_normal_bias` must be 0 with the coarse map (at 1, the default, the shadow shrinks by
  12.9 cm all round at 1024; shadow spike, `s1`); no acne was seen at 0, since world meshes cast
  nothing. `light_angular_distance` must stay 0 (it acts three different ways in the three
  renderers). Two or more splits must not be used.
- Do not count on `shadow_blur` or `shadow_bias` to change the edge under Compatibility: they
  do nothing there. They do act under Mobile and Forward+.
- `shadow_keep` must be named for what it is, a share of light. A surface that keeps 0.30 of its
  light shows about 0.55 of its display value (shadow spike, finding 5).
- The world camera must be a perspective camera. An orthographic view that needs the sun's
  shadow (a map picture, a test) must be checked first: the shadow came out striped under one.
- The shade patch's loop is the one place a shader may read a texture inside a loop. It must
  stop at `mover_count`, and it must read nothing when `shade_patch` is off.
- A sprite quad that takes light must be wound with its front face toward the eye.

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
- A texture or a bake meant for a dark place must be judged in the engine under Compatibility,
  never in the paint program (Decision 2, the dark end).

Housekeeping

- Every shader file starts with a comment that says what it draws, what it costs in texture
  reads, and which kinds of surface use it, as the look test's do.
- Behind the loading screen, before the world is shown, every material the place uses is drawn
  once in the world viewport, with the place's sun and its shadow on, with one skinned figure of
  each kind the place holds, and with 0 and then 1 to 8 dynamic lights touching it (under Mobile
  three pipeline variants were compiled during a shot's flight, light spike, L8; under
  Compatibility none was logged). Whether that removes every hitch is Verification Required 7.

## Alternatives Considered

### Alternative 1: Forward+ (what `project.yaml` says today)

- **Description**: Godot's full renderer, on Vulkan, Direct3D 12 or Metal.
- **Pros**: The engine's default path. Everything the engine can do is there if the look ever
  asks for it. It draws more than 8 lights on one large mesh (light spike, L4: 40 of 40).
  Expected, not measured: more than 8 bits a colour inside the renderer, so a wide soft sky is
  less likely to show steps. (The engine's Shader Baker, new in 4.5, pre-compiles shaders; the
  pinned reference does not say for which renderers, so it is not counted for or against any of
  the three.)
- **Cons**: Most of its strengths (global illumination, fog volumes, reflections) are things the
  art bible forbids or this game does not use, and the seven lights the game needs fit under
  Compatibility's limit. Expected, not measured and not in the pinned reference, which says
  only that Compatibility has the "broadest hardware support": it needs a graphics card and
  driver that run Vulkan or Direct3D 12 well, and older built-in graphics may not.
- **Estimated Effort**: The same shaders, with the conversion in `to_screen()`, and every light,
  additive effect and the shadow's blur set again (Decision 3).
- **Rejection Reason**: It buys nothing this look uses, and the pinned reference names
  Compatibility as the renderer for the widest range of machines. The source runs under it
  (Decision 3).

### Alternative 2: Mobile

- **Description**: Godot's lighter Vulkan renderer.
- **Pros**: Lighter than Forward+ and still on the modern driver path. Measured closer to the
  Compatibility picture than Forward+ with no dynamic light (mean 0.40 to 0.82 against 0.34 to
  1.87 in the look test; 1.127 against 2.279 in the light spike's dark corridor).
- **Cons**: The same driver path as Forward+, and so the same expectation about older machines.
  On one large mesh it also drops all but 8 lights (light spike, L4).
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
- **Rejection Reason**: One line a shader keeps the source running elsewhere, and it is measured
  to work.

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
  it in the world shaders, in place of the engine's shadow map.
- **Pros**: An edge of any width, chosen in the shader and independent of map size, the same in
  all three renderers (the engine's filter differs between them, shadow spike, S7). Blur done
  once in a pass, so thin parts could fade evenly instead of shimmering.
- **Cons**: It is no longer needed for width: the engine gives 20 to 49 cm and more under
  Compatibility from the map's size and filter (shadow spike, `s1`). It costs a second camera's
  draw of every mover each frame and the code to keep it working; the steadiness it would gain
  is unknown. It goes through floors just as the engine's does, so it needs Decision 7 all the
  same. Not built (shadow spike, S4).
- **Estimated Effort**: Several days, against one line of data.
- **Rejection Reason**: The engine's own shadow reaches the owner's wide edge. This stays the
  way to an edge that is the same in every renderer, or to thin parts that fade evenly, if the
  owner asks for either.

### Alternative 6: A torch with a shadow

- **Description**: The party's light, or a shot's, casts the engine's shadow from movers.
- **Pros**: It works under Compatibility with only movers casting, and `ATTENUATION` carries the
  shadow into the light function with no change to it (light spike, L6: a figure's shadow on a
  wall keeps 0.253 of the light). It would also hold a light in its room, if world meshes cast.
- **Cons**: Its edge is 1.0 cm (1 pixel on a wall 4 m off) whatever the settings: `shadow_blur`
  1 and 3, the soft filter at ultra, `light_size` 0.3 m at low and ultra all gave 1.0 cm. That
  is the hard edge the owner did not want. It costs one more draw per mesh the light touches
  (3 draw calls became 6 in the spike's scene) plus the shadow map's own drawing of the
  casters. Its pass is added as a display value under Compatibility, which changes the light's
  strength against Decision 4's figures. Holding a light in its room this way needs world meshes
  to cast, against Decision 6. Not measured under Mobile and Forward+.
- **Estimated Effort**: Small to switch on; large to pay for.
- **Rejection Reason**: The owner allowed lights without shadows, and with them the pictures
  look fitting (light spike, pictures 01, 02 and 04); the shadow would be thin, cost a pass per
  mesh and move the light's look.

### Alternative 7: Per-vertex dynamic lights

- **Description**: `render_mode vertex_lighting` on the grounded shaders, so each light is worked
  out at the vertices.
- **Pros**: Expected to cost less per pixel (not measured).
- **Cons**: The mode compiles without a word, but the engine then skips the shader's `light()`
  and lights by its own Lambert (light spike, `probe6`: 227 where `light()` gives 89). The bake
  is lost (the corridor, torch off: 17.7 mean, 79% of pixels off by more than 12), the yardstick
  is off by 24.9 mean, and the mover's shadow goes black and falls on ground the sun does not
  reach (16 171 pixels changed) (light spike, `l1 --vertex`, `l2`).
- **Estimated Effort**: None to switch on.
- **Rejection Reason**: It breaks Decisions 2 and 7.

### Alternative 8: Holding lights in their rooms by range alone

- **Description**: No light layers; each light's `omni_range` is kept short enough not to reach
  through a wall.
- **Pros**: No room data from the bake.
- **Cons**: A range of 2.0 m still leaked a little and left the light's own room nearly dark;
  1.6 m and 1.3 m held, but the light then lit almost nothing of its own room (light spike, L5).
  It works only for a light farther from every wall than its range, which a torch in a corridor
  never is. It would also override the design's `light_reach`.
- **Estimated Effort**: None.
- **Rejection Reason**: It fails in every corridor.

## Consequences

### Positive

- The pictures the owner has judged are the pictures the game draws, with the lights and the
  wide shadows the owner asked for.
- The game uses the renderer the pinned reference names for the widest range of machines.
- A torch and the lights of spells and shots light the stone's own colour on near walls and
  floors, run down a corridor and over figures and cards (light spike, L2, pictures 01 and 02).
- Mover shadows are wide and soft, and the look can be changed by one line of data.
- Still very little of the renderer is in play: one sun, at most seven lights without shadows,
  no environment effects.

### Negative

- **The sun stands still.** A place's sun is fixed by its bake, and so are its shadows. A day
  that passes with moving shadows is not possible under this record; the art bible's "If a day
  and night cycle is adopted" could be met only by baking a place more than once and changing
  whole sets of light. The owner should know this before the content phase.
- **Thin parts of a mover's shadow melt.** With look C the head merges into the shoulders, a
  beast's legs into one band, a raised arm keeps a third of the shadow's depth and a spear is
  near gone; thin parts shimmer by 0.2 to 0.4 of full depth as the caster walks, and the edge
  crawls by 0.70 px at 5 m. A small shadow far off is shallower than a crisp one (0.188 against
  0.421 at 20 m). This is the price of the wide edge (Decision 11).
- **In a wood, shadows show only in the pools of sun.** Decision 7 removes a mover's sun shadow
  wherever the bake found no sun, which under trees is most of the floor. The art bible's tell
  ("a dark shape sliding over lit ground") then works in the pools and not between them; between
  them the shade patch keeps a mover from floating, but it is a patch and not the true shape. The
  owner sees this with the first creature in a wood.
- **The renderers no longer look the same.** With a light on, Compatibility is brighter by a
  mean of 14 to 17 in 255 where it falls (Decision 3). A move to another renderer is a retuning
  of every light, not a project setting.
- **Dark places.** Compatibility shows dark values darker than the texture says (0.10 as 22 in
  255, 0.05 as 7, 0.025 as 0). A dark corridor's display values (0.05 to 0.15) lie in that
  range, so its textures and its bake are judged in the engine, not in the paint program. A
  dynamic light divides by the albedo in `v_tex`, and on albedo below about 0.1 it takes the
  same error, erring dark (not measured as a figure). Not checked on a real graphics card.
- **More meshes.** Lit world meshes in pieces of at most 8 m mean more draw calls: 30 calls in
  place of 1 for a 48 by 40 m floor (light spike, L4). What that costs on a real card is not
  measured.
- **Rooms become part of every place.** The bake must know rooms and openings, colour them into
  20 layers, and the game must set each light's and each mover's layers as they move. A place
  that needs more than 20 layers fails its bake until it is split or its rooms are merged.
- **Plain surfaces take no light.** A shot over water does not light the water's surface; a
  plain glow does not brighten under a torch. That is fitting for water and glows (light spike,
  L3), and it is the reason sprays of leaves became grounded.
- A figure can only be lit from baked data and from the dynamic lights: there is no ambient
  light. The bake must give figures something to read (a grid of light samples, or the light of
  the nearest ground). That choice is not made here; it is made in ADR-0001's revision or a
  record of its own before Milestone 3, and whether a figure takes other movers' shadows is
  decided with it.
- The shade patch costs up to 32 texture reads on every grounded pixel with 16 movers, whatever
  `s` is. Not measured on a real card; it can be switched off.
- Expected: Compatibility's picture has 8 bits a colour, so a very smooth, wide haze could show
  steps (Verification Required, 6). The look test's skies are photographs, whose grain hides it.
- Expected: Compatibility is not where the engine's new work goes first.
- Grounded surfaces are shaded and take up to seven lights, which costs more than unshaded. By
  how much is not measured.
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
- The art bible's "Only movers move the shadows" holds: the lights cast none. Its section is
  rewritten to say so, with the owner's choice of a wide edge.

## Risks

- **The owner's machine draws it wrongly or slowly.** Nobody has run anything there.
  *Mitigation*: the first exported build (Milestone 1) is the gorge walk; the owner runs it and
  the build records its own frame times. If Compatibility fails there, Mobile runs the same
  source, with its lights retuned.
- **Decision 7 leaks at roof edges.** *Mitigation*: `sun_share_edge`, measured in Milestone 2;
  the stated way out if it cannot be held.
- **The shadow's edge crawls under a walking mover.** Measured on llvmpipe: 0.70 px at 5 m with
  look C, 1.74 px with look D; nothing moves when only the eye does. *Mitigation*: seen on a real
  graphics card with the first creature (Verification Required, 4); look C is the steadiest of
  the wide settings measured.
- **A real driver adds passes or converts colour differently.** The bake's exactness under
  Compatibility rests on its cubic and its adding of a shadowed light's pass as display values,
  both measured only on llvmpipe. *Mitigation*: Validation Criteria 1 and 17 on a real card; the
  shared include is the one place to change.
- **Seven lights cost too much per pixel on old built-in graphics.** Not measurable on software
  drivers. *Mitigation*: `fx_lights_max` is data (0 to 7) and the game must read the same at 0
  (Combat presentation, AC-88).
- **The shade patch costs too much.** *Mitigation*: `shade_patch` off; then a plain uniform
  array set on each grounded material (not tried), or fewer movers.
- **The sun's shadow pass indoors is paid for nothing.** Kept on so lights look the same
  everywhere. *Mitigation*: if Verification Required 1 shows it matters, the sun's shadow is
  switched off where no sun reaches and every light there is tuned again (Compatibility then
  adds them as light: 34.5 against 43.2 in 255 on the floor 3 m ahead, light spike, L7).
- **Twenty layers are not enough.** *Mitigation*: the bake fails and reports it; rooms are
  merged or the place split. Validation Criterion 14 tries the largest place early.
- **A hitch when a material is first drawn or first lit.** *Mitigation*: the warm-up with 0 to 8
  lights; measured on a real graphics card (Validation Criteria).
- **Steps in the haze.** *Mitigation*: seen on a real screen in the first build; a fine grain in
  the haze, or Mobile, if they show.
- **Shaded ground costs too much on old built-in graphics.** *Mitigation*: plain copies of the
  ground shaders for far ground (Decision 5).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `design/art/art-bible.md`, amendment of 2026-12-10 | World textures read with linear filtering and mipmaps; a world picture of 960 by 540, multisampled four times, scaled up with linear filtering; smooth haze; soft baked light; one colour map a surface | Decisions 2, 5, 8 and 9 |
| `design/art/art-bible.md`, Section 2, "Only movers move the shadows" | Every shadow that moves belongs to a hero, a creature or a machine; the owner's wide, soft edge ("Mushy wide shadows sounds better."); lights that cast no shadow | Decisions 4, 6, 7 and 11. Narrowed by Decision 7 to where the bake found sun, with the shade patch in shade; the owner is told |
| `design/art/art-bible.md`, Section 2, "The place owns the light" | No state may change a place's baked light, haze hue or shadow tone | Decisions 4 and 9: the bake, the haze and `shadow_keep` come from the place; a dynamic light adds to the bake while it lasts and leaves it as it was |
| `design/gdd/game-concept.md`, technical risks, item 1 | "unlit vertex-colour shading that can still read dynamic shadows, a low-resolution picture scaled up with smoothing, interface at native resolution, smooth haze" | The whole decision; the shadow half was measured in the spikes and by the reviewers |
| `design/gdd/interface-foundation.md`, rule 1 | The world picture and the interface are separate layers, each fitted to the screen in its own way | Decision 8 |
| `design/gdd/combat-presentation-and-feedback.md`, rules on bright effects, and `shadow_min` | No glow, no wash over the picture, no flash of the whole picture; a shot of 0.15 m or more throws a moving shadow | Decision 9; Decision 6 and Decision 11 |
| `design/gdd/combat-presentation-and-feedback.md`, rule 10a and formula 9a | A look of fire or magic carries a light with `light_colour`, `light_reach`, `light_strength` and `light_fade`; it follows its carrier, rises over `light_rise`, casts no shadow, lights the world and creatures; at most `fx_lights_max` (6) at once | Decision 4 (an `OmniLight3D` without shadow, at most 6 + 1); Decision 5 (what takes the light, figures included); Key Interfaces (the mapping of each figure); Decision 12 (held to its room). The rise and fade are the game code's |
| `design/gdd/combat-presentation-and-feedback.md`, rule 49 | A light is judged with its carrier; dim form at `light_dim_share` of its strength | Key Interfaces: the renderer draws the strength the game hands it, so rule 49's strength reaches the screen unchanged |
| `design/gdd/combat-presentation-and-feedback.md`, AC-86 to AC-89 | One light at the burst's centre, the look's colour and reach, no shadow; never more than `fx_lights_max` above 0; the game reads the same at 0; strengths each frame | Decision 4 and Key Interfaces make each checkable from the lights drawn: one `OmniLight3D` a carrier, `shadow_enabled` false, `light_energy` = `light_now`, hidden at 0. AC-88's picture with and without the light is drawn by this path |
| 11 Spells and schools (not written) | The light the party carries (a torch spell): always drawn, outside `fx_lights_max`, lit and put out over no less than `light_rise` (rulings R77 and R78) | Decision 4: the seventh light, drawn as any other, with no shadow; its figures are that system's |
| `design/gdd/creature-roster-and-threat-reading.md`, `read_range` | A creature is read at a distance through the place's air | Decision 9: figures take the same haze as the ground |
| 4 Period rendering | Not written yet; settles what moving lights the picture affords (ruling R77) | This record fixes its machinery and its limit (7 at once, 8 a mesh); its document tunes the figures |

## Performance Implications

- **CPU**: One sun and at most seven lights, each with a cull mask set when it changes room.
  Draw calls are set by how places are cut (ADR-0001's cells, and pieces of at most 8 m: 30 calls
  for a 48 by 40 m floor against 1, light spike, L4) and by the number of movers. Lights without
  shadows are drawn inside each mesh's one draw in all three renderers (light spike, L4). The game
  code writes the 16 movers nearest the eye into a 16 by 2 texture each frame. Not measured.
- **GPU**: Under Compatibility the shadowed sun is an extra pass over each mesh it touches
  (proved by sums, not shown by the engine's counter: light spike, `probe6`). Per pixel, up to
  seven lights in the light function and, with the patch on, up to 32 texture reads. None of
  this is measured.
- **Memory**: One shadow map of 2048 by 2048 (a quarter of the first form's 4096). A 16 by 2
  float texture. No light maps, no environment buffers. The world picture is 960 by 540 with
  four samples. One more float channel on grounded vertices.
- **Load Time**: A warm-up draw of each material behind the loading screen, with 0 to 8 lights.
- **Network**: None.

## Migration Plan

There is no production code to move. The look test's shaders and the two spikes' shaders are
prototypes and are written again to production standard in `src/render/shaders/`, with
`to_screen()`, `engine_light()` and the shared light function from the start; none of the
prototypes' files is copied in.

**Rollback plan**: set the renderer to Mobile (or Forward+) in the project settings, set
`shadow_blur` to 0.7, and set the strength of each light and each additive effect again by eye.
The shaders do not change. If a renderer other than Compatibility becomes the shipped one, this
record is superseded by a new one that says why.

## Validation Criteria

1. **The picture test.** A fixed set of views of the gorge, as the first baked production place,
   is drawn in the agents' container under Compatibility on llvmpipe and compared with pictures
   kept from that same driver: a mean difference under 2 in 255 and under 0.1% of pixels off by
   more than 12. Views with a torch and with a shot's light are among them. Kept pictures are
   replaced only with a written reason. Until the production gorge exists, the look test's views
   and the light spike's corridor stand in.
2. **The other renderer runs.** The same views under Mobile on the container's software Vulkan
   driver draw with no error and no warning. Views with no dynamic light stay within a mean of 3
   in 255 of the Compatibility pictures, with additive effects left out; views with a light are
   not compared (Decision 3). ADVISORY until a build machine runs it.
3. **A grounded surface draws the plain picture.** With no mover and no dynamic light in the
   place, the picture test's views match a run in which every grounded shader is forced
   unshaded, to 0 in 255.
4. **Decision 7**, in the first place with a floor above a floor: a mover on the upper floor
   changes 0 pixels on a surface below whose `s` is 0; a mover's sun shadow in full baked shade
   changes 0 pixels; on open ground the shadow leaves `shadow_keep` of the light within 0.02; at
   a roof's edge the band that leaks is no wider than `sun_share_edge`.
5. **The shadow's edge.** At 540 lines, with a mover walking at its own speed across flat sunlit
   ground 5 m and 15 m from a still eye, the edge of its shadow is 20 to 25 cm wide with look C,
   and wobbles by no more than 1 pixel about its path at 5 m. Measured on llvmpipe (0.70 px,
   shadow spike `s2`); to be measured again on a real graphics card.
6. **Haze.** In the picture test's views a figure at 30 m differs from the ground beside it by
   no more in haze than 2 in 255 (they sink into the same air).
7. **First draw.** After the warm-up, on a real graphics card, no frame in the first 10 seconds
   of the gorge walk is longer than 33 ms, with a shot's light flying for part of it.
8. **The owner's machine.** The first build records its own frame times over a fixed walk of 60
   seconds through the gorge at the window's own size, with the torch on and the name of the
   graphics chip and the driver Godot picked. Pass: 95 in 100 frames under 16.7 ms. If not: the
   same build is run once more with `fx_lights_max` 0 and the torch off, and once under Mobile,
   and the performance ADR sets the reference machine and the budget from the recordings.
9. **The same look.** The owner is shown one view from the look test and the same view from the
   first build side by side and asked one question: is the second the same look? The answer is
   written into this record's Last Verified.
10. **Steps in the sky.** With the first build the owner is asked whether the sky or the haze
    shows steps on their screen. The answer is written into Last Verified.
11. **Textures.** The first imported tile and the first imported cut-out are drawn beside the
    look test's script-loaded ones: a mean difference under 1 in 255.
12. **A light's strength.** A light of energy 1 (`light_strength` 1.0), white, range 10, 1 m
    straight over a 0.5 grey floor with no bake shows that floor at 127 in 255, within 2, under
    Compatibility; with colour (1, 0.86, 0.68), 127, 108, 84 within 2. Measured on llvmpipe
    (light spike, `l2m`); kept as a test.
13. **No light dropped.** With 7 lights on (6 carried and the party's) and the eye walking
    through the gorge and the first dungeon, every light whose spot is in view is drawn in every
    frame: its spot is 8 in 255 brighter than with it off. Not measured in a real place.
14. **Rooms hold their lights.** In the first place with rooms, a light in a room changes 0
    pixels on the floor of a room behind a wall, as with the cull mask in the spike (light spike,
    L5); and the bake of the largest place in the plan (the keep, or the largest dungeon) uses
    20 layers or fewer. Not measured: the spike had two rooms.
15. **A light crosses a doorway.** A shot flying from one room into the next, with a third room
    open only to the first: the frames before and after the crossing differ in the first two
    rooms by no more than the shot's own motion; the third room loses the light in one frame.
    The owner or `art-director` says whether that loss shows. Not measured.
16. **The shade patch.** (a) Its cost: on a real graphics card, the gorge walk with 16 movers in
    view, with `shade_patch` on and off; the difference in frame time is written into Last
    Verified, and the patch stays on only if the performance ADR's budget allows it. (b) In this
    form's light function: a 1.8 m figure in shade with strength 0.85 keeps 0.41 of the light
    (red) 0.15 m before its feet within 0.03, and 1.000 at 0.60 m; 0 pixels changed where `s` is
    1. Not measured: the spike measured the patch in the first form's light function.
17. **Compatibility on a real card.** On a real graphics card under Compatibility: the light
    spike's `probe5` (`ALBEDO` 0.10 shows 22, 0.05 shows 7) and `probe6` (with the sun's shadow
    on, a sun adding 0.1 and an omni adding 0.1 show 178, the sum of display values) give the
    same figures within 2 in 255. If not, the shared include is changed and the picture test's
    pictures are kept again from that card.
18. **Dark places, by eye.** The first dark corridor's textures and bake are shown to the owner
    in the engine, with and without the torch, and judged there.

## Review record

**First form.** `technical-director`, 2026-12-12, sound with changes. Its findings, where each
was answered in the first form, and what the second form does to each:

| Finding | Answered in | Second form |
|---|---|---|
| B1 Decision 7: formula, channel, density, haze, pass test, fallback | Decision 7 | Stands. The formula is rewritten (the haze is outside the factor, `v_clear` gone) and measured again |
| B2 What ADR-0001 must carry; the two records pointing at each other; parts | "What this record asks of ADR-0001"; ADR Dependencies; Decision 6 | Stands. The asks are now a table of eight changes |
| B3 Every shader as plain or grounded; the shadow in the small multisampled viewport | Decision 5's table; Last Verified | Stands. The sprite row is settled: grounded (light spike, L3) |
| B4 Missing rules: blended surfaces, cut-outs, haze, sky, distance, shadow settings, textures, figures and effects | Decisions 9 and 10; Key Interfaces; Implementation Guidelines | Stands. Shadow settings changed (Decision 11); rules for lights added |
| B5 Criteria that could not fail, and missing ones | Validation Criteria 1 to 11 | Stands; criteria 12 to 18 added |
| A1 Claims with nothing behind them | Marked "expected" throughout; Constraints | Stands |
| A2 The soft edge | Last Verified; Consequences, "Mover shadows are thin-edged" | Moot: the owner ruled for a wide edge, and the shadow spike measured that Compatibility gives one (Decision 11). The reviewer's doubt that it depends on the renderer holds: Decision 3 |
| A3 "The same picture" | Summary; Decision 3 | Moot: Decision 3 no longer promises the same picture |
| A4 How a figure is lit | Consequences; ADR Dependencies | Stands, widened: figures now also take dynamic lights |
| A5 A fixed sun | Consequences, "The sun stands still" | Stands. Its note on the torch is moot: the torch is now allowed |
| A6 PC only; the driver on Windows | Decision 1; Verification Required 2 | Stands |
| A7 The warm-up | Implementation Guidelines, Housekeeping | Stands, widened to 0 to 8 lights |
| A8 `#if` | Decision 2; Implementation Guidelines | Stands |
| A9 Which items of the art bible's Section 8 are replaced | Consequences, Neutral | Stands |
| A10 Woods | Consequences | Stands, eased by the shade patch |
| A11 The sun's direction | Decision 4 | Stands, for every place indoors too |
| A12 Depends On; the Summary | ADR Dependencies; Summary | Stands; the Summary is rewritten |

`godot-shader-specialist`, 2026-12-12, measurements of the first form (the table under Last
Verified):

| Finding | Second form |
|---|---|
| Q1 Decision 7 works; the channels a light function can read | Stands |
| Q2 The small multisampled viewport and how to fill the window | Stands |
| Q3 Cut-outs take the shadow; cut-out movers cast holed shadows | Stands |
| Q4 The edge in motion and distance, 4096 map, low soft filter | Moot as a setting: look C replaces it (shadow spike, `s1`, `s2`). Its figures stay as the first form's record |
| Item 1 Blended surfaces over a shadow; additive surfaces differ by about 35 | Stands (Decision 3) |
| Item 2 The shadow and the haze, `v_clear` in the function | The function is moot (the haze is outside the factor); the finding that the shadow must fade with the haze stands, and it does (light spike, `l1`; shadow spike, `s6`) |
| Item 3 Global shader values | Stands; widened to a global sampler (shadow spike, S5) |
| Item 4 `shadow_blur` does not widen the edge under Compatibility | Stands for Compatibility; moot as a route to width, which now comes from the map's size and filter. Under Mobile and Forward+ `shadow_blur` does act (shadow spike, S7) |

**Second form, 2026-12-12.** This is the record's second form. The owner overruled the first
form's Decision 4 ("No engine light lights the world"), its consequence "No light the party
carries" and its thin-edged mover shadow (their words are in the Context). It stands on two
spikes run the same day under Godot 4.7.2 on llvmpipe: `prototypes/dynamic-light-spike/`
(lights that move: the shader form, the look, what takes light, limits, walls, renderers,
flicker, a torch with a shadow) and `prototypes/soft-shadow-spike/` (the wide edge, its
steadiness and shape, reach, the other renderers, the shade patch). Every item each spike's
report listed "Against ADR-0002" is answered: Decision 2 (Compatibility lights in the measure of
light; `engine_light()`; the dark end), Decision 3 (the renderers differ with a light on; the
shadow's edge needs `shadow_blur` 0.7 elsewhere), Decision 7 (`v_clear` out; the bake and haze in
the sun's call, never `EMISSION`; the shade patch in `light()` through a global sampler),
Decision 4 and Performance Implications (the 8-a-mesh and 32-in-view limits; pieces of 8 m; the
sun in every place), Decision 5 (the sprite takes light), Decision 12 (light layers, since only
movers cast), Key Interfaces (the texel estimate; normal bias 0), Risks (the patch works; the
edge crawls by a measured amount). This form has not been reviewed.

## Related

- `docs/architecture/adr-0001-how-places-are-made.md`: depends on this record and is revised to
  carry what it asks.
- `prototypes/look-test-room/README.md`, findings 7 and 30; `prototypes/mover-shadow-spike/README.md`;
  `prototypes/dynamic-light-spike/README.md`; `prototypes/soft-shadow-spike/README.md`.
- `design/art/art-bible.md`: the two amendments, Section 2 and Section 8's technical view.
- `design/gdd/combat-presentation-and-feedback.md`: rules 10a and 49, formula 9a, AC-86 to AC-89.
- `design/gdd/reviews/cross-document-rulings-2026-12-12.md`: rulings R77 and R78.
- `production/roadmap.md`, Milestone 1.
