<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Figure route spike

A throwaway engine spike for The Folded Kingdom (working title). The project's agent wrote it on
2026-12-12 to answer the roadmap's open question: where do creature models come from? It answers
by doing it once, for the smallest creature, the Needlejaw (`darter`).

## Hypothesis

Agents working headless in the cloud container can take a creature from a written description to
a figure that stands in a Godot 4.7.2 scene, moves, and shows rest, wind-up and release, inside
the art bible's figure rules and budgets. The route: a model service (meshy.ai) makes the mesh,
the rig and a walk; our own scripts cut the mesh down and flatten the texture; the moves are
written as key poses in a data file.

## How to run

Godot 4.7.2. From this folder (with no display, run it under `xvfb-run`):

```
timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility -- --shots <folder> [--scene near|attack|mid|walk|scale|moves|measure]
```

That runs the first pass (`main.tscn`), which now loads its own model, texture and poses from
`model/pass1/` and `data/poses_pass1.json`. The run takes about 4 seconds. It saves the pictures as
PNG files and prints the outline measures (lines starting `mid` and `measure`). The pictures in
`shots/pass1/` are those PNG files converted to JPEG to keep the folder small.

The second pass is its own scene, in the joined look's set-up (see "Second pass" below):

```
timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility res://pass2.tscn -- --shots <folder> \
  [--scene reads|light|strike|compare|walk|measure|shadow]
```

It takes under a minute, writes 1280 by 720 JPEGs and prints the measures.

The third pass, in its staged court (see "Third pass" below), about 10 seconds:

```
timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . \
  --rendering-driver opengl3 --rendering-method gl_compatibility res://pass3.tscn -- --shots <folder> \
  [--scene probe|pictures]
```

The fourth pass, the same way: `res://pass4.tscn` (about 40 seconds; run it whole, since the
pictures use the probe's picks; the picks are also the defaults, so `--scene pictures` runs alone).
The fifth pass likewise: `res://pass5.tscn` (about 50 seconds; `--scene pictures` runs alone).

To rebuild the model from the service's rigged file (which is kept in session scratch and not
committed). Run these from a folder that holds no downloads. They need `pip install trimesh
pymeshlab xatlas rtree networkx scipy pillow`, and `apt-get install libopengl0` for pymeshlab:

```
python3 -I tools/build_model.py <rigged.glb> model/ --faces 560 --tex 128 --fields 4   # first pass
python3 -I tools/build_model.py <rigged.glb> model/ --faces 470 --teeth 10 --steps 3 --mottle 0.35   # second pass
python3 -I tools/build_model.py <rigged.glb> model/ --faces 470 --teeth 10 --steps 3 --mottle 0.35 --leg_mix 0.5   # third pass
python3 -I tools/build_model.py <rigged.glb> model/ --faces 470 --teeth 10 --steps 3 --mottle 0.35 --leg_green 2   # fourth pass
python3 -I tools/extract_clips.py data/service_clips.json <rigged.glb> <walking.glb> <animations.glb>
```

## Files

