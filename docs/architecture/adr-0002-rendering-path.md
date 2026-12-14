# ADR-0002: The rendering path

## Status

Accepted (2026-12-13)

**Amended 2026-12-14:** light masks now go over a chain of openings, and the rule for when two rooms may share a light layer changes. See `adr-0002-amendment-2026-12-14-light-mask-chain.md`, which supersedes Decision 12's one-step mask and the Known limits line on the far-door cut.

**Amended 2026-12-14 (one air):** every surface at one distance takes the same haze, world picture and far picture alike: the near curve to a 0.60 knee, then an even climb to min(`haze_most`, 0.92) at the haze end the bridge writes as the global `haze_end` (`far_far`, else `view_far`, else the knob), with a fog place marked by `haze_end` 0. One `haze_amount` in `env_haze.gdshaderinc`, twin `HazeFormulas.haze_amount`; it also names `HAZE_FROM_UNIFORM`. See `adr-0002-amendment-2026-12-14-one-air-haze.md`, which supersedes Decision 9's haze curve and its worked example, and the far-form curve of the 2026-12-14 (third) amendment.

**Amended 2026-12-14 (fourth):** Decision 7's sun call reads each corner's `sun_keep` from `CUSTOM1` in the cut only, and "never darker" becomes never below the smaller of `sun_keep` and `shadow_keep` at the point; the shade patch under cover is held to the never-black floor by light, not by a clamp, measured again first. See Amendment 2026-12-14 (fourth) at the end.

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

Two things had to happen before it could be accepted. Both have.

