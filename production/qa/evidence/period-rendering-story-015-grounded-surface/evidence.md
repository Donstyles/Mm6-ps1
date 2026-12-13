# Evidence: Story 015, the grounded surface and the sun's call

> **Story**: `production/epics/period-rendering/story-015-grounded-surface-and-the-suns-call.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14)
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; written 2026-12-13T17:51:45). The suite `tests/picture/render_grounded_surface_picture.gd` passes 30 checks. Views are drawn by the renderer on a named near-black ground (0.04, 0.05, 0.05), enlarged 3 times. The kept view `tests/picture/kept/torch_corridor.png` is the same picture as `torch_corridor_with_sun_and_bake.png` here, at a different size.

## Verdict

**SIGNED OFF.**

A grounded surface draws the plain picture. The sun's shadow falls only where
the bake found sun. It keeps its share of the light, never less. It sinks into
the haze as the haze thickens. Both criteria are met as the lead ruled them.
The story may leave In Review on this file.

Lead ruling 3, **the torch that clips to white in daylight: accepted for now.**
It does not block 015. The shader adds light as it should. How bright the
party's light is under the sun is a design call. It is owed before any sunlit
place with a torch is shown as a look. The visual rule it must meet is under
that still, below.

My story 017 asks of 015 are all met: the corridor re-kept with a sun and a
bake, the torch on a pale sunlit floor, and one floor receding from 0 to 400 m
with a near and a far torch.

## What each still shows

### `plain_corridor_unshaded.png` and `plain_corridor_grounded.png`

The stand-in corridor, a checker of tan and olive tiles on floor and walls. One
is drawn with every grounded shader forced unshaded. The other is drawn with
`spatial_env_baked` and a sun.

- The two are the same picture to my eye. Same tiles, same values, same soft
  fall of the bake down the walls.
- Nothing is brighter or darker in the grounded one. There is no highlight and
  no ambient lift. The sun adds nothing where nothing casts.
- That is the point of the story. A place looks as its bake says until a mover
  casts on it.

### `caster_over_s0_ground.png`

A 6 m box held 3.2 m over a pale grey floor whose bake found no sun (`s` 0).
The sun is straight down.

- The floor is one flat pale grey. No shadow is drawn.
- That is right. Where the bake found no sun, a mover has no sun shadow
  (Section 2, "Only movers move the shadows"). Its grounding there is the
  patch at its feet, which is story 018's.

### `caster_over_s1_ground.png`

The same box over open ground (`s` 1), no haze.

- A broad shadow lies on the floor. It is a cool mid grey on a pale grey
  ground. It leans a little blue, from the keep of 0.30, 0.32, 0.36.
- It reads as shade, not as a hole. It is well above black.
- The lean is the Spring wood's: "the shade is a dim grey that leans cool"
  (Section 4, Regions). No blue-green is set against a warm light.
- The side edges show stair steps. That is the 3 times nearest enlargement
  and a far edge seen at a low angle. The edge's look is story 016's.

### `caster_shadow_under_haze_h12.png` and `caster_shadow_under_haze_h52.png`

The same shadow with the haze taking 0.12 and then 0.52 of the ground.

- At 0.12 the shadow is nearly as strong as with no haze. The ground has a
  faint grey-green veil.
- At 0.52 the shadow is faint. The ground and the shadow both lean toward the
  pale grey-green air. The shadow still reads as a shape.
- The haze lies over the shadow. The shadow does not cut through the haze.
  That is Section 4: haze is distance, and a far shadow is veiled like any far
  thing.

### `torch_corridor_with_sun_and_bake.png` (and `tests/picture/kept/torch_corridor.png`)

The torch corridor from story 017, now with a sun and a baked shade of 0.30.
Test colours on the walls: pale blue-grey and lavender on the left, tan and
olive on the right, a red-orange end wall, a green cube and a pale window card.

- **The far end is no longer black.** The ceiling falls to a dark plum grey.
  The far floor is 78 69 50 and the end wall 137 85 33. Both sit well above
  the crush (my 014 note 1). This was my 017 ask. It is met.
- **The torch pool still reads.** The near floor tiles are the lightest
  ground. The light falls smoothly down the corridor with no ring. The near
  walls carry the warm lift. The pool is softer than in 017's still, because
  the bake now lights the whole corridor. That is right: the torch adds to a
  place's light, it is not its only light.
- **One thing to watch.** The near tan wall on the right goes a strong
  orange, close to the top of red. It is a test colour, not Ochre. My 017
  note 2 stands: on real Ochre or Mortar near a torch, the lit stone must stay
  below the flame in value and in saturation.
- A sun in a corridor is a test's choice. Real enclosed ground has no sun
  (`s` 0). There the pool will stand out more against the shadow tone.

### `sunlit_floor_no_torch.png`

A pale floor in full sun, no torch. Flat warm pale grey, 190 182 168. Close to
Mortar (`#D0C8B0`) under a pale key. Correct.

