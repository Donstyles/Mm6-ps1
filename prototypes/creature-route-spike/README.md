<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Creature route spike: the Needlejaw three ways

**Question tested:** which way of making creatures gives a creature the owner accepts?

The owner turned down the look test's creature. This spike makes the same creature, the Needlejaw
(a knee-high, low, four-legged reptile with a very long needle-toothed jaw), by three routes and stages
each in the same torchlit corridor and sunlit court, copied from `prototypes/owners-look-spike/`
(place, torch, sun, textures and shaders unchanged).

| Route | What it is |
|---|---|
| **A** | Faithful 3D: a generated source picture, multi-image to 3D, the service's quadruped rig and walk, a plain lit material |
| **B** | Pre-rendered sprites of A's model: 8 directions, rendered offline in Godot, shown as a camera-facing billboard |
| **C** | The owner's own two pictures, keyed, multi-image to 3D, same rig and staging as A |

**Status: concluded.** All three routes were made in full (four stills, a clip, a row on the sheet each).
Nothing was cut for the credit cap.

**Fit pass (2026-12-13):** after the owner's verdict on A, B and C, route C was cut down to three detail
variants and given new procedural animation. See "Fit pass" at the end. No service call was made in that pass.

## Results to look at

- Comparison sheet, rows OLD, A, B, C: `shots/compare_A_B_old.jpg`
- Stills (1920 x 1080), per route `shots/<A|B|C>_1_side_on_2m_torch_corridor.jpg`, `_2_three_quarter_4m_sun_court.jpg`,
  `_3_warning_move_2_5m_corridor.jpg`, `_4_walk_8m_court.jpg`
- Clips (960 x 540 MP4, walks in, warning move, bite): `shots/A_clip_walk_warning_bite.mp4` (9.6 s, 1.1 MB),
  `shots/B_clip_walk_warning_bite.mp4` (9.6 s, 1.1 MB), `shots/C_clip_walk_warning_bite.mp4` (8.0 s, 0.8 MB)

The old row uses the look test's nearest shots: it had no 8 m walk in the court, so its 7.5 m corridor shot stands in.

## Figures per route

| | A | B | C |
|---|---|---|---|
| Triangles | 15,000 (10,158 vertices) | none in game (one quad); baked from A | 15,000 (10,504 vertices) |
| Texture | 1024 px JPEG, mipmapped, filtered (service made 2048, shrunk) | 4 sheets, 576 x 288 px frames | 1024 px JPEG, mipmapped, filtered (service made 2048, shrunk) |
| Skeleton | 29 joints, no jaw bone | from A | 40 joints, with jaw bones |
| Size | 0.73 x 0.60 x 2.06 m, GLB 1.10 MB | sprite files 12.5 MB PNG | 0.60 x 0.60 x 1.89 m, GLB 1.08 MB |
| Walk | service walk (0.67 s cycle) | 8 frames a direction | service walk (0.67 s cycle) |
| Idle, warning, bite | hand poses in code | baked from A's hand poses | hand poses in code, jaw gapes |

Sprite detail (B): 8 directions (45 degrees apart), idle 6 frames, walk 8, warning 6, bite 6, so 208 frames.
Each frame is 576 x 288 px covering 2.4 x 1.2 m (240 px a metre), rendered at 3 times that with a key light
(shadowed) and a fill light, filtered down (Lanczos), alpha cut at 0.5. The frame is taller than the creature so the
rearing head fits: the creature itself stands about 145 px tall and about 490 px long side on. In game: a Y-locked
billboard, direction frame picked from the angle between its facing and the eye, tinted by the baked light where
it stands plus the sun outside, soft dark blob shadow.

## Findings

1. **Route C looks best.** It is the owner's own animal, and it holds its shape: the long thin jaw, teeth, the
   heavy body, short crested tail and pale belly all read at 2 m and still read at 8 m. Its texture's average colour
   matches the owner's picture closely (texture 113, 92, 51 against picture 107, 85, 51). Its rig came back with
   jaw bones, so it is the only route whose mouth opens: the warning move gapes and the bite snaps shut.
2. **A is a believable animal but not the owner's.** The generated source picture became a monitor-lizard-like
   reptile with a shorter, thicker jaw. Its texture came out greyer and flatter than the source picture. With no jaw
   bone its mouth cannot open, so the warning move is only a raised neck.
3. **B looks almost the same as A in stills,** and is lit more evenly (the light is baked into the frames), but it
   cannot take the sun's real shadow (a blob only) and steps between the 8 directions when it turns. It costs nothing
   extra once a 3D model exists. It is worth keeping in mind for far or many creatures, not as the main route.
4. **Rig by task id, not by file.** Rigging an uploaded file gave a generic 67-joint skeleton with no walk, and the
   animation service then refused it ("skeleton was not recognized"). Rigging by the 3D task's id gave a proper
   quadruped skeleton and a dog walk. `tools/rig_clips.py` now does it that way.
5. **The service's library clips did not fit this animal.** Their armature sits in a different frame (turned
   90 degrees about X); `tools/extract_clips.py` now turns the root keys into the rigged file's frame. Once upright,
   the idles crouch with the head down and hide the jaw, and the pounce leaves the ground. So only the walk is the
   service's; idle (breathing), warning and bite are simple bone poses in `main.gd`. The 21 credits spent on library
   clips were not used in the end.