1. **The owner has seen it.** The owner has seen one real creature drawn this way, with its
   warning move, its shadow, a spell's light and a hit effect, and has not rejected it. This is
   the roadmap's Milestone 1. Until then the look of Decisions 4, 7, 10 and 11 rests on stand-ins
   (capsules, plates and plain cards) judged by agents. On 2026-12-13 the owner saw the look
   test's Needlejaw (`prototypes/owners-look-spike/`) and turned it down, verbatim: "The creature looks like shit. Probably have to do a different pipeline for animated characters or creatures."
   The condition is not met. What the owner rejected is the creature itself (its model and
   skin, made by the figure route of ADR-0014); a new route for creatures is being tried, and
   this condition is met only by a creature from it that the owner does not turn down.
   On 2026-12-13 the owner picked skin B of the new route's moody pass
   (`prototypes/creature-route-spike/shots/for_owner_moody.jpg`, model `needlejaw_c2_moody_b.glb`)
   after liking its stepped animation. The condition is still open: the owner has not yet seen
   that creature with its warning move, its shadow, a spell's light and a hit effect together.
   On 2026-12-13 the owner saw that clip (`prototypes/creature-route-spike/shots/for_owner_skin_b_clip.mp4`)
   and turned it down, verbatim: "no animation is too stuttery". The skin and model were not
   faulted; the stepped animation (11 poses a second, 12 % jitter) is. On 2026-12-13 the owner
   saw the same creature at 15, 20 and every frame side by side
   (`prototypes/creature-route-spike/shots/for_owner_smoothness_abc.mp4`) and picked, verbatim:
   "20 a second is good". Figures step at 20 poses a second with no jitter. The condition is
   still open: next is the whole look clip (warning move, shadow, a spell's light, a hit) at
   20 a second. **Met 2026-12-13**: the owner saw that whole clip at 20 a second
   (`prototypes/creature-route-spike/shots/for_owner_look_20_a_second.mp4`, with its stills) and
   answered, verbatim: "Yes, smooth enough".

Both conditions are met, so the lead moved this record to Accepted on the owner's answer, under
the owner's standing instruction to decide ("You have free reign"). Stories that rested on it are
no longer blocked by it. What the clip still shows plainly (a stiff death roll, a faint close hit,
a faint soft patch under the roof) is look work for the figure and effect stories, not a
condition of this record.
2. **It has been measured on a real graphics card.** The list "Must be measured on a real
   graphics card before acceptance" under Validation Criteria has been run on one. **Met
   2026-12-13**: the owner ran the measuring program (`prototypes/real-card-kit-spike/`, kit
   version 2026-12-13.3) on their own machine, an NVIDIA GeForce RTX 4070 SUPER under Windows,
   and sent back its file (kept as `prototypes/real-card-kit-spike/results/2026-12-13-windows-nvidia.txt`).
   Every item B1 to B7 ran: 16 PASS, 0 FAIL, 4 INFORMATION, 0 NOT RUN. The figures are in
   Last Verified.

## Date

2026-12-12 (written); revised the same day after two reviews; rewritten the same day as its
second form, after the owner's rulings on lights and shadows and two spikes; revised the same
day as its third form, after the technical director's review of the second form and a third
spike that ran the second form's parts together ("Review record"); amended 2026-12-13 with the
asks of the records written after it (ADR-0001, ADR-0007, ADR-0008, ADR-0011, ADR-0013, ADR-0014).

## Last Verified

2026-12-12, against Godot 4.7.2 in the agents' cloud container, on software drivers only
(llvmpipe: OpenGL 4.5 for Compatibility, Vulkan 1.4 for Forward+ and Mobile). Nothing below is a
speed claim, and nothing has been run on a real graphics card or on a machine of the owner's.

**2026-12-13, on a real graphics card: the owner's own machine.** The measuring program
(`prototypes/real-card-kit-spike/`, kit version 2026-12-13.3, a release export of Godot 4.7.2)
ran under Compatibility (`gl_compatibility`, driver `opengl3`) on Windows 10.0.26300, an Intel
Core i5-14600K, 32 GB, an NVIDIA GeForce RTX 4070 SUPER (OpenGL 3.3.0, NVIDIA 610.88; driver
32.0.16.1088), ANGLE not in use, a 3440 by 1440 screen at 175 Hz, the world drawn at 960 by 540.
The file as sent is `prototypes/real-card-kit-spike/results/2026-12-13-windows-nvidia.txt`.
It ran all 20 measures in 48 s: 16 PASS, 0 FAIL, 4 INFORMATION, 0 NOT RUN. Validation
Criteria B is met.

- **B1, the production include.** The `l1` yardstick in each of three hazes: mean 0.000 in
  255, max 0, 0 of 518,400 pixels changed (llvmpipe: max 1, 32 pixels). `s6` (a) and (b): 0
  pixels changed. `s6` (c), a broad caster on open sunlit ground: 0.300 0.316 0.356 kept, within
  0.02 of `shadow_keep` 0.30 0.32 0.36. Under the 1.8 m test figure's 0.24 m body 0.522 0.529
  0.562 is kept (INFORMATION, the same miss as on llvmpipe; Validation 4's line is for the first
  real creature's body). Criterion 16 (b): 0.403 0.405 0.410 kept 0.15 m before the feet,
  1.000 at 0.60 m, 0 pixels changed where `s` is 1, the patch taking 0.402 of the torch's light.
- **B2, a light through a doorway** (Criterion 15): no floor changes between two frames by more
  than 0.7 in 255. The leak through the shared wall reaches +37.3 (llvmpipe: +30 to +37); at the
  far door the cut-off takes the torch's +1.92 to 0.00. Both are for `art-director` to judge.
- **B3, fight cards** (Criterion 19): order within 0.3 in 255 of the true back-to-front blend;
  in haze within 1.0 (mean of r g b; largest single channel 2.1, at h 0.5); a see-through card
  lit through the shared function brightens by 42.0 under the torch and is within 0.0 of the
  unshaded card with it off; 60 cards fading by an instance uniform match a material per card,
  60 of 60 within 0.0, at h 0 and at h 0.5 (60 draw calls either way).
- **B4, lights on one mesh** (Criterion 13): with nine lights one is left out (`fx3`); with eight
  none is, the weakest spot 14.1 in 255 brighter with its light on.
- **B5, the costs** (INFORMATION; medians of 600 frames after 60, at 960 by 540; GPU time
  from the engine's GPU timer):

  | What | GPU off | GPU on | Added |
  |---|---|---|---|
  | Verification Required 1: the torch and 7 shot lights over 16 figures (195 draw calls) | 0.115 ms | 0.131 ms | +0.016 ms |
  | Criterion 16 (a): the shade patch | 0.090 ms | 0.109 ms | +0.019 ms |
  | Criterion 16 (a): the skirt | 0.090 ms | 0.097 ms | +0.007 ms |
  | Criterion 16 (a): both, `mover_feet` 16 by 4 written every frame | 0.090 ms | 0.118 ms | +0.028 ms |
  | Verification Required 12: the sun's shadow pass indoors | 0.080 ms | 0.119 ms | +0.039 ms |

  The whole frame was 5.71 ms in every case, which is one refresh of the 175 Hz screen
  (1000 / 175 = 5.714): the frame waited for the screen although the file reports vsync off (an
  inference: the driver's own setting held it), so the whole-frame and render CPU figures say
  nothing of cost and only the GPU column is used. This card is far above ADR-0013's reference
  class (a 2019 laptop with integrated graphics), so these figures bound nothing there: they
  show that on a real driver no part named here costs more than a few hundredths of a
  millisecond on a fast card, and that the relative order (the sun's shadow pass indoors the
  dearest, the skirt the cheapest) differs from llvmpipe's, whose figures swung by several times
  between runs. Judging them against ADR-0013's 14 ms is `technical-director`'s and
  `performance-analyst`'s, on the reference class (ADR-0013 S1).
- **B6, the instance-uniform cap** (ADR-0013 S5 on this card, not on the reference class): 255,
  as on llvmpipe; `instance_uniform_max` is unchanged.
- **B7, Criterion 25**: sun alone at `s` 1, 0.5 and 0, no channel value short of keep(A) by
  more than 1 in 255 (most short 0.84); under the torch at `s` 0, the sun's pass most short 0.84,
  the torch's pass 1.32, 0 clipped; whole pixel most short 6.40 6.23 5.75 within 6.54 6.34
  6.10. Fixture (1) fails as meant (349 values, up to 21.02); fixture (2) fails as meant (601
  values, up to 17.38).

Also answered by this run: Verification Required (2) in part. On this Windows machine Godot's
Compatibility renderer used the card maker's own OpenGL driver, not a translation layer over
Direct3D 11 (`angle_in_use: no`). The frame times of Verification Required (2) wait for the first
build's gorge walk (Validation 8). Compatibility's colour cubic, its dark end and its adding of a
shadowed light's pass (Verification Required 9) match llvmpipe's on this driver as far as B1 and
B7 reach: every pass line held at llvmpipe's figures or nearer.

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
  - M1: Decision 7's light function with the patch, look C and the torch; M2: nine lights on
    one mesh; M3: fight cards; M4: a light through a doorway on light layers, the shared wall,
    finding a point's room; M5: the haze colour by room at a cave mouth and the instance-uniform
    cap.

Each spike's full report, with the command behind every figure, is summed up in its README.

Measured by the two reviewers of the first form in scratch projects, not kept (so the figures
are copied here):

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

- On a real graphics card, anything beyond the measuring program's seven items (run on one
  fast desktop card on 2026-12-13, above): speed on ADR-0013's reference class or any slower
  card; a real place's frame time; compile behaviour and the first-draw hitch on a real driver;
  a lit see-through card's cost; the shadowed sun's extra pass outdoors. llvmpipe frame times
  mean nothing, so no speed figure is drawn from them.
- The game itself on the owner's machine (Validation 8), and the owner's look at a real creature (Status, condition 1).
- A real figure, skinned and animated. Every figure measured was a capsule or a plain shape.
- A figure's light, form term, grown shadow copy, skirt and foot patch are ADR-0014's, measured
  on llvmpipe only (`prototypes/figure-route-spike/README.md`; `prototypes/adr-probes/adr-0014/`);
  `mover_feet` at 16 by 4, updated each frame, is asserted, not measured (16 by 2 was: shadow
  spike, S5; condition B, item 5).
- Anything on ADR-0013's reference class: no machine of it has run anything.
- The cut-off of a light's pool at the far door of a joined room (Decision 12) on a real card:
  on llvmpipe the torch adds 1.8 in 255 just past the far door without the cut-off and 0 with it
  (real-card kit, finding 7).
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

Probed 2026-12-13 in 4.7.2 (`prototypes/adr-probes/adr-0002/probe-0002b/`): the defaults
`rendering/renderer/rendering_method` `forward_plus`, `.mobile` `mobile`, `.web`
`gl_compatibility`; `max_lights_per_object` 8; `max_renderable_lights` 32. It reads defaults
only; that the two keys set to `gl_compatibility` give that method is the acceptance story's to
check.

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
| **Verification Required** | (1) frame time of the gorge, and later of a loaded region, on a real graphics card under Compatibility, with grounded surfaces shaded and `fx_lights_max` + 1 lights on (seven at the starting figures, eight at most); (2) the same on the owner's machine with the graphics driver Godot picks there, which on Windows may be the maker's own OpenGL driver or a translation layer over Direct3D 11 (from memory of earlier 4.x versions, not from the pinned reference); (3) Decision 7 in a real place with a floor above a floor: the width of the band that leaks at a roof's edge against `sun_share_edge`; (4) the mover shadow's edge and its crawl on a real graphics card (measured on llvmpipe only, shadow spike `s1` and `s2`); (5) the shade patch's cost on a real graphics card; (6) smooth haze over a wide sky shows no steps in an 8-bit picture on a real screen; (7) no hitch the first time each material is drawn, after the warm-up, with 0 to 8 lights; (8) the small picture's height when the window is not 16 by 9 or not a multiple of 540 lines, and its cost at 32:9, 1920 by 540 (Decision 8); `view_far` against the largest baked place's haze (Decision 9); (9) Compatibility's colour cubic, its dark end and its adding of a shadowed light's pass as display values, on a real card's driver; (10) the texture import settings named under Implementation Guidelines, on the first imported texture, and what `rendering/textures/default_filters/use_nearest_mipmap_filter` (default false) does, unverified; (13) a foliage cut-out's outline on smaller mip levels; (11) that 20 light layers, less those held back (Decision 12), are enough for the largest place; (12) the cost of the sun's shadow pass indoors, on a real card, before Milestone 3 tunes any light (Decision 4) |

> **Note**: Knowledge Risk is HIGH. This record must be validated again if the project moves to
> another engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | ADR-0001 (how places are made), which bakes light for the picture this record fixes; ADR-0008 (the warm-up as a loading task); ADR-0011 (the world layer under the interface); ADR-0013 (budgets, the reference class, the shares of `instance_uniform_max`); ADR-0014 (how a figure takes a place's light and casts); ADR-0017 (the render bridge, its F6 step, the perspective camera and its cull mask); the code that draws the lights of `design/gdd/combat-presentation-and-feedback.md` rule 10a and of 11 Spells and schools |
| **Blocks** | Milestone 2 (the walk): every epic that draws the world. Milestone 3 (the fight): the first creature, its shadow and the first light a burst carries |
| **Ordering Note** | This record states what the picture needs from a baked place; the record on how places are made depends on this record and carries those needs ("What this record asks of ADR-0001", below), never the other way. Asked by the architecture document, § 14.1, and taken in: the render data as JSON at `assets/data/render/render_knobs.json` (Key Interfaces, Data), and no shader reading `TIME` (Key Interfaces, Time in shaders). ADR-0001 is revised to carry this record's needs before either is accepted, and loses "the ADR on the rendering path" from its own "Enables", so that the two no longer point at each other. The second and third forms ask more of ADR-0001 (the table below). Records written later (ADR-0008, 0011, 0013, 0014) depend on this one, and they and ADR-0007 asked it for changes, taken in on 2026-12-13 ("Review record"); none is depended on. ADR-0017 defines what the camera is set from (the shown pose, the kick, `fov`, near and far) and leans on this record's bridge; it is cited, not depended on, which would close a loop. The decision depends on no record; the render-data story uses ADR-0007's table forms, an edge from that story to ADR-0007, not from this record. 4 Period rendering has no design document yet: this record fixes the machinery its document will tune, and the look itself stays the art bible's and the owner's |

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
- The platform is the PC. The reference class is ADR-0013's: a laptop of about 2019 (Intel UHD
  Graphics 620 or Radeon Vega 8, 4 cores, 8 GB shared) at 1920 by 1080, the world picture at 540
  lines; target 60 frames a second, floor 30. Nothing has run on one, and nobody knows what
  machine the owner plays on.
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
   The project's settings and `project.yaml` change with the acceptance story (Migration Plan).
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
     place's baked manifest by RenderBridge and is never typed into a scene, so the mover's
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
     may lean on what the engine does past its limit. Measured (joined spike, M2, nine lights on a
     16 m floor, limit 8): which light is left out is not the farthest one; when a drawn light
     ends the left-out one pops in at full strength (+5.3 in 255); cutting the mesh into 8 m
     pieces only moves the cut to the border between pieces (a seam, 94.3 against 98.6). So lit
     meshes are not cut into pieces for the lights' sake; mesh size is ADR-0001's and ADR-0008's.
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
     itself (`light_start_share`, `light_rise`, `light_fade`, formula 9a) and hands the light its
     strength each frame (Key Interfaces). A look's light starts at `light_start_share` of its
     peak in its carrier's first frame, 1.0 for the burst of fire, when the carrier is drawn at
     full as it begins, and rises at the pace of `light_rise` from there; beside a carrier drawn
     dim from its first frame, in the other comings on, and for every light under Dimmed, it
     starts at 0 and takes `light_rise` (ruling R100 point 1, in the stricter form its
     independent check asked for). Nothing in the drawing changes. A light whose strength is 0 is hidden, so it
     holds no place among the 8. A light that has begun to fade still counts until it is hidden.
   - **Where a look's light stands** (R100 point 2). One carrier has one light, however many
     creatures it strikes. A look's light (a burst's or a flying shot's) stands on the eye's
     side of its carrier's middle, at `light_stand_off` (0.45 m to start) or half the way
     from there to the eye, whichever is
     less, and never inside a body, a wall or the floor: if the line from the middle toward the
     eye meets one nearer, the light stands short of it. The game code that hands the
     strength works the position each frame with one `WorldQuery.ray` (`MASK_WORLD`) and one
     `MoverRegistry.bodies_along` over that line, a read in its `f6_present` step like Figures'
     ground rays: at most `fx_lights_max` of each a frame (ADR-0013 Decision 8 gains the row;
     Combat presentation's first story owns the calls). In the look test, with the light 0.15 m
     from the struck point the corridor floor rose 0 in the hit's first frame; at 0.45 m, with
     the light whole, 9.6 in 255 (full form) and 22.4 in sun.
   - **The carried light in sun** (R100 point 7; proposed, waiting for the owner's eye). The
     game code multiplies the party's light's strength by one less the party's sun share (the
     baked sun share of the ground the party stands on, taken as a mover's `sun_share` is,
     ADR-0014, and eased over the design's `carried_light_ease`, 0.35 s: with a mover's 0.15 s
     the look test measured a change of 6.8 in 255 in one frame at a doorway) before handing
     it over. It is not a shader rule: under Compatibility `light()`
     cannot tell one light from another, so a shader form would fade every look's light too. No
     knob of this record's, no shader change, no criterion here. What it does not do: standing in shade beside
     sunlit ground, the whole light still falls on that sunlit ground.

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
   | `spatial_char_mover` | Grounded, with its baked light handed in | Creatures, townspeople, figures | The grounded shader with the vertex colour replaced by `instance uniform vec3 baked_light` and `instance uniform float sun_share` (the ground under the feet, ADR-0014 Decision 2) beside `haze_colour`: 3 of the 16 a shader allows. It takes dynamic lights (+53.1). `v_sun` 0 and `#define NO_PATCH`: it takes no shadow, its own or another's (ADR-0014 Decision 7). In the sun's call it adds the soft form term (ADR-0014 Decision 4): `form_depth` (data, 0.8 to start) leaves the shade side at 0.60 of flat, never below `shadow_keep`. So a figure, alone of the grounded kinds, does not draw the plain picture. Its visible mesh casts nothing |
   | `spatial_char_shadow` | Plain, shadow only | A figure's grown copy, never seen | Unshaded; pushes each vertex out along its skinned normal by the kind's `shadow_grow`; `SHADOW_CASTING_SETTING_SHADOWS_ONLY`; holds no instance uniform. It casts the figure's sun shadow from a fatter outline (ADR-0014 Decision 5) |
   | `spatial_env_sky` | Plain | The sky | Nothing casts on it or lights it |
   | `spatial_env_water`, `spatial_env_fall` | Plain | Water, falls, mist | They blend over what is behind them; the shadow and the light show on the ground beneath (light spike, L3: all of water's +13.1 is the floor seen through it). A shot flying over water does not light the water's surface |
   | `spatial_fx_glow` | Plain | A place's glow cards (a brazier, a lit window) | They add light of their own; a shadow or a light on them means nothing |
   | `spatial_fx_card_add` | Plain | Fight cards that add light: fire, sparks, magic (ruling R79) | They add light of their own and take none. Faced to the eye, `blend_add`, `depth_draw_never`. Haze scales them by (1 − h) (Decision 10) |
   | `spatial_fx_card_mix` | Grounded, with its baked light handed in, `s` 0, no patch | Fight cards seen through: dust, smoke, spray (ruling R79) | They must sit in the place's light and take the torch. Lit through the shared light function, a smoke card in a covered part goes from 48 to 101 in 255 when the torch comes on; an unshaded card with the place's light handed in stays at 48; one at its authored colour glows at 122 in the dark (joined spike, M3 (c), picture 04). `blend_mix`, `depth_draw_never`. In sun with no torch the lit and unshaded cards agree exactly, so the shadowed sun's pass does not draw it twice. Its baked light and haze colour are the struck figure's shown ones, or one ground lookup where it is made (ADR-0014 Decision 2) |

   There is one shader for each row, not a grounded and a plain copy of each. Far ground beyond
   the shadow's reach uses the grounded ground shaders, which draw the plain picture there. A
   plain copy for far ground is added only if Verification Required 1 shows the shaded ones
   cost too much.

6. **Only movers cast, and only the sun's shadow exists.** A cell's mesh and a baked-style
   part's mesh, which the place bake makes, have shadow casting off; a mover-style part's mesh
   casts (below). A creature or a townsperson casts through its grown, shadow-only copy, its
   visible mesh never (ADR-0014 Decision 5). A shot, a thrown or a dropped
   thing casts only if its smallest width is at least `shadow_min` (ruling R80; Combat
   presentation owns the knob, 0.15 m to start). Its smallest width is the least extent of its
   mesh's box in the mesh's own axes. So an arrow or a bolt casts nothing, and a stone 0.2 m
   across casts. The rule is for whole movers, not for parts of a creature: a creature's spear
   casts with the creature. Only casting figures (creatures, townspeople) are listed for the
   shade patch and the skirt (Decision 7; ADR-0014 Decision 9); a shot, a thrown thing and a
   mover part get the engine's shadow alone, so R80 draws nothing under a shot. This is a change
   from the third form, where any casting mover could be listed: the 16 slots and the
   feet-sized ellipse are figures' (ADR-0014 Decision 9), so a casting place part or thrown
   thing in shade has no patch. A part that must look grounded in shade is made baked-style. The party has
   no body in the picture and casts nothing unless 4 Period rendering's document decides otherwise. A part of a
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
   //             v_patch = (1.0 - v_sun) * strongest over the listed figures of
   //                       strength * ellipse(r) * height(|dy|) * smoothstep(0.5, 0.9, n_world.y)
   //                       // signed world n.y: ceilings take no patch (below)
   //             v_skirt = strongest over the listed figures of the skirt's ellipse
   //                       * height(|dy|) * skirt strength; 0 where v_sun is 0 or skirt_on is 0
   void light() {
       vec3 patch = mix(vec3(1.0), shadow_keep, v_patch);
       if (LIGHT_IS_DIRECTIONAL) {                    // the place's sun
           float cut = max(v_sun * (1.0 - ATTENUATION), v_sun * v_skirt);
           DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), shadow_keep, cut) * patch;
       } else {                                       // a dynamic light (Decision 4)
           float facing = max(dot(NORMAL, LIGHT), 0.0);
           DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * facing * dyn_gain * v_tex * patch;
       }
   }
   ```

   `to_light()` is the conversion the light spike measured; the joined spike wrote the comment
   lines as code (its `shaders/env_ground_light.gdshaderinc`).

   **What the function does.** The sun's call lays the shadow, the skirt and the patch on the lit
   share of the colour, `v_lit`, which already carries `(1 - h)`; the haze share, `v_base`, is
   never darkened. Each dynamic light adds to `v_tex`, the texture's share before the haze, and
   the patch darkens it too, so a body keeps the floor under it from the torch as from the
   bounce (ADR-0014 Decision 9). So the shadow fades with the haze by itself, and a dynamic light
   lights the colour under the haze, never the haze. With no haze this is exactly colour =
   texture x (baked light x sun-shadow factor + sum of the dynamic lights) x patch. Under haze
   the shadow comes out 8 to 10 in 255 lighter than "shadow, then haze" (a 4 m slab, joined
   spike, M1 (5)); accepted, since it comes from the function's form and the pictures judged
   fitting were drawn with it. All of this holds as display values under Compatibility with the
   sun's shadow on.

   **Never darker than the shadow tone.** `cut` is at most `s` (the skirt's strength is at most
   0.7) and `v_patch` at most `1 - s`, so the product of the two factors is at least
   (1 − a s)(1 − a (1 − s)) = `shadow_keep` + a² s (1 − s), with a = 1 − `shadow_keep`: never
   below `shadow_keep`, which it reaches only at s = 0 or 1. A mover, its skirt and its patch
   together never take a point below `shadow_keep` of the light it has without them; under
   cover (s = 0) that is `shadow_keep` of the baked shade, darker than the baked shadow on
   purpose (ADR-0014 Decisions 7 and 9). **The bound is per light.** Compatibility draws the sun
   (shadow on) in a pass of its own and adds the passes as display values (Context), so where a
   dynamic light also reaches the point, each pass keeps at least `shadow_keep` of its own light,
   but the pixel's sum, taken back through `to_light()`, can fall short of `shadow_keep` of the
   whole: by at most about 5.5 in 255 at `shadow_keep` 0.30 and 8.2 at 0.12 from the adding of
   the passes (worked out with Godot's output curve, 1.055 x light^(1/2.4) − 0.055, and
   `to_light()` taken back on the sRGB curve), plus up to about 1 from each pass being rounded
   to 8 bits before the add. The kit measured 6.21 under the torch at s 0 with `shadow_keep`
   0.30, 0.32 and 0.36, and none with one pass (real-card kit, finding 5). This
   is the line the record states, because it is the one the shader can keep: no pass sees what
   another drew, so no change to the include closes it, and a single pass would mean the sun's
   shadow off (Decision 4). It only deepens a patch already at its darkest under the torch;
   Criterion 18's dark corridor, with the torch and a figure, judges by eye whether it is seen.

   - `shadow_keep` is the place's shadow tone: three numbers from 0 to 1 (so a shadow may be
     cooler than the ground), a share of light, read from the manifest and set as a global
     shader value by RenderBridge like the haze figures. It is not an art number: the bake
     derives it per place from its own shade over its own sun on open ground, so that a mover's
     full shadow on sunlit open ground matches the place's baked shadow within 0.02 and is never
     darker (rounded toward lighter; ADR-0014 Decision 6, carried by ADR-0001, asks row 12).
     Measured: 0.12 (green) left a broad caster's darkest point at 0.262 against the wall's
     baked 0.256 (`prototypes/figure-route-spike/README.md`, fifth pass).
   - The shadow fades with the haze: it keeps 0.679 of the display luminance near the eye
     (h 0.12) and 0.988 at 30 m (h 0.52), the three renderers agreeing (light spike, `l1`).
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
   - **The shade patch.** Where the sun does not reach, a figure would float. So a soft dark
     patch is drawn at its feet: an ellipse sized from its feet (ADR-0014 Decision 9), soft
     (`1 - smoothstep(0.3, 1.0, r)`), faded by the surface's height above or below the feet
     (`1 - smoothstep(0.05, patch_reach_h, |dy|)`), only on faces looking up (`smoothstep(0.5,
     0.9, n.y)`, n.y signed, so a ceiling takes none), times the kind's `patch_strength` and
     `(1 - s)`; the strongest is taken where patches overlap. It is applied in `light()`, never
     on `ALBEDO` (there it came out far too dark: 0.165 kept where 0.405 was meant). Measured in
     this function with no haze (joined spike, M1 (2)): 0.403, 0.405, 0.410 kept 0.15 m before the
     feet, 1.000 at 0.60 m, 0 of 133 072 pixels changed where `s` is 1; the stair and the first
     form's figures are in `prototypes/soft-shadow-spike/README.md` (`s5`).
   - **The skirt.** In sun the engine's soft edge is narrow round a thin body, so a soft ellipse
     on the ground where the shadow copy's box projects along the sun widens the rim (ADR-0014
     Decision 8: 0.20 to 0.98 square metres in its probe P2, the darkest point unchanged). It is
     `cut`'s second term, only where `s` is above 0, at most `skirt_strength` of the full shadow,
     so the engine's true-shaped shadow stays the core. Its size, its place on the ground and
     its soft edge (full inside 0.3 of its radius, gone at 1) are ADR-0014's (Decision 8, the
     shadow copy's box projected along the sun). `shadow_skirt` in the render data turns it off
     for every kind.
   - **The list.** Both come from `mover_feet`, a 16 by 4 float texture held as a global sampler
     (a global uniform array does not compile under Compatibility: shadow spike, `arrays`), for the 16 casting figures
     nearest the eye, with hysteresis and fades so nothing switches in one frame (ADR-0014
     Decision 9). Rows 0 and 1: the patch; rows 2 and 3: the skirt (Key Interfaces). The sizes
     and strengths per kind are ADR-0014's (`figures_kinds.json`). The price is up to 64 texel
     reads a grounded pixel (32 for the patches, 32 more for the skirts where `s` is above 0),
     not measured on a real card; `shade_patch` and `shadow_skirt` can each be turned off, and
     the cost is a Validation Criterion. The include skips the patch's loop when `patch_on` is 0
     or `s` is 1, and the skirt's when `skirt_on` is 0 or `s` is 0, so an off switch reads
     nothing.
   - **A dark or covered place needs its own dark haze colour.** Under the day's bright haze a
     dark covered part's patch nearly vanishes (0.84 kept at the feet against about 0.41; joined
     spike, M1 (2)): most of what is seen there is haze, which the patch leaves alone. With a dark
     room colour it keeps 0.379, 0.381, 0.453, back to its no-haze strength within 0.05 on red
     and green (M5 (3)). So a dungeon's or a covered part's haze is dark.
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
     `haze_blend_side` is in the render data and starts at 1.0 m, a quarter of `haze_blend` (the
     look test's second judgement: 4 m left a pale band 3 m wide round a door, 16 in 255 from
     20 m; 1.0 m leaves 3.0 in a band of 0.85 m); it sets the
     sideways and upward reach, `haze_blend` the depth. The fade falls off sideways
     and upward from the opening as well as in depth, so a door in the middle of a long wall of a
     wide hall does not lay a band of day colour along the whole wall.
   - **The cut rule.** The bake cuts every triangle of X that lies within reach of an opening
     (0 ≤ z < hb, x < hs, y < hs) along the planes z = hb, |u| = a, |u| = a + hs, |v| = b and
     |v| = b + hs, and along z = 0 where a mesh crosses the opening's plane. Beside or above the
     opening (where x > 0 or y > 0) it leaves no edge longer than `haze_fade_edge`, 0.26 m (the
     bound at 4 m and 1 m) in the render data. It writes the colour at every vertex from the formula. `haze_colour_at()` runs the
     same formula from the same code.
   - **What follows from it.** Straight behind the opening (x = y = 0) the fade is linear in
     depth, so with the cuts the baked value is exact; that is where the party and creatures
     cross. Beside and above it the value is a product of two or three linear terms, and a
     triangle's straight fill misses it by at most λ x L² / 6 for edges no longer than L, λ the
     largest second derivative of w along a line (worked out, not measured). With hb = hs = 4 m,
     a day-to-dark difference of 166 in 255 and L 0.7 m: 0.85 in 255 beside the opening, 1.7 at a
     corner, within Criterion 21's 2 (0.75 m would leave no margin). `HazeFormulas.fade_edge_bound`
     (Key Interfaces) works the edge out again for any `haze_blend_side`. Where two openings'
     reaches overlap the sum bends where the sum of w passes 1, uncut, so a triangle across it
     may miss by a few in 255 (Criterion 21 (d) tests one such point).
   - **The pale ring round a door.** On the inner wall face, near z = 0, the fade is
     (1 − x/hs)(1 − y/hs): full day colour at the door frame, fading over hs. Seen from 20 m
     inside (h about 0.33) the frame is about 0.33 x 166, about 55 in 255, paler than the wall
     4 m away (worked out by the technical director, not measured). `art-director` judges it in
     condition A. If it reads as a fault, the remedy is a shorter sideways and upward reach:
     `haze_blend_side` lowered (the technical director suggests 1 m to start), while the depth
     keeps `haze_blend`. The formula and the cut planes already use it, so the remedy is a data
     change, not a code change. Judged a fault in the look test (16.0 in 255 measured at 4 m);
     `haze_blend_side` is 1.0 m from the start: 3.0 in 255, a band of 0.85 m, the pale ending at
     4.15 m under a 5 m ceiling, and 3,760 more triangles for a 2 m door (10,752 against 6,992
     for the door's wall and floor), within ADR-0013 Decision 5's primitives.
   - **Measured and designed.** Measured (M5): a fade linear in depth, in a mouth as wide as the
     passage behind it. Designed, not measured: the sideways and upward fall-off, two openings,
     the cut and edge rules; the rest is in Last Verified. The last resort, if the look fails, is
     one haze colour for a place, and a covered part that needs its own becomes a place.
   - **Why per vertex, measured (joined spike, M5 (2)).** A hard colour boundary steps by
     h x (day colour − dark colour): 55 to 65 in 255 at 20 m. Moving it 3 m inside the mouth does
     not help and leaves the covered floor under the day's grey (measured and rejected). Faded
     per vertex over 4 m it becomes a gradient (largest step 19 at 20 m against 62). An instance
     uniform on every world mesh fails: only 255 instances a scene hold their own value on this
     driver, and the rest silently draw the default.
   - **Movers, figures and cards keep an instance uniform** `haze_colour`, from one function,
     `haze_colour_at(point) -> Color`, which reads the same room data the bake used and gives the
     colour of the floor under that point. So a mover crossing a cave mouth changes over the same
     4 m as the ground (designed; Validation Criterion 21 (a)); switched in one frame it jumped by
     25 in 255 at 10 m and about 80 at 30 m (M5 (4)). It is set only when it changes by more than
     one step in 255. A MultiMesh of movers takes one value for all its instances (measured), so
     none may need two colours; this record has none.
   - **A part that travels between rooms** (a lift, a gate that swings from a dark room into a
     lit one) is declared so by the place script. It is not baked with a haze colour, and takes
     the instance uniform from `haze_colour_at()` like a mover, and the light layer of the room
     it stands in (asks of ADR-0001, row 5). A part that stays in its room keeps its baked colour
     and its room's layer.
   - **The cap on instance uniforms**, a rule with a guard like the light count. On llvmpipe
     under Compatibility (M5 (5)) at most 255 instances in the scene hold their instance
     uniforms; the others silently draw the default, and which ones is not the order they were
     made (of 512, quad 0 drew the default; real-card kit, finding 3), so the cap is a count, not
     a place in a queue. The engine prints an error each frame
     (`buffer_size` changes nothing); a shader may declare at most 16. So at most
     `instance_uniform_max` (200) instances carry them, counted by one `InstanceSlots` (Key Interfaces) over every
     shader in the world viewport, add-ons included. Past it a new mover or card gets its own
     duplicated material with `haze_colour` and `fade` as ordinary values (M3 (d): exact, the same
     draw count), and a debug build warns, naming the caller. The cap may be far lower on a real
     card (OpenGL 3.3's 16 KB uniform-block floor would give about 64, from memory, not
     measured); ADR-0013's S5 measures it and `instance_uniform_max` follows. ADR-0013 Decision 5
     shares the 200 out: creature figures 24 (one instance a figure; the shadow copy holds none,
     ADR-0014 Decision 5), travelling parts 16, cards with a fade 96, 64 spare (Performance
     Implications).
   - It passes when: a mover on an upper floor or a bridge changes 0 pixels on a surface below
     whose `s` is 0; a mover's sun shadow on ground in full baked shade changes 0 pixels; on open
     ground, with no haze, a broad caster's full shadow leaves `shadow_keep` of the light, within
     0.02, and so matches the baked shadow beside it. Measured with this form's function, the patch and look C (joined spike, M1 (2), no
     haze): 0 pixels (a mover 3.2 m up over `s` 0 ground), 0 of 133 072 pixels, and 0.316 (green)
     at 10 m and 0.324 at 24 m against 0.32. Under haze the shadow keeps more than `shadow_keep`
     (above), so the depth targets are set with no haze.
   - **The depth under a figure, `s6` (c), depends on the figure.** Under a body 0.24 m deep the
     shadow missed full depth (0.335 against 0.30; joined spike, M1), identically with the first
     form's function: the body is narrower than look C's 24 cm edge. ADR-0014's grown copy fixes
     it for figures (darkest 0.262 against the wall's baked 0.256); Validation Criterion 4 checks
     the first real creature.
   - If it fails in a real place: mover shadows fall only on surfaces the bake marks as open
     ground (every vertex has `s` 1), every other surface is plain, and the owner is asked to
     rule on "Only movers move the shadows" so narrowed. The project's own shadow picture
     (Alternative 5) is not a way out of this: it is thrown along the sun just as the engine's
     is.

8. **The world picture is small and smoothed up.** The world is drawn into its own viewport,
   `WorldViewport` (a `SubViewport`) under `WorldDisplay` (`CanvasLayer` 0), `world_lines` (540)
   lines high and as wide as the window's shape asks (the window's width x 540 / its height,
   rounded), with four-times multisampling and no other anti-aliasing. Its width is never
   capped: the picture always fills the whole window and there are never bars (Interface
   foundation rules 3 and 5), so on the supported shapes it is 720 to 1920 pixels wide (4:3 to
   32:9). ADR-0017's `view_aspect_max` is only the widest shape its near-plane check is
   promised for (ruling 33). Its size is set by the
   project's code on every window resize, never by a container that stretches it. A
   `TextureRect` draws it across the whole window with linear filtering, so a world point maps to
   the window by one scale (ADR-0011's
   `UiUnits.world_to_window`). The interface is drawn over
   it at the window's own resolution, in its own layer (ADR-0011 Decision 1; architecture § 6.3).
   540 lines is the art bible's (amendment of 2026-12-10), not a performance step: no rollback
   lowers it (Migration Plan). Both figures are data, and Settings may later offer others.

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
   set by RenderBridge from the manifest, so that no material can hold a stale copy. The
   one exception is the haze colour by room (Decision 7): world meshes carry it per vertex in
   `CUSTOM0.gba`, and movers, figures and cards as an `instance uniform` from
   `haze_colour_at()`. An instance uniform is set on the instance, not held in a material. The
   sky is a mesh with the plain sky shader, and the camera clears to the place's far haze colour
   behind it. The camera's far plane is ADR-0017's `view_far` (1000 m to start). No baked place
   has haze figures yet; with the look test's (`haze_reach` 125, `haze_curve` 1.15, `haze_most`
   0.93) the haze reaches its most at about 293 m, and it never takes the whole, so a surface cut
   at 1000 m would still show 7 in 100 of itself. `view_far` stands until the first big place is
   baked; the check then is that the largest place's farthest surface seen from any walkable
   point lies inside `view_far`, else ADR-0017 raises it within its range. If a later record needs one of the things ruled out here, it says which and why.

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
      along the view, so two cards at nearly the same distance can swap as the eye moves sideways
      (3 cm apart: a jump of 65 in 255; M3 (a)). A burst's cards are spread in distance; a card
      lives about 0.12 s (a soft card 0.3 s), so a rare swap may be accepted.
    - **Haze on fight cards.** An added card is multiplied by (1 − h), never mixed toward the haze
      (1.0 in 255 from the truth at 30 m, against 71.7 for mixing: a grey veil). A see-through
      card has its colour mixed toward the haze and keeps its see-through value (0.2 off, against
      31.9 for scaling it by (1 − h); M3 (b)).
    - **Light on fight cards.** An added card takes no light. A see-through card is lit through
      the shared light function with its baked light handed in, as a mover is (Decision 5).
    - **Soft cards** (R100 points 3 and 4) are see-through cards (`spatial_fx_card_mix`), never
      bright and with no dim form: at their thickest at least half of what lies behind them
      shows (`soft_card_cover`, 0.5, Combat presentation's; a first value), and each lives
      `soft_card_life` (0.3 s, Combat presentation's), the last `fx_fade_out` of it its fade.
      Their cost is already counted here: one draw call a card, the light loop on its pixels
      (Risks), and a slot of the cards' 96 for its whole life: 0.3 s against 0.12 s, so a soft
      card holds its slot about 2.5 times as long. Past the share a card takes its own
      duplicated material (Decision 7).
    - **The fade.** A card is at full strength in its first frame and fades over `fx_fade_out`
      (R79), through an `instance uniform float` on one shared material per kind of card, set by
      the game each frame: exact under Compatibility in 4.7.2 (59 of 60 cards within 2 in 255),
      one draw call a card. Each card with a fade counts against `instance_uniform_max`
      (ADR-0013 shares 96 to cards). Not a MultiMesh, which draws its instances in list order (a
      far dark card over a near pale one, 129 off) and sorts as one object (M3 (d)); not
      particles, expected to share that limit (inferred).
    - **Cut-outs** are not blended. They use a threshold (`ALPHA_SCISSOR_THRESHOLD`) as the look
      test's do; coverage from alpha and dithered alpha are not used unless a later measurement
      under Compatibility brings them in.

11. **Mover shadows are wide and soft: the engine's own.** The owner chose the wide edge. Under
    Compatibility the edge is set by the shadow map's texel and the soft filter (shadow spike,
    `s1`): `shadow_blur` and `shadow_bias` change nothing there, and `light_angular_distance`
    barely acts (the rim round a figure grew from 0.20 to 0.24 square metres at 5 degrees,
    ADR-0014's probe P1). The rim is widened by the grown caster and the skirt (Decision 7;
    ADR-0014 Decisions 5 and 8). The setting is the shadow spike's choice, look **C**: a
    2048 map, the soft filter at high (`SHADOW_QUALITY_SOFT_HIGH`; ultra is the same under
    Compatibility), reach 40 m, one split, `shadow_normal_bias` 0, `light_angular_distance` 0.
    It gives an edge (10 to 90 percent of full depth) of 24.2 cm at 5 m and 24.6 cm at 15 m with
    the sun from the side, and 20 cm with the sun behind the casters (shadow spike, `s1`). At 5 m
    that is 16.3 pixels across the view and 5.3 along it; at 15 m, 5.8 and 0.65.
    - What it shows, its steadiness and its fall-off with distance are in
      `prototypes/soft-shadow-spike/README.md` (`s2`, `s3`, `s6`, S8): body readable, thin parts
      melt and shimmer, the edge crawls by 0.70 px at 5 m in 2.7 cm steps; two splits double the
      near edge and are not used.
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
      room, since the mask goes one step only: on llvmpipe the torch adds 1.8 in 255 to the floor
      just past it without the cut, 0 with it (real-card kit, finding 7). A door that shuts:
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
    - **Why the second form's test is dropped.** It asked d(P, Q) ≥ R between every room of X's
      group (X and the rooms joined to it) and every room of Z's. A light in Q carries X's layer
      only if Q is joined to X, which (ii) tests, so P against Q protected nothing; and it counted
      a light anywhere in P, where only one within R of the opening carries X's layer. With the
      open air a room, no two houses with doors outside could share (ADR-0001's review, finding 1).
    - **Worked example: a street.** R = 10 m. Twenty one-room houses stand in a row, each 8 m
      along the street, 8 m deep and 3 m high, 4 m apart, so one every 12 m. Each has one door,
      1 m wide and 2 m high, in the middle of its street face, opening to the open air, whose
      boxes cover the street and touch every house. Houses i and j are 12|i − j| − 8 m apart:
      4 m next door, 16 m two along, so (i), 10.5 m with S = 0.5 m, holds from two along. For
      (ii), the open air is 0 from every house, so a house's door must be at least 20.5 m from
      the other house: 7.5 m next door, 19.5 m two along, 31.5 m three along. So houses share
      only three or more apart: 3 layers for the houses (i mod 3) and 1 for the open air, 4 in
      all, as without the slack. The second form's test gave 21 and failed the bake. Worked out
      with a short script, not run in the engine.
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

ADR-0001's fourth form carries rows 1 to 9 and 11 (its "What this record answers"); row 10 is
answered by ADR-0014; rows 12 and 13 are new. The wording each row stands on is in the Decision
it names; the rows say only what the bake must do.

| # | Ask | Carried in ADR-0001 |
|---|---|---|
| 1 | Grounded surfaces shaded: they take the sun, which carries the bake, the haze, a mover's shadow, skirt and patch, and the dynamic lights (Decisions 4, 5, 7). Plain surfaces unshaded | Constraints; Alternative 5 |
| 2 | The sun's direction in every manifest, indoors and under ground too; no switch for the sun or its shadow (Decision 4) | Decisions 6, 7 |
| 3 | `room()` and `opening()` with its rectangle; a triangle belongs to the room it is built under; one room a lit mesh; the 18 room layers by Decision 12's rule, failing above 18 and reporting the count; rooms, layers and openings in the manifest | Decisions 6, 7, 12 |
| 4 | Room boxes, the open air resolved last, `room_overlap_warn`; every grounded triangle checked against `room_at()`, every lit vertex within `room_box_slack`; room extents per cell with the 8 m column index (Decision 12) | Decision 12 |
| 5 | A part's light layer: its room's, or for a travelling part the room `room_at()` gives at its origin, set at run time | Decision 8 |
| 6 | `s` and normals as the patch and the skirt read them | Decision 6 |
| 7 | Sprites grounded and wound front face to the eye (light spike, L3) | Decision 6 |
| 8 | Grounded meshes carry normals; packing flags chosen by Criterion 20 | Decision 6 |
| 9 | Haze colour per vertex in `CUSTOM0.gba` (RGBA float), the fade formula, cuts and `haze_fade_edge`, one formula code with `haze_colour_at()`, travelling parts on the instance uniform (Decision 7) | Decisions 6, 8, 12, 13 |
| 10 | What a figure and a see-through card are lit by | ADR-0014 Decisions 2 and 7: the baked light of the ground under the feet; a figure takes no shadow |
| 11 | "A place's fires, braziers and lit windows **must** be baked into its light, with plain glow cards where they show. The bake **must never** put an engine light into a cell" | Decision 6 |
| 12 | `shadow_keep` derived per place from the bake's own shade over its own sun on open ground: a mover's full shadow there within 0.02 of the baked shadow, never darker, rounded toward lighter (Decision 7; ADR-0014 Decision 6) | ADR-0014's ask (c) of ADR-0001; if refused, the tone is set by hand per place and Criterion 4 checks it |
| 13 | A bake warning for any opening whose two rooms' haze colours differ by more than 166 in 255 in a channel, the difference `HazeFormulas.fade_edge_bound` assumes (Key Interfaces) | Not yet asked; if refused, Criterion 21 (d) stands alone and such a pair can miss by up to 2.6 in 255 at a corner |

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
 │    ├─ figures (ADR-0014): grounded, baked light and sun share as instance uniforms,
 │    │     form term, v_sun 0, no patch; a grown shadow-only copy casts ........ to_screen()
 │    ├─ fight cards (one render_priority, sorted by the engine; fade an instance
 │    │     uniform): added, unlit, x (1 - h); see-through, lit, colour to haze . to_screen()
 │    ├─ one DirectionalLight3D, pointed by the manifest, shadow on: 2048 map,
 │    │     soft high, reach 40 m, one split (look C)
 │    ├─ up to fx_lights_max + 1 (at most 8) OmniLight3D, no shadow: those carried
 │    │     by looks + 1 the party carries, each masked to its room and the rooms
 │    │     joined to it by an opening within its reach
 │    ├─ global shader values: haze figures; shadow_keep; mover_feet (16 x 4 float
 │    │     texture: patches and skirts); mover_count; patch_on; skirt_on; clocks
 │    └─ (game code: light strengths, room_at(), masks, card fades, the 16 figures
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
- **Nodes and owners** (architecture § 6.3, § 6.5; ADR-0011 Decision 1): `WorldDisplay`
  (`CanvasLayer` 0) holds `WorldViewport` (`SubViewport`) and the `TextureRect` that draws it;
  each `Place` holds one `Sun` (`DirectionalLight3D`). `RenderBridge`
  (`src/render/render_bridge.gd`, the block below) adds the global shader values at Boot, before
  any world shader loads; it only records `place_loaded` in its handler (presentation records,
  ADR-0006), and in its own F6 `present` of that frame points the sun, sets its shadow from
  `shadow_look`, and sets `shadow_keep` and the haze figures from the manifest; each F6 `present`
  sets the light strengths and masks (through `LightPool`, `src/render/light_pool.gd`) and the
  clocks, and last the camera, from what ADR-0017 Decision 6 names: the shown pose plus the kick,
  and `fov` from `PartyViewSource.fov_deg()`, written only when above 0 (near and far are set once
  at Boot from `ViewKnobs`). `MoverFeet` (`src/render/mover_feet.gd`) owns the `mover_feet` image:
  `write(patches: Array[FeetPatch], skirts: Array[FeetSkirt])`, 16 entries at most, unused
  texels at zero strength, called once a frame by Figures in its F6 step (ADR-0014); the bridge
  makes it in `setup` and App hands it to Figures at Boot stage 10 (d).
- **`RenderBridge`** (ruling 21; ADR-0017's additions; ADR-0004 Decision 2 for the F6 order):

  ```gdscript
  # src/render/render_bridge.gd
  ## The one writer of the world's camera, sun, dynamic lights and global shader values
  ## (Decisions 4, 7, 8, 9, 12; the camera as ADR-0017 Decision 6). A Node, not a RefCounted:
  ## it owns the PartyView subtree and hears the window's resize, and like every Boot node it is
  ## set up before add_child (ADR-0005); App adds it at Boot stage 10 (f). It is never handed
  ## the world node or WorldStructure: it reads the held place only through the ledger's view.
  class_name RenderBridge extends Node

  ## Boot stage 10 (b), right after Save and load, before Sound, Figures, Combat presentation
  ## and World structure (ruling 21). Adds the global shader values; sizes WorldViewport
  ## (Decision 8; never capped, the picture fills the window); makes PartyView with its
  ## Camera3D (ADR-0017 Decision 6; near and far from view_knobs, set here once), MoverFeet,
  ## ViewKick, PictureView and LightPool.
  ## knobs: render_knobs.json (ADR-0007). view: the shown pose, at_eyes and fov_deg (ADR-0017).
  ## view_knobs: view_near, view_far, view_aspect_max (ADR-0017 Decision 9). place: the stage-7
  ## LoadedPlace ledger's render_view(), the held place's manifest and room_at (an ask of
  ## ADR-0008). world_viewport and world_picture: WorldDisplay's SubViewport and TextureRect,
  ## in the tree since stage 9. logger: the log (ADR-0005). The clocks are not handed here:
  ## present is a step and receives ClockView (ADR-0004).
  func setup(knobs: RenderKnobs, view: PartyViewSource, view_knobs: ViewKnobs,
  		place: PlaceRenderView, world_viewport: SubViewport, world_picture: TextureRect,
  		logger: Log) -> void
  ## Made once in setup; App hands it to Figures at stage 10 (d), and only to Figures.
  func mover_feet() -> MoverFeet
  ## PartyView with its Camera3D, not yet in the tree; World structure's setup takes it at
  ## stage 10 (e) and puts it under the world.
  func party_view_node() -> Node3D
  ## Made once in setup; handed to Combat presentation only (ADR-0017).
  func view_kick() -> ViewKick
  ## Made once in setup; handed to Combat presentation only (ADR-0017).
  func picture_view() -> PictureView
  ## The WarmUpTask for every loading list (ADR-0008 Decision 4; the warm-up, below).
  func warm_up_task() -> LoadingTask
  ## Connected by App to WorldStructure.place_loaded at Boot stage 11 with every other wire
  ## (ADR-0006 Decision 3, which also fixes the name: every handler is _on_<signal>). Records
  ## the name only; the sun, shadow_keep and haze figures are written in this frame's present.
  func _on_place_loaded(place_name: StringName) -> void
  ## The F6 step, added after Combat presentation and after Sound (ADR-0004 Decision 2): the sun
  ## if a place_loaded was recorded, light strengths and masks, the clocks' global values, and
  ## last the camera through _write_camera().
  func present(clocks: ClockView) -> void
  ## Private; the one camera write, exactly as ADR-0017 Decision 6 and its Key Interfaces say.
  ## PictureView reaches it through a Callable only.
  func _write_camera() -> void
  ```

  Asked of ADR-0008, and granted there (its Key Interfaces, `PlaceRenderView`): a fourth
  `LoadedPlace` view, `render_view() -> PlaceRenderView`, with `manifest() -> PlaceManifest`
  (the held place's from its load's DONE, so it is there when `place_loaded` is heard; null
  when no place is held or its load is not DONE) and `room_at(point: Vector3) -> int` over the
  held place's `PlaceCell.rooms` (-1 in no room), with the same lifetime as the other three.
- A place's baked manifest (ADR-0001) gives the sun's direction, `shadow_keep`, the haze
  figures (one set of distances and one colour for the place, and the colour of each room that
  has its own), the rooms with their layers and openings, and each cell's room extents. The
  haze figures are the global shader values `haze_reach`, `haze_curve`, `haze_most`,
  `haze_tone_span`, `haze_near_rgb` and `haze_far_rgb`, the look test's `env_haze` names, from
  ADR-0001's `HazeFigures` (`reach`, `curve`, `most`, `tone_span`, `near_colour`, `far_colour`).
- **The warm-up** (ADR-0008 Decision 4): `RenderBridge.warm_up_task() -> LoadingTask`, a
  `WarmUpTask` with `task_id()` `&"render_warm_up"`, put in every loading list after the
  creature task and after ADR-0014's `figures_task` (`&"figures"`), so it sees every figure. Its
  `begin()` lists every material the place and its figures use: each cell and part material
  (both `HAZE_FROM_INSTANCE` variants where used), each figure kind's two materials
  (`spatial_char_mover`, `spatial_char_shadow`), each card kind and each glow. Each slice makes
  the next batch visible in `WorldViewport` behind the Loading screen, with the place's sun and
  its shadow on and with 0 and then 1 to 8 dynamic lights reaching it, and returns; the engine
  compiles while drawing that frame, after F0, so a slice stays within ADR-0013's 8 ms. It is
  `DONE` one slice after the last batch was drawn, and frees what it made. Nothing compiles in
  a play frame (Validation Criterion 7).
- **Rooms**: `room_at(point: Vector3) -> int`. The rule is this record's (Decision 12); the
  function is `PlaceRenderView.room_at` on ADR-0008's ledger, which holds the loaded cells' room
  extents, so there is one copy of it and the render bridge calls it there. It returns no room
  (-1) for a point in no box, and the caller keeps the last room it had.
- **The haze colour** (Decision 7): `env_haze.gdshaderinc` takes it from `CUSTOM0.gba`,
  handed on in a varying, on world meshes (written by the bake from each mesh's room, faded over
  `haze_blend` across an opening), and from `instance uniform vec3 haze_colour` on movers,
  figures, travelling parts and cards (`#define HAZE_FROM_INSTANCE` before the include picks
  the instance uniform; past `instance_uniform_max`, a duplicated material's ordinary
  `haze_colour` and `fade`, on the kind's own-values shader, where `#define HAZE_FROM_UNIFORM`
  before the include picks an ordinary `uniform vec3 haze_colour`: period-rendering story 024,
  lead rulings 1 and 2; amendment 2026-12-14, one air). `haze_colour_at(point: Vector3) ->
  Color`, in the game's render code, runs Decision 7's fade formula over the same room boxes,
  opening rectangles and `haze_blend` the bake used, and gives the colour of the floor under
  the point; it and the bake share one piece of code. An opening is a rectangle: centre c, unit
  normal n, unit axes u and v, half-sizes a and b. The game sets a mover's `haze_colour` when
  the value has changed by more than one step in 255, and when a card is made. The haze
  distance figures stay global. The formula is ADR-0001's `HazeFade.colour_at()`.
- **`HazeFormulas`** (`src/render/haze_formulas.gd`, static): `fade_edge_bound(blend: float,
  side: float) -> float`, the longest edge the bake may leave beside or above an opening:
  sqrt(6 x tolerance / (λ x difference)), with tolerance 2/255 (Criterion 21), difference
  166/255 (day to dark, asks row 13), and λ the largest eigenvalue of the 3 by 3 matrix with 0
  on its diagonal, 1/(blend x side) between depth and each side term, and 1/side² between the
  two side terms (the largest second derivative of w along a line). At 4 m and 4 m it gives
  0.76 m, so 0.7 m passes; at `haze_blend_side` 2 m, 0.46 m; at 1 m, 0.26 m (the start
  values). ADR-0007 holds
  `haze_fade_edge` to it at Boot (its `check_across`).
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
  carrying instance uniforms in the whole scene at once, counted by one `InstanceSlots`
  (`src/render/instance_slots.gd`, a `RefCounted` built by App at Boot stage 9 and handed to
  Figures, the parts' owner and Combat presentation): `take(taker: StringName) -> bool`, false
  and one log line past the taker's share or the total (the taker then uses the duplicated
  material), and `give_back(taker: StringName) -> void`. Shares are data
  (`instance_slot_shares`): figures 24, travelling parts 16, cards 96, 136 of 200.
  Measured on llvmpipe under Compatibility (joined spike, M5 (5)): 255 instances a scene hold
  their values (a count: the others, not the last made, draw the default without a word but an
  error printed each frame; `buffer_size` changes nothing) and 16 instance uniforms a shader. The real card's figures are not known.
  Past the figure, a duplicated material carrying `haze_colour` and `fade` as ordinary values.
- A grounded vertex carries: baked light (vertex colour), the weight of the sun flecks (vertex
  alpha, as in the look test), `s` (`CUSTOM0.r`) and the haze colour (`CUSTOM0.gba`). A plain
  world surface carries the haze colour in `CUSTOM0.gba` too.
- **A light that moves, from the design's figures to the engine's** (Combat presentation,
  rule 10a and formula 9a):

  | Design figure | Engine | Rule |
  |---|---|---|
  | `light_reach` (m) | `OmniLight3D.omni_range` | The same number. The engine's fall-off is `max(1 - (d / omni_range)^4, 0)^2 x d^(-omni_attenuation)`, measured within 0.007 at 13 distances from 0.6 to 9.9 m (light spike, `probe`), so the light reaches 0 at its range with no rim |
  | (none) | `omni_attenuation` = 1.0, fixed | Between 0.5 and 1 the pool is soft with no rim (steepest drop 5 in 255 per 0.25 m); at 0 its edge is a hard disc (9 per 0.25 m at 7.5 m); at 2 it dies early (light spike, `l2m`). 1.0 is the engine's default and what the pictures judged fitting were drawn with (light spike, `shots/01`, `02`, `04`). At 1.0 the visible pool ends before the range: a torch of range 8 at 1.6 m adds +102 under it, +46 at 3 m, +12 at 6 m and 0 by 7 m. So `light_reach` reads as "where the light has gone", and the light is clearly seen to about three quarters of it |
  | `light_colour` | `light_color` | Taken as given. The engine takes it through the sRGB curve and the screen shows it as given, times the texture (light spike, `probe`, L2). A colour is chosen as the tint it should show: (1, 0.86, 0.68) reads warm but not orange |
  | `light_strength`, drawn as `light_now` (formula 9a) | `light_energy = light_now`; the shader's `dyn_gain` = 1.0 | `light_strength` is a share of full sunlight on the same surface: at 1.0 a surface 1 m from the carrier, facing it, is lit as brightly as the sun lights it (full sunlight taken as the bake's light x 2 = 1). Measured: energy 1, white, 1 m over a 0.5 grey floor with no bake shows 127 in 255 at `omni_attenuation` 0.5, 1 and 2 (light spike, `l2m`). The light function divides `LIGHT_COLOR` by PI, so with `dyn_gain` 1 the energy is the share; the fall-off is 1 at 1 m. Where a surface has its bake, the light adds to it (Decision 3) |
  | `light_start_share`, `light_rise`, `light_fade`, `light_dim_share`, `fx_lights_max` | none | The game code works `light_now` each frame and hands it over; the renderer only draws the strength it is handed. A light at 0 is hidden |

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
- **The shade patch and the skirt**: a global `sampler2D` `mover_feet`, a 16 by 4
  `Image.FORMAT_RGBAF` texture added once with `global_shader_parameter_add("mover_feet",
  GLOBAL_VAR_TYPE_SAMPLER2D, ...)`, updated each frame with `ImageTexture.update(image)` and
  read with `texelFetch`. Row 0: feet x, y, z and the patch's half size along the facing; row 1:
  facing x, z, the half size across, the strength; row 2: the skirt's centre x, y, z and
  strength; row 3: its axis x, z, half along, half across (ADR-0014 Decision 8). Globals
  `mover_count` (int, at most 16), `patch_on`, `skirt_on` and `patch_reach_h` (floats). Sizes
  and strengths per kind are ADR-0014's (`figures_kinds.json`: patch 0.85, skirt 1.0 by 1.3 at
  0.5 for the first creature). Only casting figures are written (Decision 6).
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
  | `shade_patch` | true | true or false | The shade patch on or off; off sets `patch_on` 0 and, with `shadow_skirt` off too, `mover_count` 0, so the loop reads nothing (Decision 7) |
  | `shadow_skirt` | true | true or false | The skirt on or off for every kind; off sets `skirt_on` 0 (Decision 7; ADR-0014 Decision 8) |
  | `patch_reach_h` | 0.5 m | 0.1 to 1.0 m | How far above or below the feet the patch reaches (Decision 7) |
  | `haze_blend` | 4 m | 1 to 8 m | Depth of the haze colour's fade behind an opening (Decision 7) |
  | `haze_blend_side` | 1.0 m | 0.5 m to `haze_blend` | Sideways and upward reach of that fade; 1.0 m from the look test (Decision 7) |
  | `light_stand_off` | 0.45 m | 0.25 to 0.6 m | How far a look's light stands toward the eye from its carrier's middle (Decision 4). Below 0.25 m it nears the look test's 0.15 m, where the struck surface hid the light (0 in 255); above 0.6 m the light no longer reads as coming from the burst, and half the way to the eye already bounds it near |
  | `haze_fade_edge` | 0.26 m | 0.1 to 0.7 m, and never above what the triangle bound allows for the current `haze_blend_side` | Longest edge the bake leaves beside or above an opening within its fade (Decision 7) |
  | `instance_uniform_max` | 200 | 0 to 255, a whole number; 255 is the per-scene cap measured on the container's driver (joined spike, M5 (5)). ADR-0013's S5 sets the value on the class (its measured cap less 8) | Instances carrying instance uniforms at once; past it, a duplicated material (Decision 7) |
  | `room_light_reach_max` | none yet (null): set when 11 Spells and schools gives the party light its reach | 0 m and up, no less than every `omni_range` any light may have | The distance the bake colours rooms with; the light code asserts every `omni_range` is at most it (Decision 12). While null the bake refuses a place with more than one room, naming the knob, and the getter errors when read (ADR-0007, `nullable`) |
  | `instance_slot_shares` | figures 24, parts 16, cards 96 | each 0 up; their sum at most `instance_uniform_max` | Each taker's share of `InstanceSlots` (ADR-0013 Decision 5) |
  | `room_overlap_warn` | 0.5 cubic metres | 0 and up | Overlap of two rooms' boxes above which the bake warns (Decision 12) |

  `shadow_looks`, beside `shadow_look`, lists each look's `map_size` (a whole-number `one_of`:
  1024, 2048 or 4096) and filter. ADR-0007's `RenderSchema` holds these ranges, `haze_fade_edge`
  to `HazeFormulas.fade_edge_bound`, and refuses a file missing `msaa`, `shadow_look`,
  `shadow_looks`, `shade_patch` or `shadow_skirt`. The record `RenderKnobs` is sealed after Boot,
  so a change of look takes effect at the next start. `world_lines` is the art bible's 540; its
  range is for a look test, never a performance step. The patch's and the skirt's figures per
  kind are ADR-0014's data. `sun_share_edge` (0.5 m to start, Decision 7) is a bake figure, and goes
  where ADR-0001 keeps the bake's figures. These knobs are read by this record and owned by
  Combat presentation's own knobs file, not this one: `fx_lights_max` (6, safe range 0 to 7),
  `shadow_min` (0.15 m), `fx_fade_out` (0.12 s, 0 to 0.3 s), and the light figures
  (`light_reach`, `light_colour`, `light_strength`, `light_start_share`, `light_rise`,
  `light_fade`, `light_dim_share`) and `soft_card_life` (0.3 s). Fixed, not knobs: `omni_attenuation` 1.0, `dyn_gain` 1.0, 16 movers in the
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
- The mover shader must set `v_sun` to 0 and compile the shade patch out: figures take no
  shadow (ADR-0014 Decision 7), which is also why `shadow_normal_bias` 0 shows no acne on them.
  A figure's visible mesh must never cast; its grown `spatial_char_shadow` copy casts.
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
- `shadow_keep` must never be typed into a scene or a knob, unless ADR-0001 refuses asks row
  12: it comes from the manifest, derived by the bake (Decision 7). Nothing may darken a point past it (the patch and skirt included).
