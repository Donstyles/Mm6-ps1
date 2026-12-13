# ADR-0014: Figures: baked light, shade, shadow and animation on our clocks

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-13

## Last Verified

2026-12-13, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud
container, Linux, no graphics card (Mesa llvmpipe under `xvfb-run` for pictures), no sound card.

- **The figure route spike** (`prototypes/figure-route-spike/README.md`, third to fifth passes,
  and its pictures `shots/50` to `shots/54`): the source of the form, shadow, shadow-tone and
  foot-patch figures below. It is read, not migrated.
- **Probes of this record**, kept under `prototypes/adr-probes/adr-0014/` (the coordinator copies
  them there; they run on a copy of the spike's fifth pass, with its shaders changed only where
  marked `PROBE`):
  - P1, the sun's `light_angular_distance` against the shadow's rim, rendered under
    Compatibility on llvmpipe, measured from above with the fifth pass's own measure.
  - P2, a soft skirt round the mover's sun shadow in the ground shader, the same way.
  - P3, a mover that takes the sun's shadow while its own grown caster is on.
  - P4, `AnimationPlayer` in manual process mode: frozen, slowed, a long step, a looped clip, a
    method key jumped over, the cost of 24 figures of 33 bones, `seek` against `advance`,
    `Skeleton3D.modifier_callback_mode_process` set to manual. Headless.
  - P5, the ground's light read through the ground ray's face under Jolt: whether `face_index`
    is given, whether it names the right face, the cost of 24 rays and lookups, and a walk
    across a sun edge. Headless.
- The 4.7.2 class reference printed by `godot --doctool` was searched for every engine name used:
  `AnimationMixer.callback_mode_process`, `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` (2),
  `AnimationMixer.advance`, `Skeleton3D.modifier_callback_mode_process`,
  `MODIFIER_CALLBACK_MODE_PROCESS_MANUAL` (2), `GeometryInstance3D.set_instance_shader_parameter`,
  `SHADOW_CASTING_SETTING_SHADOWS_ONLY`, `PhysicsDirectSpaceState3D.intersect_ray`, and the
  project setting `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` (default false).
  The printed reference carries no descriptions, so behaviour is from the probes.

Not measured: anything on a real graphics card (skinning cost, the skirt's cost, the shadow
caster's cost, the look at 540 lines on a monitor); the figure's light in a real baked place; a
skirt judged by the art director; Jolt's memory for face indices; GPU skinning under
Compatibility (from memory, not verified: Compatibility skins on the GPU).

## Decision Makers

The coordinating agent (technical director's seat) and this record's author (an architecture
agent). The owner has delegated design and technical decisions to the agents and may overrule any
of them. Reviews are listed in the Review record. The coordinator's ruling taken here: moving
figures are softly shaded at a mild strength, held as data.

## Summary

A figure (a creature, a townsperson) takes the place's baked light from the ground under its
feet: the bake writes each collision face's corner light, the figure's ground ray names the face,
and the light is interpolated there and eased over `figure_light_ease`; a see-through fight card
takes the light of the figure it springs from, or one ground lookup where it is made. The figure
is drawn by `spatial_char_mover` with a soft form term from the sun's own direction (strength
`form_depth`, 0.8, which measured the shade side at 0.60 of flat), never darker than the place's
shadow tone, and takes no shadow, its own or another's. Its sun shadow is cast by a shadow-only
copy of its skinned mesh grown outward per kind, made at load, and widened at its rim by a soft
skirt in the ground shader; under cover a foot patch sized from its feet stands in for it and
darkens the bake and the moving lights alike. Its animation is an `AnimationPlayer` in manual
mode, stepped in `f6_present` from the world clock: act poses are sought to the act's own elapsed
game time, loops advanced by the world step, walks by the distance walked; no track ever calls a
method or announces anything. The artist's per-kind numbers (shadow growth, skirt, foot bones and
patch, form strength) are data; the model and texture rules are the importer's checks.

## Engine Compatibility