6. **Keying the owner's pictures** worked with a flood fill from the border only: fuchsia showing between the teeth
   and inside the open mouth stays (recoloured as mouth), the rim is unmixed from fuchsia, and the backdrop under the
   soft edge takes the nearest creature colour so no pink fringe shows. Both pictures went in as multi-image to 3D
   (three-quarter as front, side second).

## What looks bad (plainly)

**All routes**
- The walk is a dog's walk on a reptile: the legs step upright like a dog's, not sprawled, and the tail lifts.
- The warning move and bite are a few bones bent in code. The raised neck bends like rubber, and the bite has no
  follow-through. A proper animator's clip would do far better.
- In the clip the creature walks straight at the eye down the corridor, so its long jaw is foreshortened for most of it.
- In the sunlit court the 3D creatures (A, C) read darker than the sunlit paving around them.

**A**: greyer than its source, jaw shorter than wanted, no mouth opening; the warning move from straight on
(shot 3) reads as a lizard looking up.

**B**: a hard 1-pixel alpha edge; direction steps every 45 degrees; no real shadow, only a blob; in sun it looks
flatter and lighter than the 3D routes; the light in the frames is fixed at bake time.

**C**: under the torch it turns orange-brown (the torch is warm; the texture itself is olive like the picture); the
neck curves like a swan's in the warning move; the inside of the gaping mouth is plain and dark; the walk is the
same dog walk.

## How to run

Every Godot command runs from the repository root:

```
G='timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike --rendering-driver opengl3 --rendering-method gl_compatibility --'
```

- Stills of a route (4 PNGs to `<out>`, JPEGs to `<shots>` if given):
  `eval $G --route a --part stills --out <scratch dir> --shots prototypes/creature-route-spike/shots` (route `a`, `b` or `c`)
- Clip frames of a route, then the MP4:
  `eval $G --route a --part clip --out <scratch dir>` then
  `bash prototypes/creature-route-spike/tools/make_mp4.sh <scratch dir> a`
- Route B's bake (rewrites `sprites/` from A's model, about 1 minute): `eval $G --part bake`
- Contact sheet of clips and poses: `eval $G --route c --part clipsheet --rows walk,idle,tell,bite --out <scratch dir>`
- Comparison sheet and still JPEGs (after stills of a, b and c into `<scratch>/render_a`, `render_b`, `render_c`):
  `python3 prototypes/creature-route-spike/tools/make_sheet.py <scratch>`

Route A's paid steps already ran; `tools/record/` keeps the scripts that ran them (text to image, image to image
multi-view, multi-image to 3D), and `tools/rig_clips.py` did the rig and walk:
`python3 -I prototypes/creature-route-spike/tools/rig_clips.py <model.glb> A --scratch <new dir> --model_out prototypes/creature-route-spike/model/needlejaw_a.glb --clips_out prototypes/creature-route-spike/data/clips_a.json --task_id <3D task id>`

### Route C, one command

Meshy credits are off limits until the owner says otherwise; `tools/meshy.py` refuses every paid task unless
`MESHY_OWNER_SAID_YES=1` is set. One run costs about 41 credits (30 for the 3D model, 5 for the rig, 3 a library clip).
Put the creature on flat fuchsia #FF00FF, then from the repository root, with a new empty scratch folder:

```
MESHY_OWNER_SAID_YES=1 python3 -I prototypes/creature-route-spike/tools/route_c.py <three_quarter.png> <side.png> --scratch <new empty dir> --clips 1253,1184 --clip
```