- The world camera must be a perspective camera. An orthographic view that needs the sun's
  shadow (a map picture, a test) must be checked first: the shadow came out striped under one.
- The shade patch's loop is the one place a shader may read a texture inside a loop. It must
  stop at `mover_count`, and it must read nothing when `shade_patch` and `shadow_skirt` are off.
- A sprite quad that takes light must be wound with its front face toward the eye.

Haze and the sky

- Every shader drawn into the world picture, the sky's excepted, must apply `env_haze`.
  Creature roster's `read_range` rests on a creature sinking into the same air as the ground it
  stands on. A surface that adds light (an added card, a glow) must apply it as a multiply by
  (1 − h), never as a mix toward the haze colour. A see-through card must mix its colour toward
  the haze and keep its see-through value.
- A dark place, or a covered part of a place, must have its own dark haze colour from the place
  data (Decision 7).
- The haze colour must come from the surface's room, never from the room the eye is in: per
  vertex from the bake on a world mesh, never an instance uniform there; from
  `haze_colour_at()` on a mover, figure, travelling part or card, set when it changes by more
  than one step in 255. Nothing may switch a haze colour when the eye moves. The bake and
  `haze_colour_at()` must run Decision 7's formula from the same code, and the bake must make
  its cuts and keep `haze_fade_edge`.
