<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# ADR-0014 probes (figures, light, shadow and animation)

Record: `docs/architecture/adr-0014-figures-light-shadow-and-animation.md`, "Last Verified" (P1 to P5).
Seen in the scratch folder when copied: `spike/` (probe files and changed shaders), `jolt/`, `shots/`,
`p14.log`, `doc/`, and `td14probe/` (the reviewer's).

| Probe (record) | File | What it asks | Command | Result the record cites |
|---|---|---|---|---|
| P1 | `spike/probe14.gd`, `probe14.tscn` | The sun's `light_angular_distance` against the shadow's rim, 0 to 5 degrees, Compatibility on llvmpipe | in the laid-out spike (below): `timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility res://probe14.tscn -- --shots <dir>` | the record gives the question only; figures are in `results.txt` (rim 0.20 m2 at 0 deg to 0.24 m2 at 5 deg) |
| P2 | same run | A soft skirt round the mover's sun shadow in the ground shader (`#define SKIRT`) | same | `results.txt`: rim 0.98 to 2.94 m2 for four skirt settings |
| P3 | same run (printed as "P6" in the script and log) | A mover that takes the sun's shadow while its own grown caster is on (`char_mover_take.gdshader`, `TAKE_SHADOW`) | same | `results.txt`: mean luminance 50.0 (takes none), 32.4 (takes it), 0.0 (caster off) |
| P4 | `spike/probe_anim.gd` | `AnimationPlayer` in manual mode: frozen, slowed, a long step, a looped clip, a method key jumped over, cost of 24 figures of 33 bones, `seek` against `advance`, `Skeleton3D.modifier_callback_mode_process` | `timeout 120 godot --headless --path . -s res://probe_anim.gd` (in the laid-out spike) | "frozen, slowed, a long step ... manual process mode" |
| P4 (second part) | `spike/probe_snap.gd` | `play` with a blend then `seek`; out of an act into a loop; seek past the end; the imported model has no `AnimationPlayer` | `... -s res://probe_snap.gd` | same |
| P6 | `spike/probe_snap.gd` (the same file as the second part of P4 above) | An act's first frame: `play(act, 0.2)` then `seek(0.25, true)`, the technical director's case re-run | `... -s res://probe_snap.gd` in the laid-out spike | the record's P6 lines: after `play(act, 0.2)` a `seek` left the blend, so `play(act, 0.0)` is needed for the first frame (printed `P6.1`, `P6.2` here) |
| P5 | `jolt/probe_face.gd` | The ground's light through the ground ray's face under Jolt: is `face_index` given, right, the cost of 24 rays, a walk across a sun edge | `timeout 120 godot --headless --path prototypes/adr-probes/adr-0014/jolt -s probe_face.gd` | "whether `face_index` is given, whether it names the right face, the cost of 24 rays and lookups, and a walk across a sun edge" |
| review | `review/p.gd` | The reviewer's probe: an `AnimationPlayer` with two clips, `seek` only against `advance(0)` and `advance(0.1)`, `seek` past the end | `--path .../adr-0014/review -s p.gd` | not named in the record |

`results.txt` holds the result lines of the scratch `p14.log` (P1, P2, P3 under the script's own names), not the raw log.
`jolt/` is a project of its own, with `enable_ray_cast_face_index` set in its `project.godot`. The comment in
`probe_face.gd` mentions `-- --off`; the script never reads it, so that flag does nothing.

## How to lay out the spike for P1 to P4

`spike/` here holds only what differs from `prototypes/figure-route-spike/` (the fifth pass) or is new:
`probe14.gd`, `probe14.tscn`, `probe_anim.gd`, `probe_snap.gd`, `shaders/char_mover_take.gdshader` (new),
and `shaders/env_baked_vhaze_form.gdshader` and `shaders/env_ground_light_form.gdshaderinc` (changed, marked
`PROBE`). `probe14.gd` extends the spike's `pass5.gd`, and the probes read its `data/poses.json`, models and
textures. To run, build a copy outside the repository:

```
bash prototypes/adr-probes/adr-0014/build_probe_spike.sh /some/scratch/p14build
cd /some/scratch/p14build && godot --headless --path . --import
```

then run the commands above in that folder. Nothing inside the repository's spike is changed.

**Run from the copy:** P4 (`probe_anim.gd`: frozen 0.0000, advance(0) holds, slowed 0.25 gives 0.2500, method key
fires after one frame, loop 0.35, 24 figures x 33 bones mean 0.283 ms a frame, `seek` x24 0.088 ms, pose by advance
equals `seek` true, manual modifier mode 2), `probe_snap.gd`, P5 (`face_index` right on 1000 of 1000; 24 rays 0.037 ms,
with lookup 0.052 ms; the walk's largest step 0.0132) and `review/p.gd`. These ran headless and printed what the record
describes (it gives no figures to compare). P1 to P3 were not run (Xvfb and llvmpipe, up to 10 minutes); their figures are
in `results.txt`, from the original run.

## Not kept

`doc/`, `shots/` (pictures; the record cites none by name), the raw `p14.log`, the spike's models, textures and
data (in `prototypes/figure-route-spike/`; the ones in the scratch copy are identical), `.godot/`, `*.uid`.

## Paths to fix before re-running

None. P1 to P3 write pictures only if `--shots <dir>` is given.
