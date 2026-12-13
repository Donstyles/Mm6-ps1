# Evidence: Story 020, blended ground, cut-out cards and leaf sprays

> **Story**: `production/epics/period-rendering/story-020-blend-cutout-and-sprite-surfaces.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14). One round.
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; written 2026-12-13T18:42:40). The suite `tests/picture/render_grounded_variants_picture.gd` passes 47 checks. I read the nine stills and the stamp. I read the three shaders' uniform and filter lines to check the values named in ruling 7, and nothing else of the code.

## Verdict

**SIGNED OFF.**

All three surfaces are grounded, and they look it. Under the torch each one
warms and lifts with the floor and the wall, by about as much as the floor
does, and the spray a little more because it faces the eye. In a mover's
shadow each one sinks to the same cool shade as the ground beside it. The
card and the ground seen through its holes sink together, so no hole shows
a lit halo and no card shows a dark rim. A cut-out mover casts its holes. The
spray wound the wrong way round stays dark and is caught. Nothing is crushed
to black and nothing sits above the shadow tone.

The story may leave In Review on this file.

Lead ruling 7: **`joint_pull` 0.9 and `blend_soft` 0.16 are accepted as
starting figures, and no sway is accepted as the rule, not a gap.** The
reasons are under "Ruling 7", below.

## What each still shows

The l3 stills are the light spike's dark room: a paved floor, a back wall
where paving on the left runs into dressed stone on the right, a standing
cut-out card on the left and a leaf spray on the right. Both green shapes
use the spike's test card: a flat green with square holes cut on a diagonal.
It is a card made to be measured, not a leaf, so these stills judge the
light on a cut-out, not the look of foliage. The black round the room is
the fixture's clear colour, not a place's distance.

### `l3_torch_off.png` and `l3_forced_unshaded.png`

- The room on its dark bake. The paving side of the wall is darker than the
  stone side, the floor reads as cobbles near and falls off toward the wall.
  The card and the spray are a deep green, never black: they keep their hue
  at about 23 to 25 in 255.
- The two stills are the same to the eye. The suite measures them equal at 0
  in 255. Grounding adds nothing when nothing casts and no light is moving.
- **Met.**

### `l3_torch_on.png`

- The torch at the eye warms the whole view in one even step. The floor, both
  halves of the wall, the card and the spray all go warmer and lighter
  together. No surface lags behind the others and none jumps ahead of them.
  That is the test of "lit like the ground", and it passes by eye.
- The card goes to a yellow-green. That is its green (0.36, 0.48, 0.24) under
  the torch's warm colour (1, 0.86, 0.68), as it should be. Colour as a
  consequence of light (Section 4).
- The spray lifts more than the card (+35.9 against +24.8). It faces the eye
  and so faces the torch at the eye. It reads as a little brighter, not as a
  different material. Right for a spray whose normal is the eye's.
- The blend wall lifts on both sides (+24.3 paving, +26.5 stone). The join
  between them does not shift or show a band when the light comes on.
- Nothing clips. The lightest stone sits well below white.
- **Met.** Each surface in the torch's light.

### `l3_torch_on_spray_wound_back.png`

- The same scene with the spray's quad wound back-face to the eye. The card,
  floor and wall take the torch as before. The spray stays a dark green at
  about its torch-off value: the torch adds 0.0.
- In a lit pool it reads as a dead patch, a leaf darker than everything round
  it. That is exactly the fault the bible forbids ("a leaf is never lit
  darker than open shade"), and it is shown here only to prove the check
  catches it. It is caught.
- **Met.** The back-wound spray stays dark and fails the line.

### `shadow_open.png` and `shadow_cast.png`

Sun on `s` 1 ground, no haze. A plain grey ground on the left, the blended
ground on the right (cobbles near, flags far), the cut-out card on the grey
and the spray on the blended ground. Then an unseen slab 4 m up shades all
but the far right.

- In shadow the grey ground goes to a cool blue-grey, the keep (0.30, 0.32,
  0.36) leaning blue as a shade should. The cobbles and flags go the same
  way. The card and the spray go to a dark olive green. Every surface sinks by
  the same share: card 0.538, ground through the holes 0.559, spray 0.538,
  blended ground 0.557, each within 0.9 in 255 of the shadow-tone line.
- The holes. Through the card's holes the shaded ground shows at the ground's
  own shaded value. There is no lit ring round a hole and no dark rim round
  the card. Card and ground read as one shaded place, which is what grounded
  means.
- The shadow's edge on the blended ground runs as a soft diagonal band at the
  far right. It crosses from cobbles to flags without a step. No drawn edge.
- Nothing crushed. The darkest shaded green holds its hue at about 35 in 255
  (blue) and the ground at about 71 (red). Nothing lifted. No surface sits
  above the line; the worst is 0.9 in 255 from it.
- **Met.** Each surface in a mover's shadow.

### `mover_open.png`, `mover_with_holes_casting.png`, `mover_without_holes_casting.png`

Straight down on `s` 1 grey ground, a 4 m cut-out mover 0.5 m up.

- Open: flat grey. That is the baseline, flat by design.
- With holes: a checkerboard. Each solid 1 m block throws a cool grey square,
  each hole leaves the ground at its open value. The suite measures the holes'
  middles darkened by 0 in 255. By eye the holes are exactly the open grey.
  The squares' edges are soft, a few pixels, with no fringe. Where two dark
  squares meet only at a corner they touch cleanly; no bridge of shade forms
  across the hole beside them.
- Without holes: one solid square in the same tone, edged the same way. The
  pair proves the holes come from the cut, not from the fixture.
- The shaded tone is the same as in `shadow_cast`: the keep, not black.
- **Met.** A cut-out mover casts with its holes. A grille, a lattice gate or
  a creature with torn wings will throw a shadow with light through it.

## Whether the blend's joins read right

The stand-in joins stone into stone: cobbles into dressed stone on the l3
wall, cobbles into flags on the shadow scene's ground.

- **No hard border.** On the wall the join is a narrow soft ramp at the
  middle; on the ground it is a soft diagonal across the cobbles. No line, no
  seam, no double exposure. That meets Section 6: "No tile stands alone with
  a hard border."
- **Joints first.** At this size I can just see the cobbles' darker joint
  lines running a little way into the stone side before the stone's own
  pattern takes over. That is the bible's rule, "the darker joints of the base
  take the overlay first", and it reads as one surface wearing into another,
  not two pictures cross-faded.
- **Lit as one.** The join does not change under the torch or under the
  shadow. Both halves move together.
- **Density.** The cobbles and the stone read at about the same sharpness
  side by side. Neither looks finer than its neighbour.
- What these stills cannot show is the use the bible names: growth into
  paving, moss onto stone. Stone into stone is the hardest case to see a join
  in and the easiest to forgive. See "Owed", below.
- **Met**, for the stand-in.

## Ruling 7

### `joint_pull` 0.9 and `blend_soft` 0.16

**Accepted as starting figures.**

- They are the look test's values, the ones that produced the joins the owner
  saw. They were not measured here and need not be: they are look values, and
  the measure of a look value is the look.
- `joint_pull` 0.9 lets the overlay take the joints clearly ahead of the
  faces. The joins above read as wear along the lines of the stone. Lower, the
  join would fall back to a plain cross-fade, the soft-mush band where both
  textures show half-strength. Higher, the overlay would run along the joints
  well ahead of the ramp and draw a net of lines on stone that is otherwise
  clean.
- `blend_soft` 0.16 keeps the ramp narrow. A wider ramp would make a band of
  two half-strength tiles, which reads as a smear at the 1999 machine's
  resolution. A narrower one would start to show the threshold as an edge.
  0.16 shows neither in these stills.
- Both stay material uniforms, so a place may tune them by surface. The
  defaults stand until the growth joins below are seen.

### No sway

**Accepted. Neither the cut-out nor the spray sways, and this is the rule.**

- Section 2, "Only movers move the shadows", design test: "When a moving
  shadow could come from scenery (swaying branches, drifting cloud) or stay
  reserved for movers, this says reserve it." A still leaf keeps every moving
  shape on screen for a hero, a creature or a machine.
- Section 2, "How a wood is lit": "Flecks do not move. They are world light."
  A swaying crown over still flecks would contradict its own light.
- If sway is ever wanted (from `world_time`, as Key Interfaces allows), it
  comes back to the art-director first, and these hold:
  1. A swaying surface moves no shadow. Its shadow stays baked and still, or
     it casts none. A swaying card must never throw the sun's moving shadow,
     because then scenery moves a shadow.
  2. It moves little and slowly, small enough that from the party's eye a
     still frame and a moving one read as the same crown.
  3. It is never on a card standing in fighting ground, where any motion
     competes with a mover's outline (Section 6, "Fighting ground").

## Against the criteria

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| Torch on l3: blend +24.3 and +26.4, card +24.8, sprite +36.0, each within 2 | +24.3, +26.5, +24.8, +35.9 | All four warm and lift together; spray a little more | Yes |
| No caster, no dynamic light: equal to forced-unshaded at 0 in 255 | 0 (l3 and the shadow scene) | `l3_torch_off` and `l3_forced_unshaded` the same by eye | Yes |
| Full shadow on `s` 1, no haze: card 0.547, ground through holes 0.562, within 0.02 | 0.538, 0.559 (red; ruling 1) | Card and holes sink together, no halo, no rim | Yes |
| A cut-out mover casts with its holes | Holes' middles 0; blocks 0.559 | Checkerboard; the no-holes pair is solid | Yes |
| A back-wound sprite is caught and fails | Torch adds 0.0 | Dark dead patch in a lit pool | Yes |

## Against the art bible

- Section 2, "Only movers move the shadows": the card, spray and blended
  ground all take a mover's shadow in the shadow tone, with a soft edge. Met.
- Section 2, a torch "light[s] the world ... in [its] own colour and cast[s]
  no shadow": the torch warms every surface and throws no shape. Met.
- Section 2, the sway design test: no sway. Met (ruling 7).
- Section 6, "A surface may blend two colour maps by weights stored at its
  vertices ... The darker joints of the base take the overlay first. No tile
  stands alone with a hard border.": met for the stand-in.
- Section 6, "A leaf is never lit darker than open shade": the correctly
  wound spray and card sit at the shade line, never under it. The back-wound
  spray breaks this, and the check exists to stop it. Met.
- Section 6, "Every world texture is read with linear filtering and mipmaps":
  the blend and the spray are. **The cut-out card is not**
  (`filter_linear`, no mipmaps, as the look test had it). Not a fault in
  these stills, since the card is near and large. It is owed, below.
- Section 6, foliage "on soft-edged cut-outs turned to face the eye": the
  test card's edges are square steps by design, so the softness of a real
  leaf's cut edge cannot be judged here. Owed, below.

## Owed to later stories

None of these blocks 020.

### Story 028, imported textures and the far crown's outline (Validation 11)

- **The cut-out has no mipmaps; the spray has them.** The bible asks for
  mipmaps on every world texture. Without them a far card of leaves or a
  railing will sparkle and crawl as the party walks, which is the one thing a
  PS1 look must not borrow from the real machine. With them, a thresholded
  edge can thin and break up on small mips. That is a trade-off between the
  bible's rule and the far outline, and it is 028's to measure. Settle the
  cut-out and the spray on one choice, or write down why they differ.
- **A real leaf card, up close.** Keep a still of a real spray texture at
  1 m from the party's eye, in the torch and in shade. Its cut edge must read
  soft: no square texels, no stair-steps along a leaf's outline. The bible
  says "soft-edged cut-outs" and "never shows square texels"; ADR-0002
  Decision 10 says scissor, never blended. Both can hold, by the linear
  filter rounding the threshold's contour. 028 shows that they do.

### Story 021, the plain shaders and the sun flecks

- When the flecks (`env_dapple`) are added (ruling 6), keep one still of a
  spray and a card standing in flecked shade. The flecks must lie on the
  ground and the trunk, not move, and not read as a shadow thrown by the
  cards in front.

### The first story that dresses a place with blended growth

- **See the growth joins.** Keep stills of moss onto stone and grass into
  paving, at the party's eye height, at about 2 m and 8 m, in sun, in shade
  and under the torch. Judge `joint_pull` 0.9 and `blend_soft` 0.16 there
  before they are treated as settled. Growth should run into the joints and
  leave the stone's faces last.
- **The second overlay.** The blend shader carries three tiles (base, `UV2.x`
  overlay, `UV2.y` overlay). No still here shows the second overlay. Keep one
  still where all three meet (for example paving, moss and leaf litter), so
  the three-way join is seen once before it is used in a place.

### Import and level tools

- **The winding check should run on every sprite mesh, not only in a
  picture test.** A back-wound spray in a real place is a dark dead patch in
  the torch's pool, the exact look the bible forbids. The picture test proves
  the shader exposes it; an import or level check should stop it reaching a
  place.

### The picture fixtures

- The l3 room sits on the fixture's near-black clear colour. Fine for a
  measure. The first still of these shaders in a held place must show
  distance falling to the place's shadow tone, never to black.

Art-director: SIGNED OFF (2026-12-14)