- No MultiMesh of movers may need two haze colours. A MultiMesh of lit world things takes its
  colour per vertex.
- No more than `instance_uniform_max` instances may carry instance uniforms at once, counted by
  the game over every shader in the world viewport, add-ons included; past it a duplicated
  material, and a debug build warns, naming the caller.
- A part that travels between rooms must be declared so by the place script.
- The haze distance figures must be global shader values, added before any world shader loads
  and set by RenderBridge. A material must never carry its own copy. The haze colour on a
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
  for WORLD textures, mipmaps generated (`mipmaps/generate` on: the art bible's; minification
  without mipmaps aliases, not measured here); interface pictures keep the art bible's rule (no
  mipmap rule, canvas filter set explicitly); kept without loss and not block-compressed until a measurement says
  compression leaves the look alone; the editor's change of compression on first use in 3D
  (`detect_3d/compress_to`) switched off; `process/fix_alpha_border` on for cut-outs. The
  setting names are from the art bible's reading of the engine's own class list; what each does
  is not verified.
- Filtering is chosen in the shader, never left to a default: `filter_linear_mipmap` for world
  tiles; each card as its look test shader has it (not an art ruling). Unsettled: the figure
  sheets' filter (66 filtered tones against a 16-tone limit), which waits on Milestone 1's
  creature look test; whether a thresholded cut-out (a foliage crown) thins on smaller mip
  levels, judged on the first imported cut-out (Criterion 11). Grit is judged on the finished
  tile, not its mip levels.
