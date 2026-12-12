<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Joined-look spike

**Status: concluded (2026-12-12).** Throwaway. Nothing here ships.

Written by the project's agent as evidence for the technical director's review of ADR-0002,
second form (findings B1 to B5). It runs together the parts of the record that were never run
together, or never run at all.

## The questions (hypotheses)

1. **M1 (B2, B3).** The record's light function, copied as written, run with the shade patch,
   look C and one sun, still draws the yardstick exactly and meets the record's targets; and it
   does not matter whether `v_lit` uses `to_light()` (the snippet) or `engine_light()` (the
   guideline).
2. **M2 (B1).** With nine lights on one mesh under `max_lights_per_object` 8, cutting meshes into
   8 m pieces stops a light being dropped.
3. **M3 (B4).** R79's fight cards can be drawn in the right order, under haze, with the place's
   light, and with a fade value per card, under Compatibility.
4. **M4 (B5).** A light carried through a doorway, with rooms on light layers, does not pop and
   does not leak through walls; finding a point's room is cheap.
5. **M5.** The haze colour taken from the surface's room, as an `instance uniform`, holds
   through a saved scene, fixes the patch, and leaves an acceptable seam at a cave mouth.

## How to run

Godot 4.7.2, Compatibility. From this folder, with no display, always under `timeout` (a script
error leaves Godot sitting):

```
timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility -- --scene m1 --shots <dir>
```

Scenes: `compile` (every shader on a quad), `m5` (haze colour by room; `--limits` for the
instance-uniform limits; it writes `out/`, delete it after), `m1` (add `--nohaze` for the earlier spikes' no-haze
targets), `m2`, `m3`, `m3i` (per-instance uniforms in detail), `m4` (add `--lookup` for the room
lookup timing only). Each run builds its scene in code, saves pictures to `--shots` if given,
prints lines starting with the scene's name, and quits. For M2 with nine lights a mesh, put a
file `override.cfg` beside `project.godot` holding `[rendering]` and
`limits/opengl/max_lights_per_object=9`, run `m2`, then delete the file.

## Files

| File | What it is |
|---|---|
| `main.gd` | Builds every scene, measures, prints |
| `shaders/env_ground_light.gdshaderinc` | The record's Decision 7 include as written: fragment work, shade patch, `light()`. Switch `vlit_engine` picks the `v_lit` conversion. Ambiguities marked `CHOICE` |
| `shaders/env_baked.gdshader` | Grounded world surface on that include |
| `shaders/char_mover.gdshader` | Figure: the include with the patch compiled out, `v_sun` 0 |
| `shaders/fx_card_add.gdshader`, `fx_card_mix.gdshader`, `fx_card_mix_lit.gdshader` | Fight cards: added; see-through unshaded with the place light handed in (way A); see-through lit through the include (way B) |
| `shaders/fx_probe_instance.gdshader` | An added card whose fade is an `instance uniform` |
| `shaders/env_baked_room.gdshader`, `char_mover_room.gdshader`, `fx_card_mix_lit_room.gdshader` | M5: the same shaders with `ROOM_HAZE` (haze colour an `instance uniform`) |
| `shaders/env_baked_vhaze.gdshader` | M5 fallback: haze colour per vertex from `CUSTOM0.gba` |
| `shaders/fx_probe_many.gdshader`, `fx_probe_plain.gdshader` | M5 limits: 2,000 quads with and without instance uniforms |
| `shaders/yardstick.gdshader`, `ref_ground.gdshader` + `ref_light_spike.gdshaderinc`, `ref_shadow_spike.gdshader` | References copied from the two earlier spikes |
| `shaders/ref_shade_then_haze.gdshader` | Reference for B3: shadow first, then haze, as the record's sentence says |
| `textures/` | Paving and dressed stone from the light spike (not imported: `.gdignore`) |
| `shots/` | Ten kept pictures (below) |

## Findings

All on llvmpipe (OpenGL 4.5), Compatibility. Values are display values in 255. Speed not judged.

1. **M1: the record's function compiles as written and draws the yardstick** (mean 0.000, max 1,
   32 of 518 400 pixels, the same as the light spike's shader in this scene). With the patch,
   look C and movers: 0 pixels changed where `s` is 1, 0 pixels for a mover's shadow on `s` 0
   ground, 0 for a mover 3.2 m up. With no haze (as the earlier targets were measured) the patch
   keeps 0.403 / 0.405 / 0.410 at 0.15 m and 1.000 at 0.60 m (VC16(b) passes), and a broad
   caster's full shadow keeps 0.316 (green). The torch draws exactly as in the light spike
   (0 pixels differ with the patch off).
2. **M1: `to_light` or `engine_light` in `v_lit` makes no visible difference**: at most 1 in 255
   on 181 pixels with haze, 0 pixels without.
3. **M1: under haze the function is lighter than "shadow, then haze"** by 8 to 10 in 255 in a full
   shadow (h 0.17 to 0.56), whichever conversion. In the dark covered part under the day's haze
   the patch keeps 0.81 to 0.84 at 0.15 m (0.40 with no haze).
