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

To rebuild the model from the service's rigged file (which is kept in session scratch and not
committed). Run these from a folder that holds no downloads. They need `pip install trimesh
pymeshlab xatlas rtree networkx scipy pillow`, and `apt-get install libopengl0` for pymeshlab:

```
python3 -I tools/build_model.py <rigged.glb> model/ --faces 560 --tex 128 --fields 4   # first pass
python3 -I tools/build_model.py <rigged.glb> model/ --faces 470 --teeth 10 --steps 3 --mottle 0.35   # second pass
python3 -I tools/extract_clips.py data/service_clips.json <rigged.glb> <walking.glb> <animations.glb>
```

## Files

| File | What it is |
|---|---|
| `pass2.gd`, `pass2.tscn` | The second pass: the joined look's ground, sun, cover, party light and spell light; the nine views, four lighting cases, wind-up, comparison, walk, measures and shadow measure |
| `shaders/char_mover.gdshader`, `env_baked.gdshader`, `env_ground_light.gdshaderinc`, `textures/paving.png`, `dressed.png` | Copied unchanged from `prototypes/joined-look-spike/` (a comment line added to the shaders) |
| `model/pass1/`, `data/poses_pass1.json`, `shots/pass1/` | The first pass's model, poses and pictures, kept as they were |
| `main.gd` | (First pass) Loads the glb at run time (`GLTFDocument`), builds the `AnimationLibrary` from data, stages the figure, takes the pictures and measures the outlines |
| `shaders/figure.gdshader` | The dynamic light spike's `mover.gdshader`, plus a soft per-vertex form term (`form_strength`) and a solid black switch for the outline pictures |
| `shaders/screen.gdshaderinc`, `ground_light.gdshaderinc` | Copied from `prototypes/dynamic-light-spike/shaders/` (only a comment line added) |
| `model/crea_needlejaw_a.glb` | The second-pass figure: 584 triangles (470 body, 114 teeth), 811 vertices, 33 joints, skinned with 4 weights a vertex, texture embedded (69 KB) |
| `model/crea_needlejaw_a_128.png` | Its texture, 128 px, 14 tones |
| `data/poses.json` | (Second pass: head carried turned, mouth a little open) Key poses (bone turns in degrees) and clips written by hand: idle, fight, bite (tell, lock, release, open, guard), flinch, death |
| `data/service_clips.json` | The service's clips as joint rotations: `Walking`, `wolf_idle`, `leopard_skill2` (a pounce), `wolf_dead` |
| `tools/build_model.py` | Cuts the mesh, unwraps it again, bakes and flattens the colour, carries the weights over, writes the glb |
| `tools/extract_clips.py`, `tools/glb_io.py` | Clips out to JSON; minimal glb reading and writing |
| `textures/paving_256.png` | Staging ground, reduced from the dynamic light spike's paving |
| `shots/` | The kept pictures, listed below (second pass at the top level, first pass in `pass1/`) |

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
render passes. A second pass followed the same night (below); it is concluded too.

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
| `shots/10_near_front.jpg` | From eye height 2 m in front: a green back with the dark jaw slanting out to its left, teeth as pale ticks. Reads as a jaw, but mostly as a back seen from above |
| `shots/11_near_threeq.jpg` | The best near view: body, brown legs, pale belly, eye rim and a long dark open jaw with a row of pale teeth |
| `shots/12_near_side.jpg` | Side: the whole animal, mouth open, teeth in both jaws; a faint shadow beside the feet |
| `shots/13_mid_front.jpg` | Mid head-on with a 3x inset: dome, two legs and the jaw sticking out to one side with pale teeth. The trait reads; in the first pass this was a blob |
| `shots/14_mid_threeq.jpg`, `15_mid_side.jpg` | Mid with insets: the long jaw and teeth read clearly; the legs and belly are separate fields |
| `shots/16_far_front.jpg`, `17_far_threeq.jpg`, `18_far_side.jpg` | 24 m, beside a 1.8 m post, in the haze: a small grey-green mass at knee height to the post. Front and three-quarter are a lump; the side shows the jaw as a line |
| `shots/20_light_sun_and_shadow.jpg` | In sun: a soft grey smudge falls to the left of the feet. Faint |
| `shots/20b_feet_on_shadow_low.jpg` | Low, near: the feet stand on a darker patch, so they meet the ground. A thin sliver hangs at the upper jaw's tip |
| `shots/21_light_covered_party_light_only.jpg` | Under the cover, lit only by the party's light: warm on the figure and the paving near it; the far floor falls into grey haze |
| `shots/22_light_spell_passing.jpg` | The same with a spell light passing at its side: an orange pool on the paving; on the figure only a little orange on one flank |
| `shots/23_light_windup_in_sun.jpg` | Wind-up in sun: head thrown up and back, jaws gaping, teeth pale against the dark jaw, a soft shadow below |
| `shots/24_windup_eye_height_striking_range.jpg` | Wind-up head-on from 1.7 m at 3.4 m: a tall dark column with pale teeth over a pale chest. Clear, but small in the frame |
| `shots/25_compare_first_and_second_pass_front.jpg` | Left the first pass, right the second; top near at 2 m, bottom the mid view at 4x. Left the jaw hides behind the head; right it sticks out to the side with teeth |
| `shots/26_walk_carried_with_shadow.jpg` | Six walk frames, carried: the shadow travels under it and the feet stay on it; mouth closed in the service's clip, teeth showing |
| `shots/27_shadow_from_above.jpg` | From above: the figure with a soft shadow beside it, about its own size |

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