It keys the pictures, makes the 3D model (multi-image with two to four pictures, the first taken as the front),
rigs it with the walk, writes `model/needlejaw_c.glb` and `data/clips_c.json` (overwriting this spike's C), renders
the four stills into `shots/` and, with `--clip`, the clip and its MP4. Add `--keyed_only` to check the cut-out for
free first (writes the keyed PNGs into the scratch folder and stops). This spike ran it on the owner's pictures as
`route_c.py 31-needlejaw-three-quarter.png 30-needlejaw-side.png --scratch <dir> --clips 1253,1184 --no_render`
and rendered afterwards with the commands above.

## Service log (Meshy)

Balance before the spike 1,577; the owner's cap was 200 credits (floor 1,377). Spent **133**; balance after **1,444**
(checked with the balance endpoint at the end). Every paid task checked the balance first.

| Task | Kind and settings | Credits | Time |
|---|---|---|---|
| A1 | text to image, nano-banana-pro, 4:3, side view prompt (below) | 9 | 16 s |
| A2 | text to image, gpt-image-2-6-sunburst, 3:2, same prompt (not used: A1 was better) | 9 | 26 s |
| A3 | image to image, nano-banana-pro, three-quarter view of A1 (came back almost the same side view; wasted) | 9 | 17 s |
| A4 | image to image, nano-banana-pro, generate_multi_view (front and back used) | 9 | 22 s |
| A5 | multi-image to 3D, front + A1 side + back, meshy-7.5, remesh, triangles, 15,000, meshy-7 texture, 2k, no PBR, GLB | 30 | 63 s |
| A_rig | rigging by uploaded file, quadruped, 0.6 m (generic 67-joint rig, no walk; not used) | 5 | 12 s |
| A_rigcheck | rigging check by task id (riggable quadruped) | 1 | 5 s |
| A_rig2 | rigging by task id, quadruped, 0.6 m (29 joints, walk) | 5 | 11 s |
| A_clips | animations 1184, 1249, 1196, 1180, 1253 (not used in the end) | 15 | 57 s |
| C_3d | multi-image to 3D, owner's three-quarter + side, A's settings | 30 | 43 s |
| C_rig | rigging by task id, quadruped, 0.6 m (40 joints with jaw, walk) | 5 | 16 s |
| C_clips | animations 1253, 1184 (not used in the end) | 6 | 113 s |
| | **Total** | **133** | |

A1 and A2 prompt: "Realistic natural history study of a small wild four-legged predator, seen exactly from the side
in full profile, head to the left, whole body in frame with space around it, standing on all four legs on nothing.
About knee high. A lean, low, heavy-set reptile body like a monitor lizard's, covered in rough small scales, with
thick skin folds at the neck and the legs. Four short strong legs, bent at the elbow and knee, with real broad feet
and dark curved claws. A short, thick, tapering tail. One oversized feature: a very long, narrow, straight jaw like a
gharial's, as long as the head and neck together, mouth closed, with rows of thin needle-like interlocking teeth
showing along both jaws for their whole length. Small dark eye set high behind the jaw. Dull natural colours: mossy
green-brown back and flanks with darker brown mottled bands, a paler dirty cream belly and throat, bone-coloured
teeth. Believable animal anatomy, not cute, not a cartoon, no spikes, no horns. Plain flat light grey background,
even soft studio lighting from all sides, no cast shadow, no ground, no scenery, no text."

Not made: a test of route C's script on A's own picture before the owner's pictures arrived (skipped to save
credits; the owner's pictures were the real test).

## Files

- `main.gd`, `main.tscn`, `project.godot`: staging (place code copied unchanged from the look test between
  "copied" markers), the three routes, stills, clip, bake and contact sheet parts
- `shaders/`: the look test's place shaders (copied unchanged), `char_lit.gdshader` (plain lit creature: soft
  lambert, baked place light, sun, torch), `sprite_billboard.gdshader`, `blob_shadow.gdshader`, `char_shadow_grow.gdshader`
- `model/`: the two creatures, A's source picture, the owner's two keyed pictures; `data/`: walk and clip keys;
  `sprites/`: route B's sheets; `textures/`: the place's textures
- `tools/`: `meshy.py` (client with the cap and the off-limits switch), `route_c.py`, `rig_clips.py`,
  `extract_clips.py`, `glb_io.py`, `glb_prep.py`, `make_mp4.sh`, `make_sheet.py`, `make_fuchsia_test.py`, `record/`

Downloads were kept in the session's scratch folder, each in its own empty folder, read only by scripts run with
`python3 -I`. Nothing outside this folder was changed.

## Fit pass: detail variants and animation (2026-12-13)

**Why:** the owner on A, B and C: "I don't know. The animations are shit and it looks too detailed, not
fitting of the game world". This pass works from route C only, with the files already downloaded.
**No call of any kind was made to the 3D service** (the owner locked it); everything below is local.

### Results to look at

- For the owner, one picture: `shots/for_owner_detail_and_pose.jpg` (top row variants 1, 2, 3 side on at 2 m
  under the torch; bottom row variant 2 walking, warning move held, bite)
- Detail sheet: `shots/detail_C1_C2_C3.jpg` (columns C1, C2, C3; rows side on 2 m torch, three-quarter 4 m sun,
  8 m in the court walking with a 2x box)
- Clip: `shots/C_fit_clip.mp4` (960 x 540, 13.0 s, 1.3 MB): walks across the court seen from the side, then
  three-quarter; in the corridor it idles, turns to the party at 2.5 m, makes the warning move, holds, bites
- Walk strip: `shots/C_fit_walk_strip.jpg` (8 side frames of one walk cycle)

### Figures per variant

| | Triangles | Vertices | Texture | Teeth (in the triangles) | GLB |
|---|---|---|---|---|---|
| C1 `model/needlejaw_c1.glb` | 3,998 | 3,605 | 512 px | 56 | 434 KB |
| C2 `model/needlejaw_c2.glb` | 2,000 | 1,893 | 256 px | 40 | 188 KB |
| C3 `model/needlejaw_c3.glb` | 998 | 1,036 | 256 px | 28 | 128 KB |

Route C's source was 15,000 triangles with a 1024 px texture. All three keep the same 40-joint rig.
Texture colour (CIE Lab, mean over the skin): before L 40.1, spread of L 12.9, chroma 26.9, hue 83 (orange-brown);
after L 41, spread 8.8, chroma 12.5, hue 106 (olive). The world measured: paving and dressed wall chroma about 8.5,
hue 91; moss chroma 21, hue 114. Under the torch the flank now renders about hue 42, saturation 0.6 on screen
(before: hue 36, saturation 0.9, which read orange). Full figures: `data/fit_figures.json`.

