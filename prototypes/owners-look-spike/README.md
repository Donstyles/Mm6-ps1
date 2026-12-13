<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# The owner's look

A throwaway engine spike for The Folded Kingdom (working title), written by the project's agent.
It stages the look test that the rendering decision record waits for:
`docs/architecture/adr-0002-rendering-path.md`, "Validation Criteria", **A. The owner's look**.

## What the test asks

**Is this the look?** One real creature (the Needlejaw), drawn the way ADR-0002 and ADR-0014
decide, walks in from sunlit ground, through the mouth of a dark corridor lit by the party's
torch, and makes its warning move. It is struck by the spell `kindle` three times: once far off in
the fade, once at fight distance in the corridor, and once at fight distance in the sun after it
has fled out and bitten. Then it falls. The owner watches and answers one question: is this the
look?

## Status

**Concluded, pending the owner's eye.** Every pass the art director, the game designer, the
technical director and the coordinator asked for is done. The clip and the four stills in `shots/`
are from this final state. What is not met is listed at the end, plainly.

## The final pass (art director: FIX FIRST, two small fixes)

- **The eye**: on skin v5 the eye was a hard black square (the specks and a dark ring of 3 by 3
  texels). It is now a soft dark oval about 3.5 texels across, fading into the skin over about two
  texels. Only 48 texels round the two eye spots changed.
- **The far mass through the arch**: the breach's steps and the mass's steps are uneven (heights
  and widths differ), and the breach is moved 1.8 m and the mass 1.2 m off the arch's centre line.
- **The court's far wall**: its rubble tile is laid twice, at two scales and turned, mixed by a
  much larger sample of the same picture, so its pale stones cannot be counted as a grid.
- **The knock-back is cut.** The party stands where it stands as the bite lands. The party's own
  look tips down further during a lunge (up to 68 degrees) and the jaw stays whole in the picture.
- **The fourth still** is now the creature side on at its nearest under the torch, just after its
  first strike. The dim hit in sun is no longer a still.
- The clip's length and timings did not change (477 frames, 15.9 s).

## How to run

Godot 4.7.2, Compatibility renderer, software driver (llvmpipe), under `xvfb-run`. From the
repository root:

```
bash prototypes/owners-look-spike/make_clip.sh <scratch folder>
```

That draws the 477 frames (15.9 s at 30 a second), measures the steady windows, saves the four
stills, and makes the two MP4 files and a contact sheet with ffmpeg. It takes about 10 minutes on
the software driver. One part on its own:

```
timeout 1800 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path prototypes/owners-look-spike \
  --rendering-driver opengl3 --rendering-method gl_compatibility -- \
  --out <scratch folder> --part <part>
```

Parts: `final` (the clip), `check` (framing, hits and the day's ratio), `skin_m` (the two skins
against each other), `crit4` (the record's Criterion 4), `torch_steady` (the torch frame to frame,
camera held), `dress_d` (dressed against undressed, with triangle counts), `day`. Options:
`--skin skin_v5|skin_m|skin`, `--undressed`, `--sun_bake <share>`.

The skins: `python3 prototypes/owners-look-spike/tools/skin_v5.py` writes skin v5, and with `--m`
skin M.

Delete `.godot/` afterwards (`rm -r prototypes/owners-look-spike/.godot`). If the script has an
error, Godot does not quit: send its output to a log and look for "SCRIPT ERROR".

The clock is fixed at 1/30 s a picture, never wall time, so a run repeats exactly. The world is
drawn at 960 by 540 and shown at 1920 by 1080.

## What you see (the final clip)

| Time | Frame | What happens |
|---|---|---|
| 0.0 s | 0 | Dark corridor, 20 m in; the court bright at the far mouth |
| 0.2 to 1.5 s | 6 to 45 | The torch is lit, rising over 1.3 s |
| 0.0 to 3.0 s | | The creature walks in across the court; in the fade by 3 s |
| 3.4 s | 102 | First `kindle`, full form, at 7.5 m: a SOLID blow (light, flame, 6 chips, recoil) |
| 6.0 s | 180 | First warning move (tell) starts, 2.3 m off; held at 2.0 m (frame 189) |
| 6.5 s | 195 | The strike; the party steps aside: it misses |
| 6.9 s | 207 | Second `kindle`, dim form, 0.8 m: a TELLING blow (10 chips, dust card, recoil), then a step back |
| 7.9 to 11.6 s | | It flees out of the mouth into the court; the party follows |
| 10.9 to 12.5 s | 327 to 375 | The torch thins as the party walks into sun, and is out by 12.5 s |
| 11.3 s | 340 | The party's first frame in the court |
| 12.3 s | 369 | Second warning move starts in the sun, 2.3 m off; held at 2.0 m (frame 378) |
| 12.8 s | 384 | The strike lands; the party stands where it is (no knock-back) and looks down at it |
| 13.2 s | 396 | Third `kindle`, dim form, 0.7 m: a TELLING blow; it sags and dies on its side |
| 15.9 s | 476 | End |

