# ADR-0002: The rendering path

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

Two things must happen before it can be accepted. Neither has happened yet.

1. **The owner has seen it.** The owner has seen one real creature drawn this way, with its
   warning move, its shadow, a spell's light and a hit effect, and has not rejected it. This is
   the roadmap's Milestone 1. Until then the look of Decisions 4, 7, 10 and 11 rests on stand-ins
   (capsules, plates and plain cards) judged by agents.
2. **It has been measured on a real graphics card.** The list "Must be measured on a real
   graphics card before acceptance" under Validation Criteria has been run on one. Everything so
   far ran on a software driver in the agents' container.

## Date

2026-12-12 (written); revised the same day after two reviews; rewritten the same day as its
second form, after the owner's rulings on lights and shadows and two spikes; revised the same
day as its third form, after the technical director's review of the second form and a third
spike that ran the second form's parts together ("Review record").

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
- The second form's parts run together (`prototypes/joined-look-spike/README.md`, pictures in
  its `shots/`). Its scenes are named below as "joined spike, M1" and so on. It measured, on
  llvmpipe under Compatibility only:
  - M1: Decision 7's light function compiled as written and run with the shade patch, look C and
    the torch. The yardstick holds; `s6` (a) and (b) and VC16(b) pass with no haze; under haze
    the shadow and the patch come out lighter than "shadow, then haze"; `to_light()` and
    `engine_light()` in `v_lit` differ by at most 1 in 255.
  - M2: nine lights on one mesh and on 8 m pieces, with `max_lights_per_object` 8 and 9.
  - M3: fight cards (ruling R79): their order, their haze, the place's light on them, and how
    their fade reaches the shader.
  - M4: a light carried through a doorway between rooms on light layers; the leak through the
    shared wall of a joined room; how fast a point's room is found.
  - M5: the haze colour by room at a cave mouth: the patch under a dark room colour, the colour
    kept through a saved and reloaded scene, the seam at a hard boundary and a mover crossing
    it, a boundary 3 m inside, a per-vertex fade over 4 m, and the cap on instance uniforms.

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

**Not measured.** This is the one complete list; Validation Criteria points here.

- On a real graphics card, anything at all: speed, cost per pixel, and whether Compatibility's
  colour cubic, its dark end, its adding of a shadowed light's pass and its compile behaviour are
  the same on a real driver. llvmpipe frame times mean nothing, so no speed figure is drawn from
  them. This covers: up to 8 lights a pixel; the shade patch's loop; the shadowed sun's extra
  pass, indoors and out; a lit see-through card's cost; 9 lights a pixel.
- The owner's machine, and the owner's look at a real creature (Status, condition 1).
- A real figure, skinned and animated. Every figure measured was a capsule or a plain shape.
- How a figure, or a see-through card, gets its baked light (asks of ADR-0001, row 10).
- Whether figures take other movers' shadows.
- The cut-off of a light's pool at the far door of a joined room (Decision 12): the joined spike
  had no room beyond the joined one.
- A door that shuts, or shuts while a light is crossing (Decision 12): argued, not run.
- Whether 20 light layers, less those held back, are enough for the largest place.
- Grounded meshes packed with the engine's packing flags and carrying normals (asks of
  ADR-0001, row 8).
- Haze colour by room (Decision 7) was measured in one scene on llvmpipe (joined spike, M5).
  Not measured: any of it on a real card; the look at a real cave mouth with art; the 30 m view
  from outside (the spike's sample there was an artefact; the crossing figure at 30 m confirms
  the prediction); a room with two openings to rooms of different colours; the cost of 2,000
  world meshes with the extra vertex channel (expected small, an inference); the instance
  uniform cap on a real card; `haze_colour_at()` against the floor (Criterion 21 (a)).
- Particles' colour as a card's fade: inferred to share a MultiMesh's sorting limit, not run.
- A spot light for a shot; the torch's shadow under Mobile and Forward+; fight cards, the
  patch and the joined function under Mobile and Forward+.
- The steadiness of look E (Decision 11). It is measured only if the owner asks for E.
- `sun_share_edge` in a real place with a floor above a floor; steps in the haze on a real
  screen; the first-draw hitch; the texture import settings.

## Decision Makers