**Best fit: C2.** C1 keeps crisper stripes and edges and still reads a little sharp beside the soft, blurry
place. C3 is smooth but its feet go lumpy and the tail crest is gone. C2 sits in the world like the walls and
paving do: soft, mushy texture, smooth outline, jaw and tooth row still clear at 2 m. At 8 m C2 and C3 look
almost the same. None of the three read as too detailed any more, so no further step was tried.

### What changed (`tools/fit_variants.py`)

1. The mouth: the model's upper and lower jaws are separate shells, but the service's jaw weights were smeared
   over both. The lower jaw is now wholly on `jaw_01` and the upper snout wholly on the head, so it opens like
   a hinge, not like rubber.
2. The snout is straightened: the service had bent it about 24.6 degrees sideways (from the owner's
   three-quarter picture). Turned back about the head joint and kept as the new rest pose.
3. Teeth: closed three-sided teeth along both lips of both jaws (14, 10, 7 per row for C1, C2, C3), rigid on
   their jaw, so the tooth row is part of the outline and not paper triangles.
4. Decimation of the geometry (pymeshlab quadric edge collapse) with a budget per region: head and jaw 30 %,
   feet 14 %, the rest the body. The source atlas was too broken up for a collapse that keeps the texture,
   so a new atlas is unwrapped (xatlas) and the texture baked onto it from the full model.
5. Skin weights moved over from the full model (closest point, four largest kept); smooth normals.
6. Texture graded toward the world's palette in Lab (olive, half the chroma, the scale pattern's fine contrast
   cut to 30 %), softened, filtered down with Lanczos, edges grown outward so seams do not bleed.
7. Shading (`fit.gd`, the existing `char_lit` shader): soft wrap light from sun and torch, no highlight.

### Animation (`fit.gd`, all procedural, own code)

- **Walk:** a sprawling reptile gait worked out from the distance walked, so feet cannot slide. Diagonal pairs
  (left front with right rear, then the other pair, the rear a little behind). Each foot is planted on a fixed
  spot on the ground until it lifts, then swings low and outward to the next spot. Legs reach the feet with a
  two-bone solve per leg; elbows point out and back, knees out and forward. The spine makes an S: hips and chest
  yaw in opposite directions (11 degrees), the neck turns against it so the head stays steady. The tail waves
  (8 degrees) behind the hips and drags down. Stride 0.28 m, 0.40 m/s, each foot on the ground 66 % of the time.
- **Warning move and bite:** a few held poses with snappy timing, turning only the hips, chest, neck, head and
  jaw. Crouch (0.22 s), rear back with the jaw open 40 degrees and the head up (by 0.45 s), hold 1.2 s, lunge
  in 3 frames, snap shut in 2, hold, recover by 2.55 s. Part of the turn to the party goes through the neck.
- **Idle:** breathing and a small, slow head turn.
- **Checks:** planted toe drift over the walk 0.0000 m on all four legs; the worst gap between a foot and its
  target over the whole clip 0.003 m. Every frame of the strip and the key frames of the clip were looked at
  for sliding, pops and wrong-way knees; none seen.

### What still looks bad (plainly)

- The legs are short and thin, so the steps are small and the walk reads as a shuffle more than a stride.
- From eye height in the corridor the lunge still reads as slightly downward (perspective; it bites at knees).
- The creature is still a little more saturated than the grey-brown stone, and in the sunlit court its shaded
  side reads darker than the walls.
- At rest the mouth is slightly open (the model's own shape); the teeth show all the time.
- C3 has lumpy feet and has lost the tail crest.
- The new atlas comes from a bake: faint seams may show close up.
- No turning, curved paths or walk-to-stop blend; it walks in a straight line only.
- It uses its own two-bone solve, not the engine's `TwoBoneIK3D` (chosen so frames step exactly offline).

### Sources and licenses

- Godot 4.7 has `TwoBoneIK3D` and related IK nodes: the engine's own class reference (docs for 4.7) and the
  article "Inverse kinematics returns to Godot 4.6", https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/
  (read for what exists; not used).
- Neurotremolo/Gecko, https://github.com/Neurotremolo/Gecko ("Procedural animation in Godot Engine sample
  project", a gecko walk): no license shown, so **ideas only, no code copied** (planted feet that step when too
  far, diagonal legs, a body that bends behind the head).
- "IK-driven procedural spider locomotion in Godot 4.5", 80.lv,
  https://80.lv/articles/ik-driven-procedural-spider-locomotion-in-godot-4-5 (legs in alternating diagonal
  groups; an article, ideas only).
- No clearly licensed open-source Godot 4 quadruped example was found. All code in this pass is written here.
- Tools used locally: pymeshlab (GPL-3.0), trimesh (MIT), xatlas Python bindings (MIT), numpy, scipy, Pillow.
  Run as scripts only; nothing from them is shipped.

### How to run the fit pass

From the repository root (the variants are already in `model/`; step 1 only to rebuild them):