The creature is seen from behind on **75 frames** (239 to 288 as it darts out down the corridor,
319 to 329 and 333 to 346 in the court), the most allowed.

## Files

| File | What it is |
|---|---|
| `main.gd`, `main.tscn` | Builds the place, the creature, the clip and every test in code; saves pictures and measures |
| `make_clip.sh` | Godot, then the two MP4 files and the contact sheet |
| `model/crea_needlejaw_a.glb`, `_128.png` | The Needlejaw (fourth-pass model and sheet) from the figure route spike |
| `model/crea_needlejaw_a_128_v5.png` | Skin v5, **the skin used**; its eye is a soft dark oval (final pass) |
| `model/crea_needlejaw_a_128_m.png` | Skin M (tried, not kept) |
| `tools/skin_v5.py` | Makes skin v5, and skin M with `--m` |
| `data/poses.json` | The hand-written poses and clips (stance, flinch, the death on its side) |
| `data/walk_clip.json` | The model service's `Walking` clip, unchanged |
| `shaders/env_haze.gdshaderinc` | The record's haze formula and figures |
| `shaders/env_ground_light_form.gdshaderinc` | The ground include; its haze uses `env_haze` |
| `shaders/env_baked_vhaze_form_blend.gdshader` | The court floor: paving and earth blended by a baked weight |
| `shaders/far_strip.gdshader` | The far hills beyond the court wall |
| `shaders/env_baked_vhaze_form_twoscale.gdshader` | The rubble walls: the tile laid twice at two scales, so its pale stones show no grid |
| `shaders/fx_card_add.gdshader` | The added card (fire), with a paler core and a quarter turn |
| other shaders | Copied unchanged from the figure route spike and the ADR-0014 spike |
| `textures/` | Paving, dressed stone, earth, rubble, moss, sky, flame from the look test room; `timber.png` (Poly Haven old_planks_02, loaded but unused) |
| `shots/` | The four stills (1920 by 1080) and `owners_look_540.mp4`, all from this final state |

The four stills in `shots/`, named for what they show:

1. `01_warning_move_in_sun_with_its_shadow.jpg` (frame 378)
2. `02_warning_move_under_the_torch_in_the_corridor.jpg` (frame 189)
3. `03_kindle_light_on_the_corridor_at_7_5m.jpg` (frame 102, the full burst's first frame)
4. `04_side_on_at_its_nearest_under_the_torch_after_the_first_strike.jpg` (frame 201)

## The place

- **The corridor**: 3 m wide, 3 m high, 24 m long, dressed stone, paving floor, stone beams every
  1.5 m, three fallen stones against one wall. Its own dark haze colour, faded to the day's over
  4 m behind the mouth.
- **The mouth**: an arch of 11 stones with jamb stones, in a thick facade.
- **The court**: 16 by 24 m, paving with an earth strip, thick broken walls with steps at every
  end, a breach with uneven steps and spilled stones (moved off the arch's centre line in the
  final pass), a higher mass beside it with uneven steps, a garden wall 2.2 m high where its baked shadow is needed,
  far hills beyond. Sun 50 degrees up. The ground is flat under both fights.
- **The bake**: contact shade and tone patches are in the baked vertex light, not a separate
  sheet. The court's baked sun share is 0.48 (was 0.42; see the day below).
- **Triangles** (`dress_d`): the place 14,786 undressed, 15,712 dressed, plus 2,506 for the
  ground and hills beyond the court wall.
- **The hall** (for the door test only): 30 by 24 m, a door 2 by 3 m in its long wall.

## Findings

Measured on llvmpipe, in 255 unless said.

### 1. The skin: v5 kept

Skin M (green 0.34, legs and back 0.27, belly 0.52, teeth 0.76, eye 0.10, colour strength 0.80)
against v5, under the torch alone:

| Skin | Flank / floor at 3.0 m | Teeth / body at 3.0 m | Flank / floor at the tell | Jaw and throat / floor at the tell | Teeth / body at the tell |
|---|---|---|---|---|---|
| M | 1.57 | 1.48 | 1.37 | **1.12** | 1.56 |
| v5 | 1.86 | **1.40** | 1.62 | 1.48 | 1.50 |
| first-pass sheet | 1.09 | 1.93 | 0.99 | 0.77 | 1.86 |

M fails the jaw-and-throat line (1.12 against 1.3), so **v5 is used**. v5's teeth at 3.0 m are
1.40 times the body, under the 1.5 asked; at the tell they are 1.50.

### 2. The door

`haze_blend_side` 1.0 m, the fine triangles cut at 0.25 m edges (inside the 0.26 m asked; no
re-cut was needed). 10,752 triangles in the hall against 6,992 without (3,760 more). From 20 m
the wall beside the door is 3.0 paler than 4 m along, and the pale ends 4.15 m up, below the
ceiling.

### 3. The hits

| Hit | Frame | Where | Form | Blow | Light stands toward the eye | Struck side, light alone, first frame | Floor, light alone, first frame | Struck side, everything, first frame | Dust card | Chips seen (pixels, frames 0 / 6 / 15) |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 102 | corridor, 7.5 m | full | solid | 0.45 m | +40.2 | +35.3 | +98.0 | none | 28 / 34 / 15 |
| 2 | 207 | corridor, 0.8 m | dim | telling | 0.45 m | 0.0 | 0.0 | +22.0 | +9.3 | 0 / 752 / 624 |
| 3 | 396 | court in sun, 0.7 m | dim | telling | 0.45 m | 0.0 | 0.0 | +0.7 | +11.1 | 956 / 1068 / 523 |

- The full form's first frame: the struck side rises 40.2, over the 10 asked.
- The dust card's peak opacity is 0.5. It raises the struck part by 9.3 in the corridor and 11.1
  in sun, **under the 25 asked**. At 0.5 opacity it cannot reach 25 here.
- The dim form's light now starts at 0 and rises over 0.1 s to 0.3 of its strength (the
  coordinator's correction), so its first frame shows no light. Over the next three frames the
  light comes up: by the fifth frame the paving and the creature warm clearly, in the sun and in
  the corridor. The sun hit is not shown as a still (the art director: it does not read as a
  hit).
- **Does the dim hit read?** In the sun, yes from about the third frame: recoil, the chips
  scattering and lying, the warm light coming up. In the corridor more weakly: the first frame
  shows only the small dim flame on the jaw and the dust; the warm light shows from about the
  fourth frame and the chips from the sixth. A viewer who is not looking for it may miss the
  start of the corridor hit.

### 4. The torch

- It is lit from 0.2 s to 1.5 s, its strength the share to the power 2.2, so the picture changes
  about evenly. At 1.0 s a wall 1 m away changed 4.26 in a frame, so it was lengthened to 1.3 s.
- In the court it follows the proposed rule: strength times one minus the party's sun share,
  eased. **Eased over 0.15 s (a mover's) it broke the 4 in 255 line at the mouth (6.8); eased
  over 0.35 s it holds** on the floor and the left wall at the mouth (3.45 and 2.80).
- Measured with the camera held still, so only the light changes (largest change between two
  frames, outside the hits):

| Window | Largest change | Strength held (light moving only) |
|---|---|---|
| start: corridor wall 1 m beside the eye | 3.37 | 3.37 |
| start: corridor floor 1.5 m ahead | 2.50 | 2.50 |
| mouth: right wall at the jamb | **7.14** | 6.60 |
| mouth: left wall at the jamb | 2.80 | 1.55 |
| mouth: floor just inside | 3.45 | 2.13 |
| mouth: paving just outside | 1.47 | 1.71 |

  The right wall at the jamb changes 7.1 because the torch passes 0.3 to 0.9 m from it at walking
  speed; with the strength held it still changes 6.6. That is the light moving, not its strength.
- In the clip itself (the camera moving), the fixed windows change at most 2.2 to 5.7 on the
  corridor's floor and walls, 1.5 on the paving by the garden wall, 13.3 on the court's open
  paving and 63.0 on the facade beside the mouth. The last two are the picture sliding past (a
  window crossing a jamb's edge as the eye turns), not light.

### 5. The restage (framing at each moment)

| Moment | Frame | Head across, down (% of the picture) | Hit point across, down | In the middle 60% | Looking down | Cut by the edge |
|---|---|---|---|---|---|---|
| full kindle, first frame | 102 | 50, 49 | 50, 49 | yes | 9 degrees | no |
| first tell held | 189 | 51, 41 | 48, 54 | yes | 26 degrees | no |
| first strike's end | 195 | 45, 40 | 39, 53 | yes | 46 degrees | no |
| corridor kindle, first frame | 207 | 54, 49 | 55, 51 | yes | 43 degrees | no |
| sun tell held | 378 | 51, 50 | 49, 62 | yes | 20 degrees | no |
| second strike's end (landed, no knock-back) | 384 | 50, 35 | 48, 68 | yes | 66 degrees | the creature's back touches the top; the jaw is whole |
| sun kindle, first frame | 396 | 51, 32 | 50, 40 | yes | 58 degrees | no |

- After the first hit: recoil (held 2 frames), then a 0.45 m step back over 0.4 s, still facing
  the party. No pose is held longer than 0.7 s at near range except the tells.
- In the court the creature never faces more than about 70 degrees away from the party while it
  paces, so its flank shows.
- The sun tell looks down no more than 20 degrees, so the court wall and its top stay in the
  picture's top sixth.
- The death: a sag, then it lies on its side with its legs folded, back toward the party. The old
  death on its back with legs up is gone.

### 6. The day

Sunlit paving 2 to 3 m from the eye in the sun tell's still against the torch-lit corridor wall in
the corridor tell's still. With the court's baked sun share at 0.42: 87.1 against 73.5, **1.18**
(under the 1.3 asked). Raised to 0.48: **118.1 against 72.6, 1.63**; the brightest paving
channel 170, none at 255; `shadow_keep` unchanged. The wall measured is 2.15 m from the eye, not
1 m: no wall 1 m away is in that still.

### 7. Criterion 4 (the record's own lines, ADR-0002)

From above, sun alone (torch hidden), no haze, flat grey ground, skin v5. As light ratios against
the sunlit ground:

| Take | Creature's shadow, darkest (r, g, b) | At the skirt's rim | Baked shadow (garden wall) beside it | `shadow_keep` |
|---|---|---|---|---|
| patch and skirt off | 0.113, 0.118, 0.135 | 0.118 | 0.066, 0.065, 0.065 | 0.1125, 0.1200, 0.1350 |
| patch and skirt on | 0.113, 0.118, 0.135 | 0.118 | 0.066, 0.065, 0.065 | same |

- The creature's shadow keeps `shadow_keep` within 0.002 in every channel: passes.
- It is 0.052 **lighter** than the baked shadow, not darker: passes.
- With patch and skirt on, the darkest point under the body and at the rim are the same 0.118:
  on open sunlit ground the foot patch scales by one minus the sun share (zero there), and the
  skirt brings the ground to `shadow_keep`, the same as the shadow.
- An earlier run with skin M read blue 0.093 at the darkest point: the measuring window took in
  the creature's own edge. With v5 the same measure reads 0.135.

## What differs from the design's figures

Rulings made after the second judgement, and choices in this prototype:

- **The burst's light, full form**: whole in its first frame (no rise). **Dim form**: starts at 0
  and rises over 0.1 s (`light_rise`) to 0.3 of its strength (`light_dim_share`), as the design
  had it.
- **The light's stand-off**: min(0.45 m, half the way from the struck part to the eye), on the
  eye's side, never inside the body, a wall or the floor. 0.45 m at all three hits.
- **The dust card**: lives 0.3 s, the last 0.12 s its fade, peak opacity 0.5, no dim form; and the
  Needlejaw gets a dust card on a telling blow.
- **Which hit is which**: the far hit is SOLID (6 chips, no dust card); the two at fight distance
  are TELLING (10 chips, the dust card). Chips live 0.6 s: they fly, fall and lie.
- **The second card** (dust) is at full strength in the dim form.
- **The torch**: strength times one minus the party's sun share, eased over 0.35 s (not a mover's
  0.15 s, which broke the 4 in 255 line); lit over 1.3 s at the start.
- **The fire card**: the flame picture with a paler core, 0.9 m wide by 0.7 m high, growing by a
  third as it fades, centred on the struck part and nudged 0.15 m toward the eye, turned a
  different quarter each hit. Reach 6 m as the design has it.
- **The landed bite**: no knock-back (it was tried and cut: the design has none). To keep the jaw
  in the picture the party's own look may tip down to 68 degrees during a lunge (the player owns
  the pitch); elsewhere at most 45.
- **The court's baked sun share**: 0.48, raised from 0.42 for the day's ratio.

## What was not done

- **Leg pads.**
- **The 9 cm step** at stop and start is still there, as decided.
- From the dressing list (section D): item 6 (steps and door in the court) and item 7 (growth
  tufts). The corridor beams are stone, not timber: timber streaked badly on them.

## Still fails, by my own eye

1. The dust card cannot raise the struck part by 25 at 0.5 opacity (9.3 corridor, 11.1 sun).
2. The corridor's dim hit reads weakly in its first frames.
3. v5's teeth at 3.0 m are 1.40 times the body, under 1.5.
4. One wall at the mouth changes 7.1 between two frames as the torch passes near it (the light
   moving, not its strength).
5. The tell is about 17% of the picture's width at 2.0 m, not a quarter.
6. As the party walks out (about 10.2 to 11.3 s) the eye turns toward the creature, which is
   behind the facade, so for about a second the picture is mostly wall.
7. At the landed bite (frame 384) the eye looks 66 degrees down at the creature at its feet, and
   the creature's back touches the top of the picture.
8. The walk's feet slide in the flee at about 6 m/s.