### `torch_on_sunlit_floor.png`

The same floor with a torch of strength 1, 1 m over it.

- The middle of the frame is a flat white disc, 255 255 255. It fades out to
  a pale cream at the corners.
- The disc has no warmth left. Its centre is white, not a warm tint.
- **This fails the look.** It breaks three rules. The key is only ever a pale
  tint (Section 4). Palette hexes are ceilings and only Ember and effects may
  pass them (Section 4, Primary palette). Fire is the only warm light (owner's
  references, 2026-12-13): a white blob is neither fire nor warm.
- **It is not the shader's fault.** The shader adds the torch to the sun, as
  ADR-0002 says. A torch of strength 1 at 1 m equals the full sun. My 017
  note said a clip here would be a design call, not a shader fix.
- **Ruling 3: accepted for now.** The fix belongs to system 11, Spells and
  schools, or wherever the party's light is designed. See "Torch in daylight"
  below for the rule it must meet.

### `floor_receding_no_haze.png` and `floor_receding_into_haze.png`

One floor from 0 to 400 m. A torch pool at 3 m and one at 40 m. One still
without haze, one in the Spring wood's haze.

- **No step.** The floor's tone changes smoothly all the way out. I see no
  band and no join. The measured worst row step is 1.07 in 255. This was my
  014 note 4. It is met.
- The far edge of the floor shows a polygon outline against the black ground.
  That is the floor's own edge at 400 m, not a step in tone. A real place ends
  in terrain and sky, not a black card.
- With haze, the far floor turns a pale grey-green. It does not turn into the
  haze whole. Same as 014's 300 m square.
- **The near pool** is a soft warm oval at the bottom of the frame. No ring.
  It falls smoothly into the floor.
- **The 40 m pool** is a thin warm line near the horizon. Without haze it is
  a faint warm streak. With haze it is fainter still. It sinks into the air.
  It does not glow through it. That is what I asked for in 017. Ruling 5 of
  the Completion Notes: the faint pool is right. It is a sliver because the
  floor is seen at a grazing angle at 40 m, not because the light is weak.

## Against the criterion

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| No mover, no dynamic light: grounded matches unshaded, 0 in 255; `l1` mean 0.000, max at most 1 | Mean 0.000, worst 0 | The two corridors are the same picture | Yes |
| Caster over `s` 0 ground changes 0 pixels | 0 pixels | Flat floor, no shadow | Yes |
| Open `s` 1 ground, no haze: full shadow keeps `shadow_keep` of its light within 0.02, never darker | 0.298, 0.320, 0.361 for 0.30, 0.32, 0.36 | Cool mid-grey shade, well above black | Yes |
| Under haze, h 0.12 and h 0.52 (property worked from the ADR formula, lead ruling 1) | Within 0.003 of the formula | Shadow strong at 0.12, faint but whole at 0.52, veiled by the air | Yes |
| Retained stills of plain and grounded views and both casters | Present, drawn, on a named ground | | Yes |