| File | What it is |
|---|---|
| `pass5.gd`, `pass5.tscn` | The fifth pass (a copy of `pass4.gd`, changes marked "fifth pass"): place `shadow_keep` 0.12, the foot patch set per figure from its four toes, the three-way choice head-on with lettered panels, pictures 50 to 54 |
| `pass4.gd`, `pass4.tscn` | The fourth pass (a copy of `pass3.gd`, changes marked "fourth pass"): the wall's shadow value, the place's `shadow_keep` matched to it, the grown shadow caster, the foot patch under the party's light, the three-way form choice, pictures 40 to 45 |
| `shaders/char_shadow_grow.gdshader`, `env_baked_vhaze_form.gdshader` | The fourth pass's shadow-only caster (vertices pushed out along their normals), and the ground on the form include with `PATCH_DYN` |
| `pass3.gd`, `pass3.tscn` | The third pass: a small walled court with a covered arcade (the stand-in bake, haze colour by room per vertex), the soft form term's measures, moving lights, the shadow under looks C, D and E, the shade patch, and the owner's pictures 30 to 36 |
| `shaders/env_ground_light_form.gdshaderinc`, `char_mover_form.gdshader` | The third pass's form term: a copy of the joined include with one block added under `#define MOVER_FORM` (marked FORM), and the mover that uses it |
| `shaders/env_baked_vhaze.gdshader`, `fx_card_add.gdshader` | Copied unchanged from `prototypes/joined-look-spike/shaders/` (a comment line added) |
| `shaders/sky_plain.gdshader`, `textures/sky.jpg`, `earth.png`, `moss.png`, `rubble.png` | A plain sky dome written after the look test's; the textures copied from `prototypes/look-test-room/textures/` (CC0 sources, listed in its `SOURCES.md`) |
| `pass2.gd`, `pass2.tscn` | The second pass: the joined look's ground, sun, cover, party light and spell light; the nine views, four lighting cases, wind-up, comparison, walk, measures and shadow measure |
| `shaders/char_mover.gdshader`, `env_baked.gdshader`, `env_ground_light.gdshaderinc`, `textures/paving.png`, `dressed.png` | Copied unchanged from `prototypes/joined-look-spike/` (a comment line added to the shaders) |
| `model/pass1/`, `data/poses_pass1.json`, `shots/pass1/` | The first pass's model, poses and pictures, kept as they were |
| `main.gd` | (First pass) Loads the glb at run time (`GLTFDocument`), builds the `AnimationLibrary` from data, stages the figure, takes the pictures and measures the outlines |
| `shaders/figure.gdshader` | The dynamic light spike's `mover.gdshader`, plus a soft per-vertex form term (`form_strength`) and a solid black switch for the outline pictures |
| `shaders/screen.gdshaderinc`, `ground_light.gdshaderinc` | Copied from `prototypes/dynamic-light-spike/shaders/` (only a comment line added) |
| `model/crea_needlejaw_a.glb` | The fourth-pass figure (legs on the green ramp; the third pass's is in `model/pass3/`): 584 triangles (470 body, 114 teeth), 811 vertices, 33 joints, skinned with 4 weights a vertex, texture embedded (69 KB). The second pass's is in `model/pass2/` |
| `model/crea_needlejaw_a_128.png` | Its texture, 128 px, 14 tones, the legs on the body green's ramp two steps darker |
| `data/poses.json` | (Second pass: head carried turned, mouth a little open) Key poses (bone turns in degrees) and clips written by hand: idle, fight, bite (tell, lock, release, open, guard), flinch, death |
| `data/service_clips.json` | The service's clips as joint rotations: `Walking`, `wolf_idle`, `leopard_skill2` (a pounce), `wolf_dead` |
| `tools/build_model.py` | Cuts the mesh, unwraps it again, bakes and flattens the colour, carries the weights over, writes the glb |
| `tools/extract_clips.py`, `tools/glb_io.py` | Clips out to JSON; minimal glb reading and writing |
| `textures/paving_256.png` | Staging ground, reduced from the dynamic light spike's paving |
| `shots/` | The kept pictures, listed below (fourth pass at the top level, then `pass3/`, `pass2/`, `pass1/`) |

## What was sent to the service

Only the creature and the style. No name of the game, owner, repository or project was sent, and
the client was called `generic-client/1.0`. The prompts:

- Text to 3D (tries A and B): "A small wild four-legged animal, as high as a knee: a compact, low,
  heavy scaly body on four short thick legs, a short tail, and one part made far too big for it:
  a long, narrow jaw lined with needle teeth, as long as its head and neck together, held straight
  out in front. Standing on all four legs, ... crudely modelled, few details, no spikes, no horns.
  A believable animal, not cute, not a cartoon." The texture prompt asked for three dull colour
  fields with no highlights or shadows.
- Text to Image (try C): the same animal, described as "a very long, narrow, straight jaw like a
  gharial's or a needlefish's ... as long as the whole body", seen at three-quarters, in flat light.

## Credits

The balance was 1643 before and 1577 after, so the spike spent **66** of its 200.

| Task | Settings | Credits | Time |
|---|---|---|---|
| A: Text to 3D | `meshy-t2.5`, 1,500 faces, `meshy-6-lite` texture | 15 | 38 s |
| B: Text to 3D | the same, 5,000 faces | 15 | 36 s |
| C1: Text to Image | `nano-banana-2`, 4:3 | 6 | 11 s |
| C2: Image to 3D from C1 | `meshy-t2.5`, 3,000 faces, `meshy-n1` texture | 15 | 32 s |
| Rigging check on C2 | | 1 | 3 s |
| Rigging, `quadruped`, 0.6 m tall | includes Walking and Running | 5 | 8 s |
| Animation: 3 library clips | wolf idle, leopard pounce, wolf death | 9 | 31 s |

## Pictures

| File | What it shows |
|---|---|
| `shots/pass1/00_generation_tries.jpg` | Top: the service's previews of A, B and C2, then the C1 image. Bottom: the side and front outlines of A, B and C2 |
| `shots/pass1/01_near_rest.jpg` | Near read: the figure at rest (idle clip), from in front and to one side |
| `shots/pass1/02_attack_rest_windup_release.jpg` | Top: fighting rest, locked wind-up and release, from the side. Bottom: the same, from the party's eye (1.6 m) |
| `shots/pass1/03_mid_read_with_outline.jpg` | Middle read, 32 px tall in the 960 by 540 picture, each beside its filled black outline (shown at 2x). Top: from three-quarters; bottom: facing the party. Left to right: rest, wind-up, release |
| `shots/pass1/03a_mid_frame_yaw135_windup.jpg`, `pass1/03a_mid_frame_yaw180_windup.jpg` | Two whole frames at the middle read |
| `shots/pass1/04_walk_strip.jpg` | Six frames of the service's Walking clip |
| `shots/pass1/05_beside_1m8_post.jpg` | Beside a 1.8 m post |
| `shots/pass1/06_flinch_death_and_service_clips.jpg` | Top: fight, flinch, death thrash. Bottom: dead (our death); the service's wolf death at 1.2 s; the service's pounce at 0.6 s |
| `shots/pass1/07_service_death_and_idle_raw.jpg` | The service's own animation file in Godot, untouched. Top: wolf death; bottom: wolf idle |

## Status

Concluded 2026-12-12. The first pass took about 15 minutes of wall time with 7 service tasks and 4
render passes. A second and a third pass followed the same night (below); both are concluded.

## Findings

1. **The route that worked is a mix.** The service makes an image, then a mesh from that image,
   then the rig and the walk. Our scripts cut the mesh, flatten the texture and carry the weights
   over. The other moves are key poses written by hand in `data/poses.json` on the service's
   skeleton. Godot builds the whole `AnimationLibrary` from data at run time. No editor and no
   Blender were used anywhere.
2. **Text to 3D lost the trait both times** (A and B, 30 credits). A gave a frog-legged lump with
   ears; B gave a hippo-faced lizard. Neither had the long jaw (`00`). **Text to Image first, then
   Image to 3D, kept it** (C, 21 credits). An image fixes the one oversized part in a way a prompt
   does not. Whoever writes prompts for the other creatures should start from an image.
3. **The service's quadruped rig takes this shape.** The check said `riggable: true`, `quadruped`.
   The rig has 33 joints, including the head, the upper and lower jaw (`head_02`, `jaw_01`), the
   neck, the spine, the tail and the legs. Its Walking clip plays acceptably on the long-jawed
   body (`04`). **Its library clips do not.** The wolf death throws the body end over end through
   the air, and the leopard pounce stands it on its tail (`06`, `07`). They were made for other
   proportions and move the root. Of the 9 credits for library clips, only the idle (nearly still)
   is usable.
4. **Cutting the mesh kept the outline.** 3,019 triangles went to 560 (the budget is 300 to 600)
   by quadric edge collapse, and the outline barely changed. **The cut ate the teeth.** At the
   near read the jaw is a plain grey blade with one or two stubs (`01`). The teeth need either 40
   to 80 triangles of their own, kept out of the cut, or to be painted into the texture by script.
   Neither was done.
5. **The texture went down to 128 px in four fields** (dark moss green 41%, pale grey 22%, bark
   brown 24%, mid grey 14%). The fields come from k-means on the service's colour, which was
   baked onto a fresh unwrap. A third of the original variation was kept as mottle, then softened.
   It reads as plain fields with no painted light. **But it holds 66 tones**, not the bible's 16:
   the blur the owner asked for ("mushy") makes in-between tones, so the two rules conflict.
6. **The wind-up rule is met.** The party sees the outline grow from 0.61 m to 1.32 m tall
   (x2.17); the lock is 1.28 m. From the side, the jaw rises 47° up and back with the mouth open.
   The release drives it forward and slightly down. Measured by `--scene measure`.
7. **The middle read shows the trait's weak spot** (`03`). From three-quarters, rest, wind-up and
   release are three different outlines at 32 px. **Facing the party, the rest outline is a round
   blob, because the jaw hides behind its own head.** The release is the same blob with a short
   stub below it. The wind-up (a tall column) is unmistakable from every side. The jaw is a line,
   and a line pointed at the eye vanishes. That is the very view the creature attacks from. Fixes
   to try: carry the jaw canted to one side, approach at an angle, or give the release a downward
   strike that breaks the bottom of the outline.
8. **The open pose cannot be told from the guarded pose by outline** (x1.01 high; only the splayed
   front legs add 19% width when facing the party). That breaks Creature behaviour's rule, "told
   from the guarded part by outline alone". The poses need another pass.
9. **What is wrong with the pictures:**
   - No cast shadow. The figure floats on the ground, because the copied shader takes no sun
     shadow and the ground is not a grounded surface.
   - The knees fold like paper in the walk. With few vertices at each joint, the legs pinch.
   - The legs read as brown boots.
   - There is no eye.
   - The dead pose is a lump, and the jaw is hard to find in it.
   - The flinch is too small to see from the side.
   - The soft form term is faint. Up close the figure looks nearly flat-lit.
   - The look is the dynamic light spike's figure shader, not a tested look. Wiring in the joined
     look was not tried.
10. **Size.** The final figure is 65 KB with its texture embedded, and the clip data is 612 KB. The
    raw downloads (2.3 to 2.5 MB each) stay in session scratch.

## Second pass

Asked for: pictures fit to show the owner and an honest list of what still fails, in the joined
look's set-up (ADR-0002) with the record's shaders. **No service credits were spent** (balance
1577 before and after); every fix was a script or data change. Wall time about 35 minutes, from
22:40 to 23:15 UTC; the times below are rough shares of it.

### What was done

| Fix | How | Credits | Time |
|---|---|---|---|
| 1. The jaw head-on at mid | Pose, not mesh: rest, breathe and fight carry the head turned about 24 degrees to the creature's left with the mouth open about 12 degrees (`data/poses.json`). The cheapest fix, because the trouble was a line pointed at the eye, which only turning it solves; a new mesh or a new prompt would have kept the same line. The wind-up squares the head up, so the snap to the front belongs to the tell | 0 | 5 min |
| 2. Teeth and one accent | `build_model.py --teeth 10`: 38 three-sided spikes (114 triangles) along both jaws, kept out of the cut, each bound rigidly to its jaw bone. One accent tone, bone (0.86, 0.82, 0.70), on the teeth and an eye rim each side; the jaw field is darkened to 0.62 of the body green so the attacking part holds the strongest contrast | 0 | 10 min |
| 3. Tones | Four colour fields times three tones each by luminance, plus the accent and the eye's dark; the sheet is box-reduced to 128 px and every texel snapped to the nearest tone, with no blur after it. **14 tones** (the first pass had 2,535 distinct values) | 0 | 5 min |
| 4. Joined set-up | `pass2.gd`: the joined spike's `env_baked` paving with the bake in vertex colour, `char_mover` on the figure (casts the sun's shadow, takes none, baked light by side), sun look C at 50 degrees, the cover with the shade patch from `mover_feet`, party light `TORCH_RGB` range 10, spell light `KINDLE_RGB` range 6, `HAZE_DAY` to 60 m, 960 by 540 smoothed up to 1280 by 720 | 0 | 15 min |

