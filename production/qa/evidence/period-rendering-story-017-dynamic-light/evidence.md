# Evidence: Story 017, dynamic lights in the shared `light()`

> **Story**: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14)
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; written 2026-12-13T17:30:13). The suite `tests/picture/render_dynamic_light_picture.gd` passes 16 checks. The kept view `tests/picture/kept/torch_corridor.png` is the same picture as `torch_corridor.png` here.

## Verdict

**SIGNED OFF.**

The light lands where it should and in the right amount. It sits under the
haze. It never lights the haze itself. The torch reads as a soft, warm pool
with no edge and no shadow. Both criteria are met as the lead ruled them.
The story may leave In Review on this file.

Lead ruling 5: **the 2 m floor at 40 m is accepted.** No wider floor is asked
for. The reasons are under that still, below.

## What each still shows

### `light_clear_white_and_warm.png`

Four flat squares on a mid-grey ground. Left to right: white light 1 m over
the floor, warm light 1 m over, then the white light seen from 5 m and from
40 m. No haze.

- These are swatches, not renders. The suite fills each square with the
  centre colour it measured. So this still shows the numbers, not the look.
- White, 5 m and 40 m are the same mid grey. Without haze the eye's distance
  changes nothing. That is right.
- The warm square is a pale, dull amber. It is a tint, not a fire colour. It
  is well short of Ember. A torch's light should look like this.

### `light_hazed_near_and_far.png`

The same four views, drawn by the renderer, with the Spring wood's haze
figures. This is the still that shows the look.

- White 1 m and warm 1 m look as they do in the clear row. At 2 m the air
  takes about one level. Nothing is visible, as expected.
- The 5 m square shows the light as a soft pool. The centre is lightest. It
  falls smoothly to the corners. There is no ring and no step.
- The 40 m square shows a small lit floor in the middle of the engine's clear
  colour. Its centre is a little darker than the clear row's 40 m square.
  That drop is the haze taking its share. The floor's corners are darker
  than the clear colour round them, so a faint square shows. That is the
  card's edge, not a fault in the light.
- No haze colour is drawn anywhere. That is by design: the fixture draws
  only what the light adds. "Never on the haze" is carried by the haze-whole
  check (adds 0) and by deliberate break 1, not by this picture.

**Ruling 5, the 40 m floor.** I accept it. At 40 m the 10 degree camera sees
about 7 m. The 2 m floor is about 18 of 64 pixels. The measured centre sits
9 pixels inside its edge. At 1 m over the floor the light's pool is mostly
spent within 1 m of its centre. A wider floor would add only a dimmer ring.
It would not change the measure, and it would not show the haze, which this
fixture does not draw. The still does its job: the 40 m centre is visibly
dimmer than the same light unhazed. A floor that recedes into drawn haze is
a different still. I ask for it under story 015 below.

### `torch_corridor.png` (and `tests/picture/kept/torch_corridor.png`)

The stand-in corridor, 3 m wide and 12 m long. It is lit only by the party's
torch: strength 1.5, reach 8 m, colour (1, 0.86, 0.68), 1.3 m up and 1 m
ahead. No sun, no bake, no haze.

- A warm pool lies on the floor and on both walls near the camera. It is
  soft and round. It has no edge and casts no shadow. That is the owner's
  ruling of 2026-12-12 and Section 2's "Only movers move the shadows".
- The light falls off smoothly down the corridor. Past about 6 m it is gone.
  The end of reach draws no ring.
- The two walls take the same warm light differently. The tan wall goes a
  strong orange. The blue-grey wall goes a neutral grey-olive. That is
  colour as a consequence of surface and light (Section 4). It is right.
- The floor's tiles keep their checker under the light. Light and dark tiles
  both read in the pool.
- The far half of the corridor, the ceiling and the end wall are black.
  There is no bake or sun yet, so nothing else lights them. Lead ruling 4
  owes this to stories 015 and 019. It does not block 017: the torch adds
  to a place's light. It is not the light that keeps a place above black.

**Against the owner's mood reference.** Image 06 (dungeon with a brazier) is
near darkness with one fire. The stone near the fire takes a warm, low,
brownish light. The corridor's pool has the same warmth and the same soft
fall. The difference is the far dark. In image 06 the far arches keep a deep
warm brown that still reads. Here it is black. That is the bake's job, as
above. The README's line "fire is the only warm light" is met: the torch is
the only light here, and it is warm.