Lead ruling 1 (the ADR's 0.679 and 0.988 are not reproducible): I agree, as in
story 017. The property is what the eye sees: the shadow fades as the air
thickens. The still shows that.

Lead ruling 2 (`shadow_keep` read in light, 0.30, not in display value,
0.576): I agree for the shader. For the look, note that the eye sees the
display value. A keep of 0.30 in light is a shade a little more than half the
lit value on screen. On this pale ground that reads as a clear, soft shade,
not a dark hole. That is what Section 2 asks of a mover's shadow.

**Against the art bible.**

- Section 2, "The place owns the light": with nothing casting, the place looks
  exactly as its bake says. Met.
- Section 2, "Only movers move the shadows": the sun's shadow falls only where
  the bake found sun. Where it found none, no sun shadow. Met.
- Section 2, the mover's shadow "in the region's shadow tone": the shadow
  leans cool grey, the Spring wood's shade. Whether it lands on each region's
  tone is for 019 and 029 (notes below).
- Section 2, Enclosed ground, "never to black": the corridor's far end is a
  dark shade, not black. Met.
- Section 4, haze is smooth: the receding floor has no step. Met.
- Section 4, the key is a pale tint: not met by a torch on a sunlit pale
  floor. Accepted for now under ruling 3. Not a fault of this story's code.

**Against the owner's references (mood only).** Image 06, the dungeon with a
brazier: the far stone keeps a deep, warm shade that still reads. The
corridor's far end now does the same. Image 08, the boardwalk in misty pines:
mist gives the far ground its distance. The receding floor sinks the same way.

## Torch in daylight (lead ruling 3)

This is the visual rule for whoever designs the party's light under the sun.
It is not for 015.

- In a sunlit place the party's light must never take a surface to 255 in any
  channel.
- On sunlit Mortar, the pool must keep a warm lean (red above blue at its
  centre). It is a faint warm lift, never a white disc.
- Dimming the party light by the place's daylight, as the lead suggests, is a
  good way to get there. Turning it off under open sky would also meet the
  rule.
- Until this is ruled, no still with a torch in a sunlit place is signed off
  as a look.

## Notes for later stories

These do not block 015.

### Story 018, patch and skirt

- **The handover between sun shadow and patch.** Where `s` runs from 1 to 0,
  under an eave or at a canopy's edge, the sun shadow fades out by `s`. The
  patch must fade in over the same ground. There must be no strip where a
  mover has neither, so it floats. There must be no strip where it has both
  at full, so it is doubled. Keep a drawn still of a figure walking from sun
  into shade across an `s` ramp.
- The patch must stay centred at the feet and must not lean away from any
  light (my 017 note stands).
- The skirt must meet look C's edge with no second step. One soft edge, not a
  dark core inside a lighter rim. See story 016's evidence for why the skirt,
  not look C, carries the creature's wider edge.

### Story 019, the shadow keep

- **The uncaught break (lead ruling 4).** With `engine_light` in place of
  `to_light` in the `v_lit` split, the suite still passed. On a dark bake the
  two curves part, and the shadow would keep the wrong share. Add the case on
  a dark bake, as the lead ruled. Keep a still of it.
- **The shadow on each region's tone.** Section 2 asks for a mover's shadow in
  the region's shadow tone. The tone table is measured on Lichen grey. Keep a
  still of a full shadow on Lichen grey (`#98A088`) under the Spring wood's
  keep, beside a patch of the table's tone (`#486058`, not yet ruled). I will
  judge how close it lands. Repeat per region when each region's keep is set.
- The torch, a shadow and a patch on one spot: hold the keep, and stay above
  about 0.03 in display value (my 014 note 1, my 017 note).

### Story 020, blend surfaces

- Repeat this story's plain-picture check for each kind: blended ground,
  cut-out leaves, facing sprays. With nothing casting, each must draw what an
  unshaded twin draws.
- A shadow's edge crossing from plain ground onto blended ground must show no
  step at the join.
- A shadow on a cut-out leaf card must not draw the card's square outline.
  Only the leaves take it.
- Under haze, a shadow on a blend surface fades as on the ground here.
- The torch on a pale blend surface in sun has the same clip risk as above.

### Story 029, the manifest's sun

- `shadow_keep` comes from the manifest, per region. Never typed into a
  scene.
- **Point the sun the way the bake was lit.** If the moving shadows fall one
  way and the baked soft patches another, the frame has two suns. That breaks
  "one soft shadow language" (Section 2, Principle 3).
- Static world meshes must have casting off (lead ruling 5). A wall that
  casts the sun's map shadow would lay a second shadow, with a drawn edge,
  over the bake's soft one. Section 4 says no shadow in the world's light has
  a drawn edge.
- The first real sunlit place with the party's torch lit needs the daylight
  rule above settled first.
