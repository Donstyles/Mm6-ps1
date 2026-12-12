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

The run takes about 4 seconds. It saves the pictures as PNG files and prints the outline measures
(lines starting `mid` and `measure`). The pictures in `shots/` are those PNG files converted to
JPEG to keep the folder small.

To rebuild the model from the service's rigged file (which is kept in session scratch and not
committed). Run these from a folder that holds no downloads. They need `pip install trimesh
pymeshlab xatlas rtree networkx scipy pillow`, and `apt-get install libopengl0` for pymeshlab:

```
python3 -I tools/build_model.py <rigged.glb> model/ --faces 560 --tex 128 --fields 4
python3 -I tools/extract_clips.py data/service_clips.json <rigged.glb> <walking.glb> <animations.glb>
```

## Files

| File | What it is |
|---|---|
| `main.gd` | Loads the glb at run time (`GLTFDocument`), builds the `AnimationLibrary` from data, stages the figure, takes the pictures and measures the outlines |
| `shaders/figure.gdshader` | The dynamic light spike's `mover.gdshader`, plus a soft per-vertex form term (`form_strength`) and a solid black switch for the outline pictures |
| `shaders/screen.gdshaderinc`, `ground_light.gdshaderinc` | Copied from `prototypes/dynamic-light-spike/shaders/` (only a comment line added) |
| `model/crea_needlejaw_a.glb` | The figure: 560 triangles, 540 vertices, 33 joints, skinned with 4 weights a vertex, texture embedded (65 KB) |
| `model/crea_needlejaw_a_128.png` | Its texture, 128 px, four colour fields |
| `data/poses.json` | Key poses (bone turns in degrees) and clips written by hand: idle, fight, bite (tell, lock, release, open, guard), flinch, death |
| `data/service_clips.json` | The service's clips as joint rotations: `Walking`, `wolf_idle`, `leopard_skill2` (a pounce), `wolf_dead` |
| `tools/build_model.py` | Cuts the mesh, unwraps it again, bakes and flattens the colour, carries the weights over, writes the glb |
| `tools/extract_clips.py`, `tools/glb_io.py` | Clips out to JSON; minimal glb reading and writing |
| `textures/paving_256.png` | Staging ground, reduced from the dynamic light spike's paving |
| `shots/` | The kept pictures, listed below |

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
| `shots/00_generation_tries.jpg` | Top: the service's previews of A, B and C2, then the C1 image. Bottom: the side and front outlines of A, B and C2 |
| `shots/01_near_rest.jpg` | Near read: the figure at rest (idle clip), from in front and to one side |
| `shots/02_attack_rest_windup_release.jpg` | Top: fighting rest, locked wind-up and release, from the side. Bottom: the same, from the party's eye (1.6 m) |
| `shots/03_mid_read_with_outline.jpg` | Middle read, 32 px tall in the 960 by 540 picture, each beside its filled black outline (shown at 2x). Top: from three-quarters; bottom: facing the party. Left to right: rest, wind-up, release |
| `shots/03a_mid_frame_yaw135_windup.jpg`, `03a_mid_frame_yaw180_windup.jpg` | Two whole frames at the middle read |
| `shots/04_walk_strip.jpg` | Six frames of the service's Walking clip |
| `shots/05_beside_1m8_post.jpg` | Beside a 1.8 m post |
| `shots/06_flinch_death_and_service_clips.jpg` | Top: fight, flinch, death thrash. Bottom: dead (our death); the service's wolf death at 1.2 s; the service's pounce at 0.6 s |
| `shots/07_service_death_and_idle_raw.jpg` | The service's own animation file in Godot, untouched. Top: wolf death; bottom: wolf idle |

## Status

Concluded 2026-12-12. The work took about 15 minutes of wall time with 7 service tasks and 4
render passes.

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