- Mipmaps add a third to texture memory (256 px: 256 to 341 KiB); 2,000 such textures, about
  666 MiB, fit ADR-0013's 2,048 MB ceiling.
- A texture or a bake meant for a dark place must be judged in the engine under Compatibility,
  never in the paint program (Decision 2, the dark end).

Housekeeping

- Every shader file starts with a comment that says what it draws, what it costs in texture
  reads, and which kinds of surface use it, as the look test's do.
- Every place change must run the `WarmUpTask` (Key Interfaces) after `figures_task`; no
  material may be drawn first in a play frame. (Under Mobile three pipeline variants were
  compiled during a shot's flight, light spike, L8; under Compatibility none was logged.)
  Whether that removes every hitch is Verification Required 7.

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
- **Instance uniforms are scarce** (255 a scene on the measured driver): figures, travelling
  parts and cards share `instance_uniform_max`, and past it take a duplicated material.
- **`CUSTOM0` grows to RGBA float**: 16 bytes a vertex against 4 for `s` alone (measured by
  ADR-0001); RGBA half, 8 bytes, is the first saving to try (Criterion 20).
- **A light shows through the shared wall of a joined room**, anywhere within its reach (+30 to
  +37 in 255), until `art-director` judges it (Criterion 15); a room with no opening stays dark.
- **Rooms become part of every place**: rooms, openings and extents in the bake, layers set as
  lights and movers move; a place needing more than 18 layers fails its bake (Decision 12).
- **The light count has no safety net.** If the game ever lets a ninth light live with the limit
  at 8, one light is silently left out, and pops in when another ends (Decision 4). The count
  in the game code, and Validation Criterion 13, are the only guard.
- **Fight cards cost one draw call each** (60 for 60 cards, the engine's counter), and a lit
  see-through card runs the light loop on its pixels. Neither is measured on a real card.
- **Plain surfaces take no light.** A shot over water does not light the water's surface; a
  plain glow does not brighten under a torch. That is fitting for water and glows (light spike,
  L3), and it is the reason sprays of leaves became grounded.
- A figure is lit only from baked data and the dynamic lights: the ground under its feet
  (ADR-0014 Decision 2), one sample for the whole body, and it takes no shadow (Decision 7
  there), so a small creature inside a large one's shadow stays sunlit.
- The patch and the skirt cost up to 64 texel reads on a grounded pixel with 16 figures. Not
  measured on a real card; each can be switched off.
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

- `project.godot` and `project.yaml` change from Forward+ to Compatibility (Migration Plan).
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
- **A real driver adds passes or converts colour differently.** The cubic and the pass rule
  were measured on llvmpipe only; both are expected to be the engine's own (an inference).
  *Mitigation*: Validation Criterion 17 with the first build; the shared include is the one
  place to change.
- **Seven or eight lights cost too much per pixel on old built-in graphics.** Not measurable on
  software drivers. *Mitigation*: `fx_lights_max` is data (0 to 7) and the game must read the
  same at 0 (Combat presentation, AC-88).
- **The owner rejects the look on sight.** The owner has rejected looks on sight before (ruling
  R79 lists three). The look decisions here rest on capsules, plates and plain cards.
  *Mitigation*: acceptance waits for the owner to see one real creature with its shadow, a
  spell's light and a hit effect (Status).
- **The light count is broken in code.** A ninth light is left out without a word. *Mitigation*:
  the count is enforced where lights are made, and Validation Criterion 13 checks it.
- **The reference class cannot draw the picture at 30.** *Mitigation*: the rollback order
  (Migration Plan), each step run with ADR-0013's benchmark on the class; then a lighter picture
  or the next class up, by ADR-0013 Decision 1.
- **The patch or the skirt costs too much.** *Mitigation*: the skirt over the 8 nearest, then
  `shadow_skirt` off (ADR-0014); `shade_patch` off; fewer figures listed.
- **The sun's shadow pass indoors is paid for nothing.** *Mitigation*: measured on a real card
  before Milestone 3 tunes any light (Verification Required 12); switching it off where no sun
  reaches is a change of look the owner sees (Decision 4).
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
| `design/gdd/combat-presentation-and-feedback.md`, soft effect cards (ruling R79) | Dust, smoke and spray are see-through cards, fire, sparks and magic added light; soft edges that blend into the picture; full strength in the first frame, fading over `fx_fade_out` | Decisions 5 and 10: two card shaders, one `render_priority` with the engine's sort, haze by kind, the place's light and the torch on see-through cards (their baked light by ADR-0014), the fade as an `instance uniform` (joined spike, M3) |
| `design/gdd/combat-presentation-and-feedback.md`, rule 10a and formula 9a; rulings R89 and R91 | A look of fire or magic carries a light with `light_colour`, `light_reach`, `light_strength` and `light_fade`; it follows its carrier, starts at `light_start_share` of its peak in its carrier's first frame (1.0 for the burst of fire) when the carrier is drawn at full, and rises at the pace of `light_rise` from there (beside a dim carrier, in the other comings on and for every light under Dimmed it starts at 0 and takes `light_rise`; R100 point 1), stands `light_stand_off` toward the eye (R100 point 2), casts no shadow, lights the world and creatures; at most `fx_lights_max` (6 to start, safe range 0 to 7) at once, so `fx_lights_max` + 1 is never above 8 | Decisions 4, 5 and 12; Key Interfaces (the mapping of each figure). The rise and fade are the game code's |
| `design/gdd/combat-presentation-and-feedback.md`, rule 49 | A light is judged with its carrier; dim form at `light_dim_share` of its strength | Key Interfaces: the renderer draws the strength the game hands it, so rule 49's strength reaches the screen unchanged |
| `design/gdd/combat-presentation-and-feedback.md`, AC-86 to AC-89 | One light a carrier, standing `light_stand_off` toward the eye from the carrier's centre, or half the way to the eye where that is less, or short of a body, wall or floor the line meets sooner (R100 point 2); the look's colour and reach, no shadow; never more than `fx_lights_max` above 0; the game reads the same at 0; strengths each frame | Decision 4 and Key Interfaces: one `OmniLight3D` a carrier, `shadow_enabled` false, `light_energy` = `light_now`, hidden at 0 |
| 11 Spells and schools (not written) | The light the party carries (a torch spell): always drawn while it is lit, outside `fx_lights_max`, lit and put out over no less than `light_rise` (rulings R77 and R78); proposed, its strength times one less the party's sun share (R100 point 7) | Decision 4: the one light outside `fx_lights_max`, drawn as any other, with no shadow; its figures are that system's; the sun share is applied by the game code to the strength, not by a shader. Its `omni_range` counts toward R, the room-layer distance (Decision 12) |
| `design/gdd/creature-roster-and-threat-reading.md`, `read_range` | A creature is read at a distance through the place's air | Decision 9: figures take the same haze as the ground |
| 4 Period rendering | Not written yet; settles what moving lights the picture affords (ruling R77) | This record fixes its machinery and its limit (`fx_lights_max` + 1 at once, never above 8 a mesh); its document tunes the figures |

## Performance Implications

- **CPU**: One sun and at most eight lights, each with a cull mask set as it moves, from
  `room_at()` (0.14 to 0.74 us a lookup, timed in GDScript on the agents' container's processor,
  joined spike, M4: a sign that it is small, not a budget figure).
  Draw calls are set by how places are cut (ADR-0001's cells, one room a mesh; piece size is the
  loading decision's), by the number of movers, and by fight cards, one draw call each (60 for
  60); a figure's shadow copy draws in the shadow pass in place of its visible mesh (ADR-0014).
  For lights without shadows the engine's counter shows no extra draw, in all three
  renderers (light spike, L4); the same counter misses the shadowed sun's pass, so this is the
  counter's word, not a proof. Figures writes the 16 casting figures nearest the eye into a 16
  by 4 texture each frame. None of this is measured as time on a real machine.
- **GPU**: Under Compatibility the shadowed sun is an extra pass over each mesh it touches
  (proved by sums, not shown by the engine's counter: light spike, `probe6`), indoors as well.
  Per pixel, up to eight lights in the light function and, with the patch and the skirt on, up
  to 64 texel reads; a see-through fight card runs the light loop on its own pixels too. None of this is
  measured.
- **Memory**: One shadow map of 2048 by 2048 (a quarter of the first form's 4096). A 16 by 4
  float texture. No light maps, no environment buffers. The world picture is 960 by 540 with
  four samples. One more float channel on grounded vertices.
- **Load Time**: The `WarmUpTask` draws each material behind the loading screen with 0 to 8
  lights, each figure kind's two materials and each card's; inside ADR-0013's 5 s a place.
- **Budgets** (ADR-0013 Decision 5, taken as proposals until its benchmark runs on the class):
  rendering 9.5 ms of the main thread (10.0 less Figures' 0.5, ADR-0013 Decision 4) and 14 ms of GPU a frame at 60; at most 1,000 draw calls
  and 300,000 primitives a frame in a place's worst view, the shadowed sun's pass counted
  separately; the game under 2,048 MB. `instance_uniform_max` 200 is shared out as figures 24
  (one instance a figure), travelling parts 16, cards with a fade 96: 136 used, 64 spare, under
  the 255 measured on llvmpipe (joined spike, M5 (5); not in the engine reference). If S5 finds the class's cap below 64, instance uniforms
  are still kept while it covers the figures and parts (40); below that `instance_uniform_max`
  is 0 and every mover and card takes the duplicated material (measured exact, the same draw
  count, M3 (d)), at a material each. The benchmark flags any method but `gl_compatibility`.
- **Network**: None.

## Migration Plan

There is no production code to move. The look test's shaders and the three spikes' shaders are
prototypes and are written again to production standard in `src/render/shaders/`, with
`to_screen()`, `engine_light()` and the shared light function from the start; none of the
prototypes' files is copied in.

**The renderer setting.** `project.godot` still says `renderer/rendering_method="forward_plus"`
and `project.yaml` `engine.rendering: "Forward+"`. This record's acceptance story sets, under
`[rendering]`, `renderer/rendering_method="gl_compatibility"` and
`renderer/rendering_method.mobile="gl_compatibility"` (4.7.2's default for the second is
`mobile`; set so no export picks another), and `config/features` to name "GL Compatibility";
the coordinator changes `project.yaml` to `rendering: "Compatibility"` in the same commit.
Neither file is changed before that story.

**Rollback order** (if the reference class misses the floor, ADR-0013 Decision 1): first
`fx_lights_max` 0; then `shade_patch` and `shadow_skirt` off; then Mobile (Alternative 2). Each
step is run with ADR-0013's one-file benchmark on a machine of the class, and the order stops at
the first step that meets the floor. The world picture's 540 lines is not a step: it is the art
bible's look. Moving to Mobile (or Forward+) means `rendering_method` set to it, `shadow_blur`
0.7, and each light and additive effect set again by eye; the shaders do not change. If a
renderer other than Compatibility becomes the shipped one, this record is superseded by a new
one that says why.

## Validation Criteria

**Conditions of acceptance** (also in Status). B is met (2026-12-13, Last Verified); A is met (2026-12-13, the owner's "Yes, smooth enough" to the 20-a-second look clip). Accepted.

- **A. The owner's look.** The smallest test that can show it, set up by `art-director` from the
  technical director's review of the second form:
  - *Where*: the light spike's corridor, joined to a patch of sunlit ground.
  - *The creature*: one real creature from the roster at blockout quality, not a capsule. It
    walks, makes one warning move and strikes. Its look C shadow shows in sun and its patch in
    shade.
  - *The spell and the hit*: the party casts `kindle`. Its burst carries the design's first
    light (orange, reach 6 m, strength 1.0, whole in its first frame, fade 0.3 s) and hits the creature with
    one added card of fire and one see-through card of dust, at full strength in the first
    frame and fading over 0.12 s.
  - *The torch*: on, in the dark part, which has its own dark haze colour from its room.
  - *The mouth*: one view from the dark part out to the sunlit ground and one from the ground
    in, so that a dark-hazed part is seen meeting a day-hazed one across the 4 m fade, with the
    creature walking through it (Decision 7; measured on llvmpipe without art, not with it).
  - *The door in a long wall*: a door in the middle of a long wall of a wide dark room, seen from
    20 m inside, for the pale ring the fade lays round the door on the inner wall.
    `art-director` judges whether it reads as lit air or as a fault (Decision 7, designed, not
    measured; worked out at about 55 in 255 paler at the frame). Judged a fault at 4 m (look
    test, second judgement); 1.0 m taken.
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
     Criterion 16 (a), the shade patch and the skirt each on and off, with `mover_feet` at 16 by
     4 written every frame through `ImageTexture.update`; Verification Required 12, the sun's
     shadow pass indoors;
  6. the cap on instances carrying instance uniforms under Compatibility, on the reference
     class (255 on llvmpipe, joined spike M5 (5)), by ADR-0013's S5; if it is lower than 200,
     `instance_uniform_max` follows it;
  7. Criterion 25, in sun and under the torch, with the production include.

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
   of the light within 0.02 and is not darker than the baked shadow beside it, and so does the shadow under the first real creature's body (it
   missed under a 0.24 m body in the joined spike, M1); at a roof's edge the band that leaks is
   no wider than `sun_share_edge`.
5. **The shadow's edge.** At 540 lines, with a mover walking at its own speed across flat sunlit
   ground 5 m and 15 m from a still eye, the edge of its shadow is 20 to 25 cm wide with look C,
   and wobbles by no more than 1 pixel about its path at 5 m. Measured on llvmpipe (0.70 px,
   shadow spike `s2`); to be measured again on a real graphics card.
6. **Haze.** In the picture test's views a figure at 30 m differs from the ground beside it by
   no more in haze than 2 in 255 (they sink into the same air).
7. **First draw.** After the `WarmUpTask`, on a real graphics card, no frame in the first 10
   seconds of the gorge walk is longer than 33 ms, with a shot's light flying for part of it and
   one figure of each kind in view. This 33 ms governs the warm-up's acceptance; the loading
   gate is 50 ms (ADR-0008 Validation 18, ADR-0013 Decision 6), and both stand.
8. **The owner's machine.** The first build records its own frame times over a fixed walk of 60
   seconds through the gorge at the window's own size, with the torch on and the name of the
   graphics chip and the driver Godot picked. Pass: ADR-0013 Decision 2's target (95th
   percentile at most 16.67 ms, 99th at most 25 ms). The owner's machine is a second data point
   beside ADR-0013's class; if either misses the floor, the rollback order (Migration Plan).
9. **The same look.** The owner is shown one view from the look test and the same view from the
   first build side by side and asked one question: is the second the same look? The answer is
   written into this record's Last Verified.
10. **Steps in the sky.** With the first build the owner is asked whether the sky or the haze
    shows steps on their screen. The answer is written into Last Verified.
11. **Textures.** The first imported tile and the first imported cut-out are drawn beside the
    look test's script-loaded ones: a mean difference under 1 in 255; a far foliage crown keeps
    its outline, judged by `art-director`.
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
    shown to `art-director`, who says whether they look fitting. Measured on llvmpipe (M4; the
    far door by the real-card kit: 1.8 in 255 without the cut-off, 0 with it); to be run in the
    first place with rooms.
16. **The shade patch.** (a) Its cost: on a real graphics card, the gorge walk with 16 movers in
    view, with `shade_patch` on and off; the difference in frame time is written into Last
    Verified, and the patch stays on only if the performance ADR's budget allows it. (b) In this
    form's light function, with no haze: a 1.8 m figure in shade with strength 0.85 keeps 0.41 of
    the light (red) 0.15 m before its feet within 0.03, and 1.000 at 0.60 m; 0 pixels changed
    where `s` is 1; under the torch the patch darkens the torch's light by the same share (red
    within 0.03 of 0.41 at 0.15 m; kit: 0.402). Measured on llvmpipe (joined spike, M1: 0.403 and 1.000; 0 of 133 072).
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
    glow without it (M3 (c): 48 to 101; 48 with the torch off). (d) Fade: 60 production cards
    with fades from 0 to 1 on the instance uniform draw within 2 in 255 of the same card with a
    material per card, both carrying the haze term, at h 0 and at h 0.5. The production card
    with an instance-uniform fade carries the haze like every card (Decision 9). Measured on
    llvmpipe at h 0 only (real-card kit: 60 of 60 within 0.1; M3 (d)'s 59 of 60 compared a card
    with no haze term against one with it). Kept as tests.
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
25. **Never past the shadow tone.** Rendered with the production include under Compatibility:
    at s 0, 0.5 and 1 with the sun alone, and at s 0 under the torch, a figure with its skirt at
    strength 0.7 and its patch at 1.0, at h 0, with no ambient light and no emission. Frames: A
    without the figure, B with it. With the sun alone each ground pixel of B is at least
    `to_display(shadow_keep x to_light(A))` within 1 in 255, `to_display()` being `to_light()`'s
    inverse. Under the torch, two more frames with the torch hidden: S without the figure and T
    with it; then each pass is checked on its own (Decision 7, the bound is per light), so slack
    in one cannot hide a fault in the other: the sun's pass, T at least
    `to_display(shadow_keep x to_light(S))`; the torch's pass, B − T at least
    `to_display(shadow_keep x to_light(A − S))`; within 2 in 255, since four frames are each
    rounded to 8 bits. This holds only while the base pass draws the torch and nothing else (h 0,
    no ambient, no emission), the torch casts no shadow (else it is a third pass), and no channel
    of A is at 255 (clipping makes A − S too small); the run checks the last and reports a
    clipped pixel instead of judging it. The whole-pixel shortfall under the torch, B against
    `to_display(shadow_keep x to_light(A))`, is written down and must be no more than Decision
    7's worked figure for the run's `shadow_keep` plus 1; a larger one means Decision 7's
    explanation is wrong. Two fixtures must fail: (1) the same include with `v_patch` taken
    without its `(1 − s)`, so that in sun the patch and the shadow multiply and the point goes
    below `shadow_keep`; it fails the sun line at s 1 and 0.5 (kit: by up to 21.6 in 255);
    (2) the patch applied twice in the dynamic light's call of `light()`, so the torch's pass
    under the figure falls to `shadow_keep` squared; it fails the torch's pass (kit: by up to
    17.6 in 255). A patch left out of that call cannot fail this line, which is a lower bound
    and the fault only brightens the pass; Criterion 16 (b)'s share under the torch catches it.
    Measured on llvmpipe by the kit against an earlier
    whole-pixel line; not yet run as written here.

## Review record

The reviews themselves hold each finding; this says what each round changed.

- **First form**, 2026-12-12. `technical-director`: sound with changes (five blocking, twelve
  advisory); `godot-shader-specialist` measured it (Last Verified). The owner's rulings then
  overruled its Decision 4, "No light the party carries" and its thin shadow edge.
- **Second form**, 2026-12-12, on the dynamic light and soft shadow spikes, answering their
  "Against ADR-0002" items. `technical-director`: concerns (six blocking, ten advisory).
- **Third form**, 2026-12-12, on the joined look spike (M1 to M4): the light count rule with the
  game's count its only guard, 8 m pieces dropped; the production function run and the haze
  figures corrected; `to_light()` kept for the sun's split; fight cards; rooms, masks and
  layers; two acceptance conditions. `technical-director`: concerns (N1, N2 blocking, N3 to N9),
  closed in a second pass judged READY.
- **Haze by room**, 2026-12-12, on M5: the colour per vertex, movers and cards on an instance
  uniform; the fade formula, cuts and `haze_fade_edge` (M5-1 to M5-6; last look READY).
- **Asks of the architecture and of ADR-0001's fourth form**, 2026-12-12: the render data as
  JSON; no shader `TIME`; Depends On "None"; the sharing rule (i) to (iii) with
  `room_box_slack`, worked on a street (4 layers against 21); the open air resolved last;
  casting by part style; "lit" means grounded; row 10 named ADR-0014.
- **Asks of the later records**, 2026-12-13. ADR-0007: ranges as proposals, the 255 bound,
  `HazeFormulas.fade_edge_bound`, `map_size` a whole-number `one_of`, sealed records, null
  `room_light_reach_max`. ADR-0008 and ADR-0014 (f): the `WarmUpTask` after `figures_task`.
  ADR-0011: `WorldDisplay`, `WorldViewport` and the scaling. ADR-0013: the class, the target and
  floor, the ceilings and shares as proposals, the rollback order, 540 lines not a step.
  ADR-0014: row 10 answered; the mover shader's form term and instance uniforms; the
  `spatial_char_shadow` row; the skirt, the patch on moving lights, `mover_feet` 16 by 4; the
  derived shadow tone and the never-darker bound (Criterion 25); Decision 11's sentence; the
  `shadow_skirt` knob. ADR-0001: the haze globals' names, `HAZE_FROM_INSTANCE`, asks rows 12
  and 13. Also: the renderer keys in the Migration Plan, mipmaps on, the Review record and the
  asks table shortened. Not yet reviewed.
- **Technical director's diff check**, 2026-12-13: CONCERNS, 2 blocking. Condition B item 5
  widened to the skirt and the 16 by 4 upload, item 7 added (Criterion 25); Decision 7's bound
  worded as a share of the point's own light and Criterion 25 rendered, with a fixture that must
  fail; Decision 6 states the patch is figures' only; one instance a figure (24, 64 spare);
  engine claims marked; the `shadow_keep` guideline yields if row 12 is refused; row 13 stays a
  warning (`haze_fade_edge` is one global figure). The art director's texture notes taken.
- 2026-12-13: amended after the architecture review (items B1-1, B1-11, B2-7, B2-10, B2-15).
- 2026-12-13, second pass: the typed `RenderBridge` block (ruling 21, ADR-0017's additions, a
  Node added at stage 10 (f), F6 after Sound, camera last); "sets the camera" cites ADR-0017;
  no cap on the picture's shape in Decision 8 (ruling 33 as corrected the same day: a pillarbox
  first written here contradicted Interface foundation rules 3 and 5); `view_far` against the
  haze; ADR-0017
  in Enables and the Ordering Note. Asks ADR-0008 for `render_view()`.
- 2026-12-13, the real-card kit (`prototypes/real-card-kit-spike/README.md`): Criterion 25's bound is per light, since
  Compatibility adds the shadowed sun's pass as display values (worst case worked out, 6.21
  measured), and its fixture, which could not fail, replaced; Criterion 19 (d) compares with
  the haze term on both; the instance-uniform cap is a count; the far door's 1.8 in 255; the
  skirt's shape is ADR-0014's and the loops' switches are decided. Then the technical
  director's check (CONCERNS, four text faults): the worked figure's curves named and 8-bit
  rounding added; Criterion 25's torch line checks each pass on its own (frame T, 2 in 255, its
  conditions stated), the whole-pixel shortfall is bounded, and a fixture for the torch line;
  that fixture is the patch applied twice, since one with the patch left out could not fail,
  and Criterion 16 (b) states the torch share as a pass line.
