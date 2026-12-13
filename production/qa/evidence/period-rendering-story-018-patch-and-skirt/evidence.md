# Evidence: Story 018, the shade patch and the skirt

> **Story**: `production/epics/period-rendering/story-018-shade-patch-and-skirt.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings, which are dated 2026-12-14). Judged twice: first round not signed, second round signed after the two retakes below.
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, llvmpipe; regenerated 2026-12-13T18:16:58 for the retakes). The suite `tests/picture/render_shade_patch_and_skirt_picture.gd` passes 44 checks. The stills were made by `_make_stills()` in that suite, which I read to check what each still was set up to show.

## Verdict

**SIGNED OFF.**

The patch is right. A figure in shade keeps a small, soft patch at its feet.
It reads as grounding, not as a hole. Under the torch it stays centred at the
feet and does not lean. With both switches off, nothing of either shows.

The skirt is right. Side-on, at 5 m and 15 m, it widens the far end of the
shadow's rim in one smooth ramp and adds no shape of its own. With the sun
behind the figures, it now joins the shadow's far end and stands nowhere
alone. The on and off crops show the widening by eye, not only by number.

The story may leave In Review on this file.

Lead ruling 3: **the lighter middle of the ramp is accepted.**
Lead ruling 5: **the near-white torch pool, and the 0.5 m body hiding its
own patch, are accepted.** The reasons are under those stills, below.

## Round 1 and the retakes

Round 1 was **not signed**. `skirt_sun_behind.png` drew the skirt as a round
dark blob on open sunlit ground, 1 m to the side of the figure and touching
no shadow. The helper `_skirt` always put the centre along +x, and the still
turned the axis without moving the centre. Its caption also said the shadow
fell toward the party when the sun was set to throw it away. And no crop
showed the edge with the skirt off.

Two retakes were owed. Both are done.

1. `_skirt` now takes `falls`, the ground direction the shadow falls in, and
   puts both the centre and the axis along it
   (`skirt.centre = feet + Vector3(falls.x, 0.0, falls.y) * centre`,
   `skirt.axis = falls`). A skirt in this suite can no longer sit apart from
   its shadow. The sun-behind still uses `yaw_off` -90, so the light travels
   along +z toward the party. Its centre and half-along are the side-on
   stand-ins scaled by 1 / tan(35 degrees), along +z. The caption is fixed.
2. `combined_edge_5m_no_skirt.png` and `combined_edge_15m_no_skirt.png` are
   kept, the same crop rectangles from the same scene with the skirt off.

The coordinator reports the other stills byte-identical and all 44 checks
passing. I did not compare bytes. I re-read the retaken and new stills and
the stamp. The folder holds 16 stills: 13 unchanged, 1 retaken, 2 new. The
report said "the other 14"; I count 13. The count does not change the
verdict.

## What each still shows

All views are the fixture's ground, a flat pale grey (sRGB about 204), on the
near-black background. The fixture draws sun and shade ground at the same
value. So these stills show what the patch and skirt take away, not how a
shaded floor looks in the game. In a real place the shade sits at the
shadow tone.

### `patch_in_shade.png` and `shade_no_patch.png`

A 1.8 m figure 3 m ahead, ground `s` 0, from the party's eye (1.5 m, 60
degree view).

- With the patch, a soft grey ellipse lies under the feet. It is wider than
  the body, about one and a half body widths. It has no edge. It is gone well
  inside half a metre.
- It is centred. There is no direction in it, so it does not read as a sun
  shadow from nowhere.
- Without the patch, the figure stands on the floor with nothing under it.
  It looks pasted on. With the patch it stands. That is the whole point of
  the patch, and it works.
- It reads as grounding, not as a hole. It is lighter than the figure's own
  base and soft all round.
- **Met.** A figure in shade keeps a soft, readable patch at its feet.

### `patch_in_shade_under_torch.png` and `shade_under_torch_no_patch.png`

The same figure, with the party's torch near the eye and a little to the left.

- The patch shows as a soft grey lip in front of the feet. It is centred. It
  does not lean away from the torch. That is my 017 note for this story, met:
  a torch has no shadow, and nothing here looks like one.
- The measured share holds: the torch's light keeps 0.404 (red) at 0.15 m,
  against 0.41 within 0.03.
- The floor near the camera goes nearly white.

**Ruling 5, the near-white pool and the hidden patch.** I accept both.

- The white is the fixture, not the torch. This fixture draws the shaded
  floor at full value, then adds a torch of 0.9 at about 1.4 m. On a floor of
  204 that clips. In the game a shaded floor sits at the place's shadow tone,
  far darker, and the same torch would leave a warm pool with room above it.
  Whether a torch clips pale stone in daylight is already owed to story 015
  (my 017 note). It is not 018's.
- The patch still reads against the white. It is a soft grey lip, not lost.
- The 0.5 m box hides the back half of its own patch from the party's eye.
  That is right. A patch is under a figure, so a figure covers most of it.
  The part that shows is the front lip where the feet meet the floor. That
  lip is what the eye reads as contact. A real figure is narrower at the
  feet than a box (legs, a stance), so more of the patch will show, not less.
  The patch's real size per kind is ADR-0014's.

### `skirt_in_sun_5m.png`, `no_skirt_in_sun_5m.png`, `skirt_in_sun_15m.png`, `no_skirt_in_sun_15m.png`

A figure (skirt) left of a plain box (none), side-on, sun 45 degrees down and
travelling across the view. Unchanged in round 2.

- On and off look the same to the eye at both distances at this scale. At
  5 m the measured rim goes from 20.2 to 22.1 cm. At 15 m it goes from 20.5
  to 26.8 cm, and the shadow there is a sliver a few pixels thick.
- That is right for believability. The skirt draws no second shape, no
  ring and no blob. Nothing announces it. The plain box's shadow and the
  figure's shadow read as the same kind of shadow.
- The shadows keep the figure's true shape (Section 2), long and soft, in a
  cool grey.
- The widening itself is shown by the crops below.

### `combined_edge_5m.png` against `combined_edge_5m_no_skirt.png`

The far end of the shadow, enlarged 6 times, with the skirt and without.

- Without the skirt, the rim is an even soft band of the same width along
  the whole shadow.
- With the skirt, the rim is the same near the body. Toward the far end it
  fans out: the soft band below the shadow, and a little above it, grows
  wider and fainter. That is how a real penumbra grows with distance from the
  body, so the eye takes it as natural.
- The dark core of the shadow is the same in both. No step, no dip, no ring
  where the skirt begins. The measured "one ramp, darkest point within 0.01"
  agrees with what I see.
- **Met.** At 5 m the skirt widens the rim, believably.

### `combined_edge_15m.png` against `combined_edge_15m_no_skirt.png`

- Without the skirt, the shadow is a clean line two or three pixels thick.
- With the skirt, a lighter soft band grows round the line toward its far
  end. Near the body the two are the same.
- A faint grey stub on the sun side of the base, about 2 real pixels, is in
  both crops. It is the engine's own soft edge round the feet, not the skirt.
  Round 1 reasoned that from the skirt's extent; the off crop now shows it.
- 26.8 cm at 15 m against 22.1 at 5 m: a wider rim far off is not wrong to
  the eye, since detail is lost there anyway. Both sit in the 21 to 28 band.
  The 24 cm aim is ADR-0014's to hit (lead ruling 1).
- **Met.** At 15 m the skirt widens the rim, believably.

### `skirt_sun_behind.png` (retaken)

The sun behind the figures, 35 degrees up, its light travelling toward the
party. A figure with a skirt on the left, the plain box on the right.

- Both shadows now fall toward the eye. The figure's runs down and to the
  left, the box's down and to the right. That is the right perspective for
  two bodies either side of the view's centre with the light coming at the
  camera.
- The figure's shadow keeps its true shape, a long soft strip. Its far end,
  nearest the party, is softer and a little wider than the box's. A faint
  soft tail runs just past the tip. That is the skirt reaching a little past
  the shadow (centre about 2.0 m, half along about 1.4 m, against a shadow
  about 2.6 m long). It is joined to the shadow with no gap. It reads as a
  mushy end, not as a second thing.
- No dark shape stands alone on lit ground. The round blob of round 1 is gone.
- The box's shadow ends more firmly. That is R98, and the contrast is right:
  a figure's shadow is a little mushier than a lift's.
- The caption in `stamp.txt` now says what is drawn.
- **Met.** With the sun behind the figures, the skirt is part of the shadow's
  far end.

### `figures_listed_switches_on.png` and `both_off.png`

Two shadow-only casters, one on shade ground (left, with the torch near it)
and one on sun ground (right), both listed in `mover_feet`. Then `patch_on`
and `skirt_on` set to 0.

- Switches on: a soft patch on the left, in the torch's pool; the right
  caster's long sun shadow.
- Both off: the patch is gone. The sun shadow is the engine's own and stays,
  as it must.
- **No trace.** The suite measures both-off against the no-figure picture
  at 0 in 255. The no-figure picture is not kept, so "no trace" is carried by
  the check, as in 017. By eye, nothing of the patch is left.
- A light mark one or two pixels wide sits at the centre, on the seam where
  the shade ground meets the sun ground. It is in both pictures, so it is
  not the switches and not this story. It is a fixture seam. Noted below.

### `handover_ramp_sun_to_shade.png`

Four figures across an `s` ramp, sun on the left, shade on the right (about
`s` 0.87, 0.65, 0.39, 0.17 at their feet).

- Every figure is grounded. Under each a soft dark falls to its right: sun
  shadow at the left, more patch toward the right. None floats. None has a
  hard edge.
- By eye the four bases are about equally dark. The lighter middle cannot be
  picked out.

**Ruling 3, the lighter middle.** I accept it.

- In this fixture's floor values, the darkest point under the body runs about
  118 (sun end, 0.298) to about 144 (middle, 0.46) to about 136 (shade end,
  0.41), in sRGB on 255. The middle is about 8 levels lighter than the shade
  end. That is a small bump on a ramp that already lightens from sun to
  shade.
- It is never under `shadow_keep` and never past 0.5, so it can neither crush
  nor float.
- It is also plausible to the eye. Half in light, a figure's contact with
  the ground is less distinct than in full sun or full shade. A softer
  grounding in the middle of a soft baked edge reads as half-light, not as a
  fault.
- What a still cannot judge is motion. A figure walking across a real baked
  edge must not seem to pulse at its feet. That is owed to Figures, below.
  If it does pulse, the remedy is the form in ADR-0002 Decision 7 (the lead's
  call), not a tuning of this story.

## Against the criterion

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| Shade, 1.8 m figure, strength 0.85: 0.41 (red) at 0.15 m within 0.03; 1.000 at 0.60 m | 0.406, 0.426, 0.460 at 0.15 m; 1.000 at 0.60 m | Soft centred patch, gone within half a metre | Yes |
| Patch on `s` 1 ground changes 0 pixels | 0 | Not in a still; carried by the check | Yes, on the record |
| Under the torch, the torch's light keeps 0.41 (red) at 0.15 m | 0.404 alone; 0.398 with sun | Centred lip in the pool, no lean | Yes |
| A ceiling over the figure takes no patch | 0 pixels changed | Not in a still | Yes, on the record |
| Skirt in sun widens the darkened area; darkest point within 0.02 | 20.2 to 22.1 cm (5 m), 20.5 to 26.8 cm (15 m); within 0.01; one ramp | Far end of the rim fans wider in the on crops, even in the off crops; same dark core | Yes |
| Skirt on `s` 0 ground changes 0 pixels | 0 | Not in a still | Yes, on the record |
| Both off matches the no-figure picture to 0 in 255 | 0 | Patch gone, engine shadow kept | Yes |
| (Not a criterion) Skirt with the sun behind | Not measured | Joined to the shadow's far end; no free shape | Yes, by eye |

## Against the art bible

- Section 2, "Only movers move the shadows": in shade, a soft dark patch at
  the feet, "about the size of where it stands, gone within half a metre, so
  it does not float". Met by `patch_in_shade`.
- Section 2, in sun: "the figure's true shape, never a round patch", with a
  wide soft edge. Met side-on and, after the retake, with the sun behind.
- Section 2, R80: no dark blob. Nothing in the folder now draws one.
- Section 2, the torch "casts no shadow". The patch under the torch stays
  centred and directionless. Met.
- Section 2, recorded R98: the patch and the widened edge belong to creatures
  and townspeople only. The plain lift-sized box has neither, in every still.
  Met.
- Lead ruling 2, the up-facing gate on the skirt: I agree. A skirt on a wall
  would draw a dark smear up the stone, which no sun would make.

## Notes for later stories

None of these blocks 018.

### ADR-0014 and the Figures epic

- **The skirt must follow the sun, never be hand-set.** The suite's `_skirt`
  now ties centre and axis to the shadow's direction. The include does not:
  it draws a skirt wherever its row says, and round 1 showed what an off-line
  row looks like. Whoever writes the real rows must derive centre and axis
  from the sun's direction. Add a check with the sun not side-on (behind,
  ahead, and at 45 degrees across) that the skirt's ellipse lies along the
  figure's engine shadow.
- **The skirt's length against the sun's height.** The retake stretched the
  side-on stand-ins by 1 / tan(sun elevation). That is a fixture choice, and
  it looked right at 35 degrees. ADR-0014 should say how the skirt's centre
  and length follow the sun's height, and look at a low sun (15 to 20
  degrees), where the shadow and the stretch both grow long.
- **The sun-behind edge is not measured.** The owner ruled about 20 cm with
  the sun behind. The suite measures only side-on. When the real sizes are
  set, measure the sun-behind edge too.
- **Sizes:** the real sizes are measured against the 21 to 28 cm band (lead
  ruling 1). Aim at 24 cm side-on. 26.8 cm at 15 m is near the band's top, so
  check that the real sizes do not push the far case over.
- **Ruling 3 in motion.** When a real figure walks from sun into shade
  across a real baked edge, record a short capture or a strip of stills. The
  feet must not seem to brighten and then darken. If they do, it goes back to
  the lead as a form question.
- **A real silhouette.** Keep a still of a real figure (legs, a stance) in
  shade and under the torch, from the party's view. The patch should show
  more than it does round a box. It must still read as grounding, not as a
  hole.

### Story 015, the sun

- My 017 note stands: draw the torch on a sunlit pale floor and check it
  does not clip. The near-white pool here is the fixture, but the question is
  real in a held place.

### Story 019, the shadow keep

- Draw the patch on a floor at the place's shadow tone, not on the pale test
  ground. My 017 note for 019 stands: one still where the torch, a mover's
  shadow and its patch meet on one spot, held at its keep and above about
  0.03, never toward black.

### The picture fixtures

- The mixed scene has a light mark on the seam where the two ground strips
  meet, in both `figures_listed_switches_on` and `both_off`. Close the seam,
  or move it out of frame, before the next still is taken from that scene.
- Keep the no-figure picture beside `both_off` next time. A check proves the
  0 in 255. A kept pair lets anyone see it.
- The suite's header comment says the edge band is "22 to 27 cm". The
  constants (`EDGE_MIN_CM` 21.0, `EDGE_MAX_CM` 28.0) and lead ruling 1 say 21
  to 28. Correct the comment when the file is next opened, so whoever sets
  ADR-0014's sizes reads the right band.
- Every still here draws sun and shade ground at the same value. Fine for
  showing a share. The first still from a real place must show shade at the
  place's shadow tone, so the patch is judged where the player will see it.

Art-director: SIGNED OFF (2026-12-14)