| Field | Value |
|---|---|
| **Engine** | Godot 4.7.2 (pinned; installed 4.7.2 in the container, `VERSION.md`) |
| **Domain** | Rendering, animation, physics queries |
| **Knowledge Risk** | HIGH (`VERSION.md`: 4.5 to 4.7 are past the model's knowledge; `modules/animation.md` and `modules/rendering.md` name no change to the APIs used here) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/animation.md` (AnimationMixer is the base of AnimationPlayer and AnimationTree since 4.3; `bone_pose_updated` renamed `skeleton_updated`), `modules/rendering.md`, the 4.7.2 `--doctool` reference |
| **Post-Cutoff APIs Used** | `AnimationMixer.callback_mode_process` = `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL` and `advance()` (P4, and ADR-0004's P2); `Skeleton3D.modifier_callback_mode_process` = `MODIFIER_CALLBACK_MODE_PROCESS_MANUAL` (P4: settable; no modifier is used yet); Jolt's `enable_ray_cast_face_index` (P5) |
| **Deprecated APIs Avoided** | `AnimationPlayer.playback_process_mode` and `method_call_mode` (pre-4.3 names; `callback_mode_process` and `callback_mode_method` are used); `bone_pose_updated` |
| **Verification Required** | Validation Criteria 13 to 17 on a real machine; P4 and P5 again on every engine upgrade |

## ADR Dependencies

| Field | Value |
|---|---|
| **Depends On** | ADR-0001 (How places are made; Proposed): the bake, `s` and the baked light per vertex, collision chunks, the manifest's `shadow_keep`. ADR-0002 (The rendering path; Proposed): the shared light function, the mover shader, the shade patch and `mover_feet`, the haze colour by room, `instance_uniform_max`, the sun's shadow look. ADR-0004 (Frame order, modes and clocks; Proposed): `f6_present`, the world and stage clocks, `max_world_step`, engine time held to our clocks |
| **Also builds on** | ADR-0005 (State and dependency injection; Proposed): `setup` before `add_child`, nested nodes display only. ADR-0006 (Event architecture; Proposed): presentation only reads. ADR-0007 (Data, configuration and text; Proposed): knobs files and tables. ADR-0008 (Scene management and area loading; Proposed): the `Figures` node, creatures made by a task after the place, the warm-up |
| **Enables** | The figure's stories (mover shader, shadow caster, foot patch, animation driver); Combat presentation's see-through cards; ADR-0013's figure budget rows |
| **Blocks** | No story before Milestone 3. The first creature story waits on this record and on ADR-0002's and ADR-0001's answers to the asks below |
| **Ordering Note** | ADR-0010 (collision, bodies and navigation; written beside this record, Proposed) and ADR-0013 (budgets; not written): what this record needs of them is an ask, not a dependency |

## Context

### Problem Statement

ADR-0002 left row 10 of its asks open: how a figure and a see-through fight card get their baked
light (a grid of light samples, or the light of the nearest ground), and whether a figure takes
other movers' shadows. ADR-0004 moved out the question of how figure animation runs on our clocks
(`AnimationPlayer` in manual mode, architecture § 6.9). The figure route spike then built one real
creature five times, and left four questions open: how to widen the shadow's soft rim cheaply,
what the foot patch darkens under the party's light, what sets the mover's shadow tone, and the
look of form shade. A programmer must be able to write the figure's shader, shadow, foot patch and
animation driver from this record, and an artist must know what a figure's model and texture
carry.

### Current State

No game code exists. The spike (`prototypes/figure-route-spike/`) measured, for the Needlejaw
(584 triangles, 33 bones, a 128 px sheet of 14 tones):

- Form: the sun's wrapped diffuse mixed with a soft term from above by the place's sun share
  under the feet (A+B, wrap 0). Shade side at 0.603 of flat with `form_depth` 0.8 and 0.468 with
  1.0, from across the sun (pass 4, `41`); head-on, head and back 0.85 (B) and 0.81 (C) (pass 5).
- Shadow: a shadow-only copy grown 7 cm along its skinned normals, the visible mesh casting
  nothing; with the place's `shadow_keep` at 0.12 green the darkest point is 0.262 of the sunlit
  ground, against the wall's baked 0.256; core 0.45 m2, rim 0.20 m2 (pass 5).
- Foot patch: sized from the four toe bones (toes at 0.45 of the ellipse, at least 0.3 by
  0.22 m), darkening the dynamic light's share too (`PATCH_DYN`): darkest 0.327 under the party's
  light; the eye barely finds it in `53`.
- Moving lights: a spell 0.9 m off the flank adds +25.4 in 255 to the figure, the party's light
  at 3.2 m +20.6 (pass 3); the floor takes them once its sheets are wound right (pass 4, `44`).

The art director's verdict on the fourth pass (section F) set six requirements before production
figures; they are answered one by one in Decision 12.

### Constraints

- The world's light is baked and the place owns it (art bible, Section 2): no state may change a
  place's baked light or shadow tone; a moving light adds while it lasts.
- Only movers move shadows; a mover's shadow is its true shape with a wide soft edge, never a
  round patch, in the region's shadow tone (art bible, Section 2, owner's ruling "Mushy wide
  shadows sounds better"). Spell and torch light cast no shadow but light the world and figures
  (owner's ruling, ADR-0002 Decision 4).
- The owner disliked "a vague comic like feel": no bands, no rims, no painted light on figures.
- Compatibility renderer, display values, the shared light function, at most 255 instances with
  instance uniforms on the measured driver (`instance_uniform_max` 200), 16 instance uniforms a
  shader (ADR-0002).
- No engine time: animation advances only by a step the game hands it (ADR-0004 Decision 7).
- Presentation only reads (ADR-0006); nested nodes are display only (ADR-0005).

### Requirements

- A figure's light agrees with the ground it stands on, and does not pop when it walks from sun
  into shade.
- A figure reads as one body lit by the same light as the world, at a mild strength.
- The sun shadow seats the figure, matches the place's baked shadow and is never darker.
- Under cover, a figure does not float, under the bake and under a moving light.
- A stopped world freezes every pose; a slowed world slows it; the game's timing never comes
  from an animation.
- Per-kind numbers are data; the asset rules are checks the importer runs.

## Decision

### Decision 1: a figure's baked light is the light of the ground under its feet

- **The bake writes the light of each ground face's corners.** For every collision chunk
  (ADR-0001 `CellChunk`) the bake writes `face_light: PackedByteArray`, 12 bytes a face, in the
  shape's face order: for each of the face's three corners, RGBA8, rgb the baked light (the value
  written to the vertex colour of grounded surfaces, 0 to 1) and a the baked share of sun `s`. It
  computes them at the collision face's own corners with the same light function that lights the
  visible vertices, so where the two meshes share corners they agree exactly. Collision faces are
  cut by the same `sun_share_edge` rule as grounded triangles (an ask of ADR-0001), so the
  figure's light changes over the same distance as the floor's.
- **The figure reads it through its own ground ray.** A figure already casts a ground ray as it
  walks (architecture § 17, creature ground probes). That ray, with Jolt's
  `enable_ray_cast_face_index` on, returns `face_index` (P5: given, and naming the face that holds
  the hit in 1,000 of 1,000 rays; with the setting off it is -1). The figure takes the chunk's
  `face_light` at that face and interpolates the three corners by the hit's barycentric weights.
  It costs no extra ray: P5 timed 24 rays at 0.037 ms a frame and 24 rays with lookup at
  0.052 ms, so the lookup is about 0.015 ms for 24 figures on the container's processor.
- **It is eased.** The figure's shown light moves toward the sample with
  `shown += (sample - shown) * (1 - exp(-world_step / figure_light_ease))`, `figure_light_ease`
  0.15 s (knobs). Across a sun edge the sample itself is continuous: P5's walk at 1.4 m/s across
  an edge cut at 0.5 m took the light from 0.42 to 0.14 over 0.49 m (0.35 s), at most 0.013 a
  frame, with no step. The ease covers what the interpolation cannot: a step from a bridge down to
  the floor below, a teleport, a figure made on the spot. A stopped world (step 0) holds the light
  with the pose.
- **When it is read.** Only when the figure's ground ray runs (it moved this frame) or when it is
  made. A figure standing still keeps its light. A figure whose ray hits nothing (over a drop, a
  flier, a cell not loaded) keeps its last light; a figure made with no hit takes the light at the
  nearest ground below within `figure_light_reach` (8 m) or, failing that, the place's shade
  value from the manifest (`shade_light`, an ask of ADR-0001).
- **What reaches the shader**: two instance uniforms beside ADR-0002's `haze_colour`,
  `baked_light: vec3` (the eased rgb) and `sun_share: float` (the eased `s`, which the form term
  uses). One instance with three instance uniforms, so the figure still counts once against
  `instance_uniform_max`, and 3 of the 16 a shader may declare. The game writes each only when it
  changed by more than one step in 255 (ADR-0002's rule for `haze_colour`).
- **A large figure takes one sample, at its centre of standing**, not at each foot: the whole
  body is lit alike. A road-barring creature half in a wall's shadow is lit as its centre stands.
  This is the accepted price of a figure that takes no shadow (Decision 5).
- **Why not a grid.** A grid per cell at 0.5 m is 64 KiB a floor level of a 64 m cell in RGBA8,
  needs a height test to pick the level under a bridge, and still interpolates between samples
  that are not the floor's own vertices. The face's corners are the floor's own light, the ray is
  already paid for, and the table is 12 bytes a face (0.38 MiB for 32,768 faces, P5). The grid is
  the fallback (Risks).

### Decision 2: the see-through fight card takes the figure's light, or one ground lookup

A see-through card (dust, smoke, spray; ADR-0002 Decision 5's `spatial_fx_card_mix`) is made with
its light and keeps it for its life (`fx_fade_out` 0.12 s): the struck figure's shown
`baked_light` and `haze_colour` when it springs from a figure; otherwise one ground lookup at the
point where it is made (`GroundLight.at_point`, one down ray of `figure_light_reach`). It takes no
`sun_share` (it has no form term) and casts no shadow (ADR-0002 Decision 6). Its baked light is an
ordinary material value of a duplicated material past `instance_uniform_max`, as `haze_colour` is.
The card's lighting by moving lights is ADR-0002's, unchanged. This answers the card half of
ADR-0002's row 10 with the same light as the figure.

### Decision 3: the mover shader shades softly, never darker than the shadow tone

`spatial_char_mover` is ADR-0002's mover shader (grounded, `NO_PATCH`, `v_sun` 0, baked light
handed in) with the form term added in the sun's call of the light function:

```glsl
// sun's call, mover only (MOVER_FORM): v_sun is 0, so no cut and no patch
DIFFUSE_LIGHT += v_base + v_lit * form_term(NORMAL, LIGHT);

vec3 form_term(vec3 n_view, vec3 l_view) {
    float w  = clamp(dot(n_view, l_view), 0.0, 1.0);                       // wrap 0
    vec3  a  = mix(mix(vec3(1.0), shadow_keep, form_depth), vec3(1.0), w); // from the sun
    vec3  b  = mix(form_floor_cover, vec3(1.0), 0.5 + 0.5 * v_up);          // from above
    return mix(b, a, sun_share);
}
```

- `v_up` is the world normal's height, written in `fragment()`. The haze share `v_base` is never
  touched, so the form fades with the haze as a shadow does. No highlight, rim, band or ramp
  texture: a smooth cosine (the owner's "comic" ruling).
- **Strength is data.** `form_depth` lives in the figure kind's row (Decision 11), first value
  0.8 from the knobs file. At 0.8 the shade side measured 0.603 of flat (the prototype's "0.60",
  the art director's pick); at 0 the figure is flat, the same code. The coordinator's words "flat
  is the same code at 1.0" name the shade side's kept share: 1.0 kept is `form_depth` 0. A change
  is one number in JSON, read at Boot.
- **Never darker than the ground shadow** (requirement 4) holds by construction in sun: the shade
  side keeps at least `mix(1, shadow_keep, form_depth)` of the place's light, and `form_depth` is
  checked to lie in 0 to 1, so it never falls below `shadow_keep`, the tone a mover's full shadow
  leaves on the ground. Under cover the floor is `form_floor_cover` (0.55, knobs), which the
  loader clamps to at least `shadow_keep` per channel.
- `sun_share` comes from Decision 1; the sun's direction reaches the shader as the engine's
  `LIGHT` (ADR-0002 Decision 4 points the sun as the bake's sun pointed).
- Moving lights light the figure per pixel with `max(dot(NORMAL, LIGHT), 0)` on `v_tex`, as on the
  ground (ADR-0002 Decision 7): wrapping their facing gave +29.2 against +25.4 and is not done
  (spike, pass 3).

### Decision 4: the sun shadow is cast by a grown, shadow-only copy made at load

- The visible `MeshInstance3D` has `cast_shadow = SHADOW_CASTING_SETTING_OFF`. A second
  `MeshInstance3D` shares its mesh and skin (the same `skeleton` path), has
  `cast_shadow = SHADOW_CASTING_SETTING_SHADOWS_ONLY` and the kind's `spatial_char_shadow`
  material, whose vertex function pushes every vertex out along its skinned normal by
  `shadow_grow` metres (`VERTEX += NORMAL * shadow_grow`; unshaded, no texture read).
- It is made by the figure's own `setup` at load, never by hand and never by the importer as a
  second mesh: the copy is a node, not an asset.
- `shadow_grow` is per kind (Decision 11): 0.07 m for the Needlejaw, about a tenth of its trunk's
  width; the spike measured core 0.36 m2 at 0, 0.45 m2 at 0.07 and 0.51 m2 at 0.13 under the same
  shadow tone (pass 4). The soft edge then grows out from a fatter outline instead of eating a
  thin body's core, so the edge is never narrower than the engine's (requirement 2).
- It holds no instance uniform, so it does not count against `instance_uniform_max`. It casts
  only while the figure casts (ADR-0002 Decision 6: every creature and townsperson; R80's
  `shadow_min` judges shots, not figures).
- Cost (spike, pass 4): one more skinned instance per figure; the shadow pass draws the grown copy
  in place of the visible one, so no extra draw in either pass. The engine's skinning cost for the
  second instance on a real card is not measured.

### Decision 5: a figure takes no shadow, its own or another mover's

Measured (P3): the figure taking the sun's shadow in its shader, with its own grown caster on,
fell from a mean of 50.0 to 32.4 in 255 (5th percentile 31.6 to 22.3), because the grown shell
encloses the body and shadows all of it. Taking only other movers' shadows is not possible: there
is one sun shadow map, and the shader cannot tell which caster darkened a pixel. And
taking the bake's shadow is already done through `baked_light`. So no figure takes any engine
shadow: `v_sun` stays 0. A figure walking through another's shadow is lit as before; at middle
distance a creature's shadow on another creature is a few pixels of a soft edge and is not missed
by any rule. This answers the second half of ADR-0002's row 10.

### Decision 6: the shadow tone is derived by the bake (an ask of ADR-0002 and ADR-0001)

A mover's full shadow and the place's baked shadow are the same missing sun. The spike had to set
`shadow_keep` to 0.12 green to put a broad caster's darkest point at 0.262 against the wall's
baked 0.256 (0.10 gave 0.227, darker than the wall; 0.32, ADR-0002's example, gave 0.553, twice
too pale). So this record asks that `shadow_keep` be written by the bake, per channel c:

```
shadow_keep[c] = ceil_0.01( median over open, sunlit, grounded vertices v (s_v = 1) of
                 to_light(min(t_v[c] * b0_v[c] * 2, 1)) / to_light(min(t_v[c] * b_v[c] * 2, 1)) )
```

`b_v` is the baked light written at v, `b0_v` the same bake at v with the sun's direct share
removed (the light v would have in full shade), `t_v` the mean colour of v's tile texture, and
`to_light` ADR-0002's conversion. Rounding up to the next 0.01 keeps the mover's shadow never
darker than the baked one (requirement 1). Worked check, not run: with the stand-in bake's 0.42
in sun and 0.14 in shade and a cobble mean taken as 0.45 (assumed), the formula gives 0.123
green, against the 0.115 to 0.12 the spike matched by measure. ADR-0002's 0.30 to 0.36 suits a
place whose bake keeps about 0.55 of the display value in shade. How the bake stores `b0` is
ADR-0001's; ADR-0002 keeps `shadow_keep` as a manifest figure and replaces its example.

### Decision 7: the shadow's rim is widened by a soft skirt in the ground shader

The owner asked for mushy and wide; the spike's rim is 0.20 m2 round a 0.45 m2 core. Two means
were probed under Compatibility (P1, P2), the Needlejaw in its fight pose, look C, shadow tone
0.12, grown 0.07 m, measured from above with the fifth pass's measure:

| Means | Darkest | Core | Rim (under 0.9, beyond the core) | Extent |
|---|---|---|---|---|
| Look C, nothing added (pass 5) | 0.262 | 0.45 m2 | 0.20 m2 | 1.10 by 2.19 m |
| P1, `light_angular_distance` 1 degree | 0.262 | 0.45 | 0.20 | 1.09 by 2.18 |
| P1, 2 degrees | 0.262 | 0.44 | 0.21 | 1.10 by 2.18 |
| P1, 5 degrees | 0.262 | 0.43 | 0.24 | 1.10 by 2.19 |
| **P2, skirt 1.0 x along, 1.3 x across, strength 0.5 (picked)** | **0.262** | **0.45** | **0.98** | **1.48 by 2.19** |
| P2, skirt 1.15, 1.6, 0.5 | 0.262 | 0.45 | 1.59 | 1.83 by 2.22 |
| P2, skirt 1.15, 1.6, 0.7 | 0.262 | 0.45 | 2.01 | 1.98 by 2.30 |
| Look D (1024, soft low; pass 5) | 0.262 | 0.42 | 0.26 | not measured |

- **The sun's angular distance does nothing worth having under Compatibility here**: 0.20 to
  0.24 m2 at 5 degrees. ADR-0002 Decision 11 says it is the one setting that widens the edge; in
  this scene it barely does (an ask of ADR-0002 to say so). A second blurred shadow pass does not
  exist under Compatibility (from memory, not verified) and was not tried. Look D or E widens the
  edge only by coarsening the map, and costs shape and crawl (ADR-0002 Decision 11).
- **The skirt.** In the sun's call of the ground's light function, the cut becomes
  `cut = max(v_sun * (1 - ATTENUATION), v_sun * v_skirt)`, where `v_skirt` is the strongest over
  the casting figures of a soft ellipse on the ground: centred where the caster's box projects
  along the sun onto the ground under the feet, laid along the projection's longer axis, its half
  sizes the projection's times `skirt_along` and `skirt_across`, full inside 0.3 of the ellipse
  and gone at its edge (`1 - smoothstep(0.3, 1.0, r)`), faded by height like the patch, times
  `skirt_strength`. It darkens only where the bake found sun (`v_sun`), so it never shows in
  shade, and only up to `skirt_strength` of the full shadow, so the engine's true-shaped shadow
  stays the core and the darkest point is unchanged (0.262 in every row). The engine shadow keeps
  the shape; the skirt softens the ground round it.
- **Picked**: along 1.0, across 1.3, strength 0.5 (rim 0.98 m2, five times the spike's). Per kind
  in data (Decision 11); `skirt_strength` 0 turns it off for a kind, and the render knob
  `shadow_skirt` (true) turns it off everywhere.
- **What the eye sees.** From above the widening is gentle and soft; from the party's eye at
  3.4 m it is not plainly seen (P2's picture). A large, faint halo is exactly the "round patch"
  the owner ruled out if it is pushed: strength above 0.5 or across above 1.6 is not shipped
  without the art director's look (Validation Criterion 15).
- **Its data**: the skirt rides in `mover_feet`, which grows from 16 by 2 to 16 by 4 texels
  (rows 2 and 3: skirt centre x, y, z and strength; axis x, z and the two half sizes). An ask of
  ADR-0002 (Key Interfaces, the shade patch).
- **Cost**: two more texel reads per casting figure per grounded pixel, read only where `v_sun`
  is above 0 (a branch on a varying). Not measured on a real card; llvmpipe frame times moved
  within their noise (24.7 to 28.8 ms with and without), which proves nothing.

### Decision 8: the foot patch is sized from the feet and darkens the moving lights too

- **Size and place** (requirement 5): each figure kind names its foot bones (four for a beast,
  two for a biped) and the patch's minimum half sizes; after the pose is set each frame the
  figure centres the patch on the feet and sizes it so every foot sits at `patch_foot_at` (0.45)
  of the ellipse, at least `patch_min_along` by `patch_min_across` (0.3 by 0.22 m for the
  Needlejaw). Fight pose: 0.63 by 0.56 m, all four feet inside, darkest 0.327 (spike, pass 5).
- **Never in sun**: the patch is multiplied by `(1 - s)` (ADR-0002 Decision 7, unchanged).
- **What it multiplies** (the spike's open question b): the patch darkens the baked share and
  every moving light's share alike, `* mix(1, shadow_keep, v_patch)` on both terms of the light
  function (the spike's `PATCH_DYN`). Without it, under cover with only the party's light, the
  patch darkens almost nothing, because nearly all the light there is the torch's. A body standing
  on the floor does keep the floor under it from the torch and the bounce alike, so one rule for
  both is right. An ask of ADR-0002 (its light function's dynamic-light line).
- **How dark**: `patch_strength` per kind, first value 0.85 (ADR-0002's). It is faint by eye
  against a bright torch floor (`53`); 1.0 is the most it may be, which takes it to the place's
  shadow tone and never past it.
- **Written** into `mover_feet` rows 0 and 1 (ADR-0002's layout) for the 16 casting figures
  nearest the eye, by the Figures step in `f6_present` after the poses (Decision 9), so the patch
  follows this frame's feet.

### Decision 9: animation runs on our clocks, stepped in `f6_present`

- **One `AnimationPlayer` per figure**, `callback_mode_process = ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`,
  `callback_mode_method = ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE`, made by the figure's
  `setup` before `add_child`. No `AnimationTree`: the poses are few and a crossfade is
  `play(clip, blend)`. `Skeleton3D.modifier_callback_mode_process` is set to manual
  (`MODIFIER_CALLBACK_MODE_PROCESS_MANUAL`, P4: settable) so that no modifier added later runs
  on engine time.
- **Stepped by the Figures module's step in `f6_present`** (ADR-0004 Decision 2: a presentation
  step), which reads each figure's game state and never writes it (ADR-0006). A figure in the
  world takes the world clock; a staged performer takes the stage clock (`f4_stage`'s figures,
  ADR-0004). Nothing advances a player anywhere else.
- **Three ways a pose is chosen**, all from game time:
  - *An act* (a wind-up, a lock, a release, a recovery, a flinch, a death): the clip of the act's
    look family, **sought** to the act's own elapsed world time read from the creature's state,
    `seek(elapsed, true)`. So the lock pose shows in exactly the frame the game's lock begins,
    and a long frame shows the pose of that moment. P4: seeking 24 figures cost 0.078 ms a frame,
    and `seek(0.425)` gives the same pose as 25 advances of 0.017 s.
  - *A loop* (idle, breathing, a guard stance): `advance(world_step * rate)`, `rate` 1 unless the
    kind's row says otherwise.
  - *A walk*: `advance(distance_walked_this_frame / stride * clip_length)`, so feet do not slide
    and a stopped world (distance 0) holds the stride.
- **What P4 measured**: a manual player did not move over 30 engine frames; `advance(0)` 30
  times held the pose exactly; 60 advances of 0.25/60 s took the clip to 0.2500 s (a slowed
  world slows it); `advance(1.0)` moved 1.0 s and `advance(0.1)` (ADR-0004's `max_world_step`)
  0.1 s; a looped 1.0 s clip given 2.35 s stood at 0.35 s; a crossfade with `play(clip, 0.1)`
  under manual advance works.
- **No track calls anything or announces anything.** Figure clips hold only rotation, position,
  scale and blend-shape tracks. A method key jumped over by `advance(1.0)` fired, but in the
  default deferred mode only after the frame, outside the phase order (P4); in immediate mode it
  fired inside `advance`. Either would let a picture time the game. So: the importer refuses a
  clip with a method, audio, animation or value track that is not a bone or blend shape, and no
  code connects `animation_finished` or `animation_started`. Every hit, sound and announcement
  comes from game time in the owning system (Creature behaviour's timers, Combat presentation's
  rules). A long frame cannot skip an event the game needs, because no event lives in a track.
- **A pose is never dropped** (Combat presentation rule 8): no budget skips a figure's pose. What
  may be cut under load is the walk's and idle's update rate for figures beyond `anim_full_range`
  (24 m, knobs), which then advance every second frame by twice the step: a cut taken only if
  ADR-0013's measurement asks for it, off at first (`anim_far_halve` false).
- **Cost** (P4, the container's processor, headless, no skinning): 24 figures of 33 bones
  advanced cost 0.25 ms a frame (worst 0.37 ms in 600 frames, one outlier of 2.0 ms); seeking
  0.078 ms. The skinning of the meshes is the renderer's and is not measured here.

### Decision 10: the asset rules for a figure

The importer (the asset pipeline's import step) refuses a figure that breaks one, with the rule's
name:

- **One mesh, one skin, one `Skeleton3D`**; triangles within the art bible's Section 8 budget for
  its archetype; at most `figure_bones_max` bones (48; the Needlejaw has 33) and at most 4 bone
  weights a vertex (the engine's default format; the 8-weight flag is not used).
- **Smooth normals** on every vertex, unwelded only along a hard crease the artist means; the form
  term and the moving lights read them, and the shadow growth pushes along them, so a split
  normal tears the grown caster open.
- **The foot bones named** in the kind's row exist (two or four), and so do the clips the kind's
  looks name.
- **No shadow mesh, no second skin, no level-of-detail mesh** is authored: the shadow copy is made
  at load (Decision 4), and distance is the haze's (art bible, "Distance: what survives").
- **The texture: one ramp family per skin**, at most 16 tones, no painted light (art bible,
  "Surface rules for figures"). **No neutral pale field** (requirement 3): every field whose
  value is above 0.55 carries the skin's ramp hue at a chroma of at least `ramp_pale_chroma_min`
  (0.06 in the importer's knobs, a starting figure, not measured), so that a warm light warms it
  within its family instead of turning a white field tan; the one exception is the attacking
  part's accent (teeth, a blade), which the kind's row names. The importer measures each tone's
  chroma from the sheet and lists the tones it refused.
- **Clips**: bone and blend-shape tracks only (Decision 9).

### Decision 11: what an artist or designer tunes, and where

A table and a knobs file of the Figures module, in ADR-0007's forms, checked by its `Schema` at
Boot. What is structural (the form term's shape, the skirt's shape, the grown caster, the face
light, the manual player) is fixed here.

`assets/data/figures/figures_kinds.json`, one row a figure kind (a creature's kind names its
figure kind; townsfolk likewise):

| Field | Kind, range | First value (Needlejaw) | Meaning |
|---|---|---|---|
| `id` | string | `crea_needlejaw_a` | The model's file stem |
| `shadow_grow` | float, 0 to 0.2 m | 0.07 | Decision 4 |
| `skirt_along`, `skirt_across` | float, 0.8 to 1.6 | 1.0, 1.3 | Decision 7 |
| `skirt_strength` | float, 0 to 0.7 | 0.5 | Decision 7; 0 off |
| `feet` | list of 2 or 4 bone names | `frontToe.L`, `frontToe.R`, `rearToe.L`, `rearToe.R` | Decision 8 |
| `patch_min_along`, `patch_min_across` | float, 0.1 to 3 m | 0.3, 0.22 | Decision 8 |
| `patch_strength` | float, 0 to 1 | 0.85 | Decision 8 |
| `form_depth` | float, 0 to 1, or absent | absent (takes the knob) | Decision 3; 0 is flat |
| `accent_tones` | list of tone indices | the teeth's | Decision 10's one exception |
| `stride` | float, 0.1 to 5 m | from the walk clip | Decision 9 |

`assets/data/figures/figures_knobs.json`: `form_depth` 0.8 (0 to 1), `form_floor_cover` 0.55 (at
least `shadow_keep`, to 1), `figure_light_ease` 0.15 s (0 to 1), `figure_light_reach` 8 m (1 to
32), `patch_foot_at` 0.45 (0.3 to 0.9), `anim_full_range` 24 m, `anim_far_halve` false,
`figure_bones_max` 48 (importer), `ramp_pale_chroma_min` 0.06 (importer). The render knob
`shadow_skirt` (true) is ADR-0002's render data (an ask).

### Decision 12: the art director's six requirements, one by one

| # | Requirement (section F of the fourth-pass verdict) | How it is met or answered |
|---|---|---|
| 1 | A mover's shadow matches the place's baked shadow on the same ground and is never darker | Decision 6: the bake derives `shadow_keep` from its own shade over sun, rounded up; the spike's match (0.262 against 0.256) is the measured case. An ask of ADR-0002 and ADR-0001 |
| 2 | A shadow-only grown caster, growth set per figure, the soft edge no narrower than the prototype's | Decision 4 (made at load, `shadow_grow` per kind) and Decision 7 (the skirt widens the rim from 0.20 to 0.98 m2, the darkest point unchanged) |
| 3 | One ramp family per skin, no neutral pale field | Decision 10: an importer check on the sheet's tones; the accent is the one named exception |
| 4 | Form shade never darker than the ground shadow; strength 0.60 | Decision 3: floored at `shadow_keep` by construction; `form_depth` 0.8 is the measured 0.60; data, flat at 0 |
| 5 | A foot patch under cover that takes in all feet, sized per figure, never where the sun's shadow falls | Decision 8: sized from the named foot bones each frame, `(1 - s)` keeps it out of sun |
| 6 | Spell and party light cast no shadow but light the floor and the figure | ADR-0002 Decision 4 (no shadow), its light function on ground and figure (+25.4 and +20.6 on the figure, the floor's pool in `44`), and ADR-0001's winding and normals; Decision 8 makes the patch darken that light too |

### What this record asks of other records

| Record | Ask |
|---|---|
| ADR-0001 | (a) Write `face_light` (RGBA8 per corner: baked light, `s`; 12 bytes a face, in shape order) on every `CellChunk`, from the same light function as the vertices. (b) Cut ground collision faces by the `sun_share_edge` rule like grounded triangles. (c) Write `shadow_keep` by Decision 6's formula, and keep the shade-only light `b0` the formula needs. (d) Write the place's `shade_light` (median baked light of open ground in full shade) in the manifest, for a figure made with no ground under it. Its own asks row 10 ("what a figure is lit by") is met here |
| ADR-0002 | (a) Row 10 of its asks of ADR-0001: answered by Decisions 1, 2 and 5. (b) Decision 5's `spatial_char_mover` row: the form term, instance uniforms `baked_light` and `sun_share`; a new row for `spatial_char_shadow` (shadow-only, grown, unshaded). (c) Decision 7: `shadow_keep` derived by the bake (Decision 6), its 0.30 to 0.36 example replaced; the dynamic-light line darkened by the patch too (Decision 8); the skirt term in the sun's call (Decision 7); `mover_feet` 16 by 4; the patch's radii and strength per figure from this record's table. (d) Decision 11: under Compatibility `light_angular_distance` widened the rim only from 0.20 to 0.24 m2 at 5 degrees (P1). (e) Render data: `shadow_skirt` (true). (f) The warm-up compiles `spatial_char_mover` and `spatial_char_shadow` for each kind in the place |
| ADR-0010 (Proposed, written beside this record) | The ground ray a figure casts returns `face_index` and the chunk it hit; `physics/jolt_physics_3d/queries/enable_ray_cast_face_index` is true in `project.godot`; Jolt's memory for it is measured on the largest place |
| ADR-0013 (not written) | Budget rows: figure animation (0.25 ms for 24 figures of 33 bones, P4); the skirt's and patch's texel reads; the shadow copy's skinning; `figure_bones_max` |
| ADR-0008 | None new: figures are made by the creature task after the place and freed with it, under the `Figures` node; the warm-up after them covers their materials |

### Architecture Diagram

```
bake (ADR-0001)                       place loaded (ADR-0008)
  vertex: baked light, s, haze          CellChunk.face_light (12 B a face)
  manifest: shadow_keep (Decision 6)    manifest: shadow_keep, shade_light
                     \                         |
                      v                        v
w4_bodies: creature walks -> ground ray (face_index, chunk) ----+
                                                                |
f6_present: Figures.present(clocks)                             |
  for each figure:                                              v
    pose:  act -> seek(elapsed) | loop -> advance(world_step) | walk -> advance(dist)
    light: GroundLight.sample(chunk, face, point) -> FigureLight.reach(world_step)
           -> instance uniforms baked_light, sun_share, haze_colour (changed > 1/255)
    feet:  foot bones -> patch ellipse; caster box -> skirt ellipse
  MoverFeet.write(16 nearest casting figures) -> global sampler mover_feet (16 x 4)

draw: visible mesh  spatial_char_mover  (form term, no shadow taken, casts none)
      shadow copy   spatial_char_shadow (grown, SHADOWS_ONLY)
      ground        shared light function: engine cut, skirt (s > 0), patch (1 - s)
```

### Key Interfaces

```gdscript
# src/presentation/figures/figure_kind.gd
## One row of figures_kinds.json, sealed after Boot (ADR-0007). Read only.
class_name FigureKind
extends RefCounted
var id: StringName
var shadow_grow: float
var skirt_along: float
var skirt_across: float
var skirt_strength: float
var feet: Array[StringName]
var patch_min_along: float
var patch_min_across: float
var patch_strength: float
var form_depth: float          ## The knob's value when the row leaves it out.
var accent_tones: Array[int]
var stride: float

# src/presentation/figures/ground_light.gd
## The ground's baked light under a point, from a chunk's corner table (Decision 1).
class_name GroundLight
extends RefCounted
## faces: the chunk shape's faces (3 corners a face); face_light: 12 bytes a face.
## Returns rgb the baked light and a the sun share, interpolated at `point` on face `face`.
## A face index out of range returns Color(-1, -1, -1, -1) and logs one fault.
static func sample(faces: PackedVector3Array, face_light: PackedByteArray, face: int,
        point: Vector3) -> Color

# src/presentation/figures/figure_light.gd
## The light a figure shows, eased toward its samples on the world clock (Decision 1).
class_name FigureLight
extends RefCounted
func _init(ease_s: float, start: Color) -> void
## Moves toward `sample` by 1 - exp(-step / ease_s); step 0 changes nothing. Returns the shown light.
func reach(sample: Color, step: float) -> Color
## True when the shown light moved by more than 1/255 in any channel since the last write.
func needs_write() -> bool

# src/presentation/figures/figure_animator.gd
## Drives one manual AnimationPlayer from game time (Decision 9). Holds no clock.
class_name FigureAnimator
extends RefCounted
func _init(player: AnimationPlayer, kind: FigureKind) -> void
## An act's pose: its clip sought to the act's elapsed world time. `blend` on a clip change.
func show_act(clip: StringName, elapsed: float, blend: float) -> void
## A loop: advanced by step * rate.
func show_loop(clip: StringName, step: float, rate: float, blend: float) -> void
## A walk: advanced by the distance walked this frame over the kind's stride.
func show_walk(clip: StringName, distance: float, blend: float) -> void

# src/presentation/figures/figure.gd
## A figure's root: visible mesh, shadow copy, player. Made with setup() before add_child (ADR-0005).
class_name Figure
extends Node3D
## Builds the shadow copy and the player from `model` (an instantiated, imported scene).
func setup(kind: FigureKind, model: Node3D, mover_material: ShaderMaterial,
        shadow_material: ShaderMaterial, light: FigureLight) -> void
## Sets the instance uniforms that changed (baked_light, sun_share, haze_colour).
func show_light(shown: Color, haze: Color) -> void
## The foot patch for mover_feet rows 0 and 1, from this frame's foot bones (Decision 8).
func foot_patch(foot_at: float) -> FeetPatch
## The skirt for rows 2 and 3, from the shadow copy's box projected along `to_sun` (Decision 7).
func skirt(to_sun: Vector3) -> FeetSkirt

# src/presentation/figures/figures.gd
## The Figures module: owns every figure; its one step runs in f6_present and only reads game state.
class_name Figures
extends Node3D
func setup(kinds: Dictionary, knobs: FiguresKnobs, ground: GroundLightSource,
        mover_feet: MoverFeet, logger: Log) -> void
## The f6_present step: poses, light, patches and skirts for every figure (Decisions 1, 8, 9).
func present(clocks: ClockView) -> void
```

`FeetPatch` and `FeetSkirt` are plain records (centre, axis, half sizes, strength).
`GroundLightSource` is the narrow interface the world side implements: it gives the last ground
hit of a figure's body (chunk, face, point) and a one-off `at_point(point) -> Color`; tests fake
it. `MoverFeet` is ADR-0002's writer of the global `mover_feet` texture.

```glsl
// spatial_char_shadow.gdshader: the shadow copy (Decision 4)
shader_type spatial;
render_mode unshaded, cull_back;
uniform float shadow_grow = 0.07;   // the kind's, set once on its shared material
void vertex()   { VERTEX += NORMAL * shadow_grow; }
void fragment() { ALBEDO = vec3(0.0); }
```

### Implementation Guidelines

1. **Materials**: one `spatial_char_mover` material and one `spatial_char_shadow` material per
   figure kind, shared by all its figures (texture, `form_depth`, `shadow_grow` are kind values);
   per-figure values are instance uniforms on the visible mesh only. Past
   `instance_uniform_max`, a figure gets a duplicated mover material carrying them as ordinary
   values (ADR-0002's fallback).
2. **Building a figure**: instantiate the imported model, find its single `Skeleton3D` and
   `MeshInstance3D` (one each; the importer guaranteed it), make the shadow copy as a sibling of
   the mesh with the same `mesh`, `skin` and `skeleton`, set the cast settings, make the
   `AnimationPlayer` in manual mode, all in `Figure.setup` before `add_child`. The copy and the
   player are nested nodes, display only (ADR-0005).
3. **Order inside `Figures.present`**: for every figure, (a) pose (Decision 9), (b) light
   (Decision 1: sample only if the body's ground hit changed this frame, then `reach`), (c)
   instance uniforms where changed; then (d) choose the 16 casting figures nearest the eye, (e)
   their patches and skirts from this frame's bones, (f) one `MoverFeet` write. Poses first, so the
   patch follows the feet drawn this frame.
4. **Which clock**: world figures `clocks.world_step()`; staged performers `clocks.stage_step()`.
   Acts read their elapsed time from the owning system's state (Creature behaviour), never from a
   sum kept by the figure.
5. **Never**: `animation_finished`, method tracks, `AnimationTree`, `play()` without manual mode,
   `Engine.time_scale`, `_process` in a figure, a shadow mesh in an asset, a figure taking
   `ATTENUATION` in its shader, `SHADOW_CASTING_SETTING_ON` on the visible mesh.
6. **The ground's corner table** is loaded with the chunk and freed with it; a figure whose chunk
   is freed keeps its shown light.
7. **Haze colour** stays ADR-0002's `haze_colour_at()`; set in the same write as the light.

## Alternatives Considered

### Alternative 1: a grid of light samples per cell

A 2D grid at 0.5 m per floor level, sampled bilinearly. Rejected as the default: 64 KiB per level
of a 64 m cell, a height test to choose the level under a bridge, values between samples that are
not the floor's own, and a lookup the figure must find by position where the face is already
named by its ray. Kept as the fallback if Jolt's face index proves costly (Risks).

### Alternative 2: the light of the nearest visible vertex, or of the whole cell

Nearest vertex pops by the full sun step (0.42 to 0.14 in one frame) at a sun edge; one value a
cell or a room is wrong in every courtyard with a wall's shadow. Rejected.

### Alternative 3: widening the rim with `light_angular_distance`, or with looks D and E

P1: 0.20 to 0.24 m2 at 5 degrees, nothing at 1 or 2. D and E coarsen the whole map and cost shape
and crawl (ADR-0002 Decision 11). Rejected as the means; D and E stay ADR-0002's owner-facing
looks.

### Alternative 4: figures that take the sun's shadow

P3: the grown caster shadows the whole body (mean 50.0 to 32.4); taking only others' shadows is not
possible with one map. A figure taking shadows with an ungrown caster gives back the thin core the
spike fought. Rejected.

### Alternative 5: animation on engine time, or an `AnimationTree`

Engine time breaks ADR-0004 (a stopped world would keep breathing, a slowed one would not slow).
An `AnimationTree` adds a state machine whose transitions are a second source of timing; seek and
crossfade cover the figure's needs. Rejected.

### Alternative 6: form shade by a ramp texture or a hard two-tone

The owner disliked a comic feel; a band reads as cel shading. A smooth cosine floored at the shadow
tone does not band. Rejected.

## Consequences

### Positive

- A figure's light is the floor's own light, read with no extra ray; a sun edge is a blend over
  the floor's own distance.
- One code path from flat to softly shaded; the art director's 0.60 is one number.
- The shadow seats the figure at the place's own tone, wider and softer at its rim, with the true
  shape in its core.
- Animation can never time the game; a stopped or slowed world holds or slows every pose.
- The artist authors one mesh, one skin, one sheet; the rest is made at load or checked on import.

### Negative

- ADR-0001 writes a corner table and cuts collision faces finer; ADR-0002 changes its light
  function (patch on moving lights, skirt) and `mover_feet`.
- Jolt's face index must be on, at a memory cost not yet measured.
- A large figure is lit as one: half in a wall's shadow it is lit as its centre stands.
- The skirt adds texel reads per grounded pixel in sun; its look is quiet and must be judged.
- The patch stays faint under a bright torch; that is accepted, not fixed.

### Neutral

- Figures take no shadow, as ADR-0002 already drew them.
- Townspeople and creatures share every rule; heroes have no body in the picture (ADR-0002
  Decision 6).

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| Jolt's face index costs too much memory on the largest place | ADR-0010's measurement | Alternative 1's grid, written by the bake beside the chunk; Decision 1's ease unchanged |
| Collision faces and visible faces differ enough that a figure's light disagrees with its floor | Validation Criterion 13 on the first baked place | The bake writes `face_light` from the visible mesh's light at the collision corners (it already does); cut collision faces finer |
| The skirt reads as a round patch | The art director's look (Criterion 15) | Lower `skirt_strength`, or 0 for that kind; `shadow_skirt` false |
| The skirt's or patch's reads cost too much on the reference card | ADR-0002's Criterion 16 extended (Criterion 16 here) | The skirt loop over the 8 nearest casters only; then off |
| Form shade too quiet to matter in high sun (spike pass 5: B differs from A by about a sixth) | The owner's look at `51` and `52` | `form_depth` 0 (flat), one number |
| 48 bones is too few for a villain or too many for the card | The first villain; ADR-0013 | Raise or lower `figure_bones_max` with ADR-0013 |
| A skinned shadow copy doubles skinning cost on a weak card | Criterion 17 | Skin the visible mesh only and cast from it ungrown (the thin core returns) |

## GDD Requirements Addressed

| Requirement | GDD rule | How this record satisfies it |
|---|---|---|
| TR-roster-012 | `creature-roster-and-threat-reading.md` rules 20, 21 (the body says it first; seen before it sees) | Decisions 3 and 9 keep the body readable as one softly lit shape whose act poses (and hurt states, rule 6) show at their exact game time; Decision 4 and 7 give the shadow that changes with a wind-up; Decision 1 lights it as its ground so it never reads as a dark cut-out. Reading at `read_range` (rule 21) rests on ADR-0002's haze and the art, and is not measured here |
| TR-feedback-005 | `combat-presentation-and-feedback.md` rules 8 to 10 (order of weight; heroes' and creatures' looks; 10a lights) | Decision 9: a pose is never dropped and an act's pose is sought to its game time; clips are named by the look's family; rule 10a's lights light the figure and floor and cast no shadow (Decision 12 row 6), and the patch darkens them too (Decision 8) |

## Performance Implications

| What | Figure | Measured or guessed |
|---|---|---|
| Ground light lookup, 24 figures | About 0.015 ms a frame over the rays they already cast (0.052 against 0.037 ms) | Measured, P5, container CPU |
| Corner table | 12 bytes a ground face (0.38 MiB for 32,768) | Measured, P5 |
| Jolt face index memory | Not known | Not measured |
| Animation, 24 figures, 33 bones | 0.25 ms a frame advanced (worst 0.37 ms, one 2.0 ms outlier); 0.078 ms sought | Measured, P4, container CPU, no skinning |
| Shadow copy | One more skinned instance a figure, no extra draw in either pass | Measured draws (spike pass 4); skinning cost not measured |
| Skirt | 2 texel reads per casting figure per grounded pixel in sun (up to 32 for 16 figures) | Counted; cost not measured on a card |
| Foot patch on moving lights | One multiply per moving light per pixel | Counted (spike pass 4) |
| Instance uniforms | One instance a figure (three values), unchanged | Counted |
| Form term | One dot product, a clamp, three mixes per pixel in the sun's call | Counted (spike pass 3) |

## Migration Plan

None: no code exists. The first story builds `FigureKind`, `GroundLight`, `FigureLight` and
`FigureAnimator` with their unit tests against a fake ground and a fake clock, then one
`Figure` from the Needlejaw model in the combat room with `spatial_char_mover` and
`spatial_char_shadow`, after ADR-0002 and ADR-0001 carry the asks. The spike's code is not copied.

## Validation Criteria

Unit tests (the project's runner):

1. `GroundLight.sample` returns each corner's value at that corner and the weighted mean inside;
   an index out of range returns -1s and logs one fault.
2. `FigureLight.reach` with step 0 returns the same light 30 times; with a step equal to
   `figure_light_ease` it covers 1 - e^-1 of the gap; `needs_write` is false under 1/255.
3. `FigureAnimator` on a manual player: `show_loop` with step 0 for 30 frames holds the pose;
   steps of a quarter speed reach a quarter of the clip; `show_act` at 0.425 equals 25 advances of
   0.017 s; `show_walk` with distance 0 holds the stride.
4. A manual player does not move over 30 engine frames (`await frames(30)`) with no call.
5. The figures schema refuses `form_depth` 1.2, `skirt_strength` 0.8, a `feet` list of three,
   and clamps `form_floor_cover` to `shadow_keep`.
6. The importer's check refuses: two skins, 49 bones, 5 weights a vertex, a missing foot bone, a
   method track, a neutral field of value 0.8 and chroma 0.02 not in `accent_tones`.

Integration tests (headless, the runner):

7. A `Figure` set up and added: the visible mesh casts off, the copy `SHADOWS_ONLY` with the
   kind's material, the player in manual mode, the skeleton's modifier mode manual.
8. `Figures.present` with a fake world at step 0 changes no pose and no instance uniform.
9. A walk across a fake sun edge at 1.4 m/s changes `baked_light` by at most 0.02 a frame.
10. `mover_feet` holds the 16 nearest casting figures, rows 0 to 3, after the poses of that frame.
11. With Jolt and the setting on, the ground ray over a baked test cell returns the face whose
    `face_light` corners give the vertex colour of the floor at that point within 1/255.
12. Grep: no `animation_finished`, `animation_started`, `TYPE_METHOD` or `AnimationTree` in
    `src/presentation/figures/`.

On a real machine, or by the art director's eye:

13. In the first baked place, a figure at ten points across a wall's shadow: its `baked_light`
    within 2/255 of the floor's vertex light under it; no frame-to-frame jump over 2/255 walking.
14. The shadow tone: a broad caster's darkest point within 0.02 of the wall's baked shadow on the
    same ground, never darker, with the bake's `shadow_keep`.
15. The art director judges the skirt at 0.5 and off, from the party's eye at 3.4 m and 7.2 m:
    soft and wide, not a round patch; and the form at `form_depth` 0.8 against 0.
16. The gorge walk with 16 casting figures in view: the frame cost with the skirt on and off on
    the reference card.
17. 24 figures awake and animating: the frame cost of skinning with and without the shadow copy.

## Related

- ADR-0001, ADR-0002 (Decisions 4, 5, 6, 7, 11, 12; asks row 10), ADR-0004 (Decisions 2, 5, 7),
  ADR-0005, ADR-0006, ADR-0007, ADR-0008; ADR-0010 and ADR-0013 (asked).
- Architecture document § 6.9, § 15 (row ADR-0014), § 17, § 19 rows 7 and 17.
- `design/art/art-bible.md`: "Only movers move the shadows", "Characters and creatures",
  "Surface rules for figures", "Distance: what survives", Section 8.
- `design/gdd/creature-roster-and-threat-reading.md` rules 6, 20, 21;
  `design/gdd/combat-presentation-and-feedback.md` rules 8 to 10a.
- `prototypes/figure-route-spike/README.md` (third to fifth passes); probes P1 to P5 of this
  record, kept under `prototypes/adr-probes/adr-0014/`.

## Review record

Written 2026-12-12; not yet reviewed.