- 2026-12-13, after the owner's look test: A to E, on the technical director's ruling and design
  ruling R100: `haze_blend_side` 1.0 m and `haze_fade_edge` 0.26 m; `light_start_share`;
  `light_stand_off` 0.45 m; the carried light in sun on its strength (proposed); soft cards.
  The technical director's check of it (CONCERNS, two faults, both taken in its words): the
  stand-off's two reads a light are named and given to ADR-0013 Decision 8 and ADR-0004 rule 8;
  a soft card holds its slot for its whole life. Then, after the independent check of R100: a
  look's light starts in one frame only beside a carrier drawn at full; the AC-86 row states the
  stand-off; the party's light is always drawn while it is lit; `soft_card_cover` is named.
  The carried light's ease is the design's `carried_light_ease`, 0.35 s. The technical
  director's re-read (CONCERNS, one wording fault, taken in its words): the stand-off is every
  look's light's, a flying shot's included, as the knob row and ADR-0013 already had it.

## Related

- `docs/architecture/adr-0001-how-places-are-made.md`: depends on this record and is revised to
  carry what it asks.
- ADR-0007, ADR-0008, ADR-0011, ADR-0013 and ADR-0014: their asks of this record (Review record).
- `prototypes/figure-route-spike/README.md`; `prototypes/adr-probes/adr-0014/`;
  `prototypes/adr-probes/adr-0002/probe-0002b/`.