```
# 1. rebuild the variants from route C (needs pymeshlab, trimesh, xatlas 0.0.11)
python3 -I prototypes/creature-route-spike/tools/fit_variants.py \
    prototypes/creature-route-spike/model/needlejaw_c.glb <out_dir> c1:4000:512:14 c2:2000:256:10 c3:1000:256:7
# 2. render (parts: detail, clip, strip, poses; --view side|top|front for the strip)
timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike \
    --rendering-driver opengl3 --rendering-method gl_compatibility res://fit.tscn -- --variant c2 --part clip --out <dir>
# 3. sheets and clip
python3 prototypes/creature-route-spike/tools/make_fit_sheets.py detail <dir with c1 c2 c3 stills>
python3 prototypes/creature-route-spike/tools/make_fit_sheets.py strip <dir>
python3 prototypes/creature-route-spike/tools/make_fit_sheets.py owner <detail dir> c2 <walk.png> <warn.png> <bite.png>
bash prototypes/creature-route-spike/tools/make_fit_mp4.sh <dir>
```

New files in this pass: `fit.gd`, `fit.tscn`, `model/needlejaw_c1.glb`, `_c2.glb`, `_c3.glb`,
`data/fit_figures.json`, `tools/fit_variants.py`, `tools/make_fit_sheets.py`, `tools/make_fit_mp4.sh` and the four
shots above. `main.gd` and the shaders are unchanged.

## Stepped animation and texture pass (2026-12-13, on C2)

**Why:** the owner: "sprites for enemies aint it. i think low animation frame rate, with very slight stutter
gives us more flexibility." Then, on the fit pass: "i like the animations. problem is the texture is just mush.
absolutely not readable". **No call of any kind was made to the 3D service or any paid service.**

### Results to look at

- `shots/C2_stepped_clip.mp4` (960 x 540, 60 fps, 13.0 s): the fit clip in the stepped mode, with the new skin
- `shots/C2_smooth_vs_stepped.mp4` (1920 x 540, 60 fps, 13.0 s): left smooth, right stepped, same camera and motion
- `shots/for_owner_texture.jpg`: old skin (left) against the new skin (right), 2 m under the torch (top) and
  8 m in the sun (bottom, with a 3x inset)

### Stepped mode (`fit.gd`, part `stepclip`)

The game and the camera draw every frame. The creature's whole pose (every bone: legs, spine, tail, neck, jaw,
breathing) and its place on the ground are taken only at sample times and held between them, so a held pose
keeps its feet on their spots: nothing slides, because the body and the planted feet move together, a step at
a time. The camera follows the smooth place, so the world pans evenly while the creature steps.

| Constant | Value | Meaning |
|---|---|---|
| `POSE_RATE` | 11.0 | pose samples a second (the one number to tune) |
| `POSE_JITTER` | 0.12 | each held interval is the nominal one times 1 plus a random share within plus or minus 12 % |
| `POSE_SEED` | 6 | the stutter's seed (the same stutter every run) |

Key poses are forced onto a sample: the cut to the corridor, the warning's start, crouch (0.22 s), rear
(0.45 s), the end of the 1.2 s hold, the lunge, the snap shut and the recovery. A key that falls very soon after
a plain sample either replaces it or shares the gap evenly with it, so there are no blink-short holds. In the
clip: 144 samples in 13 s, mean interval 0.090 s (11.1 a second), shortest 0.060 s, longest 0.134 s; at 60 fps a
pose is held 3 to 8 frames, mostly 5 or 6 (5: 71 holds, 6: 57). The hold ends on the rear pose; the next sample is the lunge (one
jump), the one after (0.07 s later) the jaw shut.

**Findings (stepped).** It reads as intended: a creature that moves in held poses against a smoothly drawn
world, like stop motion. At 11 a second the steps are clearly visible in the walk but do not look broken; the
12 % stutter is not noticed as such, it only stops the walk feeling like a metronome. The bite is better than
smooth: rear, held, then the lunge and the snap arrive as two hard pose changes, which is what made the snap
read. Feet do not slide (checked on extracted stills through the walk; the body and planted feet only ever move
together). Breathing and the small idle head turn step too and look fine.

**What still looks bad (stepped).**
- The walk cycle itself is short and quick (0.7 s), so at 11 a second a stride is only about 8 poses and the
  leg swing can look like a hop from pose to pose. A slower, longer stride would suit the stepped look better.
- Only 11 a second was rendered. Lower rates should look choppier and might read as dropped frames, and higher
  rates hide the effect, but neither has been tried. The 60 fps MP4 shows the timing exactly; played at 30 fps
  the holds would be rounded to 2 or 3 frames and the stutter would partly come from that rounding.
- When the camera pans with it, the creature falls back a little in the frame during each hold and then jumps
  forward (against the ground it stays put). That is inherent to the look; it is mild at 11 a second.
- Poses are sampled at clip time, not on a game-frame tick; in the game the switch would land on the next drawn
  frame, which is what the 60 fps render does.
- The stutter is a fixed seeded sequence, not tied to anything; with many creatures each needs its own seed or
  phase, or they would step in lock step.

### Texture pass (`tools/paint_skin.py`, `model/needlejaw_c2_painted.glb`)

