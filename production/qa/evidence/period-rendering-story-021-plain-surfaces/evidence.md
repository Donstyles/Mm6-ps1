# Evidence: Story 021, sky, water, falls, mist and glows, their order, and the sun flecks

> **Story**: `production/epics/period-rendering/story-021-plain-world-shaders-and-their-order.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14). One round.
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; written 2026-12-13T19:07:43). The suite `tests/picture/render_plain_surfaces_picture.gd` passes 84 checks. I read the fourteen stills and the stamp, and the owner's references of 2026-12-14. Of the code I read `src/render/shaders/env_dapple.gdshaderinc` whole, to check the fleck values and how the flecks enter the light, and the `uniform` and `render_mode` lines of the four plain shaders, to see which texture slots exist for the fidelity owed below. Nothing else.

## Verdict

**SIGNED OFF.**

The four plain surfaces take no light and no shadow of their own. Under
the water, the torch's pool and a caster's shadow show as the floor seen
through it, and with the floor gone nothing changes at all. The sky is
untouched by the torch and by the shadow thrown at it. Water, fall, mist
and glow give one colour where they overlap, whichever is nearest. A glow
in half haze is half as bright and keeps its hue. The sun flecks lie on the
ground, the trunk and the cards, are still, and read as sun through leaves,
not as shapes thrown by the cards. Nothing is crushed to black and nothing
sits above the shadow tone.

Two of the questions cannot be fully answered from these stills, and I say
so below rather than pass them by eye: whether the flecks are "a little
dimmer and less orange than a pool" (no pool is in any frame), and how the
water, the fall, the mist and the sky look at the owner's fidelity (every
one of them is a flat stand-in here). Both are owed to named later work and
neither is this story's to settle. The story may leave In Review on this
file.

## What each still shows

The water stills are a measuring room: a flat grey floor, near black round
it (the fixture's clear colour, not a place's distance), the sky as a flat
quad at the back, a glow card on the left and a fall with mist on the
right. The surfaces carry no texture (each shader's texture slot is at its
white default), so these stills judge light, cover and order, not the look
of water.

### `water_over_floor_torch_off.png`

- The water is a flat teal-grey band lying on the grey floor at 0.55
  cover. No highlight, no reflection, no edge line. It reads as a sheet of
  still water over a bed, never as a mirror (Section 6).
- The glow card reads as a flat warm orange. Where its lower corner
  overlaps the floor's edge it adds onto the grey and goes pale yellow:
  that is `blend_add` doing what it should.
- The fall is a pale grey-blue card; the mist below and behind it is a
  darker grey veil. Both read as see-through.
- **Met** as the baseline.

### `water_over_floor_torch_on.png`

- The torch's warm pool spreads on the floor and runs on under the water
  without a break: the water's centre goes lighter and greener, as a bed
  lit through clear water would. The pool's shape inside the water is the
  same soft round as outside it, only veiled.
- The sky, the fall, the mist and the glow do not change. The water's own
  surface takes no light; all of its change is the floor's (the suite: each
  pixel (1 - 0.55) of the floor's own change, within 0.9 in 255).
- **Met.** Water over a lit floor.

### `water_over_floor_caster_shadow.png`

- A soft oval of shade lies on the floor under the water and shows through
  it as a darker teal. Its edge is soft, the same wide soft edge as every
  mover shadow in the bible (Section 2, "Only movers move the shadows").
- The second caster, aimed at the sky, leaves no mark on it. The sky stays
  one flat value.
- The shade under the water is a deep teal, not black: about a third darker
  than the water round it, with its hue held.
- **Met.** Water over a shadowed floor; the sky takes no shadow.

### `water_floor_removed_torch_on.png`

- With the floor gone and the torch on, the water is a dark green over the
  near black, and the sky, fall, mist and glow are as in the torch-off
  still. The torch has nothing to light and so changes nothing.
- Over a dark bed the water goes dark but keeps its green: 0.55 of its own
  colour sets how dark it can go. In a place, still water over a dark bed
  will read as a dark floor, which is what the owner's pond (env-04) and
  `pasted-26.jpg` show.
- **Met.** The water itself takes no light.

### `four_overlapping_water_nearest.png` and `four_overlapping_water_farthest.png`

- Nested squares on grey: the outer rings show which surfaces overlap at
  each step, and so differ between the two stills, as they should when the
  nearest surface changes. The centre, where all four overlap, is the same
  pale lilac in both. By eye I cannot tell the two centres apart; the suite
  puts the worst of 24 depth orders 2.0 in 255 from water, fall, mist, glow
  composited by hand, and shows that 23 of the 24 would differ by 6 or more
  if drawn back to front.
- The order itself is the right one for pictures. Mist after falls means
  spray at a fall's foot veils the fall, as in env-04. A glow last means a
  made light is never dimmed by a blended sheet in front of it; see "Owed"
  for the one case where that is wrong (a glow behind a mist card).
- The test colours (teal, lilac, pink) are measuring colours, not the
  palette.
- **Met.** The fixed order holds in every depth order.

### `glow_clear_air.png` and `glow_in_haze_h50.png`

- In clear air the card is a flat warm tan-orange on black.
- At h 0.5 it is the same hue at half the value: a warm brown, never grey
  and never pale. No haze colour is mixed into it (the suite: worst 0.5 in
  255 from clear x (1 - h)).
- By eye I see a faint rounded line near each corner of the hazed card. The
  suite measures every one of its 2304 pixels within 0.5 in 255 of
  clear x (1 - h), so it is at most one 8-bit step, where the haze's ramp
  across the card crosses a value. Not a fault here.
- On black the hazed card looks muddy. That is the fixture: in a place, the
  card adds onto the haze behind it, so a far lamp in haze reads as a warm
  tint on pale air, paler and weaker than a near one. That is the bible's
  rule that the far thing is paler than the near thing, and it is the right
  look for a light in mist. It is owed in a place, below.
- **Met.** The glow sits right in clear air and in haze.

### `flecked_shade_spray_and_card.png` and `shade_spray_and_card_no_flecks.png`

Story 020's sign-off still: the eye at 1.6 m in green shade (s 0) over
the light spike's paving, a stone trunk, the cut-out card on the left and
the spray on the right, then the same with no flecks.

- **On the ground.** Soft, slightly squashed warm spots of mixed size,
  merging into one another in clusters, with whole stretches left empty
  (most of the near foreground is bare). They lie flat on the paving and
  follow its perspective, round on the ground as the bible asks. They read
  as sun through a roof of leaves. Without them the same view is a flat,
  dead olive; with them it is a wood floor.
- **On the trunk.** Warm patches run up the trunk's face as long soft
  streaks, longer than the ground's spots, and a lit patch on the ground at
  its foot meets a lit streak on its lower part. "Drawn long up a trunk."
  **Met.**
- **On the cards.** The card on the left stands mostly in a fleck and
  carries a large lit share; the spray on the right stands mostly between
  flecks and is dark with a few lit streaks. That reads as one card in a
  patch of sun and one in shade, which is how a wood is. The card's lime is
  the spike's test card's green under warm light, not a leaf colour; a real
  leaf card is owed below.
- **Not a shadow thrown by the cards.** Behind neither card is there a
  dark shape of its outline, and the pattern runs past both without a gap
  or a change. The cards cast nothing (they stand in shade at s 0), and the
  flecks are light on the shade, not dark on light. **Met.**
- **Still.** A still cannot show motion. The suite does: world time 0 and
  1234.5 s differ in 0 pixels, and with the eye moved 1.7 m sideways the
  ground, the card and the spray differ by 0 where the views overlap. So
  the flecks are fixed to the world and not to the eye or the clock.
  "Flecks do not move. They are world light." **Met.**
- **Colour.** On the green shade they read straw to pale khaki: warm, but
  not orange and not fire. Against the shade (a dim green-grey) that is the
  bible's Spring wood pairing, shade cool and light warm, with no
  illustration's blue-green against orange. **Met by eye.**
- **Strength.** They are the lightest ground in the frame, about three
  times the shade at their brightest. They do not clip. Whether they are
  "a little dimmer ... than a pool, so that the pools stay the lightest
  ground" cannot be judged: there is no pool in any still. The figures are
  the look test's (finding 11 tuned them against its pools for exactly this
  rule), and lead ruling 2 makes them the place's. **Accepted as the
  starting figure; the pool comparison is owed**, below.
- The far edge of the ground is flecked as brightly as the middle, against
  the flat dark backdrop, because these stills carry no haze. In a wood the
  haze closes within a stone's throw. Owed with the wood's haze.

### `flecks_s1_open.png` and `flecks_s1_full_shadow.png`

Top down, s 1, weight 1, grounded ground left and blended ground right
(the two are the same grey here), a flat card and a spray.

- Open: cream spots on grey, with the slow noise leaving the lower half
  bare. On a mid-grey open bake the flecks are close to white; this is a
  stress fixture (full weight on ground the sun already reaches), not a
  wood.
- Full shadow: everything sinks to the cool blue-grey keep. The flecks sink
  with it and stay visible inside the shadow as dimmer taupe spots. The
  suite puts the worst flecked pixel 1.0 in 255 from the keep line on the
  ground, the blend, the card and the spray. So **nothing is lifted past
  the shadow tone** as ADR-0002 defines it (the keep share of the open
  value). Nothing is crushed: the darkest shaded ground holds a blue-grey,
  the darkest shaded leaf an olive green.
- One look question is raised, not failed: because the shadow scales the
  flecks with the bake, the fleck pattern is still seen inside a mover's sun
  shadow at about a third of its strength, warm spots in a cool shadow. A
  fleck is sun, and a body standing in the sun's way would take it out
  entirely. In a closed wood this does not arise (no sun share, only the
  patch). Where it can arise is owed below.
- **Met** for this story (the story 020 carry-over: the flecks never lift a
  shadow past its keep).

### `flecks_s0_open.png` and `flecks_s0_patch_at_full.png`

- At s 0 the open view matches the s 1 one, as it should.
- The patch at full darkens a broad soft area at the centre, flecks and
  ground and the left card together, to the cool keep, with a wide soft
  fall-off. That is contact shade, and darkening the flecks with it is
  right: the patch is the dark under a figure, and a fleck under a figure's
  feet is under the figure.
- **Met.** Nothing lifted, nothing crushed.

## Against the criteria

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| Torch 1 m over water on a grounded floor: all change under the water is the floor's; floor removed changes 0 pixels | 0 pixels with the floor removed; under the water (1 - 0.55) of the floor's change within 0.9 in 255 | The pool runs on under the water; with no floor, nothing changes | Yes |
| A caster's shadow on the floor shows through the water | Within 0.9 in 255, over 9744 pixels | A soft dark teal oval under the water | Yes |
| The sky changes 0 pixels under the torch and the shadow | 0 of 18762 | The sky one flat value in all four water stills | Yes |
| Water, fall, mist, glow in every depth order draw as water, falls, mist, glows | Worst 2.0 in 255 over 24 orders | The two centres the same lilac | Yes |
| A glow at h 0.5 within 2 in 255 of clear x (1 - h), never greyed | Worst 0.5 in 255 | Same hue at half value | Yes |
| Story 020 ruling 6: the flecks never lift a shadow past its keep | Worst 1.0 in 255 from the keep line, eight cases | Flecks sink with the ground | Yes |
| Story 020 sign-off: a spray and a card in flecked shade, flecks on ground and trunk, still, not a cast shadow | 0 pixels over time; 0 with the eye moved | As described above | Yes |

## Against the art bible

- Section 2, "How a wood is lit": soft, slightly squashed spots of mixed
  size that merge, whole stretches empty, round on the ground and drawn
  long up a trunk, never moving. Met. "A little dimmer and less orange than
  a pool": not judgeable here; owed.
- Section 2, "Only movers move the shadows": no scenery moves a shadow; the
  flecks are still; the water's shadow is the floor's. Met.
- Section 2, a torch lights "in [its] own colour and cast[s] no shadow":
  the torch warms the floor under the water and leaves the plain surfaces as
  they were. Met.
- Section 2, the Enclosed ground row, "never to black": nothing in any still
  goes to black but the fixture's own clear colour. Met for what is shown.
- Section 4, regions: shade leaning cool, light leaning warm, no blue-green
  against orange. Met by the flecks in green shade.
- Section 6, water "a flat band ... never mirror-like": flat and never a
  mirror. Met. "In a lighter step of the region's haze hue": the stand-in
  teal is darker than the floor round it. It is a measuring colour, not a
  place's, so it is not judged; the water's colour and the conflict with the
  owner's references are owed, below.
- Section 6, "Every world texture is read with linear filtering and
  mipmaps": the water and fall slots have mipmaps. The sky's and the glow's
  slots and the fleck pattern have none. None shows a fault in these stills.
  Owed, below.
- Principle 1, no glow as a sign: these shaders give a glow for a made light
  (and, per the owner's creature reference, glowing eyes). Nothing here
  uses one to mark a way. Met.

## Owed to later stories

None of these blocks 021.

### Story 022, fight cards

- The glow's order point applies to fight cards too: they draw after the
  mist, so a burst behind a mist card shows through it unveiled. Judge it
  with the first mist a fight can happen behind, beside Decision 10's
  waterfall limit.
- Lead ruling 4: judge added cards at their real colours, not at 0.2 and
  up.

### The place-pipeline epic (story 030 or the first wood), the sun flecks

- **Flecks against a pool.** Keep one still at the party's eye, at the
  game's 60 degree view and at 75, with a pool of plain sun and flecks in
  the same frame, in the wood's own haze. The flecks must be a little
  dimmer and less orange than the pool, and the pool the lightest ground.
  This is where `dapple_rgb` (0.9, 0.74, 0.48) is judged for real, when it
  moves to the manifest (lead ruling 2). If they compete, lower the value
  first, then the warmth.
- **A mover in flecks.** Where a bake gives both a sun share and a fleck
  weight (a canopy's ragged edge), keep a still of a creature's sun shadow
  over flecked ground. If the flecks still showing inside the shadow read as
  a dark glass laid over lit ground rather than as a body standing in the
  sun's way, take it to the technical-artist: the alternative is that a sun
  shadow removes the fleck light entirely rather than scaling it. I do not
  decide that here; it is a trade-off with the keep rule that ADR-0002
  settled.
- **Far flecks while walking.** The pattern has no mipmaps, on purpose (the
  look test: averaged out, far flecks fade to nothing). It is light, not a
  surface, so the bible's mipmap rule does not bind it directly, but what
  that rule guards against does: a far road whose flecks crawl or sparkle as
  the party walks. Look at it moving, in a real wood, with its haze.
- **A real leaf card and a real bark trunk** in flecked shade, at 1 m and
  at 8 m. The test card's lime cannot say whether a lit leaf card stays
  within the wood's low colour.
- **A wall nearly edge-on to the sun** carries the flecks as streaks (look
  test, view 6). Judge it where it first happens.

### The place-pipeline epic, water and the owner's references

- **Water's look is not settled, and the owner should be asked.** The bible
  writes water as a flat band in a lighter step of the haze hue. The owner
  has now sent water three ways: a patterned teal (`pasted-10.jpg`), still
  dark water as a floor (`pasted-26.jpg`), and in env-04 a dark green pond,
  softly mottled, with lily pads and reeds standing on and out of it and no
  drawn shoreline. These do not agree with the bible's lighter band. The
  shader carries `water_tex`, so any of them can be met without a new
  shader; the colour, the cover and the bed's darkness are the place's.
  This is recorded for the owner and the creative director; the bible is
  not mine to change in this file.
- **Fidelity owed (env-04):** a dark still surface with a soft photo
  mottle, lily pads as hard-edged cards lying on it, reeds as standing
  cards, and the bank meeting the water with no line. Never a mirror.
- **Water in haze.** These stills carry no haze. Keep a still of water in
  the room's haze at 10 m and at the far end of a view.
- **Authoring rule for falls over water.** Water writes no depth and falls
  and mist draw after it, so any part of a fall or mist card that runs below
  a water surface in view shows over the water as if above it. A fall's
  card ends at the water line; its foot is hidden by its mist, not by the
  pond. The level tools should check it, as the winding check in story 020.

### The place-pipeline epic, the waterfall

- **Fidelity owed (env-04, `pasted-12.jpg`, `pasted-25.jpg`):** a sheet
  streaked downward, lighter at the lip, with broken edges rather than a
  card's straight edge, the rock faintly through its thin margins, and pale
  spray at its foot where the mist card stands. `fall_tex` (mipmapped,
  tiled 2.2 by 5.5 m) is the slot for it.
- **Whether a fall moves** is not decided. Lead decision 10 says nothing
  here animates. The owner's falls read as moving water, and a streaked
  sheet held still may read frozen in a place where nothing else moves. A
  fall casts no shadow, so Section 2's rule is not touched either way. If
  it moves, it reads `world_time` and Validation 22's held-world check is
  added (Implementation Notes). This goes to the owner through the lead.

### The place-pipeline epic, the sky (and ruling 5)

- **Fidelity owed (env-01, env-03, env-04, env-06):** a painted sky,
  heavy and overcast, with big cloud shapes, lighter toward the horizon and
  softening into the far haze so the last mountain layer and the sky meet
  with no line. These stills show only a flat quad, so `horizon_soft` 0.2
  has not been seen. Keep a still of the dome with a painted texture over
  three haze layers, at 60 and 75 degrees.
- Section 2: open sky outshines sunlit stone. In a wood the dome must stay
  out of the frame on the way to a lit threshold. That is a placement rule,
  not a shader one, but the first sky still should show it.
- `sky_tex` has no mipmaps. A painted dome is seldom shrunk on screen, but
  story 028 should say so or add them.
- The dome is wound toward the eye inside it (lead ruling 5).

### The first place with mist

- The stand-in mist has straight card edges. In every owner reference
  (env-01, env-02, env-05, env-06) mist has no edge anywhere. A mist card's
  texture fades to nothing on every side, and the line where a card cuts the
  ground or a wall must not show. `depth_draw_never` does not hide that
  line. If soft edges against geometry are not possible under
  Compatibility, mist cards are placed so they never cut a surface in view.
  Technical-artist to say which.
- **A glow behind a mist card** is not veiled by it (glows draw last). The
  room's haze still veils it by (1 - h). A lamp seen through a mist card
  will look as if in front of it. Judge it with the first lamp placed in
  mist; if it reads wrong, place lamps in front of mist or in open haze.

### Glow in a place

- Keep a still of a made light's glow card at 10 m and at the far edge of a
  view, in the place's haze, over the place's clear colour (story 029).
  The far one must read as a warm tint on pale air, never as a grey card.

Art-director: SIGNED OFF (2026-12-14)