### Measured

| Measure | Value |
|---|---|
| Triangles | 584 (470 body + 114 teeth); the bible allows 300 to 600 |
| Bones | 33 (the service's quadruped rig) |
| Texture | 128 px, 14 tones (13 at 5 bits a channel) |
| Smallest width of the figure's box | 0.538 m, above `shadow_min` 0.15 m |
| Cast shadow, seen from above | the ground darkened (kept under 0.9 of its lit value) spans 1.12 by 1.75 m; the darkest spot keeps 0.70; no ground keeps under 0.6 |
| Outline at mid (7.2 m), head-on | 37 by 32 px (first pass 26 by 32) |
| Outline facing the party | rest 0.69 wide by 0.59 high; wind-up 0.53 by 1.32 (x2.2); lock 0.62 by 1.28; release 0.53 by 0.64; open 0.74 by 0.61 |
| Feet in the walk | the service's Walking clip carried at its planted-foot speed, 1.12 m/s; the largest move of a planted toe between samples is 7.7 mm |

### Pictures (second pass)

| File | What is seen |
|---|---|
| `shots/pass2/10_near_front.jpg` | From eye height 2 m in front: a green back with the dark jaw slanting out to its left, teeth as pale ticks. Reads as a jaw, but mostly as a back seen from above |
| `shots/pass2/11_near_threeq.jpg` | The best near view: body, brown legs, pale belly, eye rim and a long dark open jaw with a row of pale teeth |
| `shots/pass2/12_near_side.jpg` | Side: the whole animal, mouth open, teeth in both jaws; a faint shadow beside the feet |
| `shots/pass2/13_mid_front.jpg` | Mid head-on with a 3x inset: dome, two legs and the jaw sticking out to one side with pale teeth. The trait reads; in the first pass this was a blob |
| `shots/pass2/14_mid_threeq.jpg`, `15_mid_side.jpg` | Mid with insets: the long jaw and teeth read clearly; the legs and belly are separate fields |
| `shots/pass2/16_far_front.jpg`, `17_far_threeq.jpg`, `18_far_side.jpg` | 24 m, beside a 1.8 m post, in the haze: a small grey-green mass at knee height to the post. Front and three-quarter are a lump; the side shows the jaw as a line |
| `shots/pass2/20_light_sun_and_shadow.jpg` | In sun: a soft grey smudge falls to the left of the feet. Faint |
| `shots/pass2/20b_feet_on_shadow_low.jpg` | Low, near: the feet stand on a darker patch, so they meet the ground. A thin sliver hangs at the upper jaw's tip |
| `shots/pass2/21_light_covered_party_light_only.jpg` | Under the cover, lit only by the party's light: warm on the figure and the paving near it; the far floor falls into grey haze |
| `shots/pass2/22_light_spell_passing.jpg` | The same with a spell light passing at its side: an orange pool on the paving; on the figure only a little orange on one flank |
| `shots/pass2/23_light_windup_in_sun.jpg` | Wind-up in sun: head thrown up and back, jaws gaping, teeth pale against the dark jaw, a soft shadow below |
| `shots/pass2/24_windup_eye_height_striking_range.jpg` | Wind-up head-on from 1.7 m at 3.4 m: a tall dark column with pale teeth over a pale chest. Clear, but small in the frame |
| `shots/pass2/25_compare_first_and_second_pass_front.jpg` | Left the first pass, right the second; top near at 2 m, bottom the mid view at 4x. Left the jaw hides behind the head; right it sticks out to the side with teeth |
| `shots/pass2/26_walk_carried_with_shadow.jpg` | Six walk frames, carried: the shadow travels under it and the feet stay on it; mouth closed in the service's clip, teeth showing |
| `shots/pass2/27_shadow_from_above.jpg` | From above: the figure with a soft shadow beside it, about its own size |

### Still fails

Against the art bible and the roster entry:

1. **Flat light.** The record's `char_mover` has no form shading, so the body looks cut out of
   card in every shot; the near read's "texel painting" is all there is to show form. The bible
   forbids painted light, so the fix is in the shader, not the texture.
2. **The cast shadow is faint.** At the record's 50-degree sun with its soft filter, the darkest
   spot keeps 70 percent of the ground; at the mid read it is a smudge (`20`, `14`). The mid read's
   "cast shadow" is weak. The feet do meet it.
3. **The head-on trait is a pose.** It holds only while the creature carries its head turned. Any
   behaviour that squares it up before the tell loses the jaw again, and head-on release (0.53 by
   0.64 m) is still close to a blob.
4. **The open pose is not told from the guarded pose by outline** (0.74 by 0.61 against 0.72 by
   0.60). Unchanged from the first pass.
5. **The far read is a lump** front and three-quarter (`16`, `17`); only the side shows the jaw.
6. **The near front looks down on a back** (`10`): from eye height the creature is mostly dome.
7. **The spell light hardly touches the figure** (`22`): range 6 and its place lit the floor more
   than the flank.
8. **The cover uses the day haze.** ADR-0002 now carries haze by room; this set-up does not, so the
   covered shots are not the record's dark room.
9. **Walk.** The knees still pinch; the walk is the service's in-place clip carried at 1.12 m/s,
   not the game's speeds; its mouth is closed, unlike rest.
10. **Not re-checked this pass:** flinch, death (the service's clips stay unusable), the Poisoned
    sign AC-51 asks for (nothing on the jaw shows it carries something), a sliver at the upper
    jaw's tip (`20b`).
11. **Tones.** 14 meets the 16 limit; whether the bone accent may sit on both teeth and eyes is the
    art director's call.

Fit to show: as a route proof and a placeholder, yes (`11`, `13`, `25`). As the creature's look,
no: it needs form light on movers (a decision for ADR-0002), a firmer sun shadow, an AC-51 sign on
the jaw, and an open pose that changes the outline.

## Third pass

Asked for: one set of pictures fit to put before the owner as the creature look test, working
down the art director's list (`ad-figure-pass2`) in its order. **No service credits were spent**
(balance 1577). Wall time about 30 minutes, 23:15 to 23:45 UTC. Everything is in `pass3.gd`,
`shaders/env_ground_light_form.gdshaderinc` and `shaders/char_mover_form.gdshader`.

### 1. Soft form shading on movers (for ADR-0014 and an amendment of ADR-0002)

**What changed.** A copy of the joined include, `env_ground_light_form.gdshaderinc`, with one
block added under `#define MOVER_FORM` (every added line is marked FORM). In the sun's call the
mover's lit share is scaled by a form term: `DIFFUSE_LIGHT += v_base + v_lit * form_term(NORMAL,
LIGHT)`. Nothing else in the frame moves: Compatibility, display values, `to_screen()`, the shared
light function, `baked_light` as a uniform, `v_sun` 0 and no patch (so no shadow on itself), the
haze share `v_base` untouched (so the form fades with the haze as a shadow does), smooth normals
from the model, no highlight, no rim, no band. The mover is the joined spike's `char_mover_room`
(haze colour an instance uniform) plus the define and one line writing `v_up`, the world normal's
height, into a varying.

Ways tried (`form_mode`):

| Way | Term | Where it fails |
|---|---|---|
| 0 flat | none (the record's mover, pass 2) | cut out of card on a shaded world |
| A | wrapped diffuse from the sun's own direction, `w = clamp((N.L + wrap) / (1 + wrap))`, form = `mix(shadow_keep, 1, w)`, scaled by `sun_share`, the bake's `s` under the feet | under cover (`s` 0) it is flat again |
| B | fixed soft term from above, form = `mix(form_floor_cover, 1, 0.5 + 0.5 n_world.y)` | ignores the sun's direction: in sun the top is lit whatever side the sun is on |
| **A+B (picked)** | `mix(B, A, sun_share)`, with `wrap` 0 | |

**Measured** (the figure's inner pixels from the party's place at 3.4 m, no haze; "kept" is each
pixel's display luminance over the same pixel drawn flat):

| Case | Kept, darkest 5% | Median | Brightest 5% |
|---|---|---|---|
| In sun, A+B, wrap 0.5 | 0.748 | 0.928 | 0.993 |
| In sun, A+B, wrap 0.25 | 0.689 | 0.910 | 0.993 |
| **In sun, A+B, wrap 0 (picked)** | **0.590** | **0.891** | **0.983** |
| In sun, A+B, wrap 1 | 0.821 | 0.944 | 0.993 |
| In sun, B alone | 0.811 | 0.960 | 1.000 |
| Under cover, B (and A+B), floor 0.55 | 0.689 | 0.778 | 0.960 |

The art director's starting figure, "the shade side in sun falls about as far as ground does
under a mover's shadow": the ground under this creature's shadow keeps **0.534** of its open
value from the same eye. Wrap 0 brings the shade side to 0.59, the nearest of the four; it is
still a smooth cosine with no band, floored at `shadow_keep`, so the shade side never falls below
the place's shadow tone.

**What it costs:**
- Per pixel: one dot product, a clamp and two mixes in the sun's call; one more varying. No
  texture read. Dynamic lights are unchanged.
- **The sun's direction does not need to reach a mover**: the engine hands the sun's `LIGHT` to
  the light function, and Decision 4 already points the sun the way the bake's sun pointed.
- **The place's sun share at the mover's feet must reach it**: one per-instance float,
  `sun_share`, as an `instance uniform` beside `haze_colour`. It adds no instance to the 255 cap
  (movers already hold one), and it is the second of the 16 a shader may declare; the fallback is
  the same duplicated material as for `haze_colour`. The game sets it from the bake's `s` under
  the feet, a query like `haze_colour_at()` (call it `sun_share_at()`), only when it changes by
  more than a step, and eased across a sun edge so a mover walking into shade does not snap. That
  is a new ask of ADR-0001 (where the bake's data lives) and of the figure's light (asks row 10).
- Two place-wide constants: `form_wrap` (0) and `form_floor_cover` (0.55, the underside's share
  under cover, to be set by eye in a real covered place). `shadow_keep` is reused.

**Pick: A+B, wrap 0.** A alone goes flat under cover; B alone lights the top whatever the sun
does. The pick costs one per-instance value and one query.

### 2. Why the party light and the spell barely changed the figure in pass 2

The normal and the light function are right: a spell light 0.9 m off the flank on the eye's side
adds **+25.4** in 255 to the figure's mean (its colour goes from (11, 10, 3) to (57, 32, 4), in the
spell's own orange); the same light on the far flank adds +0.5. The party light at the eye, 3.2 m
away, adds +20.6. Pass 2's weakness was the staging: its spell stood 60 degrees off the eye's
line and 1 m up, with the party light already on, so it added only **+11.1** on a figure already at
30.9, under the day's haze, on a flat-lit body. Wrapping a dynamic light's facing like the form
term gave +29.2 against +25.4: not worth a change. The fix is in the staging (`34`): the passing
light goes by on the side the party sees, in the dark room haze.

### 3. The sun's shadow

From above, no haze, the figure casting against not casting:

| Look | Fight pose: darkest kept | Area kept under 0.9 | Under 0.7 (the core) | Wind-up: darkest | Under 0.7 |
|---|---|---|---|---|---|
| **C** (chosen by the owner) | 0.515 | 0.36 m2 | **0.186 m2** | 0.515 | 0.103 m2 |
| D | 0.521 | 0.37 m2 | 0.162 m2 | 0.515 | 0.090 m2 |
| E | 0.523 | 0.41 m2 | 0.078 m2 | 0.527 | 0.061 m2 |

The darkest point reaches the place's full shadow (about 0.53 to 0.56 of the display value) under
all three looks, so the body is broad enough. The core is what the wide edge takes: under C a
knee-high body has a fifth of a square metre of real shadow, under E less than a tenth. At the
middle distance (7.2 m, with haze) the darkest pixel keeps **0.713** of the ground and only 168
pixels of the 960 by 540 picture keep under 0.8 (`36`): a soft smudge. Haze lightens a shadow
near the eye by Decision 7's own form (0.68 at h 0.12 for any caster). **C is the best honest
one**, and nothing darker is drawn. **For the owner: the wide edge costs small creatures their
shadow core**; D and E cost more of it. The shade patch under cover keeps 0.280 at its darkest
with no haze and 0.364 under the dark room haze, so a figure in shade sits on its ground more
firmly than one in sun.

### 4. The hit

`35`: the wind-up held (the lock) and struck on the flank by a kindle burst: three of R79's added
fire cards and the burst's light, drawn in the **dim form**, because a bright card over a creature
whose tell has begun is dim (R79 (f), rule 49): cards at 0.3 of their colour, light at
`light_dim_share` 0.3. Six `scale` chips (rule 23, a solid blow; boxes 7 by 4.5 by 1.4 cm, so
they have thickness and, under `shadow_min`, cast nothing). `35b` is the same moment at full form,
for comparison only; the rule forbids it during a tell.

### 5. The place

A small walled court built here (`pass3.gd`, `_world()`) with the look test's dressed stone,
paving, earth, moss and rubble, the joined spike's ground shader with the haze colour per vertex
(`env_baked_vhaze`), a stand-in bake (each vertex's `s` by a ray to the sun against the walls,
roof and blocks; baked light 0.14 in shade, 0.42 in sun), and a covered arcade whose haze colour
fades from the day's to the dark room colour (0.03, 0.03, 0.035) over 4 m inside its mouth, by
Decision 7's formula straight behind an opening. The figure takes its room's colour as an
instance uniform. The look test's court itself was not copied: its ivy, leaves and growth are a
1,400-line script on its own shaders, and the figure is what is under test.

### 6. The legs

`build_model.py --leg_mix 0.5`: the legs' red-brown field is moved half way to the body green's
hue at its own brightness, (68, 52, 33) to (61, 55, 34). Still 14 tones.

### Measured

| Measure | Value |
|---|---|
| Triangles, bones, texture | 584 (470 + 114 teeth), 33, 128 px |
| Tones | 14 (13 at 5 bits a channel) |
| Smallest width | 0.538 m (casts: above `shadow_min` 0.15 m) |
| Shadow from above, look C | darkest 0.515 kept; 0.36 m2 under 0.9; 0.186 m2 under 0.7 |
| Shadow at 7.2 m with haze, look C | darkest 0.713 kept |
| Form, in sun, picked | shade side 0.59 of flat; ground under the shadow 0.534 |
| Moving lights, under cover | party light at 3.2 m +20.6 in 255; spell at 0.9 m +25.4 |

### Pictures (third pass)

| File | What is seen |
|---|---|
| `shots/pass3/30_fight_distance_sun_soft_form.jpg` | From the party's eye at 3.4 m in the sunlit court: the creature three-quarters on, mouth open, teeth pale, legs and belly shaded softer than the back; a faint soft shadow to the right of its jaw |
| `shots/pass3/31_fight_distance_sun_flat_as_pass2.jpg` | The same view with the record's flat mover |
| `shots/pass3/32_soft_form_left_flat_right.jpg` | Left: soft form; right: flat. The difference is small from this side: the soft one's legs, belly and lower flank are darker; the back is the same |
| `shots/pass3/33_covered_party_light_only.jpg` | Deep in the arcade under the dark room haze, lit only by the party's light: warm on the side facing the eye, the jaw and teeth clear, the room falls to near black behind it |
| `shots/pass3/34_covered_spell_passing.jpg` | The same with a kindle shot passing 0.9 m off its flank: a soft orange card and the head, jaw and flank turned orange on the side the light is on |
| `shots/pass3/35_windup_struck_by_kindle_dim_form_chips.jpg` | In sun, the wind-up (jaws raised and open) struck on the flank: a warm glow on its chest from the dim burst light, a faint dim card, dark chips flying off; its shadow under it |
| `shots/pass3/35b_same_at_full_form_not_allowed_during_a_tell.jpg` | The same at full form: a bright fire card over the chest. For comparison only |
| `shots/pass3/36_mid_distance_sun_soft_form.jpg` | 7.2 m, the court and sky: the creature small and clear, the jaw and teeth reading; its shadow is barely there |

**Show first:** `32` (soft form against flat, for the owner to choose by eye), `34` (the spell
light modelling the flank in its own colour in the dark room), `35` (the warning move, the
shadow, a spell's light and a hit in one frame).

### Still fails

1. **The soft form is subtle in sun from the party's side.** With the shade side floored at the
   place's shadow tone and a 50-degree sun, most of what the party sees faces the sun: median 0.89
   of flat. `30` and `31` look alike except for legs and belly; the back still reads flat. More
   form would need the shade side below the shadow tone, which the art director's rule forbids,
   or a lower sun.
2. **The sun shadow is a smudge at the middle distance** (0.713 at 7.2 m). Measured and not
   faked; the wide edge is the owner's choice and the cost should be put to the owner.
3. **The place is a stand-in**: plain walls, paving and two moss blocks; no growth, no ivy, no
   broken skyline beyond the wall tops. It reads as an empty yard, not the look test's court. The
   bake is a stand-in too (hard `s` per vertex at 0.5 m).
4. **Under cover without a moving light the figure is near black** (mean 10 in 255): the
   Compatibility dark end on a dark green body with baked light 0.13. With the party's light it
   reads (`33`).
5. **The hit**: the solid blow's flinch (rule 12) is not drawn; the wind-up is held. By rule the
   dim card is barely seen (`35` against `35b`), and the chips are small specks at 3.4 m.
6. **The legs** are now olive-brown but still read as darker "boots" in sun.
7. Carried from pass 2, left for the combat room by the art director: open pose against guarded
   outline, the Poisoned sign on the jaw (AC-51), pinched knees, the far front read, flinch and
   death.
8. One probe reading was unexplained: the floor sample halfway between the eye and the creature
   under cover showed +0.0 with the party light on. Explained in the fourth pass: this pass's
   ground sheets were wound the wrong way round (see "Fourth pass").

**Verdict.** Fit to show as the creature look test, on the condition that the owner is told two
things beside it: the soft form against flat is a small difference in sun (`32`), and the wide
edge leaves this creature a faint shadow at the middle distance. What would make it stronger: a
real place (the look test's court with growth), the flinch on the hit, and the owner's choice of
form and shadow edge.

## Fourth pass

The art director's verdict on the third pass: "not yet, one short round away" (the shadow, a
visible form choice, legs that belong to the body). **No credits spent** (balance 1577). Wall time
about 15 minutes, 23:45 to 00:00 UTC. All in `pass4.gd`.

### A bug in the third pass, found and fixed

`pass3.gd`'s ground sheets were wound so their front faces looked down. With `cull_disabled`
they still drew, and the sun's call does not use `NORMAL`, so every sunlit picture was right. But
`NORMAL` came out flipped, so **a dynamic light never lit the floor** (the art director's "the
spell warms jaw and chest ... not the floor under it", `pass3/34`) and **the shade patch, which
draws only on faces looking up, never drew** (`pass3/33`). The third pass's patch measure (0.280)
read a camera at the ceiling's height and is void. `pass4.gd` winds them the right way; `pass3.gd`
is left as it was, so its pictures stay reproducible. The record's shaders were not at fault.

### 1. The sun shadow

- **The wall's shadow on the same cobbles** (the arcade roof's baked shadow, from above, no haze,
  41 by 41 pixel means): **0.256** of the sunlit value (the stand-in bake's ratio is 0.287).
- **The record's `shadow_keep` (0.30, 0.32, 0.36) gives a broad caster's full shadow 0.553**: a
  mover's shadow was twice as pale as the place's own baked shadow. A shadow is the same missing
  sun whoever casts it, so the place's `shadow_keep` must be derived from its bake. A 1.6 m box
  caster gives: 0.32 → 0.553, 0.20 → 0.423, 0.15 → 0.356, 0.12 → 0.308, **0.10 → 0.273**, 0.08 →
  0.232. Picked **0.10** (green; 0.094, 0.10, 0.1125 keeping the record's tint). This is data, not
  code: in the record `shadow_keep` is already the place's manifest figure. **For ADR-0002**: the
  bake should write `shadow_keep` as its own shade-over-sun ratio, in light, so mover and baked
  shadows agree; 0.30 to 0.36 suits a place whose bake keeps about 0.55 in shade, not this one.
- **The core: grown outward.** The visible mesh now casts nothing; a second instance of the same
  skinned mesh, drawn only into the shadow map (`SHADOWS_ONLY`) with `char_shadow_grow` (every
  vertex pushed out along its skinned normal), casts instead. The soft filter's edge then grows
  outward from a slightly fatter outline instead of eating the thin body's core. Core = ground
  reaching at least 64% of the full depth (pass 3's "under 0.7"), from above, no haze, look C:

  | Caster grown | Fight: darkest | Core | 90% deep | Shadow extent | Wind-up: core |
  |---|---|---|---|---|---|
  | 0 | 0.230 | 0.36 m2 | 0.26 m2 | 0.94 by 2.02 m | 0.37 m2 |
  | 0.04 m | 0.227 | 0.43 m2 | 0.35 m2 | 1.03 by 2.14 m | 0.53 m2 |
  | **0.07 m (picked)** | **0.227** | **0.45 m2** | 0.37 m2 | 1.10 by 2.19 m | 0.64 m2 |
  | 0.10 m | 0.227 | 0.48 m2 | 0.40 m2 | 1.15 by 2.24 m | 0.72 m2 |
  | 0.13 m | 0.227 | 0.51 m2 | 0.42 m2 | 1.21 by 2.29 m | 0.81 m2 |

  Most of the gain (0.19 → 0.36) came from the deeper `shadow_keep`; the growth adds the rest. The
  darkest point (0.227, over 5 by 5 pixel means) reaches the wall's 0.256 and slightly passes it
  on dark cobbles. Under looks D and E at 0.07 m: core 0.43 and 0.37 m2. From above the shadow is
  still the creature's: trunk, jaw as a line, the legs merged into the trunk's shadow (`45`).
  **Cost**: one more skinned instance per mover (its skinning, 811 vertices here, and one node);
  the shadow pass draws the grown copy in place of the visible one, so no extra draw in either
  pass. The shape grows 7 cm all round: a thin part (the jaw) casts a little wider than it is.
- **From the party's eye, with haze**: at 3.4 m the darkest keeps **0.461**; at 7.2 m **0.585**
  (the art director's limit was 0.60; it was 0.713).

### Foot patch under cover

The record's shade patch (a term in the ground shader, Decision 7) now draws, with two changes:
its size, about where the creature stands (an ellipse with half-sizes 0.6 m along and 0.35 m
across, full inside 30% of that, gone at its edge, centred on the trunk; strength 0.85), and
`PATCH_DYN`, which lets the patch also take its share of what a dynamic light adds, so it shows
under the party's light: without it, a patch in a dark room lit only by the torch would darken
almost nothing. Measured from above with the party's light on: darkest **0.346** with no haze,
**0.341** under the dark room haze; ground darkened (under 0.9) over **0.69 by 0.68 m** beyond the
figure's own pixels. `43` against `43b` (patch off). **Cost per mover**: the record's, two texel
reads per mover per grounded pixel (32 at 16 movers), plus one multiply per dynamic light per
pixel for `PATCH_DYN`. No decal, no card.

### 2. Legs

`build_model.py --leg_green 2`: the legs take the body green's three tones times the green ramp's
step ratio (0.92) squared: (44, 47, 28), (48, 51, 30), (52, 55, 32), against the flank's green.
No red in them; under the party's light and the burst they go warm olive, not orange. Still 14
tones.

### 3. The three-way choice (`41`)

The eye at right angles to the sun's ground direction (the sun from the left of the frame), the
creature three-quarters toward the sun's side, the same pose and frame; `form_depth` sets how
far toward `shadow_keep` the shade side may go (new uniform, FORM block):

| Panel | Setting | Shade side (5th pct) of flat | Median |
|---|---|---|---|
| Left | flat | 1.00 | 1.00 |
| Middle | soft, `form_depth` 0.8 | **0.603** | 0.715 |
| Right | stronger, `form_depth` 1.0 (the third pass's setting) | **0.468** | 0.625 |

Both stay above the wall's shadow on the ground (0.256). Note the third pass's setting reads 0.59
from the old view but 0.47 from this one, so "the present 0.59" is the middle panel's figure and
the third pass's shader is the right panel.

### Pictures (fourth pass)

| File | What is seen |
|---|---|
| `shots/pass4/40_fight_distance_sun.jpg` | The stand-in court from the party's eye at 3.4 m: the creature three-quarters on, open jaw and teeth, green legs; a dark soft shadow of the trunk and jaw on the cobbles to its right, which seats it |
| `shots/pass4/41_three_ways_flat_present_stronger.jpg` | Flat, soft (0.60) and stronger (0.47), the sun crossing from the left, its shadow falling forward of it. The difference is visible on the belly, lower flank and legs; the back changes little |
| `shots/pass4/42_mid_distance_sun.jpg` | 7.2 m: the creature small, a dark shadow beside it, findable |
| `shots/pass4/43_covered_party_light_foot_patch.jpg` | Deep in the arcade, the party's light only: the floor now lit warm round it, and a dark patch under its body |
| `shots/pass4/43b_covered_party_light_no_patch.jpg` | The same with the patch off, for comparison |
| `shots/pass4/44_windup_struck_by_kindle.jpg` | The wind-up struck by the dim burst: chest lit warm, chips flying, and now an orange pool on the cobbles under it; its shadow beside it |
| `shots/pass4/45_shadow_from_above_caster_grown.jpg` | From above: the shadow of trunk and jaw, legs merged into it |

**Show first** (the art director's order): `40`, `41`, `44`.

### Still fails, by my own eye

1. **The form choice is still a quiet one.** From the party's eye the three panels differ mostly
   on the belly and legs; the back, which the eye sees most, changes little, because it faces the
   sun. "Rounder" shows only in the stronger panel, and only a little.
2. **The deeper shadow is a change of the place's `shadow_keep`**, not of the creature: every
   mover in this place now casts at 0.10. Right by the rule ("the same missing sun"), but it is a
   new ask of ADR-0002, and the shadow keeps the soft filter's crawl (look C) and 7 cm of growth.
3. **The legs merge into the trunk's shadow**; a wind-up's change of outline shows in the
   shadow's length (core 0.45 → 0.64 m2) more than in its shape.
4. **The chest under warm light goes tan**: the pale belly field, not the legs, takes the warm
   lights strongly (`44`).
5. Waiting for the combat room, as the art director said: court dressing, a flinch, the creature
   under cover with no moving light; and from before, open against guarded outline, AC-51,
   knees, far front, death.

## Fifth pass

The art director judged the fourth pass "no, by one picture" (`41`: three near-identical
unlabelled creatures). About 20 minutes, 2026-12-13. All in `pass5.gd`; pass 4's pictures moved
to `shots/pass4/`. No service calls, no credits.

### What changed

1. **The three-way picture, head-on** (`51`). The creature walks toward the eye, 22 degrees off
   axis so its sunlit flank shows; the sun crosses from the left; same camera, pose and frame in
   all three panels, lettered in the picture: A flat, B soft form 0.60 (`form_depth` 0.8),
   C soft form 0.47 (`form_depth` 1.0). One more staging, the same view with the sun at 25
   degrees (`52`; the ground keeps the high sun's bake, only the figure and its cast shadow follow
   the lower sun).
2. **The shadow's core lifted by the place's `shadow_keep`**, 0.10 to 0.12 green
   (Vector3(0.1125, 0.12, 0.135)); the caster stays grown 7 cm. The rim was not widened: neither
   more growth nor look D widens it cheaply (table below).
3. **The foot patch set per figure from its four toes** (`frontToe.L/R`, `rearToe.L/R`), after
   every pose: centred on the toes, half-sizes along and across the body such that every toe sits
   at 0.45 of the ellipse (the shader holds full strength to 0.3 and fades to 1.0), at least
   0.3 by 0.22 m. At 0.55 (tried first) the patch was too faint: darkest 0.527.

### Measured

Wall's baked shadow on the cobbles: 0.256. The creature's shadow from above, fight pose:

| look | `shadow_keep` | grown | darkest | core | deep (90%) | all under 0.9 | rim |
|---|---|---|---|---|---|---|---|
| C | 0.10 (pass 4) | 0.07 | 0.227 | 0.45 m2 | 0.37 m2 | 0.64 m2 | 0.19 m2 |
| C | 0.11 | 0.07 | 0.244 | 0.45 | 0.36 | 0.64 | 0.19 |
| **C** | **0.12 (picked)** | **0.07** | **0.262** | **0.45** | **0.26** | **0.64** | **0.20** |
| C | 0.12 | 0.10 | 0.262 | 0.47 | 0.28 | 0.68 | 0.20 |
| C | 0.13 | 0.07 | 0.280 | 0.44 | 0.14 | 0.64 | 0.20 |
| D | 0.12 | 0.07 | 0.262 | 0.42 | 0.22 | 0.68 | 0.26 |

- From the party's eye with haze: darkest 0.482 at 3.4 m, 0.598 at 7.2 m (pass 4: 0.461, 0.585).
- The deepest tenth shrank from 0.37 to 0.26 m2: the core is softer even though its outline did
  not move.
- Foot patch (covered, party light, dark-room haze): half-sizes 0.63 m along by 0.56 m across
  (the fight pose splays the feet wide); darkest 0.327; darkened area 1.00 by 0.95 m, 0.22 m2
  beyond the figure (pass 4: 0.69 by 0.68 m, darkest 0.346).
- The head and back (upper half of the figure's pixels), kept of flat: `51` B median 0.85 (5th
  percentile 0.75), C 0.81 (0.68); `52` B 0.78 (0.75), C 0.71 (0.68).

### Pictures (fifth pass)

| Picture | What I see in it |
|---|---|
| `shots/51_three_ways_head_on_A_flat_B_060_C_047.jpg` | Head-on, snout toward the eye. A is evenly green; in B the right flank and the right of the back go darker; in C more so. Visible side by side, not striking |
| `shots/52_three_ways_head_on_low_sun_A_flat_B_060_C_047.jpg` | The same with a low sun: the turn from light to shade down the back is plainer in B and C; the long cast shadow runs off to the right |
| `shots/53_covered_party_light_foot_patch_all_feet.jpg` | Under cover, party light: the floor dims under and between all four feet, rear feet included; the patch is soft and quiet at this distance, not a clear pool |
| `shots/50_fight_distance_sun.jpg` | Fight distance in sun: the shadow beside the jaw is a shade lighter than pass 4's, close to the wall's shadow; it still seats the creature |
| `shots/54_windup_struck_by_kindle.jpg` | Retaken because the shadow changed: the warm pool and chips as before, the shadow lighter |

**Show first:** `51`, then `52`, `53`, `50`.

### Still fails, by my own eye

1. **The choice is visible but small** in the high sun (`51`): B and C differ from A on the
   shaded flank, the sunlit back changes by about a sixth. With a lower sun (`52`) it is plainer.
   If the owner cannot tell from `51`, that itself is the answer: the difference is too small to
   pay for in this light.
2. **The rim is still narrow** (0.20 m2 around a 0.45 m2 core; look D gives 0.26). Widening it
   needs a wider filter, not this caster.
3. **The foot patch reads weakly** in `53` against the bright torch floor; it is right by
   measure (0.327 darkest) but the eye barely finds it.
4. The chest still goes tan under warm light (`54`), as in pass 4.

### Settings a production figure needs (per figure)

- **Shadow growth**: 0.07 m for this creature (about a tenth of its trunk's width); a slimmer or
  bulkier figure needs its own number. The place's `shadow_keep` belongs to the place (0.12 here),
  not the figure.
- **Foot patch**: the four toe bones named per skeleton, toes placed at 0.45 of the ellipse, a
  minimum of 0.3 m along by 0.22 m across, strength 0.85. For this creature in the fight pose
  that gives 0.63 by 0.56 m; standing it would be longer than wide.