## Against the criterion

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| White light 1 m over 0.5 grey, no bake: 127 within 2 | 128 128 128 | Mid grey, flat | Yes |
| Warm (1, 0.86, 0.68): 127, 108, 84 within 2 | 128 109 85 | Pale amber tint, not fire | Yes |
| With haze, 5 m (production figures, lead ruling 2) | 126.0 against 126.3 | Soft pool, smooth fall | Yes |
| With haze, 40 m (production figures, lead ruling 2) | 112.0 against 112.7; clearly under the clear 40 m | Visibly dimmer than the clear row's 40 m | Yes |
| Adds nothing where the haze is whole | 0 0 0 | Not in a still; carried by the check | Yes, on the record |
| Fall-off at 3 m and 6 m; a light under the floor adds nothing; dark bake | All within 2 | Not in a still | Yes, on the record |
| Torch lights the world, no shadow (owner ruling 2026-12-12) | Kept view passes | Warm pool on floor and both walls, no shadow | Yes |

ADR-0002 Decision 9's spike figures (120.5, 126.0, 22.9, 40.9) are not the
test. Lead ruling 2 replaced them with the same property worked from the
production haze. I agree. The property is what matters to the look.

**Against the art bible.**

- Section 2, "Only movers move the shadows": a torch lights in its own colour
  and casts no shadow. It does.
- Section 2, "The place owns the light": a light adds while it lasts and
  never regrades. The torch only adds. Nothing else in the frame changed.
- Section 4, "The key is only ever a pale tint" and Ember as made light: the
  torch's light is a pale warm tint. The flame itself, when drawn, may be
  Ember. The light it throws is not.
- Section 4, Regions: no blue-green shade against an orange light. The
  stand-in's blue-grey wall is a test colour, not a region's shade. Under the
  torch it went neutral, not blue-green. No conflict.

## Notes for later light stories

These do not block 017.

1. **Every later light still: draw it, and name the ground.** The clear row
   here is filled swatches. A swatch proves a number but not a look. Keep
   at least one drawn view of each case. Behind a small lit patch, set a
   named colour (black, or the place's haze), not the engine's default
   clear colour.
2. **The torch on Ochre and Mortar must stay below the flame.** On the tan
   wall the torch went a strong orange. On real Ochre or Mortar near the
   torch, the lit stone must stay below the flame in value and in
   saturation. Ember is the brightest made light in a scene (Section 4,
   "Constraints between sections"). Check this in the first real room.

### Story 015, the sun

- When the bake and sun are in, re-keep `torch_corridor` with a reason. The
  far end must then fall to the place's shadow tone, never to black
  (Section 2, Enclosed ground; my 014 note 1: keep darks above about 0.03).
  Send me that still.
- In that still the torch pool must still read. In enclosed ground the
  shadow tone is `#283028`. The pool should be clearly the lightest ground
  short of the flame, with a soft fall into the shadow tone.
- A torch of strength 1 at 1 m equals the full sun. In a sunlit held place
  that may push pale stone to white. Draw a torch on a sunlit Mortar floor
  and check it does not clip. If it does, how bright a torch is in daylight
  is a design call for the lead, not a shader fix.
- My 014 note 4 asked for one floor receding from 0 to 400 m. Light it with
  a torch near the camera and one at 40 m, with the haze tone drawn. The far
  pool must sink into the air. It must not glow through it.

### Story 018, the patch

- The patch darkens the torch's added light at the feet. A torch has no
  shadow, so the patch must stay centred at the feet. It must not lean away
  from the torch. Anything that looks like a directional shadow from a torch
  breaks Section 2.
- Keep a drawn still of a figure in shade, under the torch, from the party's
  view. The patch must read as grounding, not as a hole.

### Story 019, the shadow keep

- Keep one still where the torch's pass, a mover's shadow and its patch all
  meet on one spot. The point must hold its keep and must not crush toward
  black. Measure it against 0.03, as in my 014 note 1.

### Story 023, see-through cards

- A smoke card under the torch should brighten in the torch's warm colour,
  not to white. Without the torch it must not glow: smoke in the dark is
  dark.
- Keep a still with the torch off and on, side by side. Add one where the
  card stands half past the torch's reach. The fall across the card must be
  as smooth as the fall across the floor here. No line where the card meets
  the floor's pool.

### Story 030, masks

- Section 2 lets a light show behind a shared wall within its reach. The
  leak still must read as light through a joined room, not as a fault.
- The far-door cut-off must not draw a hard line on a floor that the light
  would still reach. Where the cut must happen, the door frame should hide
  it. Send me both stills, drawn from the party's height at the game's
  60 degree view.