The old C2 skin was the photo texture baked down to 256 px with its fine contrast cut to 30 % and softened:
under the torch it read as one olive smear. The new skin is painted from rules, not from the photo: each
texel is coloured from where it sits on the model in 3D (rest place, smooth normal, which bones carry it), so
UV seams match. Zones, after the owner's two pictures: cream belly, throat and under-jaw; olive flank; dark
olive back; three dark saddle bands across the back and one on the neck; three dark rings on the tail; a
light crest of scutes along the spine and tail with dark notches; brown legs going dark at the feet, darker
claws and soles; a dark lip line on both jaws; a dark red mouth inside; bone-white teeth; the eye as a dark
socket, a light rim, an amber iris and a black slit pupil. Only a faint broad value mottle (5 %), no fine
noise. Painted at 2048 px, filtered down (Lanczos), grown past the island edges. Palette (sRGB): belly
186 178 148, flank 102 100 72, back 62 62 44, bands 34 34 26, legs 80 72 52, feet 52 47 32, teeth 238 230 196,
iris 222 168 52. Mean skin colour 109 103 82 (olive, as before).

- **512 px chosen.** At 256 the eye's pupil and rim blur into one orange dot at 1 to 2 m and the lip line goes
  soft; teeth and bands still hold. 512 keeps socket, rim, iris and pupil. The GLB grows from 188 KB to 247 KB.
- **Mipmaps were not the smear.** The old skin rendered with and without mipmaps at 1.2 m and 2 m is the same
  picture; the mush was in the texture. The new skin also looks the same with and without mipmaps at 2 m.
- **Does it read?** Yes, plainly. At 2 m under the torch: belly, bands, crest, dark feet, the mouth line with
  white teeth and the eye all read as shapes. At 8 m in the sun: pale belly, dark back and bands, the striped
  tail and the dark feet read; the eye and teeth do not (about 1 px), the head reads by its outline.

**What still looks bad (texture).**
- The look is bolder and more "game" than the soft stone around it; the bands verge on tiger stripes. If it is
  too loud, the knob is the band colour (`BAND`) and the number of bands, not more blur.
