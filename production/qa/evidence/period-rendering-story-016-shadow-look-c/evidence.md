# Evidence: Story 016, the sun's shadow look

> **Story**: `production/epics/period-rendering/story-016-the-suns-shadow-look.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14)
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; written 2026-12-13T17:51:43). The suite `tests/picture/render_shadow_look_picture.gd` passes 6 checks; `tests/integration/render/render_sun_shadow_look_test.gd` passes 6 tests. Look C, 960 by 540, a 2 m slab walking at 1.5 m/s, sun 45 degrees down and 20 degrees off the walking line.

## Verdict

**SIGNED OFF.**

Look C gives a soft, wide edge that still holds the caster's shape. It reads
the same at 5 m and at 15 m. It does not crawl at the tested sun. Both
criteria are met as the lead ruled them. The story may leave In Review on
this file.

The three judgements the lead asked for:

1. **Torch clipping to white in daylight.** That still is story 015's. My
   judgement is in its evidence: accepted for now, with a rule owed.
2. **The edge of about 20 cm: keep it. Do not widen look C.** Reasons below.
   The wider edge for creatures comes from the skirt (story 018), not from
   look C.
3. **The black 5 m slab: accepted for this still.** It is a test caster, not
   a figure or a wall. Later look stills must not show it. Reasons below.

## What each still shows

### `look_c_both_distances.png`

The full 960 by 540 frame. Pale grey sunlit ground on a near-black ground. A
2 m slab at 5 m on the left and one at 15 m in the middle. The sun is from the
side, 45 degrees down.

- **The 5 m shadow** runs down and to the left from the slab's foot. It is a
  cool mid grey. Its far edge is clearly soft: a gradient, not a line. It
  still holds the slab's straight sides and corners.
- **The 15 m shadow** runs to the right. It is small, as it should be. Its
  edge is still soft, but over fewer pixels. Its shape reads at once.
- Both shadows are the same tone. Both sit well above black.
- **The 5 m slab's face is black.** It fills the left fifth of the frame. It
  faces away from the sun, the slab has no bake and no grounded shader, so
  nothing lights it.
- The 15 m slab is a dark grey upright with a lighter sliver on its sunward
  side.

### `look_c_edge_5m.png`

A 120 by 60 crop of the 5 m shadow's far end, enlarged 6 times.

- The edge is a wide, even gradient from the shadow's grey to the lit ground.
- At 6 times the shadow map's texels show as small squares in the gradient.
  At 1 times they melt into the ramp.
- No ring, no dark core, no light halo at the rim. One soft edge.
- This is "mushy wide" as the owner asked it.

### `look_c_edge_15m.png`

A 120 by 60 crop of the 15 m shadow's far end, enlarged 6 times.

- The shadow is a long, thin wedge. Its tip shows stair steps at 6 times:
  whole texels of the map.
- At 1 times those steps are one to two pixels. At the game's 540 lines they
  read as a soft tip, not a saw edge.
- The long sides look firmer than at 5 m. That is expected: the same 20 cm is
  fewer pixels at 15 m.

## Against the criterion

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| Look C: atlas 2048, soft high, one split, reach 40 m, normal bias 0, angular distance 0, blur 1.0; D and E differ only in atlas and filter | Integration tests pass; deliberate breaks caught | Not a still | Yes, on the record |
| Edge 20 to 25 cm at 5 m and 15 m | 21.1 cm and 19.6 cm (19.5 to 21.8 across sun yaws); test floor 19 cm (lead ruling 1) | Soft, even edge at both distances | Yes, as ruled |
| Wobble at most 1 px at 5 m | 0.44 px at 20 degrees off the path (lead ruling 2) | Not a still; one frame | Yes, as ruled |
| Stills at both distances retained and signed off | Present | | Yes, by this file |

The 15 m figure, 19.6 cm, is 0.4 cm under the story's 20. At 15 m that is far
under a pixel. No eye can see it. I accept the lead's floor of 19 cm.

**Against the art bible.**

- Section 2, "Only movers move the shadows": a mover's shadow is the true
  shape with a wide soft edge. The slab's straight sides and square corners
  read through the soft edge. Met.
- Section 2 gives the owner's figures as about 24 cm with the sun to the side,
  20 cm with the sun behind. Look C measures about 20 to 21 cm with the sun
  to the side, on llvmpipe. That is a little narrower. See judgement 2.
- Section 4, Regions: the shade leans cool grey in the Spring wood. The
  shadow here does.
- Principle 3, one soft shadow language: the edge has one soft ramp, no hard
  core. Met.

**Against the owner's references (mood only).** None of the eight show a
moving shadow on open sunlit ground. Image 01, dusk on worn stone, and image 05,
the autumn path, show soft shade on open ground with no drawn edge. Look C's
edge sits beside that softness without a hard line. That is the match I look
for.

## Judgement 2: the edge of about 20 cm

**Keep look C as it is.** Do not raise its filter size now.

- **The difference is small on screen.** At 5 m, 24 cm against 21 cm is about
  three pixels of ramp. At 15 m it is about one. The 5 m crop already reads
  as wide and soft.
- **The skirt is the wider edge.** The art bible's record (ruling R98, Section
  2) gives the widened soft edge to creatures and townspeople only. A lift, a
  gate or a thrown thing keeps the plain shadow. Story 018's skirt is how a
  creature's rim gets wider. If look C were widened as well, every plain
  thing would get the creature's edge, and a creature would get it twice.
- **A wider map edge costs shape.** Section 2 warns that a wider edge brings
  more crawl and less shape. Look D measured 28 cm and look E about 40 cm.
  Both blur the caster's corners more and step in larger texels.
- **The number is from llvmpipe.** Validation 5 on a real card is still owed
  (the owner's machine). If a real card also gives under 22 cm with the sun to
  the side, judge it again, with the skirt in, before touching look C.

## Judgement 3: the black 5 m slab

**Accepted for this still.** It is not a fault in what the story ships.

- The slab is a plain test caster. It has no bake and no grounded shader.
  Real walls get the bake (ADR-0001). Real figures get their own light and
  form (ADR-0014). Neither is drawn here.
- The criterion is the shadow on the ground. The slab's face is not part of
  it.
- **But it is wrong as a look.** Section 2 says shade is never black. A
  black block that big beside the shadow also makes the shadow look paler
  than it will in game, by contrast. So this still proves the edge, not the
  tone.
- **What later look stills need.** A caster whose unlit side takes the place's
  shadow tone, or the figure shader once it exists. A caster about the size
  of a figure, not a wall that fills a fifth of the frame.

## Notes for later stories

These do not block 016.

### Story 018, patch and skirt

- The skirt is the creature's wider edge (judgement 2). Measure the combined
  edge, look C plus skirt, at 5 m and 15 m with the sun to the side and
  behind. Send me both stills. Aim near the art bible's 24 cm side-on and
  wider. Keep the body and a raised arm readable.
- The skirt must meet look C's ramp as one ramp. No visible join, no dark
  core.
- A plain thing (a lift, a gate, a thrown stone) must keep look C's edge with
  no skirt. Keep one still of each beside a creature-sized caster.
- Use a caster whose shaded side is not black (judgement 3).

### Story 019, shadow keep

- The tone in this still comes from the keep, not from the edge. Story 019
  sets where the keep sits per region. Keep one still of look C's shadow on
  Lichen grey for each region's keep, as asked in 015's evidence.
- Where a shadow's edge crosses a torch pool, the ramp must stay one smooth
  ramp, never darker than the keep.

### Story 020, blend surfaces

- Draw a look C edge crossing from plain ground onto blended ground. The ramp
  must not change width or tone at the join.
- On cut-out leaves the edge must stay soft. The leaf outline must not cut
  it hard.
- Facing sprays turn with the eye. Their shadow must not swim as the eye
  turns while the mover stands still.

### Story 029, the manifest's sun

- **Sun yaw against paths.** Lead ruling 2 keeps a place's sun at least 15
  degrees off its main paths. Only 20 degrees was measured (0.44 px). 0
  degrees gave 3.0 px, which reads as stepping. Measure the wobble at 15
  degrees before the rule is used. If it is over 1 px there, make the rule
  20 degrees.
- **Creatures do not keep to paths.** In a fight they cross the sun line at
  any angle. Keep one still sequence, on a real card, of a creature walking
  straight along the sun's line at 5 m. If the stepping reads as crawl, bring
  it to me before raising look C.
- **Side or behind is a composing choice.** The edge is wider with the sun to
  the side (Section 2). Entrances and overlooks are composed for their
  region's hour. A place where movers matter most, a held place, should get
  the sun to the side of the main approach.
- Point the sun the way the bake was lit, so the moving shadows and the baked
  soft patches fall the same way.
- `shadow_look` is a render knob, not a place's choice. It stays `"c"` until
  the owner asks for a wider look. A manifest must not pick D or E.