4. **M2: under the limit of 8, the dropped light is not the one farthest from the mesh's centre.**
   A ninth light that comes into reach is the one not drawn (no pop, but it never shows). When a
   drawn light ends, the dropped one appears in one frame (+5.3). On 8 m pieces each piece drops
   its own light, so a pool is cut at the piece border (a step of about 6 in 255; picture 02).
   With `max_lights_per_object` 9 all nine are drawn on one mesh and on pieces, one draw call.
5. **M3: one `render_priority` for all fight cards gives the true back-to-front result exactly; a
   fixed class order (fire after smoke) is wrong by up to about 110 in 255.** The engine sorts by
   distance from the eye's position: two cards 3 cm apart flip as the eye slides (a jump of 65),
   not as it turns.
6. **M3 haze: added card x (1 - h) is right** (error at most 1); mixed toward the haze it is off
   by 10 at 5 m and 72 at 30 m. **See-through card: colour toward the haze, alpha kept, is right**
   (0.2); alpha x (1 - h) is off by 10 and 32.
7. **M3 light: a see-through card lit through the shared function (way B) takes the torch**
   (48 to 101) and matches the unshaded way in sun exactly (116). Unshaded with the place light
   (way A) stays 48 under the torch; the authored colour glows (122). Both: 60 draw calls for 60.
8. **M3 fade: `instance uniform` works under Compatibility in 4.7.2** (exact, values reach the
   frame they are set; 60 draw calls for 60 cards). A MultiMesh colour also works (1 draw call)
   but does not sort its instances (a far dark card drawn over a near pale one, off by 129).
9. **M4: rule (i) pops** (57 to 58 in 255 in one frame on both floors at the door plane); **rule
   (ii) does not pop** (no frame step over 0.7) **but leaks** +30 to +37 onto the next room's floor
   behind the shared wall. The third room stays at +0.0 under both. Room lookup from a per-cell
   table: 0.14 us in a one-room cell, 0.74 us in a shared cell with an 8 m column index.
10. **M5: haze colour by room** (`--scene m5`, `--scene m5 --limits`). The colour as an
    `instance uniform` survives a packed-scene save and reload (4 of 4 meshes). Under a dark cave
    colour the patch keeps 0.38 to 0.45 at the feet (0.42 with no haze; 0.79 to 0.87 under the
    day's colour). The floor steps at the boundary by h x (day - dark), as predicted (31 to 36 at
    10 m, 57 to 65 at 20 m, 75 to 85 at 30 m from inside). A mover or card crossing steps the same
    in one frame. Moving the boundary 3 m inside does not shrink the step. **Limit: only 255
    instances in the whole scene can hold instance uniforms** (each takes 16 of the buffer's 4,096
    items, the driver's cap; raising `buffer_size` does not help); the rest silently show the
    default. 16 instance uniforms a shader at most. A MultiMesh takes one value for all its
    instances. The fallback tried here (haze colour per vertex in `CUSTOM0.gba`, fading over
    4 m) has no cap and turns the line into a 4 m gradient (largest step 10 to 19 at 10 to 20 m,
    against 62 to 65).
11. Not measured: speed on a real graphics card; Mobile and Forward+; particles' colour as the
    fade; a door that shuts; the cut-off at the next room's far door; a skinned figure.

Report with every figure: `/tmp/claude-0/s/486740622801/scratchpad/light/joined-report.md`
(session scratch; the findings above carry its substance).

## Pictures (shots/)

| File | What it shows |
|---|---|
| `01_joined_sun_shade_torch.jpg` | The record's function, patch and look C, day haze. Left: torch off; right: torch on in the covered part. Figure in sun casts its look C shadow; figure in shade stands on its patch |
| `02_nine_lights_on_8m_pieces_seam.jpg` | Nine lights over a 16 m floor cut into four 8 m pieces, top-down, limit 8: the faint line across the orange pool is the piece border where one piece drops a light the other draws |
| `03_card_order_and_haze.jpg` | Top: smoke/fire/smoke near to far with one priority (right) and with a fixed class order (fire drawn last, wrong); fire/smoke/fire with one priority. Bottom, cards at 30 m in haze: fire x (1 - h) (right), fire mixed toward haze (too bright), smoke colour toward haze (right), smoke alpha x (1 - h) (too faint) |
| `04_smoke_card_place_light.jpg` | A smoke card in the covered part: authored colour (glows), way A (dark, takes no torch), way B (takes the torch), way B with the torch off |
| `05_burst_covered_part_torch_on.jpg` | Before and after: a fire burst (two added cards, an orange light of reach 6) with two lit smoke cards, in the covered part, torch on |
| `06_burst_in_sun.jpg` | The same burst in sun |
| `08_cave_mouth_day_vs_dark_haze.jpg` | Cave mouth, boundary at the mouth, views 20 m from it. Top: outside looking in; bottom: inside looking out. Left: the cave's meshes with the day's haze colour; right: with the dark one |
| `09_cave_remedy_boundary_3m_inside.jpg` | The same with the room boundary 3 m inside the mouth |
| `10_cave_haze_colour_per_vertex.jpg` | The fallback: haze colour per vertex, fading from day to dark over 4 m inside the mouth; outside looking in, inside looking out |
| `07_doorway_rule_i_and_ii.jpg` | Top-down, rooms A, B, C. Rule (i) with the light 2 cm before the door plane, rule (i) one frame later (the pop), rule (ii) before the plane (B lit through the doorway and through the wall) |
