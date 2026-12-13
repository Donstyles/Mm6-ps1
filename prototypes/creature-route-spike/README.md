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