- `prototypes/look-test-room/README.md`, findings 7 and 30; `prototypes/mover-shadow-spike/README.md`;
  `prototypes/dynamic-light-spike/README.md`; `prototypes/soft-shadow-spike/README.md`;
  `prototypes/joined-look-spike/README.md`.
- `design/art/art-bible.md`: the two amendments, Section 2 and Section 8's technical view.
- `design/gdd/combat-presentation-and-feedback.md`: rules 10a and 49, formula 9a, AC-86 to AC-89,
  `shadow_min`, `fx_fade_out`.
- `docs/architecture/review-rulings-2026-12-13.md`: the architecture review's rulings 1 to 33,
  cited here as "ruling N".
- `docs/architecture/adr-0017-the-party-view.md`: what the camera is set from; its asks of this
  record.
- `design/gdd/reviews/cross-document-rulings-2026-12-12.md`: rulings R77, R78, R79, R80, R89,
  R91 and R100.
- `production/roadmap.md`, Milestone 1.

## Amendment 2026-12-13: `haze_fade_edge` starts at 0.25 m

Found by period rendering story 002: this record's own triangle bound at `haze_blend_side` 1 m and
side 4 gives 0.2549 m, so the start value 0.26 m given above (Decision 7's example, the knob table,
the review record's R100) sits just above its own bound and would miss the fade by about 2.08 in 255
at a corner, over Validation Criterion 21's 2. Ruling: `haze_fade_edge` starts at **0.25 m** (misses
by at most 1.92 in 255); read every "0.26 m" for `haze_fade_edge` above as 0.25 m. The measured
shadow figures of 0.262 are a different quantity and do not change.

## Amendment 2026-12-14: `LightPool`'s interface

**Status of this amendment**: Accepted (technical director ruling under the owner's standing
grant of full authority to the lead).

**Context.** Key Interfaces names `src/render/light_pool.gd` and says the bridge's `present` sets
the light strengths and masks through it, but no record says who hands look lights and the
party's light to the pool, or by what calls (period-rendering EPIC, open question 1 and lead
ruling 1). Two lead rulings bound the answer: a full count refuses the newest look light, never
the party's (ruling 11), and the warm-up borrows its 0 to 8 lights from `LightPool` rather than
making its own (ruling 13).

**Decision.**

1. **Kind and maker.** `LightPool` is a `RefCounted`. The render bridge makes it once in `setup`
   (Boot stage 10 (b)), as the bridge's own comment in Key Interfaces already says. It makes
   `LIGHTS_MADE` (8) `OmniLight3D` nodes once, in `_init`, and never makes another. It is still the
   only file that makes an `OmniLight3D` (`tools/ci/render_check.sh` stands as written).
2. **Where the lights live.** The 8 lights are children of one `Node3D` the pool makes, named
   `Lights`. The bridge adds it under `WorldViewport` in `setup`, beside `PlaceRoot`. So the lights
   live across place changes and are never freed with a place. `Lights` stays at the origin with no
   rotation, so each light's `position` is its world position. Child `i` of `Lights` is light `i`;
   child 0 is the party's.
3. **Who hands what.**
   - `RenderBridge.setup` gains one argument, `fx_lights_max: int`, after `world_picture` and
     before `logger`. App reads it from Combat presentation's knobs record. Until that record is in
     the catalogue, App hands 0: the party's light only.
   - `RenderBridge.light_pool() -> LightPool` gives the one pool. App hands it at stage 10 (d) to
     Combat presentation (look lights) and to the party light's owner (11 Spells and schools; until
     that is built, the story that lights the walk's torch at Milestone 2). Nobody else is handed it.
     The `WarmUpTask` gets it from the bridge that makes the task.
   - The bridge's F6 `present` calls `light_pool.present()` after the sun and before the clocks.
     The writers write in their own F6 steps, which run before the bridge's (ADR-0004 Decision 2),
     so a value written this frame is drawn this frame.
4. **The interface.**

   ```gdscript
   # src/render/light_pool.gd
   ## The one maker and the one count of the world's dynamic lights (Decision 4). 8 shadowless
   ## OmniLight3D made once and reused: light 0 is the party's, lights 1 to fx_lights_max carry
   ## looks. Callers hold int handles and never touch a light node. Emits no signal and connects
   ## nothing. Not thread-safe: main thread only.
   class_name LightPool extends RefCounted

   ## Lights made, once: the engine's max_lights_per_object, kept at its default (Key Interfaces).
   const LIGHTS_MADE: int = 8
   ## What ask() returns when every look light is held.
   const NO_LIGHT: int = -1

   ## knobs: reads room_light_reach_max_set, and room_light_reach_max only when it is set, once
   ## here (the record is sealed). fx_lights_max: Combat presentation's knob, handed as a value.
   ## Outside 0 to LIGHTS_MADE - 1 it is one fault and the nearest end is used (8 becomes 7).
   ## logger: faults and refusals. Makes the 8 lights: shadow off, omni_attenuation 1.0,
   ## light_energy 0, hidden.
   func _init(knobs: RenderKnobs, fx_lights_max: int, logger: Log) -> void

   ## The Lights node with its 8 children, not in the tree. The bridge adds it under
   ## WorldViewport in setup.
   func lights_node() -> Node3D

   ## The party's light. It has its own place from _init to teardown: never refused, never
   ## given back, never taken by a look. Strength 0 is the torch out.
   func set_party(position: Vector3, strength: float, reach: float, colour: Color) -> void

   ## One look light for one carrier. A handle, or NO_LIGHT and one log line (a warning in a
   ## debug build, else a note) when look_max() are held. Hidden until set_look gives it a
   ## strength. Allocates nothing when it answers a handle.
   func ask() -> int
   ## This frame's values for a held look light. NO_LIGHT: nothing happens. A stale handle
   ## (given back, or never asked): one fault, nothing changes.
   func set_look(handle: int, position: Vector3, strength: float, reach: float,
   		colour: Color) -> void
   ## Gives the light's place back and hides it. NO_LIGHT: nothing happens. A stale handle:
   ## one fault, nothing changes.
   func give_back(handle: int) -> void

   ## The render bridge's F6 present only: writes each light's visible, position, light_energy,
   ## omni_range and light_color from the values held. Writes nothing while lent.
   func present() -> void

   ## The warm-up only. Lights count lights (clamped to 0 to LIGHTS_MADE) at once: white,
   ## strength 1, all at position, every light layer in their mask; hides every other light at
   ## once. Answers how many are lit. Called again, it replaces the last lend.
   func lend(count: int, position: Vector3, reach: float) -> int
   ## Hides the lent lights at once; the next present draws the play lights again. Not lent:
   ## nothing happens.
   func end_lend() -> void

   ## Lights shown now: by the last present, or by the lend while lent. For tests and debug.
   func lit_count() -> int
   ## Look lights held now, 0 to look_max().
   func looks_held() -> int
   ## The fx_lights_max this pool took, after the check in _init.
   func look_max() -> int

   ## Ends any lend, takes Lights from its parent and frees it and its lights. Safe to call
   ## twice (ADR-0005 Decision 10). The bridge's teardown calls it.
   func teardown() -> void
   ```