The agent team (producer's roadmap, 2026-12-12: "the rendering-path ADR next"). The look this
record serves is the owner's, by their verdicts of 2026-12-08, 2026-12-10 and 2026-12-12 as the
art bible's two amendments record them, and by their two rulings of 2026-12-12 on lights and
shadows (Context), which overrule parts of this record's first form.

The first form was reviewed on 2026-12-12 by `technical-director` (verdict: sound with changes;
five blocking and twelve advisory findings) and by `godot-shader-specialist` (the measurements
in the table above). The second form stood on two spikes run after the owner's rulings. It was
reviewed on 2026-12-12 by `technical-director` (verdict: concerns; six blocking and ten advisory
findings). This third form answers that review, stands on a third spike that measured five of
the six blocking findings. Its review (concerns; two blocking, seven advisory) was answered in
a second pass, which has not been reviewed. "Review record" at the end says what each
review's findings became. The owner may overrule any of it.

## Summary

The game draws its world with Godot's Compatibility renderer and a small set of the project's
own shaders: light baked into the geometry, soft textures, smooth haze, a small picture
smoothed up to the screen. The bake and the haze ride on each place's one sun, which also throws
the movers' wide, soft shadows where the bake found sun; in shade a mover gets a soft patch at
its feet. Up to eight lights without shadows (a torch the party carries, and the lights of
spells and shots; seven at the design's starting figures) add their own light per pixel, held
to their rooms by light layers. Fight effects are soft cards that blend into the picture.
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
| **Post-Cutoff APIs Used** | The shader language's `CURRENT_RENDERER`, `RENDERER_COMPATIBILITY`, `RENDERER_MOBILE` and `RENDERER_FORWARD_PLUS`, as tests for the shader preprocessor (`#if`). The pinned reference does not cover them: NOT SOURCEABLE from `docs/engine-reference/**`. They were measured in 4.7.2 (shadow spike, finding 4). Also measured and not in the reference: `ATTENUATION` in a spatial shader's `light()` function carrying a directional light's shadow under all three renderers, and an omni light's fall-off (light spike, `probe`); `LIGHT_IS_DIRECTIONAL` under all three; `LIGHT_COLOR` as the light's colour through the sRGB curve times energy times PI; how each renderer takes a shader's colour, and Compatibility's own conversion of `ALBEDO` into light (a cubic, light spike, L1); `CUSTOM0` through a varying; `global uniform` with `RenderingServer.global_shader_parameter_add` and `global_shader_parameter_set`, a global `sampler2D` added that way, and that a global uniform array does not compile (shadow spike, `arrays`); `light_cull_mask` against a mesh's layers; `rendering/limits/opengl/max_lights_per_object`; `RenderingServer.directional_shadow_atlas_set_size` and `directional_soft_shadow_filter_set_quality` at run time; `render_mode vertex_lighting` skipping `light()`; `max_lights_per_object` 9 through `override.cfg`, which draws nine lights a mesh (joined spike, M2); `instance uniform` in a spatial shader under Compatibility, at most 16 a shader and 255 instances a scene on llvmpipe (joined spike, M5), and that the engine sorts blended surfaces by the distance from the eye's position to each one's centre (joined spike, M3) |
| **Verification Required** | (1) frame time of the gorge, and later of a loaded region, on a real graphics card under Compatibility, with grounded surfaces shaded and `fx_lights_max` + 1 lights on (seven at the starting figures, eight at most); (2) the same on the owner's machine with the graphics driver Godot picks there, which on Windows may be the maker's own OpenGL driver or a translation layer over Direct3D 11 (from memory of earlier 4.x versions, not from the pinned reference); (3) Decision 7 in a real place with a floor above a floor: the width of the band that leaks at a roof's edge against `sun_share_edge`; (4) the mover shadow's edge and its crawl on a real graphics card (measured on llvmpipe only, shadow spike `s1` and `s2`); (5) the shade patch's cost on a real graphics card; (6) smooth haze over a wide sky shows no steps in an 8-bit picture on a real screen; (7) no hitch the first time each material is drawn, after the warm-up, with 0 to 8 lights; (8) the small picture's height when the window is not 16 by 9 or not a multiple of 540 lines; (9) Compatibility's colour cubic, its dark end and its adding of a shadowed light's pass as display values, on a real card's driver; (10) the texture import settings named under Implementation Guidelines, on the first imported texture; (11) that 20 light layers, less those held back (Decision 12), are enough for the largest place; (12) the cost of the sun's shadow pass indoors, on a real card, before Milestone 3 tunes any light (Decision 4) |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | ADR-0001 (how places are made), which bakes light for the picture this record fixes; the ADR on area loading and streaming; the ADR on the performance budget and the reference machine; the record that will say how a figure takes a place's light; the code that draws the lights of `design/gdd/combat-presentation-and-feedback.md` rule 10a and of 11 Spells and schools; ADR-0013, the budgets record, which is asked to set this: "the creature cap plus the cards with a fade sit under `instance_uniform_max`" (Decision 7) |
| **Blocks** | Milestone 2 (the walk): every epic that draws the world. Milestone 3 (the fight): the first creature, its shadow and the first light a burst carries |
| **Ordering Note** | This record states what the picture needs from a baked place; the record on how places are made depends on this record and carries those needs ("What this record asks of ADR-0001", below), never the other way. Asked by the architecture document, § 14.1, and taken in: the render data as JSON at `assets/data/render/render_knobs.json` (Key Interfaces, Data), and no shader reading `TIME` (Key Interfaces, Time in shaders). ADR-0001 is revised to carry this record's needs before either is accepted, and loses "the ADR on the rendering path" from its own "Enables", so that the two no longer point at each other. The second and third forms ask more of ADR-0001 (the table below). 4 Period rendering has no design document yet: this record fixes the machinery its document will tune, and the look itself stays the art bible's and the owner's |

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
is feasible and what looks fitting, and a third ran their parts together. This form is written
from all three.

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
  allows at most `fx_lights_max`, 6 to start and 0 to 7 in its safe range, lights carried by
  looks at once, and the light the party carries outside that count (rule 10a; rulings R77,
  R78, R89 and R91 in `design/gdd/reviews/cross-document-rulings-2026-12-12.md`).
- Combat presentation draws soft things (dust, smoke, fire, sparks) as flat cards that face the
  view and blend into the picture: see-through for dust and smoke, added light for fire, sparks
  and magic. A card is at full strength in its first frame and may fade over `fx_fade_out`
  (ruling R79). A thing throws a shadow only if its smallest width is at least `shadow_min`
  (ruling R80).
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
   All three spikes ran on it, on llvmpipe. The record's light function, compiled as written and
   run with the shade patch and look C under Compatibility (joined spike, M1): the yardstick
   holds (mean 0.000, max 1, as the light spike's shader in the same scene); a mover's shadow
   changes 0 pixels on `s` 0 ground, from beside or from above; with no haze the patch keeps
   0.403, 0.405, 0.410 at 0.15 m and 1.000 at 0.60 m, and a broad caster's full shadow keeps
   0.316; the torch draws exactly as in the light spike. Under haze the shadow is 8 to 10 in
   255 lighter than "shadow, then haze" (a 4 m slab, M1 (5)). The patch under haze was measured
   only in a dark covered part under the day's haze, where it nearly vanishes (0.84 kept; asks
   of ADR-0001, row 9) (Decision 7). One target, the depth
   under a figure's body in `s6` (c), is not met; that depends on the figure, not the function
   (Decision 7).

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
   that works out, from a display value, a share that scales light a dynamic light adds (`v_tex`
   in Decision 7) uses `engine_light()` from the same include: under Compatibility the
   renderer's own cubic,
   `c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878)`; under Mobile and Forward+ the sRGB
   curve. With the sRGB curve in its place under Compatibility the light spike was off by up to
   3 in 255 and a light on dark albedo came out weak (light spike, L1). The sun's split of the
   colour into `v_lit` and `v_base` is exempt: it keeps `to_light()`, as measured (Decision 7).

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

4. **The lights: one sun in every place, and at most eight lights without shadows.**
   - **The sun.** Every place has exactly one `DirectionalLight3D`, indoors and under ground too,
     with its shadow on. It points the way the bake's sun pointed. Its direction is read from the
     place's baked manifest by the place's loader and is never typed into a scene, so the mover's
     shadow and the baked shade cannot disagree. Its call of the light function carries the bake,
     the haze, the movers' shadows and the shade patch (Decision 7): the bake is drawn only
     through it, so a place without it draws only its haze. It takes no colour or brightness of
     its own into the picture. Its shadow stays on where nothing the sun reaches is in view, so
     that a dynamic light adds in the same way in every place (Decision 3). Under Compatibility
     the shadowed sun is an extra pass over every grounded mesh, so indoors the world is drawn
     about twice for a shadow nobody sees. That is worked out from the light spike's `probe6`,
     not measured. This choice must be confirmed on a real graphics card before Milestone 3
     tunes any light by eye (Verification Required 12), because every tuned light strength will
     rest on it. Switching the sun's shadow off indoors later changes how every light adds
     there (as light, not as display values: 34.5 against 43.2 in 255 on the floor 3 m ahead,
     light spike, L7). That is a change of look, not a retune, and the owner sees it before it
     is made.
   - **Dynamic lights.** A torch the party carries, and the light a look carries (Combat
     presentation, rule 10a), are each one `OmniLight3D` with its shadow off, lit per pixel by
     the project's own light function. No other kind of engine light is used: no `SpotLight3D`
     (a spot for a shot's light was not tried), no light with a shadow (Alternative 6), and no
     per-vertex lighting (Alternative 7).
   - **How many.** At most `fx_lights_max` carried by looks plus the one light the party
     carries. `fx_lights_max` starts at 6 (7 lights at once) and is data from 0 to 7, so that
     `fx_lights_max` + 1 is never above 8 (rulings R89 and R91). The rule is
     **`fx_lights_max` + 1 ≤ `max_lights_per_object`**. The project keeps the engine's default,
     `max_lights_per_object` 8. The sun does not take one of the 8: with the sun's shadow on, 8
     omni lights were drawn on one mesh (light spike, L4). The engine also draws at most 32
     lights in view (`max_renderable_lights`, its default).
   - **What guards it is the game's own count.** No more than 8 lights other than the sun are
     ever alive, so the engine never has to leave one out. Nothing else guards it, and nobody
     may lean on what the engine does past its limit. Measured (joined spike, M2: nine lights on
     a 16 m floor, limit 8):
     - the light left out is not the one farthest from the mesh's centre (the light spike's
       reading). In the one test where a light came into reach, the light that came into reach
       last was left out; with all nine made at once, one that was neither newest nor farthest
       was left out. A ninth light simply does not show;
     - when a drawn light ends, the left-out one appears at full strength in that frame: a pop
       (+5.3 in 255 on its floor);
     - cutting the mesh into 8 m pieces does not help. Each piece leaves out its own light, so a
       pool is cut along the border between two pieces: a seam (94.3 on one side, 98.6 on the
       other; `prototypes/joined-look-spike/shots/02_nine_lights_on_8m_pieces_seam.jpg`).
     So lit meshes are not cut into pieces for the lights' sake. How large a world mesh may be
     is the world-loading decision's (Milestone 2), for its own reasons.
   - **Headroom.** With `max_lights_per_object` 9, set through the project's settings, nine
     lights were drawn on one mesh and on 8 m pieces under Compatibility, with no pop, no seam
     and no change in draw calls (joined spike, M2). The cost of nine lights a pixel is not
     measured. 9 is not set now. It is the headroom if a place ever needs a live light of its
     own (below).
   - **Other light sources a place may hold later** (a brazier, a window's glow) are baked into
     the place's light, with a plain glow card where they show, and are not engine lights.
     A later decision may make one an engine light only by keeping the whole count under the
     limit: either `fx_lights_max` is cut so the sum stays at 8, or `max_lights_per_object`
     becomes 9 and its cost is measured on a real graphics card.
   - **The game draws the strength it is handed.** The game code fades each light in and out
     itself (`light_rise`, `light_fade`, formula 9a) and hands the light its strength each frame
     (Key Interfaces). A light whose strength is 0 is hidden, so it holds no place among the 8.
     A light that has begun to fade still counts until it is hidden.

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
   | `spatial_char_mover` | Grounded, with its baked light as a uniform | Creatures, townspeople, figures | The light spike's mover shader: the grounded one with the vertex colour replaced by a uniform `baked_light` set by script, and `s` 0. It takes dynamic lights (+53.1). It sets `v_sun` to 0 and compiles the shade patch out (`#define NO_PATCH` before the include, as the joined spike's `char_mover` does), so its own lower body is never darkened by its own patch or shadow. How a figure gets its baked light is not decided here (asks of ADR-0001, row 10) |
   | `spatial_env_sky` | Plain | The sky | Nothing casts on it or lights it |
   | `spatial_env_water`, `spatial_env_fall` | Plain | Water, falls, mist | They blend over what is behind them; the shadow and the light show on the ground beneath (light spike, L3: all of water's +13.1 is the floor seen through it). A shot flying over water does not light the water's surface |
   | `spatial_fx_glow` | Plain | A place's glow cards (a brazier, a lit window) | They add light of their own; a shadow or a light on them means nothing |
   | `spatial_fx_card_add` | Plain | Fight cards that add light: fire, sparks, magic (ruling R79) | They add light of their own and take none. Faced to the eye, `blend_add`, `depth_draw_never`. Haze scales them by (1 − h) (Decision 10) |
   | `spatial_fx_card_mix` | Grounded, with its baked light handed in, `s` 0, no patch | Fight cards seen through: dust, smoke, spray (ruling R79) | They must sit in the place's light and take the torch. Lit through the shared light function, a smoke card in a covered part goes from 48 to 101 in 255 when the torch comes on; an unshaded card with the place's light handed in stays at 48; one at its authored colour glows at 122 in the dark (joined spike, M3 (c), picture 04). `blend_mix`, `depth_draw_never`. In sun with no torch the lit and unshaded cards agree exactly, so the shadowed sun's pass does not draw it twice. How its baked light is found is the figure's open question (asks of ADR-0001, row 10) |

   There is one shader for each row, not a grounded and a plain copy of each. Far ground beyond
   the shadow's reach uses the grounded ground shaders, which draw the plain picture there. A
   plain copy for far ground is added only if Verification Required 1 shows the shaded ones
   cost too much.

6. **Only movers cast, and only the sun's shadow exists.** A cell's mesh and a baked-style
   part's mesh, which the place bake makes, have shadow casting off; a mover-style part's mesh
   casts (below). A creature and a townsperson have it on. A shot, a thrown or a dropped
   thing casts only if its smallest width is at least `shadow_min` (ruling R80; Combat
   presentation owns the knob, 0.15 m to start). Its smallest width is the least extent of its
   mesh's box in the mesh's own axes. So an arrow or a bolt casts nothing, and a stone 0.2 m
   across casts. The rule is for whole movers, not for parts of a creature: a creature's spear
   casts with the creature. No shot is put in the shade patch's list (Decision 7): R80 draws
   nothing under a shot. The
   party has no body in the
   picture and casts nothing unless 4 Period rendering's document decides otherwise. A part of a
   place that moves (ADR-0001's lift, gate or wall that opens) is one of two things and never
   both: *baked*, when it shades the bake, casts no engine shadow and leaves its baked shade
   behind when it moves; or a *mover*, when it is left out of the bake's rays and casts the
   engine shadow, so its mesh has casting on (ADR-0001 says whether its bake writes the flag or
   its loader sets it). ADR-0001's place script marks which (`part(..., shades)`). This record's advice is mover for
   anything the sun reaches. No dynamic light casts a shadow.

7. **The shadow falls only where the bake found sun, fades with the haze, and a patch stands in
   for it in shade.** For each vertex of a grounded surface the bake writes `s`, the baked share
   of sun: the share of the bake's bundle of sun rays that reached that vertex, from 0 to 1, and
   0 where the surface faces away from the sun. The shared include (from the light spike's
   `shaders/ground_light.gdshaderinc`) works out, in `fragment()`, which part of the colour the
   sun's shadow may darken, which part is haze, and what a dynamic light lights:

   ```glsl
   // render_mode ambient_light_disabled, specular_disabled;
   // vertex():   v_sun = CUSTOM0.r;
   //             v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;  // for the patch
   // fragment(): lit    = min(tex * bake * 2.0, 1.0);      // tex: texture; bake: vertex colour
   //             hazed  = mix(lit, haze_colour, h);         // h, haze_colour: from env_haze
   //             albedo = max(hazed, 0.004);
   //             ALBEDO = to_screen(albedo);                // exactly what the yardstick shows
   //             v_lit  = to_light(lit) * (1.0 - h) / to_light(albedo);            // the shadow darkens this; to_light(), as measured
   //             v_base = 1.0 - v_lit;                                             // the haze: nothing touches it
   //             v_tex  = engine_light(tex) * (1.0 - h) / engine_light(albedo);    // a dynamic light lights this
   //             n_world = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
   //             v_patch = (1.0 - v_sun) * strongest over the movers of
   //                       strength * ellipse(r) * height(|dy|) * smoothstep(0.5, 0.9, n_world.y)
   //                       // signed world n.y: ceilings take no patch (below)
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

   `to_light()` is the conversion the light spike measured (`ground_light.gdshaderinc`). The
   `fragment()` lines are the shared function's work, written as comments; the joined spike
   wrote them as code from these lines (its `shaders/env_ground_light.gdshaderinc`), and the
   include hands its results back in `out` arguments.

   **What the function does.** The sun's call lays the shadow and the patch on the lit share of
   the colour, `v_lit`, which already carries `(1 - h)`. The haze share, `v_base`, is never
   darkened. Each dynamic light adds to `v_tex`, the texture's share before the haze. So the
   shadow fades with the haze by itself, and a dynamic light lights the colour under the haze,
   never the haze. With no haze this is exactly colour = texture x (baked light x sun-shadow
   factor + sum of the dynamic lights). Under haze it is not quite "shadow, then haze": the
   shadow comes out 8 to 10 in 255 lighter than that order would give, at haze shares from 0.17
   to 0.56 (a 4 m slab, joined spike, M1 (5): its full shadow is +8.02 at 10 m, +9.64 at 24 m,
   +8.88 at 33 m; with no haze the two agree to 0.00). The patch under haze was measured only in
   a dark covered part under the day's haze, where it nearly vanishes (0.84 kept against 0.41
   with no haze; row 9 of the asks of ADR-0001, and below); it was not compared there with
   "shadow, then haze". This is the "fades faster
   with distance" stated below. It is accepted, not fixed: it was measured to come from the
   function's form, not from the conversion, and the pictures judged fitting were drawn with it.
   All of this holds as display values under Compatibility with the sun's shadow on.

   - `shadow_keep` is the place's figure for how much light a full shadow leaves: three numbers
     from 0 to 1 (so a shadow may be cooler than the ground), from the manifest, set as a global
     shader value by the place's loader like the haze figures. It is a share of light, not of
     the display value: 0.30 to 0.36 shows as about 0.56 of the brightness (the first form's
     reviewers: 0.562).
   - The haze share is never darkened, so the shadow fades with the haze by itself; the first
     form's `v_clear` is gone. Measured (light spike, `l1`): the shadow keeps 0.679 of the
     display luminance near the eye (h 0.12) and 0.988 at 30 m (h 0.52), against 1.000 on ground
     with `s` 0; Compatibility, Mobile and Forward+ agree (0.679 and 0.680; 0.988). This fades
     faster with distance than the first form's function did.
   - The bake and the haze must be added in the sun's call, never as `EMISSION`: measured wrong
     by a mean of 24.7 in 255, 69% of pixels off by more than 12, under Compatibility with the
     sun's shadow on (light spike, `l1`).
   - The channel is fixed: `CUSTOM0` as RGBA float (`Mesh.ARRAY_CUSTOM_RGBA_FLOAT`, shifted into the format flags by `Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT`): r is `s`,
     gba the haze colour (below). It is read in `vertex()` and handed on in varyings.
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
     up (`smoothstep(0.5, 0.9, n.y)`, with `n.y` the world normal's height, signed, so a ceiling
     takes no patch; the shadow spike used `abs(n.y)`, which also darkened ceilings), times the
     mover's strength and `(1 - s)`. The point's world position comes from a varying set in
     `vertex()`, `v_world`. Where movers'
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
     `v_lit` already carries `(1 - h)`. Measured inside this form's light function (joined
     spike, M1 (2), no haze): 0.403, 0.405, 0.410 kept 0.15 m before the feet; 0.674 at 0.30 m,
     0.935 at 0.45 m, 1.000 at 0.60 m; 0 of 133 072 pixels changed where `s` is 1. These are the
     same figures the first-form function gives in that scene.
   - **A dark or covered place needs its own dark haze colour.** Under the day's haze, in a dark
     covered part, the patch keeps 0.806, 0.840, 0.834 at the feet instead of about 0.41 (joined
     spike, M1 (2)). There the ground is dark and the haze bright, so most of what is seen is
     haze, which the patch rightly leaves alone; the patch nearly vanishes. So a dungeon's or a
     covered part's haze is dark. Measured with a dark room colour (joined spike, M5 (3): day
     colour (0.62, 0.66, 0.70), dark (0.03, 0.03, 0.035), a figure 5 m inside a cave): 0.379,
     0.381, 0.453 kept 0.15 m before the feet, against 0.419, 0.433, 0.377 with no haze and
     0.792, 0.828, 0.865 under the day colour. The dark colour brings the patch back to its
     no-haze strength, within 0.05 on red and green.
   - **The haze colour belongs to the surface's room, not to the eye's place.** The haze
     distance figures stay global, one set for a place (Decision 9). So from inside a cave the
     daylight seen through its mouth keeps the day's haze colour, and from outside the cave's
     inside fades to dark: nothing is switched when the eye goes in. Measured, in one scene on
     llvmpipe (joined spike, M5): the patch, the seam, the fade on the floor, and the
     instance-uniform cap. `haze_colour_at()` was not measured.
   - **World meshes carry it per vertex.** The bake writes the haze colour into `CUSTOM0.gba`
     (`CUSTOM0.r` keeps `s`) on every lit world mesh, plain surface and part, from its room; a
     mesh in no room, and every outdoor one, takes the place's colour. Across an opening between
     two rooms whose colours differ, the colour fades from one to the other over `haze_blend`,
     4 m in the render data, on the darker room's side of the opening, by the formula below. No
     world mesh carries an instance uniform, except a part that travels between rooms (below). A world mesh still
     never holds two rooms, but that is now only the light layers' rule (Decision 12), not the
     haze's. A MultiMesh of lit world things (foliage) takes its haze colour per vertex like any
     world mesh.
   - **The fade's formula.** An **opening** is a rectangle declared by the place script between
     two rooms, or between a room and the outdoors (which counts here as a room with the place's
     colour). It has a centre c, a unit normal n, two unit axes u and v in its plane, and
     half-sizes a (along u) and b (along v). For a point p in room X, each opening o of X that
     leads to a room Y with a lighter haze colour (by luminance; equal colours give no fade)
     gives, with n pointing into X, hb = `haze_blend` and hs = `haze_blend_side`:

     ```
     d = dot(p - c, n)            // if d < 0, w_o = 0 (see below)
     z = d
     x = max(0, |dot(p - c, u)| - a)
     y = max(0, |dot(p - c, v)| - b)
     w_o = (1 - clamp(z / hb, 0, 1)) x (1 - clamp(x / hs, 0, 1)) x (1 - clamp(y / hs, 0, 1))
     colour(p) = X's colour + sum_o w_o x (Y_o's colour - X's colour) / max(1, sum_o w_o)
     ```

     A point in the lighter room takes its room's colour unchanged. A point of X behind the
     opening's plane (d < 0, in a room that wraps round) takes w_o = 0, not the full day colour.
     `haze_blend_side` is in the render data and starts equal to `haze_blend` (4 m); it sets the
     sideways and upward reach, `haze_blend` the depth. The fade falls off sideways
     and upward from the opening as well as in depth, so a door in the middle of a long wall of a
     wide hall does not lay a band of day colour along the whole wall.
   - **The cut rule.** The bake cuts every triangle of X that lies within reach of an opening
     (0 ≤ z < hb, x < hs, y < hs) along the planes z = hb, |u| = a, |u| = a + hs, |v| = b and
     |v| = b + hs, and along z = 0 where a mesh crosses the opening's plane. Beside or above the
     opening (where x > 0 or y > 0) it leaves no edge longer than `haze_fade_edge`, 0.7 m in the
     render data. It writes the colour at every vertex from the formula. `haze_colour_at()` runs the
     same formula from the same code.
   - **What follows from it.** Straight behind the opening (x = y = 0) the fade is linear in
     depth, so with the cuts the baked value is exact; that is where the party and creatures
     cross. Beside and above the opening the value is a product of two or three linear terms,
     and a triangle's straight fill misses it. Worked out (not measured): for a triangle with
     edges no longer than L the miss is at most λ x L² / 6 (a triangle's bound; λ x L² / 8 is a
     segment's), where λ is the largest second derivative of w along any line: 1/hb² where two
     terms vary (beside or above), 2/hb² where three do (at a corner of the opening), with hs
     equal to hb. Taking the full day-to-dark difference as about 166 in 255 (blue, 0.70 − 0.035),
     with hb 4 m and L 0.7 m: beside the opening 0.0051 of the difference, 0.85 in 255; at a
     corner 0.0102, 1.7 in 255; both within Criterion 21's 2. At 0.75 m the corner gives 1.95,
     no margin, so `haze_fade_edge` is 0.7 m. A numeric search over random triangles found real
     triangles well inside the bound (1.04 in 255 at 0.75 m, three terms). If `haze_blend_side`
     is shortened, λ grows and `haze_fade_edge` is worked out again from the same bound. Where
     two openings' reaches overlap the sum is continuous, but it bends where the sum of w passes
     1; the bake does not cut along that bend, so a triangle across it may miss by more (a few
     in 255 at 0.7 m, the technical director's estimate). Criterion 21 (d) tests one such point.
     Not measured.
   - **The pale ring round a door.** On the inner wall face, near z = 0, the fade is
     (1 − x/hs)(1 − y/hs): full day colour at the door frame, fading over hs. Seen from 20 m
     inside (h about 0.33) the frame is about 0.33 x 166, about 55 in 255, paler than the wall
     4 m away (worked out by the technical director, not measured). `art-director` judges it in
     condition A. If it reads as a fault, the remedy is a shorter sideways and upward reach:
     `haze_blend_side` lowered (the technical director suggests 1 m to start), while the depth
     keeps `haze_blend`. The formula and the cut planes already use it, so the remedy is a data
     change, not a code change.
   - **Measured and designed.** MEASURED (M5): a fade linear in depth, in a mouth as wide as the
     passage behind it. DESIGNED, NOT MEASURED: the sideways and upward fall-off, two openings,
     the cut rule, the edge rule.
   - **Why per vertex, measured (joined spike, M5 (2)).** With a hard boundary the colour steps
     by h x (day colour − dark colour), measured within about 5 in 255 of that: a hard line of
     about 30 in 255 at 10 m and 55 to 65 at 20 m (75 to 85 at 30 m from inside). Moving the
     boundary 3 m inside the mouth does not reduce it (58 against 62 at 20 m) and leaves the
     first 3 m of the covered floor under the day's grey haze (68 to 94 against 11 to 15): that
     remedy is measured and rejected. Faded per vertex over 4 m the line becomes a gradient:
     largest step between samples 0.25 m apart 10.3 at 10 m (9.3 with no colour seam at all)
     and 19 at 20 m (62 with the hard line); `shots/10_cave_haze_colour_per_vertex.jpg`. An
     instance uniform on every world mesh was also measured and fails: only 255 instances in the
     whole scene can hold instance uniforms under Compatibility on this driver, and past that
     they silently draw the default (below and Key Interfaces).
   - **Movers, figures and cards keep an instance uniform** `haze_colour`, and do not switch in
     one frame. The game asks one function, `haze_colour_at(point) -> Color`, which reads the
     same room data the bake used (the room boxes, the openings and `haze_blend`) and gives the
     colour of the floor under that point, by the formula above. So a mover walking through a
     cave mouth changes over the same 4 m as the ground it stands on (designed; not measured:
     Validation Criterion 21 (a)). With a switch in one frame it jumped by the same
     amount as the hard line, 25 in 255 at 10 m and about 80 at 30 m (joined spike, M5 (4)). The
     game sets a mover's `haze_colour` only when the value has changed by more than one step in
     255, so not every frame for a mover deep inside a room. `haze_colour_at` and the bake must
     come from one piece of code or one table, or the mover and the floor will disagree
     (Validation Criterion 21). A MultiMesh of movers takes one value for all its instances
     (measured), so it must never need two colours; no MultiMesh of movers exists in this
     record.
   - **A part that travels between rooms** (a lift, a gate that swings from a dark room into a
     lit one) is declared so by the place script. It is not baked with a haze colour, and takes
     the instance uniform from `haze_colour_at()` like a mover, and the light layer of the room
     it stands in (asks of ADR-0001, row 5). A part that stays in its room keeps its baked colour
     and its room's layer.
   - **The cap on instance uniforms**, a rule with a guard like the light count. Measured on
     llvmpipe under Compatibility (joined spike, M5 (5)): at most 255 instances in the whole scene
     can hold instance uniforms at once; past that they silently draw the uniform's default and
     the engine prints an error each frame; raising `buffer_size` changes nothing; a shader may
     declare at most 16. So at most `instance_uniform_max`, 200 in the render data, instances
     carry instance uniforms at once (movers, figures, travelling parts, cards with `fade`). The
     game's own code counts them, over every shader drawn in the world viewport, add-ons
     included. Past the figure a new mover or card is not refused: it gets its own duplicated
     material, which carries `haze_colour` and `fade` as ordinary material values (measured in
     M3 (d): exact under Compatibility, no cap, the same draw count). The count stays, and a
     debug build warns, naming the caller. So instance uniforms are a saving, not a hard limit.
     The fallback exists because the cap may be far lower on a real card: if the engine sizes
     the buffer from the driver's largest uniform block, OpenGL 3.3's floor of 16 KB would give
     about 64 instances (the technical director's memory of the specification, not measured).
     255 is this driver's figure; the real card's is not known (condition B). If it is lower
     than 200, `instance_uniform_max` follows it. The creature cap and the cards with a fade sit
     under `instance_uniform_max` by the budgets record, ADR-0013 (ADR Dependencies).
   - **Still not measured.** Any of this on a real card; the look at a real cave mouth with art
     (condition A); the 30 m view from outside (the spike's sample there was an artefact; the
     crossing figure at 30 m confirms the prediction); a room with two openings to rooms of
     different colours; the cost of 2,000 world meshes with the extra vertex channel (expected
     small, an inference). The last resort, if the look fails, is one haze colour for a place,
     and a covered part that needs its own becomes a place of its own.
   - It passes when: a mover on an upper floor or a bridge changes 0 pixels on a surface below
     whose `s` is 0; a mover's sun shadow on ground in full baked shade changes 0 pixels; on open
     ground, with no haze, a broad caster's full shadow leaves `shadow_keep` of the light, within
     0.02. Measured with this form's function, the patch and look C (joined spike, M1 (2), no
     haze): 0 pixels (a mover 3.2 m up over `s` 0 ground), 0 of 133 072 pixels, and 0.316 (green)
     at 10 m and 0.324 at 24 m against 0.32. Under haze the shadow keeps more than `shadow_keep`
     (above), so the depth targets are set with no haze.
   - **The depth under a figure, `s6` (c), depends on the figure, not on the function.** Under a
     body 0.24 m deep across the sun's line the shadow keeps 0.335, 0.351, 0.398 against 0.30,
     0.32, 0.36: it misses, and misses identically with the first-form function in the same
     scene (joined spike, M1). The body is narrower than look C's 24 cm edge, so its shadow never
     reaches full depth. The shadow spike met the target (0.304, 0.316, 0.360, `s6`) with its
     own figure in its own scene. So the target holds only under a body broad enough, and the
     first real creature is measured against it (Validation Criteria 4). With the patch on, the
     patch darkens ground in shade by design.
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
   world picture except the sky's, which softens its own horizon. A surface that adds light (an
   added fight card, a glow) is multiplied by (1 − h) and never mixed toward the haze colour
   (Decision 10). A dynamic light lights the
   colour before the haze takes it, and the haze is not lit: one omni light 1 m over the floor
   adds 120.5 in 255 at 5 m with haze and 126.0 without, 22.9 against 40.9 at 40 m, and nothing
   where the haze is whole (light spike, L1). A place's haze figures are global shader values,
   set by the place's loader from the manifest, so that no material can hold a stale copy. The
   one exception is the haze colour by room (Decision 7): world meshes carry it per vertex in
   `CUSTOM0.gba`, and movers, figures and cards as an `instance uniform` from
   `haze_colour_at()`. An instance uniform is set on the instance, not held in a material. The
   sky is a mesh with the plain sky shader, and the camera clears to the place's far haze colour
   behind it. If a later record needs one of the things ruled out here, it says which and why.

10. **Surfaces that blend are few and ordered.** A blended surface uses `blend_mix` or
    `blend_add` and no other mode, and writes no depth (`depth_draw_never`). It is plain, with
    one exception: a see-through fight card is lit (Decision 5). No other grounded surface is
    blended. Where they overlap they are drawn in a fixed order by `render_priority`: water,
    then falls, then mist, then a place's glows, then all fight cards.
    - **Fight cards** (ruling R79) share one `render_priority`, above water, falls, mist and
      glows. Inside it the engine sorts them back to front, added and see-through together,
      and that gives the true result. A fixed order by kind (smoke under fire) is wrong by up to
      about 110 in 255 (joined spike, M3 (a), picture 03).
    - **Known limit: a burst behind water or mist.** Since fight cards are drawn after water,
      falls and mist, a burst behind a waterfall or deep in mist is drawn over it, as if in front.
      Not measured. `art-director` judges it with the first waterfall or mist that a fight can
      happen behind; if it looks wrong, mist may share the fight cards' priority.
    - **The engine sorts by distance from the eye's position** to each card's centre, not by depth
      along the view (measured: an off-axis pair was drawn by distance). So two cards at nearly
      the same distance can swap as the eye moves sideways: a fire and a smoke card 3 cm apart
      jumped by 65 in 255 at the step where their distances crossed; turning the eye on the spot
      gave no jump (joined spike, M3 (a)). A burst's cards are spread in distance
      (Implementation Guidelines). A card lives about 0.12 s, so a rare swap may be accepted.
    - **Haze on fight cards.** An added card (fire, sparks, magic) is multiplied by (1 − h) and
      never mixed toward the haze: at 30 m (h 0.50) that is 1.0 in 255 from the truth, and mixing
      it toward the haze is 71.7 off, a grey veil. A see-through card (dust, smoke) has its
      colour mixed toward the haze and keeps its see-through value: 0.2 off, where scaling its
      see-through value by (1 − h) is 31.9 off (joined spike, M3 (b)).
    - **Light on fight cards.** An added card takes no light. A see-through card is lit through
      the shared light function with its baked light handed in, as a mover is (Decision 5).
    - **The fade.** A card is at full strength in its first frame and fades over `fx_fade_out`
      (R79). The game sets the card's fade each frame through an `instance uniform float` on one
      shared material per kind of card. Measured exact under Compatibility in 4.7.2 (59 of 60
      cards within 2 in 255; the one outside at the dark end), and a value set reaches the next
      drawn frame. It costs one draw call a card (60 for 60, the engine's counter). Each card
      with a fade counts against `instance_uniform_max` (Decision 7: at most 255 instances in
      the scene can hold instance uniforms on the measured driver), so a burst's cards are few
      and the card cap is set by the budgets record. Not a
      MultiMesh: it draws its instances in list order, not sorted (a far dark card drew over a
      near pale one, 129 off), and sorts as one object against other cards (joined spike,
      M3 (d)). Not particles either: they are expected to share that limit (inferred, not run).
    - **Cut-outs** are not blended. They use a threshold (`ALPHA_SCISSOR_THRESHOLD`) as the look
      test's do; coverage from alpha and dithered alpha are not used unless a later measurement
      under Compatibility brings them in.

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
      | E | 1024, soft high | 48.7 cm | A patch, the shape mostly gone (`s3`). Steadiness not measured, and measured only if the owner asks for E; it has D's texel, so crawl steps of D's size are expected |

    - Under Mobile and Forward+ the same edge needs `shadow_blur` 0.7 (Decision 3).

12. **Lights stay in their rooms by light layers.** With no shadow a light shines through a wall:
    a light 1 m behind a 0.3 m wall raised the floor 0.3 m before the wall on the eye's side
    from 25.5 to 73.3 in 255 (light spike, L5). The light's cull mask holds it in exactly (25.5,
    and its own side unchanged at 45.3), with no extra draw on llvmpipe (the engine's counter).
    Cutting its range holds it only by starving its own room; its own shadow holds it at the
    price of Alternative 6.
    - **Layers held back.** Of the 20 render layers, layer 1 and layer 20 are held back for
      things that are not rooms (a map view, a first-person hand, a debug view). Rooms use
      layers 2 to 19: 18 layers. The world camera's cull mask holds every room layer and any
      held-back layer it draws. The sun's cull mask holds every layer.
    - **Lit means grounded.** Here and in ADR-0001, a *lit* mesh is a grounded one (Decision 5),
      the only kind a dynamic light can change. A plain surface takes no light, so its layer
      decides only which cameras draw it. A plain surface built under no room takes the place's
      haze colour (Decision 7), and ADR-0001 names the layer it sits on, one the world camera
      draws.
    - **Finding the room a point is in.** The place script declares each room's boxes (one or
      more axis-aligned boxes a room). A triangle belongs to the room it is built under, and a
      wall between two rooms is built once from each side. Where boxes of two rooms overlap,
      `room_at` returns the room declared first, with one exception: an open-air room (ADR-0001's
      `outdoors`) always resolves last, whatever order it was declared in, so its boxes may lie
      over every building without being carved around it. The bake warns of every overlap
      larger than `room_overlap_warn` (render data, 0.5 cubic metres) between two rooms that are
      not open air; overlaps with the open air are not counted. ADR-0001 will enforce a bake
      test: every grounded triangle's room is checked against `room_at()` with the code the game
      uses (at the triangle's middle, nudged inward), and the bake fails where they differ and
      reports a triangle in no room, so a mover and the floor under it always take the same
      room (Validation Criterion 21 (e)). ADR-0001's bake writes room extents for each cell (its
      64 m cell, the unit of loading): a cell wholly inside one room holds that room's number; a
      cell shared by rooms holds a list of boxes (axis-aligned; a room may have several), each
      with its room, and an index of 8 m columns listing the boxes that touch each column. The
      game asks `room_at(point) -> int` (Key Interfaces). Timed in GDScript over 20 000 points,
      on the container's processor (no graphics involved):
      0.14 us in a cell of one room, 0.74 us in a shared cell of 80 boxes with the column index,
      4.72 us without it (joined spike, M4 (b)). A point in no box (inside rock) returns no room,
      and the game keeps the mover's last room.
    - **A light's mask** is the layer of its room plus the layer of every room joined to that
      room by an opening within the light's reach (the distance from the light to the opening's
      rectangle), set by the game code as the light moves. A mover takes the layer of the room it
      stands in, so a light lights a creature only in the rooms it can light.
    - **A light crossing a doorway** does not pop under this rule. Carried from one room into the
      next at 1.4 m/s, no floor changed by more than 0.7 in 255 between frames, which is the
      light's own motion; the joined room comes into the mask while the light is still too far
      for it to show. Giving a light only its own room's layer, switching at the door, popped by
      57 to 58 in 255 in one frame and never showed the light through the open doorway (joined
      spike, M4 (a), picture 07).
    - **Known limit: the shared wall.** A light whose mask holds a joined room lights all of that
      room within its reach, through the wall the two rooms share as well as through the
      opening. Measured: +30 to +37 in 255 on the joined room's floor behind the shared wall, as
      bright as through the doorway (joined spike, M4 (a)). A torch 1 m from a door with reach
      10 m lights the joined room's floor up to 10 m along the wall (worked out from the reach,
      not measured). Accepted until `art-director`
      judges it (Validation Criterion 15). The owner allowed lights that cast no shadow; they did
      not rule on lights passing through walls. A room with no opening to the light's room stays
      dark: 0 changed. So a light never reaches a room it has no opening to within its reach;
      into a joined room it can show anywhere within its reach behind the shared wall. The art
      bible says the same.
    - **Known limits not measured.** A light's pool is cut hard at the far door of the joined
      room, since the mask goes one step only (the spike had no room beyond). A door that shuts:
      the game drops the joined room from the mask in that frame, so the leak through the wall
      vanishes at once, a visible change through the wall; the doorway part is hidden by the door
      itself (argued, not run).
    - **When two rooms may share a layer.** Let R be `room_light_reach_max`, one figure in the
      render data: the largest `omni_range` any light may have, the party's light included (not a
      fixed 8 m: the party's light belongs to 11 Spells and schools, and the light spike's torch
      had range 10). The bake colours rooms with it, and the light code asserts that every
      `omni_range` it sets is at most that figure, so a later spell with a longer reach fails
      loudly instead of quietly breaking the colouring. By the mask rule, a light carries room
      X's layer when it stands in X, or when it stands in a room P joined to X by an opening o
      and is within its reach, so within R, of o. Let d(A, B) be the least straight-line
      distance between two things (a room's boxes, an opening's rectangle), through walls,
      always with the plain boxes. Let S be `room_box_slack`, ADR-0001's bake figure (0.5 m to
      start). The rule rests on one premise: every surface on Z's layer lies within S of Z's
      boxes, which ADR-0001's bake enforces by checking every vertex of a lit triangle against
      its room's boxes grown by S and reporting any beyond it (a mover standing in Z is taken
      to lie within S of Z's boxes too: its feet are in them, its body is not checked).
      Rooms X and Z may share a layer only if all three hold:
      (i) d(X, Z) ≥ R + S;
      (ii) for every opening o of X into a room P: d(P, Z) ≥ R + S, or d(o, Z) ≥ 2R + S;
      (iii) the same with X and Z swapped.
      Reason: a light carrying X's layer lights everything on that layer within R of it, through
      walls, and the rest of that layer is Z's surfaces and the movers standing in Z, all within
      S of Z's boxes. A light stands in a room by `room_at`, so inside that room's plain boxes,
      and an opening's rectangle is exact, so only Z's side takes S, once (not 2S). A light in
      X is at least R + S from Z's boxes by (i), so at least R from anything on Z's layer. A
      light in P is the same when d(P, Z) ≥ R + S; otherwise it is within R of o, so at least
      d(o, Z) − R ≥ R + S from Z's boxes. (iii) does the same for lights carrying Z's layer. A
      light at a point in no box keeps its last room (Finding the room a point is in) and is
      not covered by this argument. No room is special by name: the open air is a room like
      any other. The colouring always counts every door as open, so a door shutting never
      changes the layers. The rule is safe, not tight: the exact test is the distance from Z to
      the part of P within R of o, and (ii) stands in for it because boxes and rectangles give
      it cheaply.
    - **Why the second form's test is dropped.** It asked d(P, Q) ≥ R for every P in X's group
      (X and the rooms joined to it) and every Q in Z's. A light in Q carries X's layer only if
      Q is joined to X, and then (ii) tests it; otherwise none of the layers it carries is X's,
      and the pair tests of those rooms already cover it. So P against Q
      protected nothing. It also counted a light anywhere in P, where only one within R of the
      opening carries X's layer. With the open air as a room it was ruinous: every house with a
      door outside has the open air in its group, 0 from the open air in the other's group, so
      no two such houses could share (ADR-0001's review, finding 1).
    - **Worked example: a street.** R = 10 m. Twenty one-room houses stand in a row, each 8 m
      along the street, 8 m deep and 3 m high, 4 m apart, so one every 12 m. Each has one door,
      1 m wide and 2 m high, in the middle of its street face, opening to the open air, whose
      boxes cover the street and touch every house. Houses i and j are 12|i − j| − 8 m apart:
      4 m next door, 16 m two along, so (i), 10.5 m with S = 0.5 m, holds from two along. For
      (ii), the open air is 0 from every house, so a house's door must be at least 20.5 m from
      the other house: 7.5 m next door, 19.5 m two along, 31.5 m three along. So two houses share only when three or
      more apart: three layers for the houses (house i takes i mod 3) and one for the open air,
      4 in all, the same as without the slack. The second form's test gave 21, every house a layer of its own and the open air
      one more, and failed the bake. Worked out with a short script, not run in the engine.
    - **M4 still holds.** The rule decides only which rooms share a layer; the mask rule and a
      mover's layer are unchanged. M4's three rooms each had a layer of their own, so its
      figures stand: no pop at the doorway, the leak through the shared wall, 0 in the room
      with no opening. M4 did not test two rooms sharing a layer; Validation Criterion 24 does.
    - **More rooms than layers.** Layers are reused under that rule. That 18 is enough for the
      largest place is not shown by any spike: the bake reports how many it used and fails a
      place that needs more than 18 (Validation Criteria 14 and 24). A dense town can still run
      out: houses whose doors are within 2R of each other, or a block of many small rooms. The
      remedies, in order: a lower `room_light_reach_max` for that place (a figure of its own in
      the render data, at most the global one, which shortens every light's reach there, the
      party's included); then fewer enterable rooms near each other (a room seen only through
      a window becomes part of the open air or of the room it opens on).
    - Nothing else in the engine does this job: `OmniLight3D` has no occluder or portal,
      `distance_fade` fades by distance to the eye, and `light()` cannot tell which light it is
      lighting from, so a shader-side room test is not possible (light spike, L5).

### What this record asks of ADR-0001

ADR-0001 is revised to carry these before either record is accepted. It already carries the
first form's asks (shaded grounded surfaces, the manifest's sun direction, `shadow_keep` and
haze, `s` in `CUSTOM0.r` with `sun_share_edge`, the shader named on every surface, no baked mesh
casting, baked and mover parts, one direction between the two records). The third form asks
these changes to ADR-0001 as it is written now. The second form's row on 8 m pieces is dropped
(Decision 4: they guard nothing), and the rows after it are numbered again. Row 10 is pending:
it names a decision still to be made, due before Milestone 3, and ADR-0014 (architecture § 15)
makes it.

| # | Where in ADR-0001 | Change | Why |
|---|---|---|---|
| 1 | Constraints, third item ("Surfaces a mover's shadow can fall on are shaded and take nothing from the engine's light but that shadow; the rest are unshaded"), and the same words in GDD Requirements Addressed ("baked light on unshaded materials") and Alternative 5 ("vertex light on unshaded") | "Grounded surfaces are shaded: they take the place's sun, which carries the bake, the haze, a mover's shadow and the shade patch, and the dynamic lights of ADR-0002 Decision 4. Plain surfaces are unshaded" | Decisions 4, 5 and 7 |
| 2 | Decision 7, the manifest; Implementation Guidelines, "The sun's direction ... must be written to the manifest" | The manifest gives the sun's direction for every place, indoors and under ground too, as the bake used it; where no sun reaches, `s` is 0 on every vertex and the direction is still written. The manifest carries no switch for the sun or its shadow: both are always on | Decision 4: the bake is drawn only through the sun's call of the light function (light spike, Against ADR-0002 item 7) |
| 3 | Decision 2 (what the layout holds) or Key Interfaces, `PlaceBuilder`; Decision 6's list; Decision 7, the manifest | Add rooms: the builder gains `room(name)`, under which geometry belongs to that room, and `opening(room_a, room_b, door := "")`, where `door` is the placement id of a part that closes it. The place script must call `room()`: rooms are not guessed from the geometry. A triangle belongs to the room it is built under; a wall between two rooms is built once from each side, so each room has its own face of it. A lit world mesh never holds two rooms. The bake gives each room one of the 18 room layers (2 to 19; layers 1 and 20 are held back) by ADR-0002 Decision 12's rule: rooms X and Z share a layer only if they are at least R apart, and each opening of either, into a room P, either has P at least R from the other room or lies at least 2R from it, through walls, where R is `room_light_reach_max` from the render data, and every door counts as open. No room is special by name. It sets each lit mesh's layers to its room's; it fails a place that needs more than 18 and reports how many it used. The manifest lists each room with its layer and its openings | Decision 12. Light spike, L5; joined spike, M4 |
| 4 | Key Interfaces, `PlaceBuilder`, `room()`; Decision 6's list; Decision 7, the manifest | The place script declares each room's boxes: one or more axis-aligned boxes for a room, given with `room()`. Where boxes of two rooms overlap, `room_at` returns the room declared first, except that an open-air room always resolves last, whatever its order; the bake reports every overlap larger than `room_overlap_warn` (render data, 0.5 cubic metres) between two rooms that are not open air as a warning. The bake checks every grounded triangle's room against `room_at()` and fails where they differ (Decision 12). Add room extents for each cell from those boxes: a cell wholly inside one room holds that room's number; a cell shared by rooms holds a list of axis-aligned boxes, each with its room (a room may have several), and an index of 8 m columns listing the boxes that touch each column. The game's `room_at(point) -> int` reads them | Decision 12. Joined spike, M4 (b): 0.14 to 0.74 us a lookup in GDScript |
| 5 | Decision 8, parts | A mover part takes the layer of the room it stands in, like any mover. A baked part that stays in its room takes its room's layer like any baked mesh. A part that travels between rooms (row 9), baked or mover, takes the layer of the room it stands in, set at run time like a mover's from `room_at()` at the part's origin: the layer changes in the frame `room_at()` there returns another room. A part whose origin stands in the opening between two rooms takes the room `room_at()` returns there (the room whose box holds the point, the first declared where two overlap and the open air last, Decision 12); a light in either room already holds the other in its mask within reach, so the part is lit from both sides as it crosses (ADR-0001's ruling, taken here) | Decision 12 |
| 6 | Decision 6's list, the bullet on `s` | No change for the shade patch: it reads `s` and the face's normal, which the bake already writes; the movers' feet come from the game at run time | Decision 7 |
| 7 | Key Interfaces, `PlaceBuilder`, the `sprite` call; Decision 6's list | `spatial_env_sprite` is now grounded: the bake writes `s` in `CUSTOM0.r` on a sprite's vertices like any grounded surface, and the builder winds each sprite quad with its front face toward the eye (the face its view-space normal (0, 0, 1) names). Wound the other way it draws the same but takes no light (light spike, L3: +0.0) | Decision 5 |
| 8 | Decision 6's list; the findings on packing (`ARRAY_FLAG_COMPRESS_ATTRIBUTES`); Validation Criteria | Add: grounded meshes carry normals. The packing flags are checked against the picture test with `CUSTOM0` and the normals in place; a flag that changes the picture, or leaves a mesh that cannot be read back, is not used on grounded meshes | Dynamic lights use the normal (`facing`) and the shade patch uses its height (Decision 7). ADR-0001 records that a packed mesh with no normals cannot be read back. Not measured |
| 9 | Decision 7, the manifest; the place's haze figures; Key Interfaces, `PlaceBuilder`, `room()` | Add: the place script gives a room its own haze colour, or the room takes the place's. The manifest keeps one set of haze distance figures and one haze colour for the place. The bake writes the haze colour per vertex into `CUSTOM0.gba` (`CUSTOM0.r` keeps `s`) on every lit world mesh, plain surface and part, and on the vertices of a MultiMesh of lit world things, from its room; one in no room, and every outdoor one, takes the place's colour. `CUSTOM0` becomes RGBA float (`Mesh.ARRAY_CUSTOM_RGBA_FLOAT`, shifted into the format flags by `Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT`): r is `s`, gba the haze colour, 16 bytes a vertex against 4 for `s` alone, 12 more (measured by ADR-0001, probe-0001); RGBA half is the first saving to try, 8 bytes a vertex (measured there), and whether it keeps the look is not measured, and Validation Criterion 20's packing test covers the format. The place script declares each opening's rectangle (centre, normal, two axes in its plane and two half-sizes), between two rooms or between a room and the outdoors; row 3's `opening()` gains it. Across an opening between two rooms whose colours differ, the colour fades over `haze_blend` (4 m, render data) on the darker room's side, by ADR-0002 Decision 7's formula (depth over `haze_blend`, sideways and upward fall-off over `haze_blend_side`, which starts at 4 m; a point behind the opening's plane takes none; several openings summed and divided by max(1, the sum of weights)). The bake cuts every triangle within reach of an opening along the planes Decision 7 names, leaves no edge longer than `haze_fade_edge` (0.7 m) beside or above an opening, and writes the colour at every vertex from the formula, using the same code as ADR-0002's `haze_colour_at()`. No world mesh carries an instance uniform. A part that travels between rooms (a lift, a gate swinging from a dark room into a lit one) is declared so by the place script, is not baked with a haze colour, and takes the instance uniform from `haze_colour_at()` like a mover, and its light layer from the room it stands in (row 5); a part that stays in its room keeps its baked colour and its room's layer. A dungeon's or a covered part's haze colour is dark. Fallback if the look fails: one colour for a place, and a covered part that needs its own becomes a place of its own | Decision 7. Joined spike, M1: under the day's bright haze a dark covered part's shade patch keeps 0.84 at the feet instead of about 0.41; M5: with a dark room colour it keeps 0.38, and the per-vertex fade turns the seam into a gradient |
| 10 | Pending: ADR-0014 answers it (architecture § 15), before Milestone 3 | Decide how a figure, and a see-through fight card, gets its baked light: a grid of light samples, or the light of the nearest ground. Decide with it whether a figure takes other movers' shadows | Decision 5 (the mover shader and the see-through card take baked light handed in); Consequences. Blocks the mover shader and the fight cards |
| 11 | Implementation Guidelines | Add: "A place's fires, braziers and lit windows **must** be baked into its light, with plain glow cards where they show. The bake **must never** put an engine light into a cell" | Decision 4 |

### Architecture Diagram

```
window (the screen's own resolution)
 ├─ world viewport: 540 lines, 4x multisampled, its size set in code
 │    │   its picture is drawn across the window with linear filtering
 │    ├─ baked place (ADR-0001): meshes with vertex light and normals, one room a
 │    │     │                    mesh, each on its room's light layer (2 to 19);
 │    │     │                    cast no shadow; room extents per cell
 │    │     ├─ grounded surfaces : shaded; light() takes from the sun the bake, haze,
 │    │     │                      the mover's shadow and the shade patch, and from
 │    │     │                      each dynamic light its light ................. to_screen()
 │    │     └─ plain surfaces    : unshaded (sky, water, falls, glows) .......... to_screen()
 │    ├─ movers: cast the sun's shadow; grounded, baked light as a uniform,
 │    │     v_sun 0, no patch on themselves ..................................... to_screen()
 │    ├─ fight cards (one render_priority, sorted by the engine; fade an instance
 │    │     uniform): added, unlit, x (1 - h); see-through, lit, colour to haze . to_screen()
 │    ├─ one DirectionalLight3D, pointed by the manifest, shadow on: 2048 map,
 │    │     soft high, reach 40 m, one split (look C)
 │    ├─ up to fx_lights_max + 1 (at most 8) OmniLight3D, no shadow: those carried
 │    │     by looks + 1 the party carries, each masked to its room and the rooms
 │    │     joined to it by an opening within its reach
 │    ├─ global shader values: haze figures; shadow_keep; mover_feet (16 x 2 float
 │    │     texture); mover_count
 │    └─ (game code: light strengths, room_at(), masks, card fades, the 16 movers
 │          nearest the eye)
 └─ interface layer (29 Interface foundation): drawn sharp over the world picture
```

### Key Interfaces

- `res://src/render/shaders/screen.gdshaderinc`: `vec3 to_screen(vec3 display_rgb)`, and
  `vec3 engine_light(vec3 display_rgb)` (Decision 2: Compatibility's cubic under it, the sRGB
  curve under the others). The last line of every shader drawn into the world picture is
  `ALBEDO = to_screen(...)`.
- `res://src/render/shaders/env_haze.gdshaderinc`: the haze, as in the look test, reading the
  global shader values and giving back the hazed colour and `h`.
- `res://src/render/shaders/env_ground_light.gdshaderinc`: the varyings (`v_sun`, `v_world`,
  `v_lit`, `v_base`, `v_tex`, `v_patch`), the shared `fragment()` function (results in `out`
  arguments), the shade patch and the `light()` function of Decision 7, shared by every
  grounded shader so there is one copy. A shader that defines `NO_PATCH` before the include
  (the mover shader, the see-through card) has no patch and sets `v_sun` 0.
- A place's baked manifest (ADR-0001) gives the sun's direction, `shadow_keep`, the haze
  figures (one set of distances and one colour for the place, and the colour of each room that
  has its own), the rooms with their
  layers and openings, and each cell's room extents. The place's loader points the sun and sets
  the global shader values from it, `shadow_keep` among them.
- **Rooms**: `room_at(point: Vector3) -> int`, in the game's render code, from the loaded cells'
  room extents (Decision 12). It returns no room (-1) for a point in no box, and the caller keeps
  the last room it had.
- **The haze colour** (Decision 7): `env_haze.gdshaderinc` takes it from `CUSTOM0.gba`,
  handed on in a varying, on world meshes (written by the bake from each mesh's room, faded over
  `haze_blend` across an opening), and from `instance uniform vec3 haze_colour` on movers,
  figures, travelling parts and cards (`#define` picks which; past `instance_uniform_max`, a
  duplicated material's ordinary `haze_colour` and `fade`). `haze_colour_at(point: Vector3) ->
  Color`, in the game's render code, runs Decision 7's fade formula over the same room boxes,
  opening rectangles and `haze_blend` the bake used, and gives the colour of the floor under
  the point; it and the bake share one piece of code. An opening is a rectangle: centre c, unit
  normal n, unit axes u and v, half-sizes a and b. The game sets a mover's `haze_colour` when the value has changed by more than one step
  in 255, and when a card is made. The haze distance figures stay global.
- **Fight cards**: `spatial_fx_card_add` and `spatial_fx_card_mix`, one shared material for each
  kind of card, every fight card at the same `render_priority` (above water, falls, mist and
  glows), and `instance uniform float fade` (1.0 in the first frame, then down over
  `fx_fade_out`), set by the game on each card's `GeometryInstance3D` each frame, and
  `instance uniform vec3 haze_colour` from `haze_colour_at()`.
- **Time in shaders**: no shader reads the engine's `TIME`. Global uniforms `world_time`,
  `stage_time` and `interface_time`, set each frame by the render bridge from the game's clocks
  (the architecture document, § 6.9), each wrapped modulo a period chosen for its use (a 32-bit
  float loses precision after hours), so a shader that needs a cycle of P seconds reads its
  clock wrapped at a whole multiple of P and stays exact in a long session. The shaders this
  record names:

  | Shader | Animates | Clock |
  |---|---|---|
  | `spatial_env_baked`, `spatial_env_blend`, `spatial_char_mover`, the includes (`screen`, `env_haze`, `env_ground_light`) | No | None |
  | `spatial_env_water`, `spatial_env_fall` (water, falls, mist) | Yes, if they scroll | `world_time` |
  | `spatial_env_cutout`, `spatial_env_sprite` (leaves, ivy) | Yes, if they sway | `world_time` |
  | `spatial_env_sky` | Yes, if clouds drift | `world_time` |
  | `spatial_fx_glow` (a place's glow) | Yes, if it flickers | `world_time` |
  | `spatial_fx_card_add`, `spatial_fx_card_mix` | No: the fade and the position come from the game each frame | None |
  | Anything in a staged moment that runs while the world is held | Yes | `stage_time` |
  | Interface shaders (not this record's) | As their record says | `interface_time` |

  Whether water, leaves, the sky and glows animate at all is 4 Period rendering's and the art
  bible's to say; if they do, it is from these clocks. The lights' own flicker, if any, is the
  game code's strength each frame, not a shader's.
- **Instance uniforms, the cap**: at most `instance_uniform_max` (200, render data) instances
  carrying instance uniforms in the whole scene at once, counted by the game's own code.
  Measured on llvmpipe under Compatibility (joined spike, M5 (5)): 255 instances a scene (past
  that, the default is drawn without a word but an error printed each frame; `buffer_size`
  changes nothing) and 16 instance uniforms a shader. The real card's figures are not known.
  Past the figure, a duplicated material carrying `haze_colour` and `fade` as ordinary values.
- A grounded vertex carries: baked light (vertex colour), the weight of the sun flecks (vertex
  alpha, as in the look test), `s` (`CUSTOM0.r`) and the haze colour (`CUSTOM0.gba`). A plain
  world surface carries the haze colour in `CUSTOM0.gba` too.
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
- **Lights per mesh**: `rendering/limits/opengl/max_lights_per_object` stays 8, the default,
  with `fx_lights_max` + 1 ≤ it; `max_renderable_lights` stays 32 (the defaults, read in the
  light spike, L4). 9 was measured to work (joined spike, M2) and is not set.
- **Light layers**: layers 1 and 20 held back; rooms on 2 to 19. A lit world mesh's `layers` is
  its room's (ADR-0001); a light's `light_cull_mask` is its room's plus every room joined to it
  by an opening within the light's reach; the sun's mask is all layers; the world camera's
  `cull_mask` holds every room layer; a mover's `layers` is the room it stands in (Decision 12).
- **The shade patch**: a global `sampler2D` `mover_feet`, a 16 by 2 `Image.FORMAT_RGBAF` texture
  added once with `global_shader_parameter_add("mover_feet", GLOBAL_VAR_TYPE_SAMPLER2D, ...)`,
  updated each frame with `ImageTexture.update(image)` and read with `texelFetch`. Row 0: feet
  x, y, z and the patch's radius along the facing; row 1: facing x, z, the radius across, the
  strength. A global int `mover_count` (at most 16), a global float `patch_on` and a global float
  `patch_reach_h`. The game code writes the 16 movers nearest the eye. First figures, from the
  spike: radius 0.6 m along by 0.5 m across for a 1.8 m figure, strength 0.85, `patch_reach_h`
  0.5 m. Only movers that cast are written; no shot (Decision 6).
- **Data** ("the render data" elsewhere in this record): `assets/data/render/render_knobs.json`, a JSON table like every data table, loaded
  and checked at Boot by the one data loader (the architecture document, § 8). Its schema, its
  ranges and what happens to a missing or out-of-range value (refuse or clamp, and a missing
  required file stopping play) are the data record's, ADR-0007. First values are owned by 4
  Period rendering when it is written. The ranges below are this record's proposals for that
  schema, not decisions. Every knob this record puts in the file, once:

  | Knob | Start | Proposed range | What it sets |
  |---|---|---|---|
  | `world_lines` | 540 | 360 to 1080 | Height of the world picture (Decision 8) |
  | `msaa` | 4 | 1, 2 or 4 | Multisampling of the world picture (Decision 8) |
  | `shadow_look` | `"c"` | `"c"`, `"d"`, `"e"` | The mover shadow's look (Decision 11). Each look's map size and filter (`c`: 2048, soft high; `d`: 1024, soft low; `e`: 1024, soft high) are listed in the file beside it. For every look: reach 40 m, one split, `shadow_normal_bias` 0, `light_angular_distance` 0, `shadow_blur` 1.0 (0.7 under Mobile and Forward+), `shadow_bias` the engine's own; these are fixed by Decision 11 and the guidelines, not tuned |
  | `shade_patch` | true | true or false | The shade patch on or off; off sets `patch_on` 0 and `mover_count` 0, so the loop reads nothing (Decision 7) |
  | `patch_reach_h` | 0.5 m | 0.1 to 1.0 m | How far above or below the feet the patch reaches (Decision 7) |
  | `haze_blend` | 4 m | 1 to 8 m | Depth of the haze colour's fade behind an opening (Decision 7) |
  | `haze_blend_side` | 4 m | 0.5 m to `haze_blend` | Sideways and upward reach of that fade; lowered if the pale ring round a door reads as a fault (Decision 7) |
  | `haze_fade_edge` | 0.7 m | 0.1 to 0.7 m, and never above what the triangle bound allows for the current `haze_blend_side` | Longest edge the bake leaves beside or above an opening within its fade (Decision 7) |
  | `instance_uniform_max` | 200 | 0 to the cap measured on the reference machine | Instances carrying instance uniforms at once; past it, a duplicated material (Decision 7) |
  | `room_light_reach_max` | none yet: set when 11 Spells and schools gives the party light its reach | no less than every `omni_range` any light may have | The distance the bake colours rooms with; the light code asserts every `omni_range` is at most it (Decision 12) |
  | `room_overlap_warn` | 0.5 cubic metres | 0 and up | Overlap of two rooms' boxes above which the bake warns (Decision 12) |

  The patch's radius (0.6 m along, 0.5 m across) and strength (0.85) are first figures for a
  1.8 m figure, written per mover by the game code; whose data holds them for each kind of mover
  is not decided here. `sun_share_edge` (0.5 m to start, Decision 7) is a bake figure, and goes
  where ADR-0001 keeps the bake's figures. These knobs are read by this record and owned by
  Combat presentation's own knobs file, not this one: `fx_lights_max` (6, safe range 0 to 7),
  `shadow_min` (0.15 m), `fx_fade_out` (0.12 s, 0 to 0.3 s), and the light figures
  (`light_reach`, `light_colour`, `light_strength`, `light_rise`, `light_fade`,
  `light_dim_share`). Fixed, not knobs: `omni_attenuation` 1.0, `dyn_gain` 1.0, 16 movers in the
  patch list. The shadow map's size and filter are set at run time from `shadow_look`, through
  `RenderingServer.directional_shadow_atlas_set_size` and
  `directional_soft_shadow_filter_set_quality`; the map size gave the same edge set that way as
  by the project setting (shadow spike, `s1`). The first form's estimate of a 2 cm texel at
  4096 was wrong: the hard filter's edge is 3.7 cm at 4096 and scales with the texel, so a
  texel there is nearer 3 to 4 cm (an inference from the measured widths); at 2048, twice that.

### Implementation Guidelines

Colour and the renderer

- A shader drawn into the world picture must never use `source_color` on a colour, and must
  never write `ALBEDO` without `to_screen()`. That includes figures, movers and effects.
- A shader that turns a display value into a share that scales light a dynamic light adds
  (`v_tex`, and any other such share) must use `engine_light()`, never `to_light()`. The sun's
  split into `v_lit` and `v_base` is exempt: it must use `to_light()`, as measured. Using
  `engine_light()` there changes the picture by at most 1 in 255 (181 of 518 400 pixels under
  haze, none with no haze; joined spike, M1), so the exemption keeps the measured form, not a
  different look.
- A shader must never test the renderer anywhere but inside `screen.gdshaderinc`, and there
  only with `#if`.
- A world material must be a `ShaderMaterial` on one of the project's shaders. A
  `StandardMaterial3D` must never be used in the world picture.

Light and shadow

- A cell's mesh and a baked-style part's mesh must never cast a shadow; a mover-style part's
  mesh must cast it (Decision 6). A grounded shader must switch ambient light and
  highlights off (`ambient_light_disabled`, `specular_disabled`) and must take its light only
  through the shared `light()` function.
- The bake and the haze must be added in the sun's call of `light()`, never through `EMISSION`.
  The shade patch must be applied in `light()`, never on `ALBEDO`.
- A shader must never use `render_mode vertex_lighting`: the engine then skips `light()`.
- A shader must never read `TIME`. An animated shader must take its time from `world_time` (in
  the world), `stage_time` (a staged moment while the world is held) or `interface_time` (the
  interface), wrapped modulo a period that is a whole multiple of its own cycle, so that it stops
  and slows with its clock and stays precise in a long session.
- A scene must never hold a `SpotLight3D`, a second `DirectionalLight3D`, an `OmniLight3D` that
  the light code did not make for a carrier or for the party's light, or a `WorldEnvironment`
  that sets fog, glow, ambient light or tone mapping, unless a later record allows it.
- An `OmniLight3D` must have its shadow off, `omni_attenuation` 1.0, `omni_range` from
  `light_reach` and its strength from the game each frame; it must be hidden at strength 0.
  The light code must assert that every `omni_range` it sets is at most `room_light_reach_max`.
  No more than `fx_lights_max` + 1 may be visible at once (those carried by looks, and 1 the
  party carries), and that sum must never be above `max_lights_per_object` (8). The game's own
  count is the only guard; code must never rely on what the engine does past its limit.
- Every light's `light_cull_mask`, and every mover's `layers`, must be set from the room it is
  in, found with `room_at()`. A light's mask must hold its room and every room joined to it by
  an opening within its reach, updated as it moves; a joined room must never be dropped from the
  mask while its opening is within reach and its door open.
- The mover shader must set `v_sun` to 0 and compile the shade patch out. Its
  `shadow_normal_bias` 0 was judged free of acne only because figures take no sun shadow; if
  the record on a figure's light (asks of ADR-0001, row 10) lets figures take shadows, acne must
  be checked again.
- A shot, a thrown or a dropped thing must cast only if its smallest width (the least extent of
  its mesh's box in its own axes) is at least `shadow_min`; no shot is written to `mover_feet`.
- The place's sun must take its direction from the manifest and must be present, with its
  shadow on, in every place. Its shadow settings must come from data, and changing the look
  must stay one line (`shadow_look`).
- `shadow_normal_bias` must be 0 with the coarse map (at 1, the default, the shadow shrinks by
  12.9 cm all round at 1024; shadow spike, `s1`); no acne was seen at 0, since world meshes cast
  nothing. `light_angular_distance` must stay 0 (it acts three different ways in the three
  renderers). Two or more splits must not be used.
- Do not count on `shadow_blur` or `shadow_bias` to change the edge under Compatibility: they
  do nothing there. They do act under Mobile and Forward+.
- `shadow_keep` must be named for what it is, a share of light. A surface that keeps 0.30 to
  0.36 of its light shows about 0.56 of its display value (Decision 7).
- The world camera must be a perspective camera. An orthographic view that needs the sun's
  shadow (a map picture, a test) must be checked first: the shadow came out striped under one.
- The shade patch's loop is the one place a shader may read a texture inside a loop. It must
  stop at `mover_count`, and it must read nothing when `shade_patch` is off.
- A sprite quad that takes light must be wound with its front face toward the eye.

Haze and the sky

- Every shader drawn into the world picture, the sky's excepted, must apply `env_haze`.
  Creature roster's `read_range` rests on a creature sinking into the same air as the ground it
  stands on. A surface that adds light (an added card, a glow) must apply it as a multiply by
  (1 − h), never as a mix toward the haze colour. A see-through card must mix its colour toward
  the haze and keep its see-through value.
- A dark place, or a covered part of a place, must have its own dark haze colour from the place
  data (Decision 7).
- The haze colour must come from the surface's room, never from the room the eye is in. A world
  mesh takes it per vertex from the bake (`CUSTOM0.gba`); a world mesh must never carry a haze
  colour as an instance uniform. A mover, a figure or a card takes it from `haze_colour_at()`,
  set when it has changed by more than one step in 255. Nothing may switch a haze colour when
  the eye moves.
- `haze_colour_at()` and the bake must read one piece of code or one table.
- No MultiMesh of movers may need two haze colours: an instance uniform holds one value for the
  whole MultiMesh. A MultiMesh of lit world things takes its colour per vertex.
- No more than `instance_uniform_max` instances may carry instance uniforms at once. The game
  code counts them over every shader drawn in the world viewport, add-ons included; past the
  figure a new mover or card gets its own duplicated material carrying `haze_colour` and `fade`
  as ordinary material values, and a debug build warns, naming the caller.
- The bake and `haze_colour_at()` must run Decision 7's fade formula from the same code, and the
  bake must make the cuts and keep the edge rule (`haze_fade_edge`) it names.
- A part that travels between rooms must be declared so by the place script, and must take its
  haze colour from `haze_colour_at()` like a mover, never a baked one.
- The haze distance figures must be global shader values, added before any world shader loads
  and set by the place's loader. A material must never carry its own copy. The haze colour on a
  mover or a card as an `instance uniform` does not break this: an instance uniform is set on
  the instance, not held in a material.
- The camera's clear colour must be the place's far haze colour.

Blended and cut-out surfaces

- A blended surface must follow Decision 10: plain (a see-through fight card excepted),
  `blend_mix` or `blend_add`, `depth_draw_never`, and its place in the fixed order.
- Every fight card must use the one fight-card `render_priority`. Its fade must be the
  `instance uniform` on its kind's shared material; fight cards must not be drawn as a
  MultiMesh or as particles.
- A burst's cards should be spread in distance from the eye, so that two cards do not sit at
  nearly the same distance and swap as the eye moves. Starting figure: at least 0.1 m apart in
  distance. This is a starting guess from one measurement (a pair 3 cm apart swapped with a
  jump of 65 in 255, joined spike, M3 (a)); no spread was measured to be safe. It is settled
  with the first real effect, by eye.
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
  art bible forbids or this game does not use, and the eight lights at most the game needs fit
  under Compatibility's limit. Expected, not measured and not in the pinned reference, which says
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

### Alternative 9: Cutting lit meshes into 8 m pieces to keep lights from being left out

- **Description**: The second form's guard. Each lit world mesh is cut into pieces no larger
  than 8 m, so that the engine's limit of 8 lights a mesh is met piece by piece.
- **Pros**: With small lights spread thinly every light was drawn, up to the cap of 32 (light
  spike, L4: range 2.4 m on a 6 m grid).
- **Cons**: Fight lights gather round the party, so one piece is touched by all of them at once.
  With nine lights, each 8 m piece still left one out, and a pool was cut along the border
  between pieces (joined spike, M2). It also costs draw calls: 30 for 1 on the light spike's
  48 by 40 m floor.
- **Estimated Effort**: A bake step.
- **Rejection Reason**: It guards nothing. The game's own count does (Decision 4).

### Alternative 10: Fight cards in a MultiMesh or as particles

- **Description**: Draw a burst's cards as one MultiMesh, or as engine particles, with each
  card's fade in its instance colour.
- **Pros**: One draw call for a burst (a MultiMesh: 1 against 60, the engine's counter).
- **Cons**: A MultiMesh draws its instances in list order, not back to front: a far dark card
  drew over a near pale one, 129 in 255 off. It also sorts as one object against other cards
  (joined spike, M3 (d)). Particles are expected to share that limit (inferred, not run).
- **Estimated Effort**: About the same as one card a node.
- **Rejection Reason**: See-through and added cards must be sorted together (Decision 10).

## Consequences

### Positive

- The pictures the owner has judged are the pictures the game draws, with the lights and the
  wide shadows the owner asked for.
- The game uses the renderer the pinned reference names for the widest range of machines.
- A torch and the lights of spells and shots light the stone's own colour on near walls and
  floors, run down a corridor and over figures and cards (light spike, L2, pictures 01 and 02).
- Mover shadows are wide and soft, and the look can be changed by one line of data.
- Still very little of the renderer is in play: one sun, at most eight lights without shadows,
  no environment effects.
- Fight effects blend into the picture: smoke sits in the place's light and takes the torch,
  fire fades into distant haze without turning grey, and mixed bursts draw in the right order
  (joined spike, M3, pictures 03 to 06).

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
- **The shadow is lighter under haze than "shadow, then haze".** By 8 to 10 in 255 at haze
  shares 0.17 to 0.56 (Decision 7). Accepted.
- **Dark places need their own haze colour.** Under a bright haze colour a dark covered part
  loses its shade patch almost wholly (0.84 kept at the feet against about 0.41). Every
  dungeon and covered part is given a dark haze colour, held by its room and baked per vertex,
  fading over 4 m across an opening (Decision 7; asks of ADR-0001, row 9); with it the patch
  keeps 0.38 (joined spike, M5). Its look is judged at a real cave mouth (condition A).
- **One more vertex channel on world meshes** (`CUSTOM0.gba`, the haze colour). Its cost over
  2,000 world meshes is expected small (an inference, not measured).
- **Instance uniforms are scarce.** Under Compatibility on the measured driver only 255
  instances in a scene can hold them, so movers, figures and cards with a fade share a counted
  budget (`instance_uniform_max`, 200); past it each new one gets its own duplicated material,
  which costs no extra draw (M3 (d)).
- **`CUSTOM0` grows to RGBA float**: 16 bytes a vertex against 4 for `s` alone (R float), 12 more
  bytes a vertex than today on grounded and plain
  world meshes (measured by ADR-0001, probe-0001). RGBA half is the first saving to try: 8
  bytes a vertex (measured there); whether it keeps the look is not measured.
- **A light shows through the shared wall of a joined room.** A light lights a room joined to
  its own by an opening anywhere within its reach behind the shared wall, as well as through
  the opening (+30 to +37 in 255 measured). Accepted until `art-director` judges it
  (Validation Criterion 15). A room with no opening to the light stays dark. The art bible
  says so.
- **Rooms become part of every place.** The bake must know rooms, openings and room extents,
  colour the rooms into 18 layers, and the game must set each light's and each mover's layers
  as they move. A place that needs more than 18 layers fails its bake until a lower reach is
  set for it, its rooms are merged, or it is split (Decision 12).
- **The light count has no safety net.** If the game ever lets a ninth light live with the limit
  at 8, one light is silently left out, and pops in when another ends (Decision 4). The count
  in the game code, and Validation Criterion 13, are the only guard.
- **Fight cards cost one draw call each** (60 for 60 cards, the engine's counter), and a lit
  see-through card runs the light loop on its pixels. Neither is measured on a real card.
- **Plain surfaces take no light.** A shot over water does not light the water's surface; a
  plain glow does not brighten under a torch. That is fitting for water and glows (light spike,
  L3), and it is the reason sprays of leaves became grounded.
- A figure can only be lit from baked data and from the dynamic lights: there is no ambient
  light. The bake must give figures something to read (a grid of light samples, or the light of
  the nearest ground). That choice is not made here; it is made in ADR-0001's revision or a
  record of its own before Milestone 3, and whether a figure takes other movers' shadows is
  decided with it (asks of ADR-0001, row 10). See-through fight cards wait on the same choice.
- The shade patch costs up to 32 texture reads on every grounded pixel with 16 movers, whatever
  `s` is. Not measured on a real card; it can be switched off.
- Expected: Compatibility's picture has 8 bits a colour, so a very smooth, wide haze could show
  steps (Verification Required, 6). The look test's skies are photographs, whose grain hides it.
- Expected: Compatibility is not where the engine's new work goes first.
- Grounded surfaces are shaded and take up to eight lights, which costs more than unshaded. By
  how much is not measured.
- Under Compatibility the shadowed sun is an extra pass over every grounded mesh, indoors too,
  so the world is drawn about twice (worked out from the light spike's `probe6`, not measured).
  Once lights are tuned by eye this choice is in every tuned value (Decision 4).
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
  both measured only on llvmpipe. Both are expected to be the engine's own behaviour rather
  than the driver's, so this risk is thought low; that is an inference, and the pinned
  reference does not cover it. The real-card risk is cost and precision. *Mitigation*:
  Validation Criterion 17 on a real card, with the first build; it does not hold up
  acceptance. The shared include is the one place to change.
- **Seven or eight lights cost too much per pixel on old built-in graphics.** Not measurable on
  software drivers. *Mitigation*: `fx_lights_max` is data (0 to 7) and the game must read the
  same at 0 (Combat presentation, AC-88).
- **The owner rejects the look on sight.** The owner has rejected looks on sight before (ruling
  R79 lists three). The look decisions here rest on capsules, plates and plain cards.
  *Mitigation*: acceptance waits for the owner to see one real creature with its shadow, a
  spell's light and a hit effect (Status).
- **The light count is broken in code.** A ninth light is left out without a word. *Mitigation*:
  the count is enforced where lights are made, and Validation Criterion 13 checks it.
- **The shade patch costs too much.** *Mitigation*: `shade_patch` off; then a plain uniform
  array set on each grounded material (not tried), or fewer movers.
- **The sun's shadow pass indoors is paid for nothing.** Kept on so lights look the same
  everywhere. *Mitigation*: if Verification Required 1 shows it matters, the sun's shadow is
  switched off where no sun reaches and every light there is tuned again (Compatibility then
  adds them as light: 34.5 against 43.2 in 255 on the floor 3 m ahead, light spike, L7). That
  is a change of look the owner sees, and it is hard to make once lights are tuned, so its cost
  is measured on a real card before Milestone 3 tunes any light (Verification Required 12).
- **Eighteen layers are not enough.** *Mitigation*: the bake fails and reports it; rooms are
  merged or the place split. Validation Criterion 14 tries the largest place early.
- **A joined room's leak through the shared wall, or the hard cut-off at its far door, looks
  wrong in a real place.** *Mitigation*: judged by eye with the doorway test (Validation
  Criterion 15); if it does, rooms are cut so that a shared wall lies farther from an opening,
  or the owner rules on it.
- **Instance uniforms run out.** Past the driver's cap, instances draw the default without a
  word. *Mitigation*: `instance_uniform_max` counted by the game code; past it a duplicated
  material (M3 (d)); a debug warning naming the caller; the cap measured on the reference
  machine (condition B).
- **A mover and the floor disagree in haze colour at a mouth.** *Mitigation*: `haze_colour_at()`
  and the bake share one piece of code or one table; Validation Criterion 21 (a).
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
| `design/gdd/combat-presentation-and-feedback.md`, rules on bright effects, and `shadow_min` (ruling R80) | No glow, no wash over the picture, no flash of the whole picture; a thing throws a moving shadow only if its smallest width is at least `shadow_min` (0.15 m to start), so an arrow or a bolt throws none | Decision 9; Decision 6 (smallest width, whole movers only) and Decision 11 |
| `design/gdd/combat-presentation-and-feedback.md`, soft effect cards (ruling R79) | Dust, smoke and spray are see-through cards, fire, sparks and magic added light; soft edges that blend into the picture; full strength in the first frame, fading over `fx_fade_out` | Decisions 5 and 10: two card shaders, one `render_priority` with the engine's sort, haze by kind, place light and the torch on see-through cards, the fade as an `instance uniform` (joined spike, M3). How a see-through card gets its baked light waits on asks of ADR-0001, row 10 |
| `design/gdd/combat-presentation-and-feedback.md`, rule 10a and formula 9a; rulings R89 and R91 | A look of fire or magic carries a light with `light_colour`, `light_reach`, `light_strength` and `light_fade`; it follows its carrier, rises over `light_rise`, casts no shadow, lights the world and creatures; at most `fx_lights_max` (6 to start, safe range 0 to 7) at once, so `fx_lights_max` + 1 is never above 8 | Decision 4 (an `OmniLight3D` without shadow; `fx_lights_max` + 1 ≤ `max_lights_per_object`, 8); Decision 5 (what takes the light, figures included); Key Interfaces (the mapping of each figure); Decision 12 (held to its room and the rooms joined to it). The rise and fade are the game code's |
| `design/gdd/combat-presentation-and-feedback.md`, rule 49 | A light is judged with its carrier; dim form at `light_dim_share` of its strength | Key Interfaces: the renderer draws the strength the game hands it, so rule 49's strength reaches the screen unchanged |
| `design/gdd/combat-presentation-and-feedback.md`, AC-86 to AC-89 | One light at the burst's centre, the look's colour and reach, no shadow; never more than `fx_lights_max` above 0; the game reads the same at 0; strengths each frame | Decision 4 and Key Interfaces make each checkable from the lights drawn: one `OmniLight3D` a carrier, `shadow_enabled` false, `light_energy` = `light_now`, hidden at 0. AC-88's picture with and without the light is drawn by this path |
| 11 Spells and schools (not written) | The light the party carries (a torch spell): always drawn, outside `fx_lights_max`, lit and put out over no less than `light_rise` (rulings R77 and R78) | Decision 4: the one light outside `fx_lights_max`, drawn as any other, with no shadow; its figures are that system's. Its `omni_range` counts toward R, the room-layer distance (Decision 12) |
| `design/gdd/creature-roster-and-threat-reading.md`, `read_range` | A creature is read at a distance through the place's air | Decision 9: figures take the same haze as the ground |
| 4 Period rendering | Not written yet; settles what moving lights the picture affords (ruling R77) | This record fixes its machinery and its limit (`fx_lights_max` + 1 at once, never above 8 a mesh); its document tunes the figures |

## Performance Implications

- **CPU**: One sun and at most eight lights, each with a cull mask set as it moves, from
  `room_at()` (0.14 to 0.74 us a lookup, timed in GDScript on the agents' container's processor,
  joined spike, M4: a sign that it is small, not a budget figure).
  Draw calls are set by how places are cut (ADR-0001's cells, one room a mesh; piece size is the
  loading decision's), by the number of movers, and by fight cards, one draw call each (60 for
  60). For lights without shadows the engine's counter shows no extra draw, in all three
  renderers (light spike, L4); the same counter misses the shadowed sun's pass, so this is the
  counter's word, not a proof. The game code writes the 16 movers nearest the eye into a 16 by
  2 texture each frame. None of this is measured as time on a real machine.
- **GPU**: Under Compatibility the shadowed sun is an extra pass over each mesh it touches
  (proved by sums, not shown by the engine's counter: light spike, `probe6`), indoors as well.
  Per pixel, up to eight lights in the light function and, with the patch on, up to 32 texture
  reads; a see-through fight card runs the light loop on its own pixels too. None of this is
  measured.
- **Memory**: One shadow map of 2048 by 2048 (a quarter of the first form's 4096). A 16 by 2
  float texture. No light maps, no environment buffers. The world picture is 960 by 540 with
  four samples. One more float channel on grounded vertices.
- **Load Time**: A warm-up draw of each material behind the loading screen, with 0 to 8 lights,
  and of each fight card's material.
- **Network**: None.

## Migration Plan

There is no production code to move. The look test's shaders and the three spikes' shaders are
prototypes and are written again to production standard in `src/render/shaders/`, with
`to_screen()`, `engine_light()` and the shared light function from the start; none of the
prototypes' files is copied in.

**Rollback plan**: set the renderer to Mobile (or Forward+) in the project settings, set
`shadow_blur` to 0.7, and set the strength of each light and each additive effect again by eye.
The shaders do not change. If a renderer other than Compatibility becomes the shipped one, this
record is superseded by a new one that says why.

## Validation Criteria

**Conditions of acceptance** (also in Status). Neither is met yet.

- **A. The owner's look.** The smallest test that can show it, set up by `art-director` from the
  technical director's review of the second form:
  - *Where*: the light spike's corridor, joined to a patch of sunlit ground.
  - *The creature*: one real creature from the roster at blockout quality, not a capsule. It
    walks, makes one warning move and strikes. Its look C shadow shows in sun and its patch in
    shade.
  - *The spell and the hit*: the party casts `kindle`. Its burst carries the design's first
    light (orange, reach 6 m, strength 1.0, rise 0.1 s, fade 0.3 s) and hits the creature with
    one added card of fire and one see-through card of dust, at full strength in the first
    frame and fading over 0.12 s.
  - *The torch*: on, in the dark part, which has its own dark haze colour from its room.
  - *The mouth*: one view from the dark part out to the sunlit ground and one from the ground
    in, so that a dark-hazed part is seen meeting a day-hazed one across the 4 m fade, with the
    creature walking through it (Decision 7; measured on llvmpipe without art, not with it).
  - *The door in a long wall*: a door in the middle of a long wall of a wide dark room, seen from
    20 m inside, for the pale ring the fade lays round the door on the inner wall.
    `art-director` judges whether it reads as lit air or as a fault (Decision 7, designed, not
    measured; worked out at about 55 in 255 paler at the frame). If a fault, `haze_blend_side`
    is lowered in the render data.
  - *What the owner sees*: a short clip at 960 by 540, smoothed up, and four stills. They answer
    one question: is this the look? A "no" reopens the decisions it names. This is the
    roadmap's Milestone 1.
- **B. Must be measured on a real graphics card before acceptance.** The joined spike ran each
  of these on llvmpipe; each is run again on one real graphics card under Compatibility, with
  the figures written into Last Verified:
  1. the production include, with the light function, the shade patch and look C together: the
     `l1` yardstick, `s6` (a), (b) and (c), and Criterion 16 (b);
  2. a light carried through a doorway, the leak through the shared wall of a joined room, and
     the cut-off at the joined room's far door (Criterion 15);
  3. an added and a see-through card under the torch and in haze, and overlapping (Criterion
     19);
  4. nine lights on one mesh with `max_lights_per_object` 8 (one is left out) and with the game's
     count held to 8 (none is) (Criterion 13);
  5. the costs, which only a real card can tell: Verification Required 1 with eight lights on;
     Criterion 16 (a), the shade patch on and off; Verification Required 12, the sun's shadow
     pass indoors;
  6. the cap on instances carrying instance uniforms under Compatibility, on the reference
     machine (255 on llvmpipe, joined spike M5 (5)); if it is lower than 200,
     `instance_uniform_max` follows it.

What has and has not been measured is listed once, in Last Verified.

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
   changes 0 pixels; on open ground, with no haze, a broad caster's shadow leaves `shadow_keep`
   of the light within 0.02, and so does the shadow under the first real creature's body (it
   missed under a 0.24 m body in the joined spike, M1); at a roof's edge the band that leaks is
   no wider than `sun_share_edge`.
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
13. **No light dropped.** (a) In code: a test asks the light code for `fx_lights_max` + 2 lights
    at `fx_lights_max` 7 and finds no more than 8 alive, the party's light among them. (b) With
    `fx_lights_max` + 1 lights on and the eye walking through the gorge and the first dungeon,
    every light whose spot is in view is drawn in every frame: its spot is 8 in 255 brighter
    than with it off. Eight lights all drawn on one mesh was measured on llvmpipe in the light
    spike (L4) and in the joined spike's M2 case where a drawn light ended and eight remained;
    not in a real place.
14. **Rooms hold their lights.** In the first place with rooms, a light changes 0 pixels on the
    floor of a room it has no opening to within its reach (light spike, L5; joined spike, M4:
    0 in room C); and the bake of the largest place in the plan (the keep, or the largest
    dungeon) uses 18 room layers or fewer. Not measured in a real place.
15. **A light crosses a doorway.** A shot flying from one room into a joined one: no floor
    changes between frames by more than the shot's own motion (joined spike, M4: 0.7 in 255 at
    most); the leak through the shared wall and the cut-off at the joined room's far door are
    shown to `art-director`, who says whether they look fitting. Measured on llvmpipe, without a
    room beyond the joined one; to be run in the first place with rooms.
16. **The shade patch.** (a) Its cost: on a real graphics card, the gorge walk with 16 movers in
    view, with `shade_patch` on and off; the difference in frame time is written into Last
    Verified, and the patch stays on only if the performance ADR's budget allows it. (b) In this
    form's light function, with no haze: a 1.8 m figure in shade with strength 0.85 keeps 0.41 of
    the light (red) 0.15 m before its feet within 0.03, and 1.000 at 0.60 m; 0 pixels changed
    where `s` is 1. Measured on llvmpipe (joined spike, M1: 0.403 and 1.000; 0 of 133 072).
    (c) Under the place's own haze colour in a dark covered part, the patch is shown to
    `art-director` and judged by eye. Measured as a figure on llvmpipe (joined spike, M5 (3):
    0.379, 0.381, 0.453 kept against 0.419, 0.433, 0.377 with no haze); not judged by eye.
17. **Compatibility on a real card.** Run with the first build; acceptance does not wait for
    it. On a real graphics card under Compatibility: the light
    spike's `probe5` (`ALBEDO` 0.10 shows 22, 0.05 shows 7) and `probe6` (with the sun's shadow
    on, a sun adding 0.1 and an omni adding 0.1 show 178, the sum of display values) give the
    same figures within 2 in 255. If not, the shared include is changed and the picture test's
    pictures are kept again from that card.
18. **Dark places, by eye.** The first dark corridor's textures, bake and dark haze colour are
    shown to the owner in the engine, with and without the torch, and judged there.
19. **Fight cards.** (a) Order: smoke, fire, smoke on one line from the eye draw as back to front
    within 2 in 255 (joined spike, M3 (a): exact). (b) Haze: an added card at h 0.5 is within 2
    of the card in clear air with the haze over it, and so is a see-through card (M3 (b): 1.0 and
    0.2). (c) Light: a see-through card in a dark part brightens under the torch and does not
    glow without it (M3 (c): 48 to 101; 48 with the torch off). (d) Fade: 60 cards with fades
    from 0 to 1 draw within 2 in 255 of a material per card (M3 (d): 59 of 60). Measured on
    llvmpipe; kept as tests.
20. **Packing and normals.** A grounded mesh packed with the flags ADR-0001 chooses draws the
    picture test's views as the unpacked mesh does, with `CUSTOM0` (RGBA float: `s` and the
    haze colour) and the normals in place, and the dynamic lights, the patch and the haze colour
    at a cave mouth unchanged; if RGBA half is tried, the same test decides it (asks of ADR-0001,
    rows 8 and 9). Not measured.
21. **Haze colour by room.** (a) A figure standing at five points across a cave mouth (outside,
    the opening, and 1, 2 and 4 m inside) matches the floor under it, by its haze colour, within
    2 in 255, so `haze_colour_at()` and the bake agree. (b) In the cave, under the dark colour,
    the patch keeps 0.41 within 0.05 0.15 m before the feet (M5 (3): 0.379, 0.381). (c) With
    `instance_uniform_max` + 1 see-through cards in a dark room, the card past the cap draws
    with the right haze colour and fade (on its duplicated material) within 2 in 255 of one
    under the cap, and a debug build warns. (d) A headless unit test, needing no picture, in
    `tests/unit/render/`: the bake's interpolated value on its cut triangles matches
    `haze_colour_at()` within 2 in 255 on a floor beside a door at x = 0.5, 1.5 and 3 m, and at
    one wall corner (x = y = 1 m); and, at one point where two openings' reaches overlap, beyond
    the bend where the sum of w passes 1, within 4 in 255. Measured on llvmpipe: (b) only, in
    one scene; (a), (c) and (d) not run. (e) ADR-0001's bake test of every grounded
    triangle's room against `room_at()` passes on every place, and a fixture with a floor built
    under the wrong room fails the bake. Not run.

22. **No engine time.** A grep of the project's `*.gdshader` and `*.gdshaderinc` files for the
    word `TIME` finds nothing (the architecture's CI grep, a word match). With the world held
    (Game flow's pause), the first animated world surface (water, or else leaves) is drawn the
    same in two frames 0.5 s apart, to 0 in 255. Not run: no production shader exists.
23. **The render data.** `assets/data/render/render_knobs.json` loads through the data loader
    at Boot and passes its schema (ADR-0007); a value out of range is handled as ADR-0007 says,
    and the `ValidationReport` lists it. Not run.
24. **Rooms sharing layers.** (a) Decision 12's street, 20 one-room houses each with a door to
    the open air, R = 10 m: the bake reports the count, 4, and with a light in the open air 1 m
    from house 0's door, the floor of house 3, which shares house 0's layer, changes by 0
    pixels. (b) A fixture that must fail: 19 rooms 2 m across in a block of 5 by 4 (one place
    empty), with R = 10 m and S = 0.5 m, so every pair is within R + S (7.2 m at most): the bake reports 19 and fails the place.
    Worked out, not run.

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
edge crawls by a measured amount).

`technical-director` reviewed the second form on 2026-12-12: concerns; six blocking findings and
ten advisory. The joined-look spike (`prototypes/joined-look-spike/`) then measured B1 to B5 on
llvmpipe. What the third form does with each:

| Finding | What was done | Where |
|---|---|---|
| B1 The light count and the 8 m pieces | Rule stated: `fx_lights_max` + 1 ≤ `max_lights_per_object`, kept at 8, with `fx_lights_max` 0 to 7 (R89, R91). The game's own count is the guard. What the engine does past its limit is written as measured, so nobody leans on it. 9 measured to work, kept as headroom, not set. 8 m pieces removed as a guard; piece size handed to the loading decision; the asks row dropped and the rows renumbered | Decision 4; asks of ADR-0001; Key Interfaces; Implementation Guidelines; Alternative 9; Consequences; Risks; Validation Criterion 13 |
| B2 The production function never run | Run by the joined spike (M1) and Decision 1 reworded to what was measured. The "shadow, then haze" sentence corrected: under haze the shadow is 8 to 10 in 255 lighter (a 4 m slab, M1 (5)), accepted; the patch under haze was measured only in a dark covered part under the day's haze, where it nearly vanishes (0.84 kept). `s6` (c) shown to depend on the figure. A dark or covered place needs a dark haze colour: new asks row 9, a Consequence, a guideline | Decisions 1 and 7; asks row 9; Consequences; Validation Criteria 4 and 16 |
| B3 `to_light` against `engine_light` | `v_lit` and `v_base` keep `to_light()`, as measured; the guideline narrowed to `v_tex` and any share that scales a dynamic light's light; the split exempt, with the measured difference (at most 1 in 255) | Decisions 2 and 7; Implementation Guidelines |
| B4 R79's fight cards | Two card shaders added to Decision 5's table. One `render_priority` for all fight cards above water, falls, mist and glows, sorted by the engine; it sorts by distance from the eye, so a burst's cards are spread in distance (a starting figure, to settle with the first real effect). Added cards x (1 − h) and unlit; see-through cards lit through the shared function, colour mixed toward the haze, see-through value kept. Fade an `instance uniform`; not a MultiMesh | Decisions 5, 9 and 10; Key Interfaces; Implementation Guidelines; Alternative 10; Validation Criterion 19 |
| B5 Rooms and layers | Room extents per cell in the bake; `room_at(point) -> int`. A light's mask: its room and every room joined to it by an opening within its reach (measured: no pop). The leak through a joined room's shared wall stated as a known limit, accepted until the art director judges it (second pass, N3); the cut-off at the far door and a shutting door stated as not measured. The layer-sharing rule uses R, the largest range of any light, the party's included, from data, with every door counted open. Art bible line softened to match | Decision 12; asks rows 3 and 4; Key Interfaces; Consequences; Risks; Validation Criteria 14 and 15; `design/art/art-bible.md`, "Only movers move the shadows" |
| B6 Nothing shown to the owner | Two conditions of acceptance: the owner's look at one real creature (Milestone 1), and the measured list run on a real card. Both stated as not met | Status; Validation Criteria, conditions A and B |
| A1 R80 | Smallest width against `shadow_min`, defined as the least extent of the mesh's box in its own axes; whole movers only; no shot in the patch list | Decision 6; Key Interfaces; Implementation Guidelines; GDD Requirements |
| A2 The sun's shadow indoors | Its cost to be confirmed on a real card before Milestone 3 tunes lights; switching it is a look change the owner sees | Decision 4; Verification Required 12; Consequences; Risks |
| A3 Compatibility on a real card | VC17 kept, run with the first build, not held for acceptance; the risk reworded | Risks; Validation Criterion 17 |
| A4 Normals and packing | New asks row 8 and Validation Criterion 20 | Asks of ADR-0001; Validation Criteria |
| A5 Render layers | Layers 1 and 20 held back; rooms on 2 to 19 (18); the camera's mask stated | Decision 12; Key Interfaces; asks row 3; Risks |
| A6 The mover shader's own settings | `v_sun` 0 and the patch compiled out; acne to be checked again if figures take shadows | Decision 5; Key Interfaces; Implementation Guidelines |
| A7 "One draw" | Reworded as the engine's counter's word | Performance Implications |
| A8 The not-measured list | Made the one complete list; Validation Criteria points to it | Last Verified |
| A9 The figure's light | Pending asks row 10, due before Milestone 3; see-through cards wait on it too | Asks of ADR-0001; Consequences |
| A10 Small errors | One figure (about 0.56) in both places; the Risks line cites VC17 only; "at no cost" now "no extra draw on llvmpipe"; look E measured only if the owner asks | Decision 7; Implementation Guidelines; Risks; Decisions 11 and 12 |

**Third form, second pass.** `technical-director` reviewed the third form on 2026-12-12:
concerns; two blocking findings (N1, N2) and seven advisory (N3 to N9). What changed:

| Finding | What was done | Where |
|---|---|---|
| N1 "The shadow and the patch are 8 to 10 lighter under haze" | The 8 to 10 is the slab's shadow only (M1 (5)). The patch under haze was measured only in a dark covered part under the day's haze, where it nearly vanishes (0.84 kept against 0.41 with no haze), and not against "shadow, then haze" | Decision 1; Decision 7, "What the function does"; this record's B2 row |
| N2 A haze colour for each covered part could not be built | (Superseded by the per-vertex colour after M5, below.) Decided: the haze colour belongs to the surface's room, not to the eye's place. The distance figures stay global; the colour is an `instance uniform`, written by the bake on each built part from its room, and set by the game's code on movers, figures and cards from `room_at()` when they change room. An instance uniform is not a material's copy. NOT MEASURED; added to the owner's look test (a cave mouth); fallback: one colour a place, and a covered part that needs its own becomes a place | Decisions 7 and 9; asks row 9; Key Interfaces; Implementation Guidelines; Consequences; Last Verified; Validation Criteria, condition A |
| N3 The leak described too narrowly, with the wrong reason | "Anywhere within its reach behind the shared wall"; accepted until `art-director` judges it (Criterion 15), not by the owner's ruling. The art bible sentence corrected the same way | Decision 12; Consequences; `design/art/art-bible.md` |
| N4 R needs one named figure | `room_light_reach_max` in the render data; the bake colours rooms with it; the light code asserts every `omni_range` is at most it | Decision 12; asks row 3; Key Interfaces, Data; Implementation Guidelines |
| N5 How rooms and boxes are made | One rule: a triangle belongs to the room it is built under; a wall between two rooms is built once from each side. The place script declares each room's boxes; where two rooms' boxes overlap `room_at` returns the room declared first, and the bake warns of overlaps over `room_overlap_warn` (0.5 cubic metres, added after the second pass) | Decision 12; asks rows 3 and 4 |
| N6 Criterion 13 (b) cited the wrong run | Now cites light spike L4 and M2's case where a drawn light ended and eight remained | Validation Criterion 13 |
| N7 Condition B left out the costs | Item 5 added: Verification Required 1 with eight lights, Criterion 16 (a), Verification Required 12 | Validation Criteria, condition B |
| N8 Fight cards over water and mist | Stated as a known limit; `art-director` judges it with the first waterfall or mist a fight can happen behind | Decision 10 |
| N9 Stale words | "Two spikes" and "the two spikes' shaders" now name three | Context; Migration Plan |

Second pass, technical director: READY (fit to stay Proposed), 2026-12-12; N1 to N9 closed; P1 to P3 applied (superseded by the per-vertex colour after M5, below). P1: "built part" became "every lit world mesh, plain surface and part", and the haze colour is saved in the cell scene as the instance's own shader parameter. P2: the step at a room boundary, a mover's one-frame change, splitting geometry at the boundary, and the first remedy (the boundary a few metres inside the mouth) were stated in Decision 7 and asks row 9. The remedy was then measured and rejected (joined spike, M5: 58 against 62 in 255), and the split is no longer needed (below). P3: no MultiMesh or merged mesh spans two rooms with different haze colours (Implementation Guidelines). N5's overlap volume is named `room_overlap_warn`, 0.5 cubic metres, in the render data.

Haze by room measured (joined spike M5), 2026-12-12: mechanism changed from an instance uniform
on every world mesh to a baked per-vertex colour; movers and cards keep the instance uniform
under a counted cap. In detail: world meshes carry the colour in `CUSTOM0.gba`, faded over
`haze_blend` (4 m) on the darker room's side of an opening; movers, figures and cards take it
from `haze_colour_at()`, which shares the bake's room data; `instance_uniform_max` (200) guards
the measured cap of 255 instances a scene; the remedy "boundary a few metres inside the mouth"
is withdrawn as measured not to work; the cap on a real card joins condition B; Validation
Criterion 21 added. Where: Decisions 7, 9 and 10; Key Interfaces; Implementation Guidelines;
asks row 9; Consequences; Risks; conditions A and B; Last Verified.

Confirming look after M5, technical director, 2026-12-12: CONCERNS, one blocking (M5-1) and five
advisory. What changed:
- M5-1, the fade's formula: openings are declared rectangles; the fade falls off in depth,
  sideways and upward; several openings summed; the bake's cut rule and `haze_fade_edge`
  (0.75 m then, from a segment bound; set to 0.7 m in the last look, below); measured and designed parts marked; a view of a door in a long
  wall added to condition A; Criterion 21 (d) added. Decision 7; asks row 9; Key Interfaces.
- M5-2: `CUSTOM0` as RGBA float, 12 more bytes a vertex; RGBA half to try; Criterion 20 covers
  it. Decision 7; asks row 9; Consequences.
- M5-3: the mover's 4 m change marked designed, not measured; "measured" now names the patch,
  the seam, the fade on the floor and the instance-uniform cap.
- M5-4: past `instance_uniform_max` a duplicated material, not a refusal; the count covers every
  shader in the world viewport; the 16 KB floor noted; the ask of ADR-0013 in ADR Dependencies;
  Criterion 21 (c) tests the fallback.
- M5-5: a part that travels between rooms takes the instance uniform. Decision 7; asks row 9;
  Implementation Guidelines.
- M5-6: the N2 row and the second-pass line marked superseded.
Not yet reviewed.

Last look after M5-1 to M5-6, 2026-12-12: READY; four advisory notes applied.

Asks of the architecture document (§ 14.1) and of ADR-0001's fourth form, 2026-12-12: the render
data is `assets/data/render/render_knobs.json`, its schema and bad-value rules ADR-0007's, with
every knob listed once in Key Interfaces, Data; no shader reads `TIME`, animated shaders read
wrapped `world_time`, `stage_time` or `interface_time` (Key Interfaces, Implementation
Guidelines, Criteria 22 and 23); the Depends On row says only "None", its explanation moved to
the Ordering Note, so the dependency script no longer reports a cycle; a travelling part takes
the light layer of the room it stands in (rows 5 and 9, Decision 7); the format is
`Mesh.ARRAY_CUSTOM_RGBA_FLOAT` (checked in 4.7.2), 16 bytes a vertex against 4; a part's style
is marked in the place script (Decision 6). L1: the triangle
bound λ x L² / 6, `haze_fade_edge` 0.7 m (0.85 in 255 beside, 1.7 at a corner). L2: Criterion
21 (d) is a headless unit test with fixed points and an overlap point beyond the bend (4 in
255). L3: `haze_blend_side` in the formula and the cut planes (4 m to start), the remedy for
the pale ring as a data change; a point behind the opening's plane takes no fade. L4: the N2
row was already marked superseded in this copy.

From the technical director's review of ADR-0001's fourth form (findings 1, 2, 6, 14, 18),
2026-12-12: Decision 12's sharing rule is now (i) to (iii), what the mask rule implies, with no
room special by name; the second form's P-against-Q test is dropped; a worked street of 20
houses needs 4 layers against 21; a dense town's remedies are stated; M4 stands; Criterion 24
added. An open-air room resolves last in `room_at` and is left out of `room_overlap_warn`;
ADR-0001's bake checks every grounded triangle's room (Criterion 21 (e)). Decision 6 and its
guideline: cell meshes and baked-style parts cast nothing, mover-style parts cast (no
criterion said otherwise). Row 10 names ADR-0014. "Lit" means grounded, and a plain surface
under no room takes the place's haze colour. Not yet reviewed.

Confirming look at ADR-0001 (finding N3), 2026-12-12: the sharing rule's premise, every surface
on Z's layer within `room_box_slack` (S, 0.5 m) of Z's boxes, is stated and rests on ADR-0001's
vertex check; the distances become R + S in (i) and in (ii)'s room test and 2R + S in (ii)'s
opening test, S once because lights stand inside the plain boxes and openings are exact. The
street still needs 4 layers; Criterion 24's figures do not move. Not yet reviewed.

## Related

- `docs/architecture/adr-0001-how-places-are-made.md`: depends on this record and is revised to
  carry what it asks.
- `prototypes/look-test-room/README.md`, findings 7 and 30; `prototypes/mover-shadow-spike/README.md`;
  `prototypes/dynamic-light-spike/README.md`; `prototypes/soft-shadow-spike/README.md`;
  `prototypes/joined-look-spike/README.md`.
- `design/art/art-bible.md`: the two amendments, Section 2 and Section 8's technical view.
- `design/gdd/combat-presentation-and-feedback.md`: rules 10a and 49, formula 9a, AC-86 to AC-89,
  `shadow_min`, `fx_fade_out`.
- `design/gdd/reviews/cross-document-rulings-2026-12-12.md`: rulings R77, R78, R79, R80, R89 and
  R91.
- `production/roadmap.md`, Milestone 1.
