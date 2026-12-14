# ADR-0014: Figures: baked light, shade, shadow and animation on our clocks

## Status

Proposed (revised 2026-12-13 after the technical director's review; see Review record)

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-13

## Last Verified

2026-12-13, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud
container, Linux, no graphics card (Mesa llvmpipe under `xvfb-run` for pictures), no sound card.

- **The figure route spike** (`prototypes/figure-route-spike/README.md`, third to fifth passes,
  pictures `shots/50` to `shots/54`): the source of the form, shadow, shadow-tone and foot-patch
  figures. It is read, not migrated.
- **Probes of this record**, kept under `prototypes/adr-probes/adr-0014/`, on a copy of the
  spike's fifth pass (shader changes marked `PROBE`):
  - P1, `light_angular_distance` against the shadow's rim; P2, a skirt round the sun shadow;
    P3, a mover taking the sun's shadow with its own grown caster on (all rendered).
  - P4, a manual `AnimationPlayer`: frozen, slowed, long step, loop, method key, 24 figures of 33
    bones, `seek` against `advance`, the skeleton's manual modifier mode.
  - P5 (headless), Jolt's `face_index`: given and right, the cost of 24 rays, a sun-edge walk.
  - P6 (`prototypes/adr-probes/adr-0014/spike/probe_snap.gd`), an act's first frame:
    `play(act, 0.2)` or `play(act, 0.0)`, then `seek`; a blend out of an act; a seek past the
    end; whether the imported model brings a player.
- Every engine name used was found in the 4.7.2 `godot --doctool` reference (behaviour from the
  probes): `AnimationMixer.callback_mode_process`
  and `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` (2), `advance`, `Skeleton3D.modifier_callback_mode_process`
  and `MODIFIER_CALLBACK_MODE_PROCESS_MANUAL` (2), `set_instance_shader_parameter`,
  `SHADOW_CASTING_SETTING_SHADOWS_ONLY`, `intersect_ray`, and the project setting
  `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` (default false).

**Not measured**: anything on a real graphics card (skinning, the skirt's and patch's reads, the
shadow copy, the look at 540 lines); that Compatibility skins on the GPU (from memory); that a second `MeshInstance3D` sharing the visible one's `skin`
and `skeleton` is posed in step with it at no extra pose cost on the processor (the spike counted
draws only), including under the skeleton's manual modifier mode; a 16 by 4 `Image.FORMAT_RGBAF`
`mover_feet` (ADR-0002 measured 16 by 2 in that float format; RGBA8 cannot hold a world position);
Jolt's memory for face indices; a skirt judged by the art director; the figure's light in a real
baked place.

## Decision Makers

The coordinating agent (technical director's seat) and this record's author (an architecture
agent). The owner has delegated design and technical decisions to the agents and may overrule any
of them. The coordinator's rulings taken here: moving figures are softly shaded at a mild strength
held as data; the split of work between Figures and Combat presentation (Decision 1); acts snap.

## Summary

A Figures module owns every creature's and townsperson's figure: its nodes, pose, shown light,
shadow copy, foot patch and skirt. It steps in `f6_present` after HUD and before Combat
presentation, and its pose is a pure function of game state read that frame: an act's clip is
snapped to and sought to the act's elapsed world time, loops and walks advance by the world step
or the distance walked, and no track calls anything. A figure takes the baked light of the ground
under it through the ground ray's face and the bake's corner light, snapping on a spawn, load or
jump and easing over continuous motion; a see-through card takes its figure's shown light. The
mover shader shades softly by the sun's direction (`form_depth` 0.8, the shade side measured at
0.60 of flat), never darker than the shadow tone, and takes no shadow. A grown shadow-only copy
made at load casts the sun shadow, a soft skirt in the ground shader widens its rim, and under
cover a foot patch sized from the feet darkens the bake and the moving lights alike.

## Engine Compatibility

| Field | Value |
|---|---|
| **Engine** | Godot 4.7.2 (pinned and installed, `VERSION.md`) |
| **Domain** | Rendering, animation, physics queries |
| **Knowledge Risk** | HIGH (`VERSION.md`: 4.5 to 4.7 are past the model's knowledge; `modules/animation.md` and `modules/rendering.md` name no change to the APIs used) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/animation.md` (AnimationMixer the base of AnimationPlayer since 4.3), `modules/rendering.md`, the 4.7.2 `--doctool` reference |
| **Post-Cutoff APIs Used** | `AnimationMixer.callback_mode_process` manual with `advance` and `seek` (P4, P6; ADR-0004's P2); `Skeleton3D.modifier_callback_mode_process` manual (P4: settable; no modifier used yet); Jolt's `enable_ray_cast_face_index` (P5) |
| **Deprecated APIs Avoided** | `playback_process_mode`, `method_call_mode` (pre-4.3 names); `bone_pose_updated` |
| **Verification Required** | Validation Criteria 15 to 19 on a real machine; P4 to P6 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|---|---|
| **Depends On** | ADR-0001 (How places are made; Proposed): the bake, `s` and baked light per vertex, collision chunks, the manifest. ADR-0002 (The rendering path; Proposed): the shared light function, the mover shader, the shade patch and `mover_feet`, the haze colour by room, `instance_uniform_max`. ADR-0004 (Frame order, modes and clocks; Accepted): `f6_present`, the clocks, `max_world_step`, engine time held to our clocks. ADR-0005 (State and dependency injection; Accepted): `setup` before `add_child`, Boot stages 10 and 11, `teardown`, nested nodes display only. ADR-0006 (Event architecture; Accepted): presentation only reads; only App connects; Figures records `area_left`. ADR-0007 (Data, configuration and text; Accepted): the table and knobs file and their `Schema`. ADR-0008 (Scene management and area loading; Accepted): `LoadingTask` lists, `LeavePlaceTask`, `area_left`, `PlaceRoot`, `ChunkLightView`, the warm-up. ADR-0010 (Collision, bodies and navigation; Accepted): `BodyGroundView`, `GroundHit` |
| **Enables** | The figure stories (mover shader, shadow copy, foot patch, animation driver); Combat presentation's see-through cards and figure looks; ADR-0013's figure rows; ADR-0018 (the creature view's fields) |
| **Blocks** | No story before Milestone 3; the first creature story waits on this record and on the asks below |
| **Ordering Note** | ADR-0018 (the play modules' contracts; Proposed) defines the creature views (`CreaturesView.look_of`, `RosterView.creature_of`) that App's `FigureStateSource` adapter reads; it depends on this record, so it is not in Depends On. ADR-0017 (the party view; Proposed) gives the shown pose that App's `FigureEyeSource` adapter reads; an adapter's source, not a dependency. ADR-0013 (budgets; Proposed) takes this record's rows |

## Context

### Problem Statement

ADR-0002 left row 10 of its asks open: how a figure and a see-through card get their baked light,
and whether a figure takes other movers' shadows. ADR-0004 moved out how figure animation runs on
our clocks (architecture § 6.9). The figure route spike built one creature five times and left
open how to widen the shadow's rim cheaply, what the foot patch darkens under the party's light,
what sets the mover's shadow tone, and the look of form shade. A programmer must be able to write
the figure's shader, shadow, foot patch and animation driver from this record, and an artist must
know what a figure's model and texture carry.

### Current State

No game code exists. The spike measured, for the Needlejaw (584 triangles, 33 bones, a 128 px
sheet of 14 tones): form A+B, wrap 0, shade side 0.603 of flat at `form_depth` 0.8 and 0.468 at
1.0 (pass 4, `41`); a shadow-only copy grown 7 cm, the visible mesh casting nothing, with the
place's `shadow_keep` at 0.12 green: darkest 0.262 against the wall's baked 0.256, core 0.45 m2,
rim 0.20 m2 (pass 5); a foot patch sized from the toes and darkening the dynamic light's share,
darkest 0.327, barely found by eye in `53`; a spell 0.9 m off the flank +25.4 in 255 on the
figure, the party's light at 3.2 m +20.6 (pass 3), and the floor's pool in `44`. The art
director's fourth-pass verdict set six requirements (section F), answered in Decisions 4 to 9.

### Constraints

- The place owns the light; only movers move shadows, in their true shape with a wide soft edge,
  never a round patch, in the region's shadow tone ("Mushy wide shadows sounds better"); spell and
  torch light cast no shadow but light the world and figures (art bible Section 2; ADR-0002).
- No bands, rims or painted light: the owner disliked "a vague comic like feel".
- Every picture begins whole in the frame of its announcement; nothing eases in (Combat
  presentation rule 3; art bible).
- Compatibility, display values, the shared light function, `instance_uniform_max` 200 (255
  measured), 16 instance uniforms a shader (ADR-0002).
- No engine time (ADR-0004 Decision 7); presentation only reads (ADR-0006).

### Requirements

A figure's light agrees with its ground and does not pop; it reads as one body lit like the world
at a mild strength; its shadow seats it at the place's tone, never darker; it does not float under
cover, under the bake or a moving light; a stopped world freezes poses and a slowed one slows
them; an act's pose shows whole in its first frame; no game timing comes from an animation.

## Decision

### Decision 1: a Figures module, its step, and its split with Combat presentation

**Departure from the architecture.** The architecture's scene tree says "Figures (Node3D):
creature figures (31 draws, 13 owns the creature)" and its F6 list (ADR-0004 Decision 2) has no
Figures step. This record makes Figures a module of its own with its own step. Why: a figure's
pose, light, shadow copy, patch and skirt are one per-frame job over every figure, driven by state,
not by events; putting it inside Combat presentation would mix a state-driven driver with the
event-driven pictures 31 owns. The split, decided by the coordinator:

- **Creature behaviour (12)** owns each creature's act, its elapsed time, its position and facing;
  **the roster (13)** owns the creature, its kind, its hurt state and its death. Neither knows a
  figure exists.
- **Figures** owns every figure's nodes, pose, shown light, shadow copy, foot patch and skirt. The
  pose is a pure function of game state read that frame (Decision 3), so nobody "chooses" a pose.
- **Combat presentation (31)** owns the pictures of events: effects, cards, marks, flashes, the
  dim of lights, the sounds. It asks Figures for nothing; it only reads `FigureLightView` (a
  figure's shown light for its card, and this frame's footfalls).
- **The figure's own looks, found in the GDDs**: the flinch and the larger flinch on a solid or
  telling blow (Combat presentation rule 23, "12's pose") are Creature behaviour's state:
  `FigureState` carries `flinch: StringName` (`&""`, `&"solid"`, `&"telling"`) and
  `flinch_elapsed: float`, and Figures shows it as an additive clip over the current act or loop.
  It never replaces an act's clip, so a tell is never hidden. Figures holds no flinch timer. A
  reading for the design documents: a solid blow that does not stagger (the creature is in a tell,
  or `stagger_rest` holds) shows no flinch pose; it shows by Combat presentation's pieces, sound
  and hold. Everything else is also state Figures reads: tells, lock, release, open, reel, wary and hunting poses, giving up (Creature
  behaviour; rule 39's "Visible equal" column); hurt and failing offsets and the death fall and
  lying pose (roster rule 6 and its Visual/Audio Requirements); the Hobbled limp offset (rule 42).
  The Poisoned drip is 31's pieces, not a figure look.

**Step order in `f6_present`**: `Kit.present`, HUD, **Figures**, Combat presentation, Music,
Sound, RenderBridge. So a card made by 31 reads this frame's shown light and footfalls. An ask of
ADR-0004 (its Decision 2 table) and a note for architecture § 15 and the scene tree ("Figures:
creature and townsfolk figures; Figures draws, 12 and 13 own the creature, 31 reads the light").

**Life of a figure.**
- **At a place load**, Figures gives a `LoadingTask` (`figures_task`, task id `&"figures"`) that
  World structure puts in every list after the creature task and before ADR-0002's warm-up
  (ADR-0008 Decision 4); `begin()` frees any figure it built in an earlier run; each slice builds
  at most `figures_per_slice` (4, knobs) figures from the roster's creatures; `DONE` when all are
  built. So the warm-up sees every figure's material.
- **No creature is made or removed in play** (ADR-0006: creatures are made only by the loading
  task; a body lies until the place is unloaded). A figure whose creature died stays, showing the
  fall and lying pose, until `area_left`. If `FigureStateSource.read` returns false, Figures frees
  that figure: a guard for a creature that is gone, not a per-step comparison of lists.
- **`area_left`**: Figures records it in `_on_area_left` (ADR-0006 and ADR-0008: Figures R) and frees
  every figure in its next step. `area_left` is emitted in F0, in `LeavePlaceTask` slice 2, and
  the chunks are freed in the same call; Figures' step runs in F6 of that same frame and frees the
  figures there. Between the two only the one-line handler runs, and a figure never holds a chunk across
  frames: it asks `GroundLightSource` each time, which answers "no light" for a place or chunk
  that is gone.
- App connects `area_left` to `Figures._on_area_left` in `wire_figures` (`src/app/wiring.gd`, Boot
  stage 11, ADR-0006 Decision 3); Figures calls no `.connect(`. `Figures.teardown()` frees every
  figure and disconnects what App connected to it; `Figure.teardown()` frees
  its player and shadow copy (ADR-0005 Decision 10).

### Decision 2: a figure's baked light is the light of the ground under its feet

- **The bake writes each collision face's corner light.** For every collision chunk the bake
  writes `face_light: PackedByteArray`, 12 bytes a face in the shape's face order: per corner RGBA8,
  rgb the baked light and a the sun share `s`, **the values the bake wrote at that welded vertex**.
  ADR-0001 makes collision from the builder triangles (its Decision 6, step 3), whose corners are
  welded vertices of the picture, so every collision corner is a lit picture vertex and no new
  evaluation (and no nudge) is needed. A corner under a skirting board is as dark in the table as
  in the picture.
- **The collision cut.** The picture's triangles are split further where `s` changes
  (`sun_share_edge`, 0.5 m), after collision is made, so a coarse collision face can span a sun
  edge. This record asks ADR-0001 to apply that split to walkable ground builder triangles
  (normal height above 0.5) before collision and navigation are made. Growth, worked out and not
  measured: about 8 triangles per metre of sun edge on walkable ground (a 0.5 m strip each side,
  cut to 0.5 m); a 64 m cell with 200 m of edges gains about 1,600, one more chunk under the
  2,500-triangle cap, a slice more at load. Navigation is built from the same builder triangles,
  so ADR-0010's check that navigation has collision under it is unchanged; its navigation input
  grows by the same count. Memory: 12 bytes a face is 2.4 MB for a 200,000-face place, about
  2.6 MB with the cut's growth (guessed at 10 percent). If ADR-0001 declines the cut, the light
  still has no step: it blends across the whole coarse face, so near a sun edge a figure
  brightens or darkens up to half a face early or late; accepted as the fallback.
- **The lookup.** For a figure that moved this frame, `GroundLightSource.light_under` reads the
  creature body's last ground hit, which ADR-0010 Decision 9 keeps (`found`, `kind`, `height`,
  `body`, `face_index`, `by_gap`), with no ray of its own. When `kind == STATIC` and not `by_gap`, the point is
  `(position.x, height, position.z)` and the light is that chunk's `face_light` at `face_index`,
  the point taken into the shape's local space by the source (chunks are built in place, so local
  equals world today) and the corners interpolated by barycentric weights. Otherwise the answer is
  "no light". One down ray of `figure_light_reach` (8 m) is cast only for a figure built or jumped
  with no hit kept, and for a card not on a figure. P5: `face_index` named the face holding the
  hit in 1,000 of 1,000 rays with the setting on (-1 with it off; ADR-0010's P8 agrees); the lookup
  over 24 figures cost about 0.015 ms a frame on the container's processor (0.052 ms for rays and
  lookups against 0.037 ms for the rays).
- **What the hit is.** The first face hit is the ground: on a bridge, the bridge. A part (a lift,
  a gate), another body, a gap hit or a cell not loaded is not a chunk under the feet: "no light",
  and the figure keeps its last light. A figure with nothing within 8 m keeps its last light; a
  figure built with nothing below takes `shade_light`.
- **Snap or ease.** `FigureLight` starts at the first sample and snaps (takes the sample whole) on
  a build, a load, and any move Creature behaviour marks as a jump (a teleport, a set-down).
  Continuous motion eases: `shown += (sample - shown) * (1 - exp(-world_step / figure_light_ease))`,
  `figure_light_ease` 0.15 s. Across a sun edge the sample itself is continuous: P5's walk at
  1.4 m/s across an edge cut at 0.5 m took the light from 0.42 to 0.14 over 0.49 m (0.35 s), at
  most 0.013 a frame. The ease covers what interpolation cannot, such as stepping off a bridge
  onto the floor below. A stopped world holds the light with the pose. "No light" keeps the last.
- **To the shader**: instance uniforms `baked_light: vec3` and `sun_share: float` beside
  ADR-0002's `haze_colour`, written only when changed by more than one step in 255. One slot per
  figure from ADR-0002's `InstanceSlots` (`take(&"figures")` at build, `give_back` at free; share
  24); refused, the figure takes a duplicated mover material. 3 of 16 per shader.
- **One sample for the whole body**: a road-barring creature half in a wall's shadow is lit as
  its centre stands, the price of a figure that takes no shadow (Decision 7).
- **A see-through card** (`spatial_fx_card_mix`) is made with the struck figure's shown light and
  haze colour, read through `FigureLightView`; one not on a figure takes one lookup where it is
  made. It keeps them for its life (0.12 s), has no form term and casts nothing. This answers the
  card half of ADR-0002's row 10.

### Decision 3: animation runs on our clocks, and an act snaps

- **One `AnimationPlayer` per figure**, `callback_mode_process` manual, made in `Figure.setup`
  before `add_child`; any `AnimationPlayer` or `AnimationTree` in the imported scene is removed
  there (P6: the Needlejaw's scene holds none; an importer may add one). The skeleton's
  `modifier_callback_mode_process` is manual. Nothing advances a player but `Figures.present`.
- **Clocks**: a figure in the world takes `world_step()`, a staged performer `stage_step()`.
- **An act** (wind-up, lock, release, open, reel, death and fall): its clip is started
  with blend 0 (snap) and sought to the act's elapsed world time, `seek(elapsed, true)`, every
  frame. P6, the technical director's case re-run: after `play(act, 0.2)`, `seek(0.25, true)` left
  the old pose (x 0.300 where the act alone gives 10.250); after `play(act, 0.0)` it gave 10.250 at
  once and 10.400 at the next seek. So the act's first frame is its clip at `elapsed`, whatever was
  playing (rule 3). An act sought past its end holds its last pose (P6: position 1.000), so a death
  lies. P4: seeking 24 figures cost 0.078 ms a frame, and `seek(0.425)` equals 25 advances of
  0.017 s.
- **Loops and walks**: a loop advances by `world_step * rate`; a walk by
  `distance_this_frame / stride * clip_length`, so feet do not slide and a stopped world holds the
  stride. Blending is allowed only between loops and walks, and out of an act into a loop or
  walk, with `play(clip, blend)` driven by `advance` (P6: 0.2 s out of an act reached the loop
  within 12 frames of 1/60 s; P4: a crossfade under manual advance works). Never into an act.
- **Offsets and the flinch**: hurt, failing and limp offsets (held at full weight, reached in two
  frames: roster "1 to 2 frames") and the flinch (its clip sampled at `flinch_elapsed`) are laid
  over the act, loop or walk. The player has one clip, so Figures applies them after the player's
  `seek` or `advance`, in the same step: each offset bone's pose rotation is set to the current
  clip's rotation for that bone at the player's position (`Animation.rotation_track_interpolate`
  on the playing clip, or the bone's rest when the clip has no track for it) times the offset
  clip's rotation at that time, with `Skeleton3D.set_bone_pose_rotation`. It is never multiplied
  onto the pose already on the skeleton, so the result does not depend on whether the player
  wrote the bone this frame. Both names are in the 4.7.2 reference; the result is not measured
  (Criterion 4).
- **What P4 measured**: no movement over 30 engine frames without a call; `advance(0)` 30 times
  held the pose; quarter-speed steps reached 0.2500 s of clip; `advance(1.0)` moved 1.0 s and
  `advance(0.1)` (`max_world_step`) 0.1 s; a looped 1.0 s clip given 2.35 s stood at 0.35 s.
- **No track calls or announces anything.** Clips hold bone and blend-shape tracks only. A method
  key jumped over by `advance(1.0)` fired, in the default deferred mode only after the frame,
  outside the phase order; in immediate mode inside `advance` (P4). So the importer refuses method,
  audio, animation and other value tracks, and no code connects `animation_finished` or
  `animation_started`. Game timing lives in the owning systems; a long frame cannot skip an event
  the game needs.
- **Footfalls.** No GDD names who asks for a creature's footstep (the Sound GDD names the party's,
  from Party movement). Figures exposes this frame's footfalls as a read: a footfall is a crossing
  of one of the kind's foot-down marks (`foot_downs`, shares of the walk clip) by
  `distance walked / stride`. Combat presentation, after Figures in F6, asks Sound for the step
  (`SoundRequests.play`, allowed in F6 before Sound's step, ADR-0004 Decision 2). That Combat
  presentation asks is a reading for the design documents (an ask of its GDD and of Sound's).
- **A pose is never dropped** (Combat presentation rule 8). Halving the update of far loops and
  walks (`anim_far_halve`, beyond `anim_full_range` 24 m from the eye point below) exists as a knob, off, for ADR-0013.
- **Cost** (P4, container processor, headless, no skinning): 24 figures of 33 bones advanced
  0.25 ms a frame (worst 0.37 ms in 600 frames, one outlier of 2.0 ms); sought 0.078 ms.

### Decision 4: the mover shader shades softly, never darker than the shadow tone

`spatial_char_mover` is ADR-0002's mover shader (grounded, `NO_PATCH`, `v_sun` 0, baked light
handed in) with a form term in the sun's call:

```glsl
DIFFUSE_LIGHT += v_base + v_lit * form_term(NORMAL, LIGHT);   // sun's call, mover only

vec3 form_term(vec3 n_view, vec3 l_view) {
    float w = clamp(dot(n_view, l_view), 0.0, 1.0);                        // wrap 0
    vec3  a = mix(mix(vec3(1.0), shadow_keep, form_depth), vec3(1.0), w);  // from the sun
    vec3  b = mix(form_floor_cover, vec3(1.0), 0.5 + 0.5 * v_up);          // from above
    return mix(b, a, sun_share);
}
```

`v_up` is the world normal's height, written in `fragment()`; the haze share is untouched, so the
form fades with the haze. No highlight, rim, band or ramp texture. `form_depth` is data (first
value 0.8, measured shade side 0.603 of flat, the art director's pick); flat is `form_depth` 0,
which is "1.0 kept" in the coordinator's words; one number in JSON. Never darker than the ground
shadow (requirement 4): in sun the shade side keeps at least `mix(1, shadow_keep, form_depth)`,
never below `shadow_keep` while `form_depth` lies in 0 to 1; under cover the floor is
`form_floor_cover` (0.55), clamped at load to at least `shadow_keep`. Moving lights light the
figure per pixel with `max(dot(NORMAL, LIGHT), 0)` on `v_tex`, as on the ground; wrapping them gave
+29.2 against +25.4 and is not done (spike, pass 3).

### Decision 5: the sun shadow is cast by a grown, shadow-only copy made at load

The visible mesh has `cast_shadow = SHADOW_CASTING_SETTING_OFF`. A second `MeshInstance3D`
sharing its mesh, skin and skeleton has `SHADOW_CASTING_SETTING_SHADOWS_ONLY` and the kind's
`spatial_char_shadow` material, which pushes every vertex out along its skinned normal by
`shadow_grow` (unshaded, no texture). `Figure.setup` makes it; it is never an authored asset.
`shadow_grow` is per kind (0.07 m for the Needlejaw, about a tenth of its trunk's width; core 0.36
m2 at 0, 0.45 at 0.07, 0.51 at 0.13, spike pass 4), so the soft edge grows out from a fatter
outline and is never narrower than the engine's (requirement 2). It holds no instance uniform.
Cost (spike pass 4): one more skinned instance; the shadow pass draws the copy in place of the
visible mesh, so no extra draw in either pass; skinning cost not measured.

### Decision 6: the shadow tone is derived by the bake, never darker (an ask)

A mover's full shadow and the place's baked shadow are the same missing sun. The spike had to set
`shadow_keep` to 0.12 green for a broad caster's darkest point of 0.262 against the wall's baked
0.256 (0.10 gave 0.227, darker; ADR-0002's example 0.32 gave 0.553, twice too pale). This record
asks ADR-0001 and ADR-0002 that `shadow_keep` be **derived by the bake from its own shade over its
own sun on open ground, as a share of light, and never darker than the baked shadow** (rounded
toward lighter). How is ADR-0001's. A worked check, not run: the sRGB-curve ratio of 0.45 x 0.14 x
2 over 0.45 x 0.42 x 2 (the stand-in bake, a cobble mean of 0.45 assumed) is 0.123, against the
0.115 to 0.12 matched by measure. Requirement 1 is met when ADR-0001 carries it.

### Decision 7: a figure takes no shadow, its own or another mover's

P3: a figure taking the sun's shadow, its grown caster on, fell from a mean of 50.0 to 32.4 in 255
(5th percentile 31.6 to 22.3): the grown shell shadows the whole body. Taking only others' shadows
is not possible (one sun map; no caster is known per pixel). The bake's shadow is in `baked_light`. So `v_sun` stays 0. Accepted and to be looked at (Criterion
17): a small creature standing wholly inside a rank-5 creature's shadow stays sunlit; a figure is
not darkened by its own foot patch, so under cover a body is brighter than the smudge it stands
in. This answers the second half of ADR-0002's row 10.

### Decision 8: the shadow's rim is widened by a soft skirt in the ground shader

Two means were probed under Compatibility (P1, P2): the Needlejaw in its fight pose, look C,
shadow tone 0.12, grown 0.07 m, measured from above with the fifth pass's measure.

| Means | Darkest | Core | Rim (under 0.9, beyond the core) | Extent |
|---|---|---|---|---|
| Look C alone (pass 5) | 0.262 | 0.45 m2 | 0.20 m2 | 1.10 by 2.19 m |
| P1, `light_angular_distance` 1, 2, 5 degrees | 0.262 | 0.43 to 0.45 | 0.20, 0.21, 0.24 | 1.10 by 2.19 |
| **P2, skirt along 1.0, across 1.3, strength 0.5 (picked)** | **0.262** | **0.45** | **0.98** | **1.48 by 2.19** |
| P2, skirt 1.15, 1.6, 0.5 | 0.262 | 0.45 | 1.59 | 1.83 by 2.22 |
| P2, skirt 1.15, 1.6, 0.7 | 0.262 | 0.45 | 2.01 | 1.98 by 2.30 |

- The angular distance barely widens the rim, against ADR-0002 Decision 11's sentence (an ask).
- **The skirt**: in the ground's sun call, `cut = max(v_sun * (1 - ATTENUATION), v_sun * v_skirt)`,
  where `v_skirt` is the strongest over the listed figures of a soft ellipse on the ground,
  centred where the shadow copy's box projects along the sun onto the ground at the feet, laid
  along the projection's longer axis, half sizes the projection's times `skirt_along` and
  `skirt_across`, full inside 0.3 and gone at 1 (`1 - smoothstep(0.3, 1.0, r)`), faded by height
  like the patch, times `skirt_strength`. Only where the bake found sun, and at most
  `skirt_strength` of the full shadow: the engine's shadow stays the core, the darkest unchanged.
- Picked: 1.0, 1.3, 0.5 (rim 0.98 m2, five times the spike's), per kind in data; strength 0 turns
  a kind off, and the render knob `shadow_skirt` all. From the party's eye at 3.4 m it is not
  plainly seen (P2). Pushed further it becomes the round patch the owner ruled out: strength above
  0.5 or across above 1.6 needs the art director's look (Criterion 17).
- Data: `mover_feet` grows from 16 by 2 to 16 by 4 texels of `FORMAT_RGBAF` (row 2: skirt centre
  x, y, z, strength; row 3: axis x, z, half along, half across). Cost: two more texel reads per
  listed figure per grounded pixel, read only where `v_sun` is above 0; not measured on a card.

### Decision 9: the foot patch, and which 16 figures are listed

- **Size** (requirement 5): each kind names two or four foot bones and minimum half sizes; after
  the pose each frame the patch is centred on the feet and sized so every foot sits at
  `patch_foot_at` (0.45) of the ellipse, at least `patch_min_along` by `patch_min_across` (0.3 by
  0.22 m). Fight pose: 0.63 by 0.56 m, darkest 0.327 (spike pass 5). Never in sun: times `(1 - s)`.
- **What it multiplies**: the baked share and every moving light's share alike,
  `* mix(1, shadow_keep, v_patch)` (the spike's `PATCH_DYN`); otherwise, under cover with only the
  party's light, the patch darkens almost nothing. An ask of ADR-0002.
- **How dark**: `patch_strength` per kind, 0.85 (faint under a bright torch, accepted); at most
  1.0, which reaches the shadow tone and never passes it.
- **Which 16** (the patch and skirt; the engine's core shadow is drawn for every casting figure):
  the casting figures nearest the eye point: `FigureEyeSource.eye_point()`, App's adapter over
  ADR-0017's `PartyViewSource.shown_pose(out).origin` (the shown pose, a lent view included;
  never the camera node or play's `eye_pose`). A listed figure leaves the list only when it is farther than
  the nearest unlisted one by `feet_hysteresis` (2 m, knobs). A figure entering the list has its
  patch and skirt strengths raised from 0 over `feet_fade` (0.3 s, world clock); one leaving fades
  out over the same before its texel is reused. So no patch or skirt switches in one frame.
  Written into `mover_feet` rows 0 to 3 by Figures in its step, after the poses.

### Decision 10: the model, the texture and the per-kind data

**Asset rules**, as importer checks (each refusal names its rule): one mesh, one skin, one
`Skeleton3D`; triangles within the art bible's Section 8 budget; at most `figure_bones_max` (48;
the Needlejaw has 33) bones and 4 weights a vertex; smooth normals (the form term, the lights and
the shadow growth read them); the kind's foot bones and clips exist; clips hold bone and
blend-shape tracks only; no shadow mesh, second skin or lower-detail mesh is authored. The texture
keeps the art bible's surface rules (one ramp family per skin, at most 16 tones, no painted light)
and, for requirement 3, **no neutral pale field**: a tone above 0.55 in value carries the skin's
ramp hue at chroma at least `ramp_pale_chroma_min` (0.06, a starting figure), except the kind's
`accent_tones`. The art bible's Section 8 records the rules (an ask); this record checks them.

**Data** (ADR-0007's forms, the Figures module's `Schema`). `assets/data/figures/figures_kinds.json`,
one row a figure kind (a roster kind names its figure kind; townsfolk likewise): `id` (the model's
file stem), `shadow_grow` (0 to 0.2 m; 0.07), `skirt_along` and `skirt_across` (0.8 to 1.6; 1.0,
1.3), `skirt_strength` (0 to 0.7; 0.5), `feet` (2 or 4 bone names), `patch_min_along` and
`patch_min_across` (0.1 to 3 m; 0.3, 0.22), `patch_strength` (0 to 1; 0.85), `form_depth` (0 to 1,
optional), `accent_tones`, `stride` (0.1 to 5 m), `foot_downs` (shares of the walk clip, one per
foot), `clips` (look family to clip name), `bounds` (centre and half sizes of the rest pose's box,
checked by the importer against the model). `assets/data/figures/figures_knobs.json`: `form_depth`
0.8, `form_floor_cover` 0.55, `figure_light_ease` 0.15 s, `figure_light_reach` 8 m,
`patch_foot_at` 0.45, `feet_hysteresis` 2 m, `feet_fade` 0.3 s, `figures_per_slice` 4,
`anim_full_range` 24 m, `anim_far_halve` false, `figure_bones_max` 48, `ramp_pale_chroma_min`
0.06. What is structural (the form term, the skirt, the grown copy, the face light, the manual
player, snapping acts) is fixed here.

The art director's six requirements map to Decisions 6 (1), 5 and 8 (2), 10 (3), 4 (4), 9 (5),
and ADR-0002 Decision 4 with Decision 9 here (6: moving lights cast no shadow, light floor and
figure, and are darkened by the patch).

### What this record asks of other records

| Record | Ask | If refused |
|---|---|---|
| ADR-0001 | (a) Write `face_light` on every `CellChunk` from the vertex values at the collision corners | The grid fallback (Alternative 1), written beside the chunk |
| ADR-0001 | (b) Split walkable ground builder triangles by `sun_share_edge` before collision and navigation | The light blends across coarse faces, up to half a face early or late (Decision 2) |
| ADR-0001 | (c) Derive `shadow_keep` from the bake, never darker than the baked shadow (Decision 6) | Each place's `shadow_keep` set by hand against a measured broad caster (Criterion 16) |
| ADR-0001 | (d) Write `shade_light` (median baked light of open ground in full shade) in the manifest | A figure built with nothing below takes the light under the party (one lookup); a figure with nothing within 8 m keeps its last light, as before |
| ADR-0002 | (a) Row 10 of its asks answered here (Decisions 2, 7) | None needed |
| ADR-0002 | (b) Decision 5: `spatial_char_mover` gains the form term and instance uniforms `baked_light`, `sun_share`; a `spatial_char_shadow` row | Figures drawn flat and casting from the visible mesh (the thin core returns) |
| ADR-0002 | (c) Decision 7: the patch darkens moving lights too; the skirt term; `mover_feet` 16 by 4 RGBAF; patch figures per kind from this record's table; `shadow_keep`'s example replaced | Without the patch change, the patch is invisible under the torch; without the skirt, the rim stays 0.20 m2 |
| ADR-0002 | (d) Decision 11: under Compatibility `light_angular_distance` widened the rim only 0.20 to 0.24 m2 at 5 degrees (P1) | The sentence stays wrong; no effect on this record |
| ADR-0002 | (e) Render data `shadow_skirt` (true); (f) the warm-up compiles each kind's two materials | The skirt has no global switch; first draws may stutter |
| ADR-0004 | Decision 2's F6 row: `Kit.present`, HUD, Figures, Combat presentation, Music, Sound, RenderBridge | Figures after Combat presentation: cards take last frame's light and footfalls are a frame late |
| ADR-0005 | Decision 9 (ruling 21 (d)): Figures built and set up at stage 10 with App's three adapters, `instance_slots` and `render_bridge.mover_feet()`, before `world`, without `add_child` (World structure adds it under `PlaceRoot`, ADR-0008); at stage 11 App's `wire_figures` connects `WorldStructure.area_left` to `Figures._on_area_left` | Figures is not built or hears no `area_left`, and its figures outlive the place |
| ADR-0006 | Met: Figures R on `area_left`; `creature_made` and `creature_removed` are reserved names there, not rows, until creatures are made or removed in play | None needed |
| ADR-0008 | `figures_task` in every list after the creatures and before the warm-up; Figures R on `area_left` (already there); `ChunkLightView.chunk_light(body: RID) -> ChunkLight` (its fields; this record needs a chunk's collision faces, its `face_light` and the shape's transform to take a world point into local space, made once at load) | Figures built after the load, unwarmed; without the view, Alternative 1's grid |
| ADR-0010 | Met: Decision 9's `GroundHit` and Decision 8's `BodyGroundView.last_ground_of`, read in F6 | None needed |
| ADR-0013 | Hard rows: figure animation (0.25 ms for 24 figures of 33 bones), the skirt's and patch's texel reads, the shadow copy's skinning, `figure_bones_max` | The figures' first values stand unbudgeted; Criteria 18 and 19 set them |
| ADR-0017, ADR-0018 | Met. ADR-0018 Decision 11: `CreaturesView.look_of(creature, out: CreatureLook)` (motion, clip family, act elapsed, distance, position, facing, `jumped`, `staged`, `flinch`, `flinch_elapsed`), `RosterView.creature_of(creature, out: CreatureFacts)` (kind, hurt, `alive`, `dead_elapsed`), `ConditionsView.carries(creature, &"hobbled")`. ADR-0017 Decision 5: `PartyViewSource.shown_pose` for the eye point | None needed |
| Combat presentation GDD, Sound GDD | A creature's footsteps are asked by Combat presentation from Figures' footfalls (a reading) | Creatures walk silently |
| Art bible Section 8, asset pipeline | Record Decision 10's skinning and texture checks | The importer checks them unrecorded |
| Architecture § 15 and scene tree | The Figures module and its step (Decision 1) | The document and the record disagree |

### Architecture Diagram

```
bake (ADR-0001): vertex light, s; CellChunk.face_light; manifest shadow_keep, shade_light
load (ADR-0008): ... creatures -> figures_task (slices of 4) -> warm-up
play:
  W2/W4  Creature behaviour: act, elapsed, flinch, position, distance, jump (ADR-0018 look_of)
  W4     last ground hit kept per body (ADR-0010 BodyGroundView.last_ground_of)
  roster: hurt, death (ADR-0018 creature_of)                         (13 owns)
  F0 LeavePlaceTask s2: area_left -> chunks freed; Figures._on_area_left records (App wires it)
  F6  Kit, HUD,
      Figures.present: free all if area_left; per figure: pose (act snap+seek | loop/walk advance)
                       light (light_under -> snap or ease) -> instance uniforms
                       offsets and flinch laid over; footfalls; 16 listed (hysteresis, fades) -> patch, skirt -> MoverFeet
      Combat presentation: cards read FigureLightView; footsteps from its footfalls
                       -> SoundRequests
      Music, Sound, RenderBridge
draw: spatial_char_mover (form, takes no shadow) | spatial_char_shadow (grown, SHADOWS_ONLY)
      ground light function: engine cut, skirt (s > 0), patch (1 - s) on bake and moving lights
```

### Key Interfaces

```gdscript
# src/presentation/figures/figure_state_source.gd
## Game state a figure shows, read in F6. App's adapter over ADR-0018 Decision 11's
## CreaturesView.look_of, RosterView.creature_of and ConditionsView.carries; tests fake it.
## Read only; never stored across frames.
@abstract class_name FigureStateSource
extends RefCounted
enum Motion { LOOP, WALK, ACT }
## Fills `out` for `creature`; false if either view does not hold it (then Figures frees its figure).
@abstract func read(creature: BearerId, out: FigureState) -> bool

# src/presentation/figures/figure_state.gd
## One figure's state this frame.
class_name FigureState
extends RefCounted
var kind_id: StringName          ## CreatureFacts.kind_id; the rest to `flinch_elapsed` is CreatureLook.
var motion: FigureStateSource.Motion  ## CreaturesView.Motion, same values.
var clip_family: StringName      ## A look family (Combat presentation rule 10) or a loop name.
var act_elapsed: float           ## World seconds since the act began (ACT only).
var distance: float              ## Metres walked this frame (WALK only).
var position: Vector3            ## Feet, world space.
var facing: Vector3              ## Unit, on the ground plane.
var jumped: bool                 ## Moved without walking this frame: the light snaps.
var staged: bool                 ## Takes the stage clock (f4_stage's performers).
var flinch: StringName           ## &"", &"solid" or &"telling": Creature behaviour's stagger.
var flinch_elapsed: float        ## World seconds since the flinch began.
var hurt: int                    ## The roster's hurt state (offset).
var hobbled: bool                ## Conditions' mark (limp offset).
var dead: bool                   ## not CreatureFacts.alive.
var dead_elapsed: float          ## World seconds since death: the fall, then the lying pose.

# src/presentation/figures/ground_light_source.gd
## The baked light of the ground under a creature (Decision 2). App adapter over ADR-0010's
## BodyGroundView.last_ground_of(id, out: GroundHit) (found, kind, height, body, face_index,
## by_gap), ADR-0008's
## ChunkLightView.chunk_light(body) (faces, face_light, the shape's transform), and
## WorldQuery.ground_at for the rare ray; tests fake it.
@abstract class_name GroundLightSource
extends RefCounted
## From the body's last ground hit, no ray: true and `out` = rgb baked light, a sun share when
## kind == STATIC and not by_gap, at (position.x, height, position.z); false ("no light": keep the
## last) otherwise. The source takes the point into the shape's local space.
@abstract func light_under(creature: BearerId, position: Vector3, out: GroundLightHit) -> bool
## One down ray of `reach` from `point`: only for a figure built or jumped with no hit kept, and a
## card not on a figure. Same answer rules.
@abstract func light_by_ray(point: Vector3, reach: float, out: GroundLightHit) -> bool

# src/presentation/figures/figure_eye_source.gd
## Where the picture is seen from (Decision 9). App adapter over ADR-0017's
## PartyViewSource.shown_pose(out).origin; tests fake it. Figures holds no camera or view node.
@abstract class_name FigureEyeSource
extends RefCounted
## The shown pose's origin, world space, read once in Figures' step.
@abstract func eye_point() -> Vector3

# src/presentation/figures/ground_light_hit.gd
class_name GroundLightHit
extends RefCounted
var light: Color                 ## rgb baked light 0..1, a = s.
var point: Vector3               ## The hit, world space.

# src/presentation/figures/ground_light.gd
## Corner interpolation over a chunk's table. `faces` are the shape's faces in its local space
## (3 corners a face); `point` in the same space. Out of range: false, one fault, `out` untouched.
class_name GroundLight
extends RefCounted
static func sample(faces: PackedVector3Array, face_light: PackedByteArray, face: int,
		point: Vector3, out: GroundLightHit) -> bool

# src/presentation/figures/figure_light.gd
## The light a figure shows (Decision 2).
class_name FigureLight
extends RefCounted
func _init(ease_s: float) -> void
## Takes `sample` whole (a build, a load, a jump).
func snap(sample: Color) -> Color
## Moves toward `sample` by 1 - exp(-step / ease_s); step 0 changes nothing.
func reach(sample: Color, step: float) -> Color
## The light shown now.
func shown() -> Color
## True when it moved by more than 1/255 in a channel since the last call.
func needs_write() -> bool

# src/presentation/figures/figure_animator.gd
## Drives one manual AnimationPlayer from game time (Decision 3). Holds no clock.
class_name FigureAnimator
extends RefCounted
func _init(player: AnimationPlayer, kind: FigureKind) -> void
## An act: on a new clip, play with blend 0 (snap); then seek(elapsed, true). Never blends in.
func show_act(clip: StringName, elapsed: float) -> void
## A loop: blend allowed from a loop, a walk or an act; advance(step * rate).
func show_loop(clip: StringName, step: float, rate: float, blend: float) -> void
## A walk: advance by distance / stride * length. Returns the foot indices that came down.
func show_walk(clip: StringName, distance: float, blend: float) -> PackedInt32Array
## After the act, loop or walk: hurt, failing and limp offsets (full weight, reached over two
## calls) and the flinch clip at `flinch_elapsed`, multiplied onto the bone poses.
func show_offsets(hurt: int, hobbled: bool, flinch: StringName, flinch_elapsed: float) -> void

# src/presentation/figures/figure_kind.gd
## One row of figures_kinds.json, sealed after Boot (ADR-0007). Fields as Decision 10 lists.
class_name FigureKind
extends RefCounted

# src/presentation/figures/figure.gd
## A figure's root. setup() before add_child (ADR-0005); the shadow copy and player are nested,
## display only.
class_name Figure
extends Node3D
## Removes any player or tree in `model`, builds the shadow copy and the manual player.
func setup(kind: FigureKind, model: Node3D, mover_material: ShaderMaterial,
		shadow_material: ShaderMaterial, light: FigureLight) -> void
## Sets the instance uniforms that changed.
func show_light(shown: Color, haze: Color) -> void
## The foot patch from this frame's foot bones.
func foot_patch(foot_at: float) -> FeetPatch
## The skirt from the shadow copy's box projected along `to_sun`.
func skirt(to_sun: Vector3) -> FeetSkirt
func teardown() -> void

# src/presentation/figures/feet_patch.gd and feet_skirt.gd: plain records for mover_feet.
class_name FeetPatch
extends RefCounted
var centre: Vector3
var facing: Vector2
var half_along: float
var half_across: float
var strength: float

class_name FeetSkirt
extends RefCounted
var centre: Vector3
var axis: Vector2
var half_along: float
var half_across: float
var strength: float

# src/presentation/figures/figure_light_view.gd
## Read view for cards and footsteps.
class_name FigureLightView
extends RefCounted
## The figure's shown light (rgb baked light, a sun share); false if no figure.
func light_of(creature: BearerId, out: GroundLightHit) -> bool
## The figure's haze colour as last written.
func haze_of(creature: BearerId) -> Color
## This frame's footfalls, filled in Figures' step; `out` is cleared first.
func footfalls(out: Array[Footfall]) -> void
## The figure's extent for Combat presentation's cover and tell tests (its rule 49, formula 9):
## the kind's fixed `bounds` box placed at the figure's position and facing, world space; never
## the engine's per-frame AABB. False if no figure. 31 projects its corners with ADR-0017's
## `PictureView.picture_point`, then ADR-0011's `world_to_window`. Figures steps before 31 in
## `f6_present` (ADR-0004 Decision 2), so the box is this frame's placement.
func extent_of(creature: BearerId, out: FigureExtent) -> bool

# src/presentation/figures/footfall.gd
class_name Footfall
extends RefCounted
var creature: BearerId
var point: Vector3               ## The foot's ground point, world space.
var ground_kind: StringName      ## GroundHit.ground_kind from BodyGroundView.last_ground_of(id, out), parts too (ADR-0010).

# src/presentation/figures/figure_extent.gd
class_name FigureExtent
extends RefCounted
var centre: Vector3              ## World space.
var basis: Basis                 ## The figure's facing.
var half_size: Vector3           ## The kind's `bounds`.

# src/presentation/figures/figures.gd
## The Figures module (Decision 1). Built and set up at Boot stage 10 before `world`, without
## add_child; World structure adds it under PlaceRoot (ADR-0005 Decision 9, ADR-0008).
class_name Figures
extends Node3D
func setup(kinds: Dictionary[StringName, FigureKind], knobs: FiguresKnobs, state: FigureStateSource,
		ground: GroundLightSource, eye: FigureEyeSource, mover_feet: MoverFeet,
		models: FigureModels, slots: InstanceSlots, logger: Log) -> void
## Recording handler for WorldStructure.area_left; App connects it at Boot stage 11.
func _on_area_left(place_name: StringName) -> void
## The LoadingTask that builds a place's figures in slices of figures_per_slice.
func figures_task(roster: RosterView) -> LoadingTask
## The f6_present step: a recorded area_left frees all; then poses, light, footfalls, patches, skirts.
func present(clocks: ClockView) -> void
func light_view() -> FigureLightView
func teardown() -> void
```

`FiguresKnobs` is the sealed knobs record; `FigureModels` loads a kind's imported model and its two
shared materials; `MoverFeet` is ADR-0002's writer (`write(patches: Array[FeetPatch],
skirts: Array[FeetSkirt])`, 16 entries at most, unused texels zero strength). `_on_area_left` is
one line (it sets a flag) and changes no node.

```glsl
// spatial_char_shadow.gdshader (Decision 5)
shader_type spatial;
render_mode unshaded, cull_back;
uniform float shadow_grow = 0.07;   // the kind's, on its shared material
void vertex()   { VERTEX += NORMAL * shadow_grow; }
void fragment() { ALBEDO = vec3(0.0); }
```

### Implementation Guidelines

1. **Materials**: one mover and one shadow material per kind, shared; per-figure values are
   instance uniforms on the visible mesh only; past `instance_uniform_max`, a duplicated mover
   material (ADR-0002's fallback).
2. **Building a figure**: instantiate the model, remove every `AnimationPlayer` and
   `AnimationTree` in it, find its one `Skeleton3D` and `MeshInstance3D`, make the shadow copy
   with the same `mesh`, `skin` and `skeleton`, set both cast settings, make the manual player and
   set the skeleton's modifier mode to manual, all in `Figure.setup` before `add_child`.
3. **Order in `Figures.present`**: `area_left` recorded: free all; for each figure read its
   state (absent: free, the guard), pose (Decision 3), light (sample if moved or
   built; snap if built, loaded or jumped, else ease), instance uniforms where changed, footfalls;
   then choose the 16 with hysteresis and fades, their patches and skirts, one `MoverFeet` write.
4. **Clocks**: world figures `world_step()`, staged performers `stage_step()`; an act's elapsed
   time is read from state, never summed by the figure.
5. **Never**: a blend into an act; `animation_finished`; method, audio or animation tracks;
   `AnimationTree`; a player not in manual mode; `Engine.time_scale`; `_process` in a figure; a
   shadow mesh in an asset; a figure taking `ATTENUATION`; casting from the visible mesh; a chunk
   held across frames.
6. `haze_colour` stays ADR-0002's `haze_colour_at()`, written with the light.

## Alternatives Considered

### Alternative 1: a grid of light samples per cell

A 0.5 m grid per floor level: 64 KiB a level of a cell, a height test under bridges, not the
floor's own values. Kept only as the fallback for ADR-0001's ask (a).

### Alternative 2: the nearest vertex, or one light a cell or room

Nearest vertex pops by the full sun step; one value a cell is wrong beside every wall.

### Alternative 3: `light_angular_distance`, or looks D and E, for the rim

P1: 0.20 to 0.24 m2 at 5 degrees. D and E coarsen the whole map. Rejected as the means.

### Alternative 4: figures that take shadows

P3: the grown caster shadows the whole body; others' shadows alone are not possible.

### Alternative 5: figures drawn by Combat presentation (the architecture's line)

31 would own a state-driven driver beside its event pictures, and the card's light and footfalls
would hang on its internal order. Rejected (Decision 1).

### Alternative 6: engine time, an `AnimationTree`, or crossfades into acts

Engine time breaks ADR-0004; a tree adds a second source of timing; a crossfade into an act breaks
rule 3 and under `seek` never shows the act (P6). Rejected.

### Alternative 7: form by a ramp texture or two tones

A band reads as the comic look the owner disliked.

## Consequences

### Positive

- The figure's light is the floor's own, continuous across sun edges, snapping where a jump is.
- One code path from flat to soft; the art director's 0.60 is one number.
- The shadow seats the figure at the place's tone, soft and wide at its rim, true in its core.
- An act shows whole in its first frame; animation never times the game; one mesh, skin, sheet.

### Negative

- A new module and step, against the architecture's line; more state in Creature behaviour's
  view (flinch, jump, staged; met by ADR-0018 Decision 11).
- ADR-0001 writes a corner table and cuts ground collision finer; ADR-0002 changes its light
  function and `mover_feet`; Jolt's face index must be on.
- A large figure is lit as one; a small creature in a big one's shadow stays sunlit.
- The skirt costs reads in sun; the patch stays faint under a bright torch.
- Patches and skirts may switch (by fades) during an entrance, as a lent view moves the shown
  pose away from the party. Accepted: the picture favours what the player is looking at.

### Neutral

- Figures take no shadow, as ADR-0002 drew them. Heroes have no body shown.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Jolt's face index costs too much memory | ADR-0010's measurement | The grid (Alternative 1) |
| Coarse collision faces blur the light at sun edges | Criterion 15 | ADR-0001's cut (ask b); else accepted |
| The skirt reads as a round patch | Criterion 17 | Lower or zero `skirt_strength`; `shadow_skirt` false |
| The skirt's or patch's reads cost too much on the reference card | Criterion 18 | The skirt over the 8 nearest; then off |
| Form too quiet in high sun (pass 5: about a sixth on the back) | The owner's look at `51`, `52` | `form_depth` 0 |
| 48 bones wrong for a villain or the card | The first villain; ADR-0013 | Change `figure_bones_max` |
| The skinned shadow copy doubles skinning cost | Criterion 19 | Cast from the visible mesh ungrown (thin core) |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-roster-012 | `creature-roster-and-threat-reading.md` rules 20, 21 (and rule 6's hurt states, which rule 20 binds) | Decision 3 shows every pose, hurt and failing offset and the death fall from state, an act whole in its first frame; Decision 4 lights the body as one soft shape and Decision 2 as its ground, never a dark cut-out; Decisions 5 and 8 give the shadow, whose outline follows the body's wind-up because the copy is skinned with it. Reading at `read_range` (rule 21) rests on ADR-0002's haze and the art; not measured here |
| TR-feedback-005 | `combat-presentation-and-feedback.md` rules 8 to 10 (with rule 3) | Decision 3: a pose is never dropped, an act snaps and is sought to its game time (rule 3), clips are named by look family (rule 10); Decisions 1 and 3: the flinch (rule 23, "12's pose") read from Creature behaviour's state and laid over the act, never hiding a tell (rule 8), shown in its frame; rule 10a's lights light the figure and floor, cast no shadow, and are darkened by the patch (Decision 9) |
| TR-feedback-018 | `combat-presentation-and-feedback.md` rule 49, formula 9 (what the cover and tell tests read) | Key Interfaces: `extent_of` gives the kind's fixed `bounds` box at this frame's placement; Combat presentation projects it through `PictureView.picture_point` (ADR-0017 Decision 6) and judges it each frame. The strength it then asks for reaches the screen by ADR-0002's Key Interfaces |
| TR-feedback-024 | `combat-presentation-and-feedback.md`, creature footsteps | Decision 3 and Key Interfaces: `footfalls(out)` gives the frame's `Footfall`s, each with its creature, ground point and the `ground_kind` under it from `BodyGroundView.last_ground_of` (ADR-0010 Decision 9); Combat presentation asks Sound for the step (ADR-0012 Decision 5) |

## Performance Implications

| What | Figure | Measured or guessed |
|---|---|---|
| Ground light, 24 figures | About 0.015 ms a frame for the lookups; no ray of Figures' own (ADR-0010 Decision 9 keeps each body's hit) | Measured, P5, container CPU |
| Corner table | 12 bytes a face; 2.4 MB for 200,000 faces, about 2.6 MB with the cut | Counted; growth guessed |
| Jolt face index memory | Not known | Not measured |
| Animation, 24 figures, 33 bones | 0.25 ms advanced (worst 0.37 ms); 0.078 ms sought | Measured, P4, no skinning |
| Shadow copy | One more skinned instance a figure, no extra draw | Draws measured (spike); skinning not |
| Skirt | 2 texel reads per listed figure per grounded pixel in sun (up to 32) | Counted, not measured on a card |
| Patch on moving lights | One multiply per moving light per pixel | Counted |
| Instance uniforms | One instance a figure, three values | Counted |

## Migration Plan

None: no code exists. The first story builds `FigureLight`, `GroundLight`, `FigureAnimator` and
`FigureKind` with unit tests against fakes, then one `Figure` from the Needlejaw in the combat room,
after ADR-0001, ADR-0002 and ADR-0004 carry the asks. The spike's code is not copied.

## Validation Criteria

Unit tests (the project's runner):

1. `GroundLight.sample` gives each corner at that corner and the weighted mean inside; out of
   range returns false with one fault.
2. `FigureLight`: `snap` takes the sample whole; `reach` with step 0 thirty times changes nothing;
   a step of `figure_light_ease` covers 1 - e^-1 of the gap; `needs_write` false under 1/255.
3. **An act's first frame equals its clip at `elapsed`, whatever was playing before**: from a loop
   mid-blend and from another act, `show_act` then the pose compared with a fresh player sought to
   `elapsed`.
4. `FigureAnimator`: `show_loop` with step 0 holds the pose; quarter-speed steps reach a quarter;
   `show_walk` with distance 0 holds; a walk crossing a `foot_downs` mark returns that foot once;
   an act sought past its end holds its last pose; `show_offsets` after a seek changes the bone
   poses by the offset clip's rotation and leaves the player's clip and position unchanged,
   and 30 frames at step 0 with `hurt` set leave every bone pose unchanged.
5. A manual player does not move over 30 engine frames (`await frames(30)`).
6. The figures schema refuses `form_depth` 1.2, `skirt_strength` 0.8, three feet; clamps
   `form_floor_cover` to `shadow_keep`.
7. The importer refuses two skins, 49 bones, 5 weights, a missing foot bone, a method track, a
   neutral tone of value 0.8 and chroma 0.02 not in `accent_tones`.

Integration tests (headless, the runner):

8. A built `Figure`: visible mesh casts off, copy `SHADOWS_ONLY` with the kind's material, the
   copy's skin and skeleton the visible mesh's, one manual player and no other player or tree,
   the skeleton's modifier mode manual.
9. `Figures.present` at world step 0 changes no pose and no instance uniform.
10. A walk across a fake sun edge at 1.4 m/s changes `baked_light` by at most 0.02 a frame; a
    jump snaps it in one frame; "no light" keeps it.
11. `mover_feet` rows 0 to 3 hold the 16 casting figures nearest a fake `FigureEyeSource`'s point; with
    20 figures shuffling at the 16th distance, no listed figure's patch or skirt strength changes
    by more than one `feet_fade` step a frame.
12. `area_left` in F0: figures freed in that frame's F6, no `GroundLightSource` call reaches a
    freed chunk; `teardown` leaves no orphan nodes (ADR-0005's count).
13. A fake state with `flinch` &"solid" during a wind-up: the wind-up clip stays the player's
    clip at its elapsed time, and the flinch offset shows in that frame's bone poses; Figures
    keeps no flinch time of its own.
14. With Jolt and the setting on, over a baked test cell, `light_under` from a body's last ground
    hit gives the floor's vertex colour at that point within 1/255; for a part, a gap hit or
    `NOT_LOADED` it returns false; no ray is cast for a figure with a hit kept. Grep: no
    `.connect(`, `animation_finished`, `animation_started`, `TYPE_METHOD` or `AnimationTree` in
    `src/presentation/figures/`.

On a real machine, or by the art director's eye:

15. In the first baked place, a figure at ten points across a wall's shadow within 2/255 of the
    floor under it; no jump over 2/255 a frame walking.
16. A broad caster's darkest point within 0.02 of the wall's baked shadow, never darker.
17. The art director judges the skirt at 0.5 and off from the party's eye at 3.4 and 7.2 m (soft,
    wide, not a round patch); `form_depth` 0.8 against 0; and one shot of a small creature
    standing inside a rank-5 creature's shadow, sunlit.
18. The gorge walk with 16 casting figures: frame cost with the skirt on and off.
19. 24 figures animating: skinning cost with and without the shadow copy, and the copy in step
    with the visible mesh.

## Related

- ADR-0001, ADR-0002 (Decisions 4 to 7, 11, 12; asks row 10), ADR-0004 (Decisions 2, 4, 5, 7),
  ADR-0005, ADR-0006, ADR-0007, ADR-0008; ADR-0010 and ADR-0013 (asked).
- Architecture document § 6.9, § 15 (row ADR-0014), § 17, § 19 rows 7 and 17, the scene tree.
- `design/art/art-bible.md`: "Only movers move the shadows", "Characters and creatures", "Surface
  rules for figures", "Distance: what survives", Section 8.
- `design/gdd/creature-roster-and-threat-reading.md` rules 6, 20, 21;
  `design/gdd/combat-presentation-and-feedback.md` rules 1 to 3, 8 to 10a, 23, 39, 42.
- `prototypes/figure-route-spike/README.md`; probes P1 to P6 of this record, kept under
  `prototypes/adr-probes/adr-0014/`.

## Review record

Written 2026-12-12.

- 2026-12-13, `technical-director`: CONCERNS, 3 blocking, 11 advisory; core decisions stand.
  Revised: acts snap and are sought (P6); the Figures module stated as a departure; interfaces,
  footfalls, snaps, fliers, the corner rule, the 16 with hysteresis, a fallback for each ask.
- 2026-12-13, `technical-director`, confirming look: blocking findings closed; six points folded
  in: the flinch is Creature behaviour's state, laid over the act, and the `FigureLooks` port is
  gone; the light comes from the last ground hit ADR-0010 Decision 9 keeps, no ray of Figures' own
  but at a build or jump with no hit; `Footfall`; `staged`; the flier rule and ADR-0001 (d) agree;
  `kinds` typed.
- 2026-12-13, `technical-director`, closing look: APPROVE. One point folded in: offsets are set
  from the clip's rotation times the offset, never multiplied onto the pose on the skeleton.
- 2026-12-13, ADR-0006's answer: the two roster signals dropped (reserved there; no creature is
  made or removed in play); App wires `area_left` to `Figures._on_area_left` at Boot stage 11.
- 2026-12-13: amended after the architecture review (items B1-6, B1-7, B1-11, S4 TR-feedback-018,
  S4 TR-feedback-024, B2-15, S2 TR-behaviour-022, B3-6).
- 2026-12-13, second pass: ADR-0017's ask (the eye point is `PartyViewSource.shown_pose().origin`
  through App's `FigureEyeSource`; the entrance consequence accepted); ADR-0018's ask (asks met by
  its Decision 11; the diagram's last ground hit read from `BodyGroundView`); `GroundHit` names per
  ADR-0010; `Figures.setup` per ruling 21 (d); Enables and Ordering Note (rulings in
  `docs/architecture/review-rulings-2026-12-13.md`).
- 2026-12-13, the review's re-grade: `extent_of`'s comment names `PictureView.picture_point` as
  the projection and says the box is this frame's; TR-feedback-018 and TR-feedback-024 have rows
  in GDD Requirements Addressed (they were answered but cited only here).
- 2026-12-14, `technical-director`, revision while Proposed: Decision 4's form floor takes the
  ground's `sun_keep` (`ground_keep`), carried by a `face_keep` table beside `face_light`;
  Decision 9's patch keeps `shadow_keep` (Amendment 2026-12-14 (second) at the end).

## Amendment 2026-12-14: figures of hidden pieces and of resting creatures (ADR-0020's ask)

An ask, in force when both this record and ADR-0020 are Accepted.

- A figure whose creature's piece is not drawn this frame (`PieceCuller.is_drawn`) has its picture
  hidden; while its creature is Active or Still and within the sun shadow's reach, its shadow copy
  (Decision 5) keeps casting, so a shadow never vanishes from a street the eye sees.
- A Dormant creature's figure costs nothing a frame: no pose, no lookups, no patch or skirt. Whether
  it is kept built and hidden or freed and rebuilt on waking is this record's choice; if freed, the
  figure is rebuilt before the creature's first think after waking.
- `figures_task` need build figures only for the creatures Active or Still when the place loads,
  if the choice above is to rebuild; the 24 animated and 16 with patch and skirt stay the caps.

## Amendment 2026-12-14 (second): a figure's form floor takes the ground's keep

A revision of this Proposed record, in force when it is Accepted. Written by the technical director
for ADR-0001's ask (Decision 6 revised 2026-12-14, Asks of other records, row ADR-0014) and
place-pipeline story 079 lead ruling 4, under the owner's standing approval. Where the lines above
differ, this amendment governs.

- **Decision 4, the form term.** The sun side's floor is the `sun_keep` of the ground under the
  figure's feet, not the place's `shadow_keep`, so a figure's dark side sits near the baked shade
  around it:
  `a = mix(mix(vec3(1.0), ground_keep, form_depth), vec3(1.0), w)`. In sun the shade side keeps at
  least `mix(1, ground_keep, form_depth)`, never below `ground_keep` while `form_depth` lies in 0 to
  1. The cover term `b` is unchanged: `form_floor_cover` (0.55) is still clamped at load to at least
  `shadow_keep`, because under cover a corner's `sun_keep` falls near black (ADR-0002 amendment
  2026-12-14 (fourth)).
- **Decision 2, where the keep comes from.** Yes to ADR-0001's question: the bake writes
  `face_keep: PackedByteArray` beside `face_light` on every collision chunk, 12 bytes a face in the
  shape's face order, per corner RGBA8 with rgb the corner's `sun_keep` in 1/255 steps (a unused,
  255). `GroundLight.sample` interpolates it with the same barycentric weights as the light,
  `FigureLight` eases it with the light (`figure_light_ease`), and "no light" keeps the last. A
  figure built or jumped with no hit kept, and a flier, takes `shadow_keep`. ADR-0008's
  `ChunkLight` gains `face_keep` (an ask of that record).
- **To the shader**: instance uniform `ground_keep: vec3` beside `baked_light` and `sun_share`
  (3 of the 16 a shader allows), set only when it moved by more than 1/255. It counts against
  `instance_uniform_max`: 24 animated figures add 24.
- **Cost**: 12 bytes a collision face, 2.4 MB for a 200,000-face place, beside `face_light`'s
  same figure; one more interpolation per lookup.
- **Decision 9 is unchanged**: the patch multiplies by `shadow_keep`, darker than the baked shade
  under cover on purpose. Whether it may fall under the art bible's never-black floor of 20 is
  ruled in ADR-0002's amendment 2026-12-14 (fourth): by light, not a clamp, measured again first.