5. **The rules behind the calls.**
   - **The count.** The party's light holds light 0 always. Look lights are counted by place
     held, not by strength: at most `look_max()` held at once. So at most `look_max()` + 1 ≤ 8
     lights can ever be shown, whatever the strengths, and the engine never has to leave one out.
   - **A full count.** The ask that finds every look place held is the newest, and it is the one
     refused (ruling 11). A light already held is never taken back. The party's light is not in
     the look count, so it is never the one refused. The caller's rule: a carrier refused a light
     keeps no light for its life and does not ask again, so no light pops in part way through
     (Combat presentation's light story owns this; the pool cannot see carriers).
   - **Strength 0 hides.** A light handed a strength of 0 or less, or a reach of 0 or less, is
     hidden at the next `present` and is not in `lit_count()`. It keeps its place until it is given
     back, so a light that starts at 0 and rises (ruling R100 point 1, Dimmed) is never refused
     part way. Combat presentation gives a look light back when its fade ends or its carrier ends.
     A fading light counts until it is hidden, as Decision 4 says.
   - **The reach rule** (Guidelines). A reach above `room_light_reach_max` is one fault, and the
     light is drawn at `room_light_reach_max`, never past it. While the knob is null (ruling 12), a
     light handed a strength above 0 is one fault naming the knob, and it stays hidden. At most one
     such fault a light until it is handed a good reach, so a bad value set every frame does not
     flood the log. A light at strength 0 raises nothing.
   - **Values are held.** A light keeps the last values it was handed until it is handed new ones
     or given back. The design hands the strength each frame; the pool does not clear it.
   - **The warm-up's lights** (ruling 13). The `WarmUpTask` calls `lend` in each slice, 0 and then
     1 to 8, at the batch it draws, with a reach no greater than `room_light_reach_max`, and calls
     `end_lend` when it is `DONE` or abandoned. `lend` writes the nodes at once, so it works
     whether or not the bridge's `present` runs while loading. While lent, the play lights are
     hidden but their values and places are kept; `set_party`, `ask`, `set_look` and `give_back`
     still work. At most 8 lights are shown during a lend, the play lights included. While
     `room_light_reach_max` is null, `lend` lights none and writes one note: no light can be lit in
     that build, so there is no light variant to warm.
   - **No allocation on the hot path.** `set_party`, `ask`, `set_look`, `give_back`, `present`,
     `lend` and `end_lend` allocate nothing (a log line's text excepted). Values are held in packed
     arrays of 8 made in `_init`.
   - **Handles** are opaque ints: a light's index and a use count packed together, so a handle
     kept after `give_back` is caught as stale even when its light has been handed out again.
   - **Masks.** Until story 030 each light keeps the engine's default `light_cull_mask`. Story 030
     sets the play lights' masks in `present` through `PlaceRenderView.room_at` (Decision 12); a
     lent light keeps every layer.
6. **Knobs it reads.** From `RenderKnobs`: `room_light_reach_max_set` and `room_light_reach_max`,
   once, in `_init`. Handed, never read from a file: `fx_lights_max`. Fixed, not knobs:
   `LIGHTS_MADE` 8, `omni_attenuation` 1.0, shadow off. The light figures (`light_reach`,
   `light_colour`, `light_strength`, the rise and fade) stay Combat presentation's and 11 Spells
   and schools'; they reach the pool only as the values handed to `set_look` and `set_party`.

**Consequences.**
- Positive: callers never touch an `OmniLight3D`, so the render check's one-file rule holds; the
  count guards the engine's limit by construction, not by strength; the warm-up needs no light of
  its own; nothing is made or freed in play.
- Negative: `RenderBridge.setup` gains an argument, so its existing callers change with story 012
  (App's stage 10 (b) line; `tests/integration/render/render_bridge_globals_test.gd`,
  `tests/integration/render/render_world_viewport_size_test.gd`,
  `tests/visual/render_world_picture_fill_capture.gd`, and the example in
  `src/render/world_display.gd`). A look that holds its place at strength 0 for long blocks a look
  light; Combat presentation must give lights back when their fades end.
- Performance: `present` writes at most 5 values on 8 nodes a frame; no allocation; no new budget
  row.

**Alternatives considered.**
- App builds the pool at stage 9 beside `InstanceSlots`: the bridge needs it anyway for `present`
  and the warm-up, and this record already says the bridge makes it.
- Handing out the `OmniLight3D` nodes: callers would write the engine directly, and the count and
  the reach rule could be stepped round.
- Counting lights by strength above 0 instead of by place held: a light refused while another is
  at 0 could later need a place the count no longer has, or pop in when one frees.
- The lights under `PlaceRoot` or `PartyView`: freed with each place, or moved with the party.
- The warm-up making its own lights: refused by ruling 13 and the Guidelines.

**What else this changes.** Key Interfaces' `setup` signature reads with the new argument, and its
list of what `setup` makes includes `light_pool()`. Owed by their owners, not edited here: ADR-0005
Decision 9's stage 10 (b) and (d) lines (the argument, and the pool handed to Combat presentation
and the party light's owner); `docs/architecture/architecture.md` § 6.3's tree (`Lights` under
`WorldViewport`); period-rendering story 025's note on the warm-up's own lights, which this replaces
with `lend` and `end_lend`.

**Validation.** Validation Criterion 13 (a) is unchanged and is story 012's test. We will know this
was right if Combat presentation's light story and the walk's torch are built on these calls with
no change to them, and if no `OmniLight3D` ever appears outside `light_pool.gd`.

## Amendment 2026-12-14 (second): `room_light_reach_max` is 12 m

The lead sets the shipped value (period-rendering EPIC decision 12), so the torch and spell light
can be lit before 11 Spells and schools is designed; that system may lower or raise it later, with
the bake and the light masks re-checked. **12 m**: a torch lights a useful pool of about 8 m and the
largest light spell reaches 12 m; past that, darkness is the point. It matches the sound mix's
12 m reach for a torch's crackle (`design/gdd/sound-playback-and-mix.md`, the Small row). With
`R` = 12 m a light's mask holds its own room and the rooms joined to it within 12 m, which keeps
the room-mask cost of Decision 12 small in dungeon corridors. The knob table's start value is now
12 m; the null case stays in the schema (`nullable()`) for a later system to clear on purpose.

## Amendment 2026-12-14: two more global shader values

Period-rendering story 021 adds two global shader values to Key Interfaces, both written only by `RenderBridge` through `ShaderGlobalWriter`:
- `dapple_pattern`: the sun flecks' pattern texture. `DapplePattern` builds it in `RenderBridge.setup` from a fixed integer hash with no chance, so it is the same on every build. `teardown` lets it go.
- `sun_toward`: the unit direction toward the sun. It reads straight up until a sun is handed. Then `present` writes it from the handed sun's basis, and once a place manifest is loaded (story 029) it comes from the manifest's `sun_direction`.

The flecks are read from vertex colour alpha by every grounded shader, through `env_dapple.gdshaderinc`, inside the bake's light. A mover's shadow and the feet patch therefore darken them as they darken the bake, and a fleck never lifts a shadow past its keep.

## Amendment 2026-12-14 (third): culling by the visibility table, the far picture (ADR-0020)

In effect from 2026-12-14, when ADR-0020 was Accepted on the owner's confirmation; where the
lines above differ, this amendment governs.

- **What is drawn** (ADR-0020 Decision 3): the render bridge gains a `PieceCuller` step in
  `f6_present`. From the eye's piece it hides, through `RenderingServer.instance_set_visible`, the
  meshes and part pictures of every piece the table rules out; `LightPool` leaves unlit a play light
  whose piece is hidden and whose reach touches no drawn piece; the far picture stops updating when
  no far form and no open-air piece is in the row. Decision 12's masks are unchanged and still hold
  light inside the drawn rooms.
- **Decision 9, the sky and `view_far`** (ADR-0020 Decision 4): the sky's gradient and the far
  forms beyond the held place's reach are drawn in a second viewport, a child of `WorldViewport`
  with its own `World3D` and no light, its camera's near and far from the manifest; the world
  picture's sky mesh draws that picture at `SCREEN_UV`. "The camera clears to the place's far haze
  colour behind it" now describes the far picture. The world camera's far is the place's baked
  `view_far` (300 to 4,000 m), which answers this Decision's check "the largest place's farthest
  surface seen from any walkable point lies inside `view_far`" at the bake. Far forms use one plain
  far shader on the **held** place's haze colour and this record's own haze curve, by true distance,
  reaching `haze_most` at the far end of the reach (not at 1.5 km) and never past 92 percent (the
  art director's condition 4). Validation 1's picture test adds, in the composed frame: a form at
  one distance shows the same value in either picture (within 1 percent); a landmark stays at least
  10 percent of the value range from its haze layer; the last land layer sits within 10 percent of
  the sky at the horizon across the two pictures' seam; and a far form seen nearer than 400 m is
  shown beside its source exterior.
- **Textures** (ADR-0020 Decision 10): block compression is allowed past a place's texture budget,
  in the art director's order, least seen texel first: BPTC for far-mass tiles; BPTC for ground,
  rock, masonry, bark and dressed features; BPTC for foliage atlases (cut-out edges checked at the
  near read); DXT1 for far-mass tiles with no cut-out, and nothing else. Never compressed: figure
  sheets, the sky, interface pictures and lettering, and DXT1 on any near tile, cut-out or figure.
  A step passes Validation 1's picture test only if each compressed texture's mean stays within 1
  percent a channel of the lossless one and no block edge shows at the near read. Implementation
  Guidelines' import settings gain `rendering/textures/vram_compression/import_s3tc_bptc` on for
  any place that takes a step.
- **Distance** (Implementation Guidelines, "Distance"): "Which meshes are far ground is ADR-0001's
  and the loading ADR's to say" is answered: none inside the held place; other places are far
  forms.

## Amendment 2026-12-14 (fourth): the per-corner sun keep, and the floor under cover

In effect from 2026-12-14. Written by the technical director for place-pipeline story 079 lead
ruling 4 (ADR-0001's ask, Decision 6 revised 2026-12-14) and place-pipeline story 018 lead ruling
19, under the owner's standing approval. Where the lines above differ, this amendment governs.

- **Decision 7, the sun's call reads the corner's keep.** `vertex()` unpacks `CUSTOM1.r` (R float,
  r + 256 g + 65536 b, three 1/255 steps; ADR-0001 Decision 6) into a varying `keep`; 0 means none
  was written and reads as `shadow_keep` (a travelling part, a mesh without `CUSTOM1`). The cut
  becomes `DIFFUSE_LIGHT += v_base + v_lit * mix(vec3(1.0), keep, cut) * patch;`. **Only the cut
  changes**: `patch` keeps `mix(vec3(1.0), shadow_keep, v_patch)`, and the dynamic branch keeps
  `shadow_keep` in its patch. Why the patch keeps the place's tone: under cover a corner's sun part
  is unblocked and large against a small sky part, so its `sun_keep` falls near black.
- **"Never darker than the shadow tone" becomes the per-corner bound.** With `a = 1 - keep` in the
  cut and `b = 1 - shadow_keep` in the patch, the product of the two factors is at least
  `min(keep, shadow_keep)` at the point: exactly `keep` at s 1, `shadow_keep` at s 0. The per-light
  bound for passes added under Compatibility is unchanged. No new varying: `s` and `keep` share
  one vec4.
- **Row 12's match is per corner.** A mover's full shadow on a corner draws that corner's own sky
  part: the bake's full cut is within 1 in 255 of the baked shadow beside it (story 079, measured
  on gate court). A mover's shadow narrower than 1 m may be lighter than the wall's baked shadow
  by up to 8 in 255, never darker: the engine's soft shadow core (Decision 11), not the bake (story
  079 ruling 1, `MOVER_SOFT_MAX` 8 in `places_gate_court_picture.gd`). If the art-director judges
  that gap visible, Decision 11's filter is revisited, not the bake.
- **Criterion 25** gains a frame whose corners carry a `sun_keep` other than `shadow_keep`: story
  018's still 07 (a figure half in the rampart's baked shadow, half in sun) is that frame.
- **The floor under cover** (story 018 ruling 19). The shade patch on the passage floor measured
  about 19 in 255, under the art bible's never-black floor of 20 (Section 4, as ruled 2026-12-14 in
  story 018 ruling 30: tones as shares of the same surface in full sun, the floor of 20 the one
  absolute figure). Ruled:
  - The floor binds the patch as it binds every pixel. **No clamp in the shader**: a clamp
    flattens the patch on exactly the dark floors where it keeps a figure grounded, and passes
    added under Compatibility would not hold it anyway (the per-light bound above). ADR-0014
    Decisions 7 and 9 stand: under cover the patch is darker than the baked shade on purpose.
  - The 19 was measured before story 018's shade lift (ruling 23: sky times 1.33, `shadow_keep`
    from about 0.15 to 0.24 up to 0.26, 0.31, 0.43). Worked, not measured: the same patch now draws
    about 24 (if the passage's light is mostly the bounce, which the lift held) to 28 (if it is sky). It is measured again, by a picture check of a figure standing in the passage
    (1st percentile of the patch, at least 20), before anything changes.
  - Where it is under 20, the order is the art-director's (story 018 ruling 32): the light under
    cover first (story 037's per-place presets, or the bake's light in that room), then the tile's
    value; never a lighter patch by hand. The bake's report warns where a full patch under cover
    can fall under 20 (ADR-0001 amendment 2026-12-14 (d)), so the level designer meets it on paper.