- Under the warm torch the olive reads yellow-green.
- The mouth sits slightly open at rest (the model's shape), so the dark red inside and the lip line show all the
  time, which reads a little like a red gum line from the side.
- The zones follow the surface's normals: the inner upper legs take some belly cream, and the crest only reads
  clearly on the tail (the back is broad and the crest stripe is narrow there).
- Painted by rule, not by hand: an artist's pass in a paint program on this UV layout would do better in the
  same budget (the UV islands are small and many, made by xatlas for the bake).

### How to run

From the repository root:

```
# the new skin and the painted GLB (numpy, scipy, Pillow); 256 is written too, for comparison
python3 -I prototypes/creature-route-spike/tools/paint_skin.py prototypes/creature-route-spike/model/needlejaw_c2.glb \
    <out_dir> 512 256 --glb prototypes/creature-route-spike/model/needlejaw_c2_painted.glb --glb_px 512
G='timeout 1500 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike --rendering-driver opengl3 --rendering-method gl_compatibility res://fit.tscn --'
# texture check stills (2 m torch, 8 m sun, head, three-quarter); --skin <png> draws any skin, --mips 0 drops mipmaps
eval $G --variant c2 --part skincheck --out <old_dir>
eval $G --variant c2_painted --part skincheck --out <new_dir>
python3 prototypes/creature-route-spike/tools/make_texture_sheet.py <old_dir> <new_dir> prototypes/creature-route-spike/shots/for_owner_texture.jpg
# the clip, smooth and stepped frames in one run (about 9 minutes), then both MP4s
eval $G --variant c2_painted --part stepclip --fps 60 --out <clip_dir>
bash prototypes/creature-route-spike/tools/make_step_mp4.sh <clip_dir> 60 1
```

New files in this pass: `tools/paint_skin.py`, `tools/make_texture_sheet.py`, `tools/make_step_mp4.sh`,
`model/needlejaw_c2_painted.glb` and the three shots above. `fit.gd` gained the parts `stepclip` and `skincheck`
and the `--skin`, `--mips` and `--fps` switches; `_fit_clip_at` now takes the pose time apart from the clip time.

## Moody skin pass (2026-12-13, on C2)

**Why:** the owner on the painted skin: "in the distance it looks great, up close it looks comic like. what
happened to our moody ps1 dark fantasy graphics?" **No call of any kind was made to the 3D service or any paid
service.**

**Look at:** `shots/for_owner_moody.jpg`, a row per strength (A light, B middle, C heavy), each with 2 m under
the torch and 8 m in the sun (3x inset). Models: `model/needlejaw_c2_moody_a.glb`, `_b.glb`, `_c.glb` (512 px).

**What changed (`tools/paint_moody.py`).** It keeps the painted skin's big value shapes and adds:
- a darker, duller earth palette: the bands are brown-black (44 36 28, near the art bible's Iron #302820), the
  belly is a darkened Mortar (138 128 102), the back 58 54 41, the teeth bone (176 166 138), the eye dim amber
  with one small glint
- every zone edge and band edge frayed by 3D noise, bands broken into blotches where they meet the base
- the full route C model's photo texture baked onto C2's UVs (closest point, as the fit pass did), its fine
  light and dark (scales, wrinkles) laid over the zones, and for B and C part of its dulled colour too, with
  the bands laid on again over it so they still read at 8 m
- dirt in creases (from the mesh's concavity), under the jaw and throat, low on the belly and round the feet
- the mouth shut at rest: `JAW_REST` (-8 degrees, `fit.gd`, moody variants only); the full gape is unchanged,
  and the mouth floor is painted dark, so gum red only shows when the jaw opens

| Strength | Photo detail | Photo colour | Bands again | Dirt | Grime | Edge fray |
|---|---|---|---|---|---|---|
| A | 0.55 | 0 | 0 | 0.40 | 0.10 | 12 mm |
| B | 1.00 | 0.15 | 0.35 | 0.60 | 0.16 | 18 mm |
| C | 1.45 | 0.38 | 0.70 | 0.80 | 0.22 | 24 mm |

**Findings.** All three read at 8 m: dark back, tail rings and the saddles, pale throat. Up close, B is the best
fit: scaly and grimy, bands frayed into the base, no clean vector edge, and it sits with the stone. C is close to
the old photo look, with the bands still there but fainter on the body. A is less clean than the painted skin but
still has a fairly hard cream belly stripe and camouflage-like blotches; it is the one that could still read as
painted or toy-like up close.

**The owner's pick (2026-12-13): B.** Shown `shots/for_owner_moody.jpg` with the question, the owner answered "b". The creature route goes on with `model/needlejaw_c2_moody_b.glb` (middle strength).

**What still looks bad.** Under the torch all three are dark and warm and lose some shape on the shaded side.
The eye's glint is barely visible (and the art bible bars painted light in a figure's texture, so it is kept
tiny). With the mouth shut the teeth hardly show at rest. The crest is lost under the grime on B and C. The
stepped clip was not re-rendered with a moody skin (`--variant c2_moody_b --part stepclip`).

**Run:** `python3 -I prototypes/creature-route-spike/tools/paint_moody.py prototypes/creature-route-spike/model/needlejaw_c2.glb
prototypes/creature-route-spike/model/needlejaw_c.glb <out_dir> --glb_dir prototypes/creature-route-spike/model`, then
`--variant c2_moody_<a|b|c> --part skincheck --out <dir>/c2_moody_<a|b|c>` for each, then
`python3 prototypes/creature-route-spike/tools/make_moody_sheet.py <dir> prototypes/creature-route-spike/shots/for_owner_moody.jpg`.

## Skin B look clip (2026-12-13, ADR-0002 condition 1)

**Why:** ADR-0002's condition 1 asks that the owner see one real creature drawn this way with its warning
move, its shadow, a spell's light and a hit effect, all together. The owner picked skin B and liked the
stepped animation, so this stages exactly that creature (`model/needlejaw_c2_moody_b.glb`, stepped at
`POSE_RATE` 11, `POSE_JITTER` 0.12, `POSE_SEED` 6) in the owner's look's court and corridor, with the owner's
look's torch, sun and kindle. **No call of any kind was made to the 3D service or any paid service.**

**Look at:** `shots/for_owner_skin_b_clip.mp4` (960 x 540, 60 fps, 14.8 s) and `shots/for_owner_skin_b_stills.jpg`
(2 x 2, labelled: warning move under the torch, strike in the sun, spell light, hit).

| Time | What happens |
|---|---|
| 0.0 to 3.5 s | Court, sun: it walks, side on at 2.4 m, its sun shadow under it (the fit clip's first shot) |
| 3.5 to 6.6 s | Court, sun, 2.3 m: warning move (crouch, rear with the jaw wide, held), then the strike (lunge, snap at 5.62 s) |
| 6.6 to 8.8 s | Corridor, torch: it walks in near the mouth; a kindle bolt flies from the party and bursts on it at 7.5 m, full form (orange light on it and both walls, flame card, 6 chips); it flinches |
| 8.8 to 12.1 s | Corridor, torch, 2.5 m: the soft dark patch under it (no sun under the roof), warning move held, the strike |
| 12.1 to 14.8 s | A kindle hits it at 2.5 m in the dim form (light at 0.3 share, flame card, dust card, 10 chips); it flinches, rolls onto its side in about 6 held poses and lies dead |

**How it is built (`look.gd`, extends `fit.gd`).** The place, sun, torch, creature, rig, stepped schedule and
poses are fit.gd's and main.gd's. The kindle (full or dim by formula 9, light, flame card, dust card, chips) is
copied from the owner's look's `_kindle_final`, with `shaders/fx_card_add.gdshader`,
`shaders/fx_card_mix_lit_room.gdshader` and `textures/flame.png` copied unchanged. Added here, not in the owner's
look: the bolt's flight before each burst (20 m a second, its light at 0.6 of the burst's) so the light passes
over the creature and the walls; a flinch pose with an 8 cm hop back; the death roll. The creature's pose and
place are stepped (hit, flinch and fall keys forced onto samples); the camera, spell and chips run every frame.

**How to run** (from the repository root, on the software driver):

```
timeout 1800 xvfb-run -a -s "-screen 0 1280x720x24" godot --path prototypes/creature-route-spike \
  --rendering-driver opengl3 --rendering-method gl_compatibility res://look.tscn -- --out <scratch dir>
bash prototypes/creature-route-spike/tools/make_skin_b_look.sh <scratch dir> 60
```

The render took about 18 minutes here (888 frames). `--only_stills 1` draws only the still frames (a
minute); `--from <frame>` resumes a run that was cut short. Delete `.godot/` and any `*.uid` afterwards (this
run made none). The MP4 is 1.25 MB.

**What still looks bad (plainly).**
- The spell-light still has the creature small (7.5 m, the owner's look's distance for a full burst); the
  light reads on the walls and floor more than on the creature.
- The hit at 2.5 m is the dim form by rule, so the flame is a faint orange smudge and the dust card mostly
  blurs the creature's head; it reads as "something hit it", not as a strong blow.
- The soft patch under it in the corridor is faint: under the torch it barely separates the feet from the floor.
- In the sun shot the shadow lies to its right and is soft; it is there but not strong.
- The death is a stiff roll of the whole body: the legs stay set as if standing and stick out, the near legs
  dip a little into the floor. A real death pose (legs folding) would need its own key poses.
- The walk-to-stand change at the far hit and the cut changes are pose jumps (hidden by the flinch and cuts).
- The flinch pose (head thrown up, jaw half open) is a guess, not reviewed by the art director.

### Owner's answer on the skin B look clip (2026-12-13)

Turned down, verbatim: "no animation is too stuttery". The skin and model were not faulted. Next: the same
creature and moves at smoother pose rates, side by side, for the owner to pick one.

## Smoothness choice (2026-12-13)

**What it shows:** `shots/for_owner_smoothness_abc.mp4` (1920 x 540, 60 fps, 6.6 s), three panels of 640 x 540, the same
creature, camera, place, sun and motion in each, only the pose rate differs: **A: 15 a second**, **B: 20 a second**,
**C: smooth** (a new pose every frame, no holding). Content is the first part of the skin B look clip: the sunlit
court walk (0 to 3.5 s), then the warning move and the strike in the sun (3.5 to 6.6 s, jaw snaps at 5.62 s). The
earlier clip was 11 a second with jitter 0.12; the owner found it too stuttery. **Jitter is 0 for A and B** (a plain
even step; a small jitter such as 0.04 was not used), and C has none by nature. Seed 6 is unchanged. Key poses are
still forced onto a sample, so a held interval around the warning keys can be a little off the plain step. Each
panel is rendered at 640 wide with the camera keeping its height, so the sides of the 960 x 540 framing are cut.

**Command line** (in `fit.gd`, read by `fit.gd` and `look.gd`; defaults now 20 and 0, the owner's pick):
`--pose_rate <n>` (poses a second; `0` or `smooth` means every frame) and `--pose_jitter <share>`, for example
`--pose_rate 18 --pose_jitter 0`. `look.gd` also takes `--to <seconds>` (stop early) and `--view_w <px>`.

**How to run** (from the repository root; the three renders run side by side, about 3 minutes in all here):

```
bash prototypes/creature-route-spike/tools/make_smoothness_abc.sh <scratch dir>
JITTER=0.04 bash prototypes/creature-route-spike/tools/make_smoothness_abc.sh <scratch dir>   # to try a jitter
```

The script renders `a`, `b`, `c` under the scratch dir and stitches the MP4 with ffmpeg (`hstack`, labels with
`drawtext`). Delete `.godot/` and any `*.uid` afterwards.

### Owner's pick (2026-12-13)

Verbatim: "20 a second is good". That is panel B: 20 poses a second, jitter 0. `fit.gd`'s `POSE_RATE` is now 20.0
and `POSE_JITTER` 0.0, so every render from here on uses the owner's pick unless `--pose_rate` says otherwise.
Recorded in ADR-0002 (condition 1) and `production/decisions-for-the-owner.md`. Next: the whole look clip at 20 a
second (`look.gd`), for the owner's yes or no on condition 1.

## Whole look clip at 20 a second (2026-12-13, ADR-0002 condition 1)

The skin B look clip again, all 14.8 s and every move (walk, warning, strike, spell light, hit, death roll), at the
owner's pick: 20 poses a second, jitter 0. Nothing else changed. **No call of any kind was made to the 3D service.**
Look at: `shots/for_owner_look_20_a_second.mp4` (960 x 540, 60 fps) and `shots/for_owner_look_20_a_second_stills.jpg`.
Made with the look.tscn command above (defaults are now 20 and 0) and the two ffmpeg lines of
`tools/make_skin_b_look.sh`, writing to these new names so the 11-a-second clip stays for comparison.
The "What still looks bad" list above still holds; only the stutter is meant to be gone.

### Owner's answer on the 20-a-second look clip (2026-12-13)

Verbatim: "Yes, smooth enough". ADR-0002 condition 1 is met and the record is Accepted. Figures step at 20 poses a
second, jitter 0. The "What still looks bad" list stays as look work for the figure and effect stories.
